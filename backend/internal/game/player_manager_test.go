package game

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
)

func TestJoinValidationCapacityAndInGameRetention(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)
	mgr := NewManager(clk, cat, DefaultManagerConfig())
	defer func() { _ = mgr.Shutdown(context.Background()) }()

	// Nickname validation
	if _, _, err := mgr.CreateSession(context.Background(), "   ", nil); !errors.Is(err, ErrValidation) {
		t.Fatalf("blank nickname err = %v, want ErrValidation", err)
	}
	if _, _, err := mgr.CreateSession(context.Background(), "a\nb", nil); !errors.Is(err, ErrValidation) {
		t.Fatalf("newline nickname err = %v, want ErrValidation", err)
	}
	if _, _, err := mgr.CreateSession(context.Background(), "1234567890123456789012345", nil); !errors.Is(err, ErrValidation) {
		t.Fatalf("25-char nickname err = %v, want ErrValidation", err)
	}

	intP := func(v int) *int { return &v }
	boolP := func(v bool) *bool { return &v }
	sess, hostRes, err := mgr.CreateSession(context.Background(), "Alice", &SettingsPatch{
		MaxPlayers:    intP(2),
		AllowLateJoin: boolP(false),
		CountdownSec:  intP(0),
		RoundCount:    intP(1),
	})
	if err != nil {
		t.Fatalf("CreateSession: %v", err)
	}

	// Case-insensitive duplicate nickname
	if _, _, err := mgr.Join(context.Background(), sess.Code(), "alice"); !errors.Is(err, ErrNicknameTaken) {
		t.Fatalf("duplicate nickname err = %v, want ErrNicknameTaken", err)
	}

	// Lowercase & whitespace code normalization
	_, bobRes, err := mgr.Join(context.Background(), " "+sess.Code()+" ", "Bob")
	if err != nil {
		t.Fatalf("Join Bob: %v", err)
	}

	// Session full
	if _, _, err := mgr.Join(context.Background(), sess.Code(), "Charlie"); !errors.Is(err, ErrSessionFull) {
		t.Fatalf("session full err = %v, want ErrSessionFull", err)
	}

	// Bob leaves in lobby -> completely deleted, nickname "Bob" freed!
	if err := sess.Leave(context.Background(), bobRes.PlayerToken); err != nil {
		t.Fatalf("Bob Leave in lobby: %v", err)
	}
	_, bob2Res, err := mgr.Join(context.Background(), sess.Code(), "bob")
	if err != nil {
		t.Fatalf("re-join freed nickname in lobby: %v", err)
	}

	// Start game -> AllowLateJoin=false rejects Charlie
	if err := sess.Start(context.Background(), hostRes.PlayerToken); err != nil {
		t.Fatalf("Start: %v", err)
	}
	if _, _, err := mgr.Join(context.Background(), sess.Code(), "Charlie"); !errors.Is(err, ErrGameInProgress) {
		t.Fatalf("late join disabled err = %v, want ErrGameInProgress", err)
	}

	// Bob2 leaves in-game -> retained in scoreboard and nickname reserved until Restart
	if err := sess.Leave(context.Background(), bob2Res.PlayerToken); err != nil {
		t.Fatalf("Bob2 Leave in-game: %v", err)
	}
	clk.Advance(120 * time.Second) // finish 1-round game

	if _, _, err := mgr.Join(context.Background(), sess.Code(), "Charlie"); !errors.Is(err, ErrSessionFinished) {
		t.Fatalf("join finished err = %v, want ErrSessionFinished", err)
	}

	// Restart frees left player's nickname
	if err := sess.Restart(context.Background(), hostRes.PlayerToken); err != nil {
		t.Fatalf("Restart: %v", err)
	}
	if _, _, err := mgr.Join(context.Background(), sess.Code(), "Bob"); err != nil {
		t.Fatalf("join freed nickname after Restart: %v", err)
	}
}

