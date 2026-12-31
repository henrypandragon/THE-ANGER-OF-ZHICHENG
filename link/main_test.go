package main

import (
	"bytes"
	"context"
	"net/http/httptest"
	"net/netip"
	"path/filepath"
	"testing"
	"time"

	"tailscale.com/ipn/store"
	"tailscale.com/tsnet"
	"tailscale.com/tstest/integration"
	"tailscale.com/tstest/integration/testcontrol"
	"tailscale.com/types/logger"
)

func TestIdentity(t *testing.T) {
	if !trusted("https://login.tailscale.com/a/example") || trusted("https://login.tailscale.com.example/a/token") || trusted("file:///a/url") {
		t.Fatal("invalid login filter")
	}
	if accountID(4) == accountID(5) {
		t.Fatal("profile collision")
	}
	b := []byte("test-state")
	enc, err := protect(b, true)
	if err != nil || bytes.Equal(b, enc) {
		t.Fatal(err)
	}
	plain, err := protect(enc, false)
	if err != nil || !bytes.Equal(b, plain) {
		t.Fatal(err)
	}
	ip := netip.MustParseAddr("100.65.33.12")
	code := invitation(ip)
	if len(code) != 15 || address(code) != ip || address("AAAA").IsValid() {
		t.Fatal("invalid invite")
	}
}

// Two real userspace WireGuard nodes under a local test coordinator, no account required.
func TestPrivateRoom(t *testing.T) {
	control := &testcontrol.Server{DERPMap: integration.RunDERPAndSTUN(t, logger.Discard, "127.0.0.1"), MagicDNSDomain: "test.ts.net", Logf: logger.Discard}
	server := httptest.NewUnstartedServer(control)
	control.HTTPTestServer = server
	server.Start()
	t.Cleanup(server.Close)
	ctx, cancel := context.WithTimeout(t.Context(), 35*time.Second)
	defer cancel()
	node := func(name string) (*tsnet.Server, netip.Addr) {
		dir := t.TempDir()
		fs, err := store.New(logger.Discard, filepath.Join(dir, "node.dpapi"))
		if err != nil {
			t.Fatal(err)
		}
		s := &tsnet.Server{Hostname: name, Dir: dir, ControlURL: server.URL, Store: vault{fs}, UserLogf: logger.Discard}
		t.Cleanup(func() { s.Close() })
		st, err := s.Up(ctx)
		if err != nil {
			t.Fatal(err)
		}
		if st.Self == nil || st.Self.UserID == 0 {
			t.Fatal("no login profile")
		}
		ip, _ := s.TailscaleIPs()
		return s, ip
	}
	a, ipa := node("host")
	b, ipb := node("guest")
	left, right := make(chan event, 100), make(chan event, 100)
	wait := func(queue chan event, op string) event {
		t.Helper()
		select {
		case got := <-queue:
			if got.Op != op {
				t.Fatalf("want %s, got %v", op, got)
			}
			return got
		case <-ctx.Done():
			t.Fatalf("timeout waiting for %s", op)
		}
		return event{}
	}
	host := newMatch(ctx, 1, "0.8.3-dev", func(e event) { left <- e })
	go host.start(a, ipa, event{Op: "host"})
	invite := wait(left, "hosted").Value
	guest := func(version string) *match {
		g := newMatch(ctx, 2, version, func(e event) { right <- e })
		go g.start(b, ipb, event{Op: "join", Value: invite})
		return g
	}
	guest("0.8.2-dev")
	wait(right, "error")
	for i := 0; i < 2; i++ {
		g := guest("0.8.3-dev")
		wait(left, "connected")
		wait(right, "connected")
		frame := []byte{4, 1, 0, 0, 0, 2, 0, 0, 0, 3, 0, 0, 0}
		host.out <- frame
		if !bytes.Equal(wait(right, "data").Data, frame) {
			t.Fatal("bad host frame")
		}
		g.out <- frame
		if !bytes.Equal(wait(left, "data").Data, frame) {
			t.Fatal("bad guest frame")
		}
		g.cancel()
		wait(left, "away")
	}
	host.cancel()
	lc, _ := a.LocalClient()
	if err := lc.Logout(ctx); err != nil {
		t.Fatal(err)
	}
}
