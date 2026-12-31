package main

import (
	"context"
	"crypto/rand"
	"encoding/base32"
	"io"
	"net"
	"net/netip"
	"strings"
	"time"
)

const port = "41839"

var pool = netip.MustParsePrefix("100.64.0.0/10")
var alphabet = base32.NewEncoding("ABCDEFGHJKLMNPQRSTUVWXYZ23456789").WithPadding(base32.NoPadding)

// 3 address bytes + a fresh 48-bit ticket. No public room directory.
func invitation(ip netip.Addr) string {
	a := ip.As4()
	var raw [9]byte
	copy(raw[:], a[1:])
	rand.Read(raw[3:])
	return alphabet.EncodeToString(raw[:])
}
func address(code string) netip.Addr {
	raw, err := alphabet.DecodeString(code)
	if err != nil || len(raw) != 9 || alphabet.EncodeToString(raw) != code {
		return netip.Addr{}
	}
	ip := netip.AddrFrom4([4]byte{100, raw[0], raw[1], raw[2]})
	if !pool.Contains(ip) {
		return netip.Addr{}
	}
	return ip
}

type network interface {
	Listen(string, string) (net.Listener, error)
	Dial(context.Context, string, string) (net.Conn, error)
}
type match struct {
	context.Context
	cancel  context.CancelFunc
	id      int
	version string
	send    sender
	out     chan []byte
}

func newMatch(parent context.Context, id int, v string, send sender) *match {
	ctx, cancel := context.WithCancel(parent)
	return &match{ctx, cancel, id, v, send, make(chan []byte, 2048)}
}
func (m *match) emit(op, value string) { m.send(event{Op: op, ID: m.id, Value: value}) }
func (m *match) fail(msg string) {
	if m.Err() == nil {
		m.emit("error", msg)
	}
	m.cancel()
}

func (m *match) start(n network, ip netip.Addr, e event) {
	defer m.cancel()
	host := e.Op == "host"
	code := strings.ToUpper(e.Value)
	var listener net.Listener
	var target netip.Addr
	if host {
		l, err := n.Listen("tcp", ":"+port)
		if err != nil {
			m.fail("开房失败，请稍后重试")
			return
		}
		listener = l
		defer l.Close()
		context.AfterFunc(m, func() { l.Close() })
		code = invitation(ip)
		m.emit("hosted", code)
	} else {
		target = address(code)
		if !target.IsValid() || target == ip {
			m.fail("请粘贴好友发来的完整邀请码")
			return
		}
	}
	greeting := "TZ3/" + code + "/" + m.version + "\n"
	var until time.Time
	var partner string
	for m.Err() == nil {
		if !until.IsZero() && time.Now().After(until) {
			m.fail("重连超时，请重新开房")
			return
		}
		var c net.Conn
		var err error
		if host {
			c, err = listener.Accept()
			if err != nil {
				m.fail("房间已关闭")
				return
			}
		} else {
			sub, cancel := context.WithTimeout(m, 9*time.Second)
			c, err = n.Dial(sub, "tcp", net.JoinHostPort(target.String(), port))
			cancel()
			if err != nil {
				if until.IsZero() {
					m.fail("无法连接房主，请确认已加入同一 Tailscale 网络或共享设备")
					return
				}
				select {
				case <-time.After(500 * time.Millisecond):
					continue
				case <-m.Done():
					return
				}
			}
		}
		peer, _, _ := net.SplitHostPort(c.RemoteAddr().String())
		unhook := context.AfterFunc(m, func() { c.Close() })
		c.SetDeadline(time.Now().Add(3 * time.Second))
		if host {
			buf := make([]byte, len(greeting))
			_, err = io.ReadFull(c, buf)
			if err != nil || string(buf) != greeting || (partner != "" && partner != peer) {
				c.Write([]byte{0})
				unhook()
				c.Close()
				continue
			}
			if _, err = c.Write([]byte{1}); err != nil {
				unhook()
				c.Close()
				continue
			}
			partner = peer
		} else {
			var ack [1]byte
			if _, err = c.Write([]byte(greeting)); err == nil {
				_, err = io.ReadFull(c, ack[:])
			}
			if err != nil || ack[0] != 1 {
				unhook()
				c.Close()
				m.fail("邀请已失效、房间已满或游戏版本不同")
				return
			}
		}
		c.SetDeadline(time.Time{})
		until = time.Time{}
		m.exchange(c)
		unhook()
		if m.Err() != nil {
			return
		}
		m.emit("away", "")
		until = time.Now().Add(15 * time.Second)
		// Both games enforce the 15 s deadline, including while Accept is blocked.
		select {
		case <-time.After(400 * time.Millisecond):
		case <-m.Done():
			return
		}
	}
}

// Wire frames are always 13 bytes, including a reserved zero heartbeat.
// The game exchanges inputs and ordered host frames only.
func (m *match) exchange(c net.Conn) {
	for len(m.out) > 0 {
		<-m.out
	}
	done := make(chan struct{})
	stopped := make(chan struct{})
	go func() {
		defer close(stopped)
		defer c.Close()
		tick := time.NewTicker(time.Second)
		defer tick.Stop()
		for {
			var packet []byte
			select {
			case <-done:
				return
			case <-m.Done():
				return
			case packet = <-m.out:
			case <-tick.C:
				packet = make([]byte, 13)
			}
			c.SetWriteDeadline(time.Now().Add(4 * time.Second))
			if _, err := c.Write(packet); err != nil {
				return
			}
		}
	}()
	m.emit("connected", "")
	for m.Err() == nil {
		data := make([]byte, 13)
		c.SetReadDeadline(time.Now().Add(5 * time.Second))
		if _, err := io.ReadFull(c, data); err != nil {
			break
		}
		if data[0] >= 1 && data[0] <= 6 {
			m.send(event{Op: "data", ID: m.id, Data: data})
		}
	}
	close(done)
	c.Close()
	<-stopped
}
