// Windows-only companion. The game's ephemeral loopback listener owns its lifetime.
package main

import (
	"bufio"
	"context"
	"crypto/sha256"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net"
	"net/netip"
	"net/url"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"sync"
	"time"
	"unsafe"

	"golang.org/x/sys/windows"
	"tailscale.com/ipn"
	"tailscale.com/ipn/store"
	"tailscale.com/tsnet"
)

// Only the current Windows user can decrypt the embedded node's state.
type vault struct{ ipn.StateStore }

func protect(b []byte, encrypt bool) ([]byte, error) {
	in := windows.DataBlob{Size: uint32(len(b)), Data: unsafe.SliceData(b)}
	var out windows.DataBlob
	var err error
	if encrypt {
		err = windows.CryptProtectData(&in, nil, nil, 0, nil, windows.CRYPTPROTECT_UI_FORBIDDEN, &out)
	} else {
		err = windows.CryptUnprotectData(&in, nil, nil, 0, nil, windows.CRYPTPROTECT_UI_FORBIDDEN, &out)
	}
	if err != nil {
		return nil, err
	}
	defer windows.LocalFree(windows.Handle(unsafe.Pointer(out.Data)))
	return append([]byte{}, unsafe.Slice(out.Data, out.Size)...), nil
}
func (v vault) ReadState(k ipn.StateKey) ([]byte, error) {
	b, err := v.StateStore.ReadState(k)
	if err != nil {
		return nil, err
	}
	return protect(b, false)
}
func (v vault) WriteState(k ipn.StateKey, b []byte) error {
	if b == nil {
		return v.StateStore.WriteState(k, nil)
	}
	data, err := protect(b, true)
	if err != nil {
		return err
	}
	return v.StateStore.WriteState(k, data)
}

type event struct {
	Op      string `json:"op"`
	ID      int    `json:"id,omitempty"`
	Value   string `json:"value,omitempty"`
	Profile string `json:"profile,omitempty"`
	Data    []byte `json:"data,omitempty"`
}

type sender func(event)

func main() {
	log.SetOutput(io.Discard)
	if len(os.Args) != 4 || len(os.Args[2]) != 48 || len(os.Args[3]) > 32 {
		return
	}
	port, err := strconv.ParseUint(os.Args[1], 10, 16)
	if err != nil || port == 0 {
		return
	}
	ipc, err := net.DialTimeout("tcp4", fmt.Sprintf("127.0.0.1:%d", port), 3*time.Second)
	if err != nil {
		return
	}
	defer ipc.Close()
	var mu sync.Mutex
	enc := json.NewEncoder(ipc)
	send := func(e event) {
		mu.Lock()
		defer mu.Unlock()
		ipc.SetWriteDeadline(time.Now().Add(3 * time.Second))
		if enc.Encode(e) != nil {
			ipc.Close()
		}
	}
	send(event{Op: "hello", Value: os.Args[2]})
	ctx, stop := context.WithCancel(context.Background())
	defer stop()
	commands := make(chan event, 512)
	go func() {
		defer stop()
		scan := bufio.NewScanner(ipc)
		for scan.Scan() {
			var e event
			if json.Unmarshal(scan.Bytes(), &e) != nil || e.Op == "quit" {
				return
			}
			select {
			case commands <- e:
				if e.Op == "logout" {
					// Finish clearing the saved authorization even if the game
					// window closes immediately after the player signs out.
					<-ctx.Done()
					return
				}
			case <-ctx.Done():
				return
			}
		}
	}()
	if run(ctx, commands, send, os.Args[3]) != nil {
		send(event{Op: "failure", Value: "联机组件启动失败，请关闭重复运行的游戏并重试"})
	}
}

func trusted(raw string) bool {
	u, err := url.Parse(raw)
	return err == nil && u.Scheme == "https" && u.User == nil && (u.Host == "login.tailscale.com" || u.Host == "controlplane.tailscale.com") && strings.HasPrefix(u.Path, "/a/") && len(raw) < 2048
}

