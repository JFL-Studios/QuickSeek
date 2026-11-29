package ws

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/coder/websocket"

	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

type wsEnv struct {
	Type string          `json:"type"`
	Seq  uint64          `json:"seq"`
	Data json.RawMessage `json:"data"`
}

func newTestWSServer(t *testing.T) (*httptest.Server, *game.Manager) {
	t.Helper()
	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("mission.Load: %v", err)
	}
	seed := uint64(7)
	mgr := game.NewManager(clock.Real{}, cat, game.ManagerConfig{
		MissionSeed:  &seed,
		PrepareEvent: PrepareEvent,
	})
	t.Cleanup(func() { _ = mgr.Shutdown(context.Background()) })

	h := NewHandler(mgr, Options{
		PingInterval:  30 * time.Second,
		PongTimeout:   5 * time.Second,
		WriteTimeout:  2 * time.Second,
		SendQueueSize: 16,
	})
	mux := http.NewServeMux()
	mux.Handle("GET /v1/sessions/{code}/ws", h)
	srv := httptest.NewServer(mux)
	t.Cleanup(srv.Close)
	return srv, mgr
}

func dialWS(t *testing.T, srv *httptest.Server, code, token string) *websocket.Conn {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	url := strings.Replace(srv.URL, "http://", "ws://", 1) + "/v1/sessions/" + code + "/ws"
	var opts *websocket.DialOptions
	if token != "" {
		opts = &websocket.DialOptions{HTTPHeader: http.Header{"Authorization": {"Bearer " + token}}}
	}
	c, _, err := websocket.Dial(ctx, url, opts)
	if err != nil {
		t.Fatalf("dial: %v", err)
	}
	t.Cleanup(func() { _ = c.CloseNow() })
	return c
}

func readEnv(t *testing.T, c *websocket.Conn) wsEnv {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	_, data, err := c.Read(ctx)
	if err != nil {
		t.Fatalf("read: %v", err)
	}
	var e wsEnv
	if err := json.Unmarshal(data, &e); err != nil {
		t.Fatalf("unmarshal: %v", err)
	}
	return e
}

func expectCloseCode(t *testing.T, c *websocket.Conn, want int) {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	for {
		_, _, err := c.Read(ctx)
		if err != nil {
			if got := websocket.CloseStatus(err); got != websocket.StatusCode(want) {
				t.Fatalf("close code = %d, want %d (err=%v)", got, want, err)
			}
			return
		}
	}
}

func TestWSProtocolAndCloseCodes(t *testing.T) {
	srv, mgr := newTestWSServer(t)
	ctx := context.Background()

	zero := 0
	sess, host, err := mgr.CreateSession(ctx, "Alice", &game.SettingsPatch{CountdownSec: &zero})
	if err != nil {
		t.Fatalf("CreateSession: %v", err)
	}
	_, bob, err := mgr.Join(ctx, sess.Code(), "Bob")
	if err != nil {
		t.Fatalf("Join: %v", err)
	}

	// Unknown session -> 4004; bad token -> 4001.
	expectCloseCode(t, dialWS(t, srv, "AAAAAA", host.PlayerToken), game.CloseSessionNotFound)
	expectCloseCode(t, dialWS(t, srv, sess.Code(), "invalid-token"), game.CloseUnauthorized)

	// Host connects -> receives session_snapshot with selfPlayerId, then ping -> pong.
	cHost := dialWS(t, srv, sess.Code(), host.PlayerToken)
	first := readEnv(t, cHost)
	if first.Type != string(game.EventSessionSnapshot) {
		t.Fatalf("first event = %q, want session_snapshot", first.Type)
	}
	var snap game.SessionSnapshot
	_ = json.Unmarshal(first.Data, &snap)
	if snap.SelfPlayerID != host.PlayerID {
		t.Fatalf("selfPlayerId = %q, want %q", snap.SelfPlayerID, host.PlayerID)
	}
	wctx, cancel := context.WithTimeout(ctx, 2*time.Second)
	_ = cHost.Write(wctx, websocket.MessageText, []byte(`{"type":"ping"}`))
	cancel()
	for {
		ev := readEnv(t, cHost)
		if ev.Type == string(game.EventPong) {
			break
		}
	}

	// Duplicate connection for host replaces the old one with 4008.
	cHost2 := dialWS(t, srv, sess.Code(), host.PlayerToken)
	if ev := readEnv(t, cHost2); ev.Type != string(game.EventSessionSnapshot) {
		t.Fatalf("replacement first event = %q", ev.Type)
	}
	expectCloseCode(t, cHost, game.CloseReplaced)

	// Bob connects, then host kicks Bob -> Bob closed with 4010.
	cBob := dialWS(t, srv, sess.Code(), bob.PlayerToken)
	_ = readEnv(t, cBob)
	if err := sess.Kick(ctx, host.PlayerToken, bob.PlayerID); err != nil {
		t.Fatalf("Kick: %v", err)
	}
	expectCloseCode(t, cBob, game.CloseKicked)

	// Start -> End -> Restart: host receives session_snapshot with SelfPlayerID populated.
	if err := sess.Start(ctx, host.PlayerToken); err != nil {
		t.Fatalf("Start: %v", err)
	}
	if err := sess.End(ctx, host.PlayerToken); err != nil {
		t.Fatalf("End: %v", err)
	}
	if err := sess.Restart(ctx, host.PlayerToken); err != nil {
		t.Fatalf("Restart: %v", err)
	}
	for {
		ev := readEnv(t, cHost2)
		if ev.Type == string(game.EventSessionSnapshot) {
			var rsnap game.SessionSnapshot
			_ = json.Unmarshal(ev.Data, &rsnap)
			if rsnap.State != game.StateLobby || rsnap.SelfPlayerID != host.PlayerID {
				t.Fatalf("restart snapshot state=%q self=%q", rsnap.State, rsnap.SelfPlayerID)
			}
			break
		}
	}
}