func TestLobbyDisconnectGraceAndHostGrace(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)
	// Short explicit windows keep this test focused on the transfer/removal mechanics.
	cfg := DefaultManagerConfig()
	cfg.LobbyHostGrace = 30 * time.Second
	cfg.LobbyDisconnectGrace = 2 * time.Minute
	mgr := NewManager(clk, cat, cfg)
	defer func() { _ = mgr.Shutdown(context.Background()) }()

	sess, hostRes, _ := mgr.CreateSession(context.Background(), "Host", nil)
	_, p2Res, _ := mgr.Join(context.Background(), sess.Code(), "Player2")
	_, p3Res, _ := mgr.Join(context.Background(), sess.Code(), "Player3")

	subHost := &mockSubscriber{}
	subP2 := &mockSubscriber{}
	subP3 := &mockSubscriber{}
	_, _ = sess.Attach(context.Background(), hostRes.PlayerToken, subHost)
	_, _ = sess.Attach(context.Background(), p2Res.PlayerToken, subP2)
	_, _ = sess.Attach(context.Background(), p3Res.PlayerToken, subP3)

	// Host disconnects -> reconnects after 20s (< 30s HOST_GRACE) -> host stays Host
	sess.Detach(hostRes.PlayerID, subHost)
	clk.Advance(20 * time.Second)
	subHost2 := &mockSubscriber{}
	_, _ = sess.Attach(context.Background(), hostRes.PlayerToken, subHost2)
	clk.Advance(15 * time.Second)
	snap, _ := sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if snap.HostID != hostRes.PlayerID {
		t.Fatalf("host changed despite reconnecting within grace: got %s", snap.HostID)
	}

	// Host disconnects again -> 30s expires -> transfers to Player2 (earliest connected)
	sess.Detach(hostRes.PlayerID, subHost2)
	clk.Advance(30 * time.Second)
	snap, _ = sess.Snapshot(context.Background(), p2Res.PlayerToken)
	if snap.HostID != p2Res.PlayerID {
		t.Fatalf("hostId = %s after HOST_GRACE, want %s (Player2)", snap.HostID, p2Res.PlayerID)
	}

	// Old host reconnects at +45s (< 2m LOBBY_DISCONNECT_GRACE) -> remains regular player!
	clk.Advance(15 * time.Second)
	subHost3 := &mockSubscriber{}
	_, _ = sess.Attach(context.Background(), hostRes.PlayerToken, subHost3)
	snap, _ = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if snap.HostID != p2Res.PlayerID {
		t.Fatalf("reconnected old host reclaimed host unexpectedly: %s", snap.HostID)
	}

	// Player3 detaches in lobby -> removed after 2m LOBBY_DISCONNECT_GRACE, nickname freed
	sess.Detach(p3Res.PlayerID, subP3)
	clk.Advance(2 * time.Minute)
	snap, _ = sess.Snapshot(context.Background(), p2Res.PlayerToken)
	if len(snap.Players) != 2 {
		t.Fatalf("expected 2 players after Player3 lobby timeout, got %d", len(snap.Players))
	}
	if _, _, err := mgr.Join(context.Background(), sess.Code(), "Player3"); err != nil {
		t.Fatalf("expected Player3 nickname freed after lobby timeout: %v", err)
	}
}

func TestManagerTTLsMaxSessionsAndCleanShutdown(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)
	cfg := DefaultManagerConfig()
	cfg.MaxGlobalSessions = 2

	mgr := NewManager(clk, cat, cfg)

	s1, _, err := mgr.CreateSession(context.Background(), "H1", nil)
	if err != nil {
		t.Fatalf("CreateSession s1: %v", err)
	}
	s2, h2, err := mgr.CreateSession(context.Background(), "H2", &SettingsPatch{
		CountdownSec: func() *int { v := 0; return &v }(),
		RoundCount:   func() *int { v := 1; return &v }(),
		// Keep the round active past AbandonedTTL so the session is abandoned, not finished.
		RoundDurationSec: func() *int { v := 900; return &v }(),
	})
	if err != nil {
		t.Fatalf("CreateSession s2: %v", err)
	}
	if _, _, err := mgr.CreateSession(context.Background(), "H3", nil); !errors.Is(err, ErrServerFull) {
		t.Fatalf("MaxGlobalSessions err = %v, want ErrServerFull", err)
	}

	sub1 := &mockSubscriber{}
	_, _ = s1.Attach(context.Background(), func() string {
		// Create another session isn't needed; let's attach via CreateSession token
		return ""
	}(), sub1) // ignore error, test with s2

	sub2 := &mockSubscriber{}
	_, _ = s2.Attach(context.Background(), h2.PlayerToken, sub2)
	if mgr.Stats().ActiveConnections != 1 || mgr.Stats().ActiveSessions != 2 {
		t.Fatalf("unexpected Stats: %+v", mgr.Stats())
	}

	// Start s2 then detach -> abandoned after 5m Tick; s1 lobby idle after 30m Tick
	_ = s2.Start(context.Background(), h2.PlayerToken)
	s2.Detach(h2.PlayerID, sub2)
	clk.Advance(5 * time.Minute)
	mgr.Tick(clk.Now())
	if _, err := mgr.GetSession(s2.Code()); !errors.Is(err, ErrSessionNotFound) {
		t.Fatalf("expected abandoned s2 closed after 5m Tick, got %v", err)
	}
	if _, err := mgr.GetSession(s1.Code()); err != nil {
		t.Fatalf("s1 should still be open at 5m, got %v", err)
	}

	clk.Advance(25 * time.Minute)
	mgr.Tick(clk.Now())
	if _, err := mgr.GetSession(s1.Code()); !errors.Is(err, ErrSessionNotFound) {
		t.Fatalf("expected lobby idle s1 closed after 30m Tick, got %v", err)
	}

	// Shutdown with active session + subscriber -> server_shutdown + 1012 + 0 pending timers
	s3, h3, err := mgr.CreateSession(context.Background(), "H3", nil)
	if err != nil {
		t.Fatalf("CreateSession s3: %v", err)
	}
	sub3 := &mockSubscriber{}
	if _, err := s3.Attach(context.Background(), h3.PlayerToken, sub3); err != nil {
		t.Fatalf("Attach s3: %v", err)
	}

	if err := mgr.Shutdown(context.Background()); err != nil {
		t.Fatalf("Shutdown: %v", err)
	}
	closed, code, _ := sub3.ClosedState()
	if !closed || code != CloseServiceRestart {
		t.Fatalf("sub3 closed=(%v, %d), want (true, 1012)", closed, code)
	}
	evts := sub3.Events()
	if len(evts) == 0 || evts[len(evts)-1].Type != EventServerShutdown {
		t.Fatalf("expected server_shutdown event, got %+v", evts)
	}
	if mgr.Stats().ActiveSessions != 0 || mgr.Stats().ActiveConnections != 0 {
		t.Fatalf("expected zero stats post-shutdown: %+v", mgr.Stats())
	}
	if clk.Pending() != 0 {
		t.Fatalf("expected 0 pending timers on Fake clock after shutdown, got %d", clk.Pending())
	}
}