func run(ctx context.Context, commands <-chan event, send sender, version string) error {
	for _, s := range os.Environ() {
		k, _, _ := strings.Cut(s, "=")
		if strings.HasPrefix(strings.ToUpper(k), "TS_") || strings.HasPrefix(strings.ToUpper(k), "TSNET_") {
			os.Unsetenv(k)
		}
	}
	base, err := os.UserCacheDir()
	if err != nil {
		return err
	}
	dir := filepath.Join(base, "Zhicheng", "Link")
	if err = os.MkdirAll(dir, 0700); err != nil {
		return err
	}
	lock, err := os.OpenFile(filepath.Join(dir, "node.lock"), os.O_CREATE|os.O_RDWR, 0600)
	if err != nil {
		return err
	}
	defer lock.Close()
	if err = windows.LockFileEx(windows.Handle(lock.Fd()), windows.LOCKFILE_EXCLUSIVE_LOCK|windows.LOCKFILE_FAIL_IMMEDIATELY, 0, 1, 0, &windows.Overlapped{}); err != nil {
		return err
	}
	silent := func(string, ...any) {}
	path := filepath.Join(dir, "node.dpapi")
	fs, err := store.New(silent, path)
	if err != nil {
		return err
	}
	s := &tsnet.Server{Dir: dir, Store: vault{fs}, Hostname: "zhicheng-game", UserLogf: silent, Logf: silent}
	lc, err := s.LocalClient()
	if err != nil {
		return err
	}
	closed := false
	defer func() {
		if !closed {
			s.Close()
		}
	}()
	tick := time.NewTicker(550 * time.Millisecond)
	defer tick.Stop()
	var room *match
	defer func() {
		if room != nil {
			room.cancel()
		}
	}()
	var self netip.Addr
	var profile, auth string
	for {
		select {
		case <-ctx.Done():
			return nil
		case <-tick.C:
			sub, cancel := context.WithTimeout(ctx, 2*time.Second)
			st, err := lc.Status(sub)
			cancel()
			if err != nil {
				continue
			}
			if profile != "" {
				if st.BackendState == "NeedsLogin" || st.BackendState == "Stopped" || st.BackendState == "NeedsMachineAuth" || (st.Self != nil && st.Self.UserID != 0 && profile != accountID(int64(st.Self.UserID))) {
					send(event{Op: "failure", Value: "授权已失效，请重新登录"})
					return nil
				}
				continue
			}
			if st.AuthURL != "" && st.AuthURL != auth && trusted(st.AuthURL) {
				auth = st.AuthURL
				send(event{Op: "auth", Value: auth})
			}
			if st.BackendState == "NeedsMachineAuth" {
				send(event{Op: "approval"})
				continue
			}
			if st.BackendState != "Running" || st.Self == nil || st.Self.UserID == 0 {
				continue
			}
			for _, ip := range st.TailscaleIPs {
				if pool.Contains(ip) {
					self = ip
					break
				}
			}
			if !self.IsValid() {
				continue
			}
			user := st.User[st.Self.UserID]
			name := strings.TrimSpace(user.DisplayName)
			if name == "" {
				name, _, _ = strings.Cut(user.LoginName, "@")
			}
			profile = accountID(int64(st.Self.UserID))
			send(event{Op: "ready", Value: name, Profile: profile})
			tick.Reset(5 * time.Second)
		case e := <-commands:
			switch e.Op {
			case "logout":
				if room != nil {
					room.cancel()
				}
				sub, cancel := context.WithTimeout(ctx, 4*time.Second)
				err := lc.Logout(sub)
				cancel()
				s.Close()
				closed = true
				if del := os.Remove(path); del != nil && !os.IsNotExist(del) {
					send(event{Op: "failure", Value: "未能清除本机登录状态，请重试"})
					return nil
				}
				note := "已退出登录"
				if err != nil {
					note = "已清除本机登录，远端撤销未确认，请在 Tailscale 设备页核查"
				}
				send(event{Op: "logout", Value: note})
				return nil
			case "host", "join":
				if profile == "" || e.ID <= 0 {
					continue
				}
				// Never dial an arbitrary CGNAT address from an untrusted invite.
				if e.Op == "join" {
					ip := address(e.Value)
					sub, cancel := context.WithTimeout(ctx, 2*time.Second)
					st, err := lc.Status(sub)
					cancel()
					visible := false
					if err == nil && ip.IsValid() {
						for _, peer := range st.Peer {
							if slices.Contains(peer.TailscaleIPs, ip) {
								visible = true
								break
							}
						}
					}
					if !visible {
						send(event{Op: "error", ID: e.ID, Value: "未找到房主，请确认邀请码，并先接受房主的 Tailscale 设备分享"})
						continue
					}
				}
				if room != nil {
					room.cancel()
				}
				room = newMatch(ctx, e.ID, version, send)
				go room.start(s, self, e)
			case "leave":
				if room != nil && e.ID == room.id {
					room.cancel()
					room = nil
				}
			case "data":
				if room != nil && e.ID == room.id && len(e.Data) == 13 {
					select {
					case room.out <- e.Data:
					default:
						room.fail("网络拥堵，请重新开房")
					}
				}
			}
		}
	}
}

func accountID(id int64) string {
	return fmt.Sprintf("%x", sha256.Sum256([]byte(fmt.Sprintf("zhicheng/ts-user/%d", id))))[:24]
}