// Lobby defaults tolerate a locked phone: a player keeps their spot for 10 min
// and the host keeps the role for 3 min. Once the game starts, the host role
// moves after the regular 30 s HOST_GRACE.
func TestLobbyDefaultsTolerateLockedPhonesButGameHostGraceStaysShort(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)
	mgr := NewManager(clk, cat, DefaultManagerConfig())
	defer func() { _ = mgr.Shutdown(context.Background()) }()

	sess, hostRes, _ := mgr.CreateSession(context.Background(), "Host", nil)
	_, p2Res, _ := mgr.Join(context.Background(), sess.Code(), "Player2")
	_, p3Res, _ := mgr.Join(context.Background(), sess.Code(), "Player3")

	subHost := &mockSubscriber{}
	subP2 := &mockSubscriber{}
	subP3 := &mockSubscriber{}
	_, _ = sess.Attach(context.Background(), hostRes.PlayerToken, subHost)
	_, _ = sess.Attach(context.Background(), p2Res.PlayerToken, subP2)
	_, _ = sess.Attach(context.Background(), p3Res.PlayerToken, subP3)

	// Host locks the phone for 2 min 50 s in the lobby: still host.
	sess.Detach(hostRes.PlayerID, subHost)
	clk.Advance(2*time.Minute + 50*time.Second)
	snap, _ := sess.Snapshot(context.Background(), p2Res.PlayerToken)
	if snap.HostID != hostRes.PlayerID {
		t.Fatalf("lobby host lost role before 3 min: host=%s", snap.HostID)
	}
	// At 3 min the role moves to the earliest connected player.
	clk.Advance(10 * time.Second)
	snap, _ = sess.Snapshot(context.Background(), p2Res.PlayerToken)
	if snap.HostID != p2Res.PlayerID {
		t.Fatalf("hostId = %s after LOBBY_HOST_GRACE, want Player2", snap.HostID)
	}

	// Player3 locks the phone for 9 min: still in the lobby, and can come back.
	sess.Detach(p3Res.PlayerID, subP3)
	clk.Advance(9 * time.Minute)
	snap, _ = sess.Snapshot(context.Background(), p2Res.PlayerToken)
	found := false
	for _, p := range snap.Players {
		if p.ID == p3Res.PlayerID {
			found = true
		}
	}
	if !found {
		t.Fatal("Player3 removed before LOBBY_DISCONNECT_GRACE (10 min)")
	}
	subP3b := &mockSubscriber{}
	if _, err := sess.Attach(context.Background(), p3Res.PlayerToken, subP3b); err != nil {
		t.Fatalf("Player3 could not come back after 9 min: %v", err)
	}

	// Host reconnects too, then the game starts: host grace drops back to 30 s.
	subHost2 := &mockSubscriber{}
	_, _ = sess.Attach(context.Background(), hostRes.PlayerToken, subHost2)
	if err := sess.Start(context.Background(), p2Res.PlayerToken); err != nil {
		t.Fatalf("Start: %v", err)
	}
	sess.Detach(p2Res.PlayerID, subP2)
	clk.Advance(30 * time.Second)
	snap, _ = sess.Snapshot(context.Background(), p3Res.PlayerToken)
	if snap.HostID == p2Res.PlayerID {
		t.Fatalf("in-game host kept role after 30 s HOST_GRACE (state=%s)", snap.State)
	}
}
