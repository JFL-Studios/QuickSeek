package game

import (
	"context"
	"encoding/json"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

type spyPreparedEvent struct {
	evt Event
	raw []byte
}

func (s spyPreparedEvent) RawEvent() Event { return s.evt }

type mockSubscriber struct {
	mu          sync.Mutex
	events      []Event
	closed      bool
	closeCode   int
	closeReason string
}

func (m *mockSubscriber) Send(msg PreparedEvent) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.events = append(m.events, msg.RawEvent())
}

func (m *mockSubscriber) Close(code int, reason string) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.closed = true
	m.closeCode = code
	m.closeReason = reason
}

func (m *mockSubscriber) Events() []Event {
	m.mu.Lock()
	defer m.mu.Unlock()
	cp := make([]Event, len(m.events))
	copy(cp, m.events)
	return cp
}

func (m *mockSubscriber) ClosedState() (bool, int, string) {
	m.mu.Lock()
	defer m.mu.Unlock()
	return m.closed, m.closeCode, m.closeReason
}

func TestFormatTimeExactSecondsHasMillis(t *testing.T) {
	ts := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	got := FormatTime(ts)
	if got != "2026-11-29T15:00:00.000Z" {
		t.Fatalf("FormatTime = %q, want 2026-11-29T15:00:00.000Z", got)
	}
	if FormatTimePtr(nil) != nil {
		t.Fatal("FormatTimePtr(nil) != nil")
	}
	z := time.Time{}
	if FormatTimePtr(&z) != nil {
		t.Fatal("FormatTimePtr(zero) != nil")
	}
}

func TestJSONNullsAndBilingualPayloads(t *testing.T) {
	// RoundEndedData.NextRoundAt == nil must marshal as "nextRoundAt": null
	re := RoundEndedData{
		RoundNumber: 5,
		Mission: mission.Mission{
			ID: "m_12345678",
			Label: mission.LocalizedText{
				FR: "Chaise",
				EN: "Chair",
			},
			Hint: mission.LocalizedText{
				FR: "Trouvez une chaise",
				EN: "Find a chair",
			},
		},
		Reason:      EndReasonTimeUp,
		EndedAt:     "2026-11-29T15:00:00.000Z",
		NextRoundAt: nil,
		Completions: []CompletionView{},
		Scoreboard:  []ScoreEntry{},
	}
	b, err := json.Marshal(re)
	if err != nil {
		t.Fatalf("Marshal RoundEndedData: %v", err)
	}
	if !strings.Contains(string(b), `"nextRoundAt":null`) {
		t.Fatalf("expected explicit nextRoundAt:null, got %s", b)
	}
	if !strings.Contains(string(b), `"fr":"Chaise"`) || !strings.Contains(string(b), `"en":"Chair"`) {
		t.Fatalf("expected bilingual mission label, got %s", b)
	}

	// GameStats.FastestFind == nil must marshal as "fastestFind": null
	gs := GameStats{
		TotalRoundsPlayed: 2,
		TotalCompletions:  0,
		FastestFind:       nil,
		AverageFindMs:     0,
	}
	b, err = json.Marshal(gs)
	if err != nil {
		t.Fatalf("Marshal GameStats: %v", err)
	}
	if !strings.Contains(string(b), `"fastestFind":null`) {
		t.Fatalf("expected explicit fastestFind:null, got %s", b)
	}
}

func TestAttachReplacementSingleMarshalAndNoSecrets(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)
	var prepareCalls atomic.Int64

	cfg := DefaultManagerConfig()
	cfg.PrepareEvent = func(evt Event) PreparedEvent {
		prepareCalls.Add(1)
		raw, _ := json.Marshal(evt)
		return spyPreparedEvent{evt: evt, raw: raw}
	}
	mgr := NewManager(clk, cat, cfg)
	defer func() { _ = mgr.Shutdown(context.Background()) }()

	sess, hostRes, err := mgr.CreateSession(context.Background(), "Alice", nil)
	if err != nil {
		t.Fatalf("CreateSession: %v", err)
	}
	_, bobRes, err := mgr.Join(context.Background(), sess.Code(), "Bob")
	if err != nil {
		t.Fatalf("Join Bob: %v", err)
	}

	subAlice1 := &mockSubscriber{}
	subBob := &mockSubscriber{}

	pidA, err := sess.Attach(context.Background(), hostRes.PlayerToken, subAlice1)
	if err != nil || pidA != hostRes.PlayerID {
		t.Fatalf("Attach Alice: (%s, %v)", pidA, err)
	}
	pidB, err := sess.Attach(context.Background(), bobRes.PlayerToken, subBob)
	if err != nil || pidB != bobRes.PlayerID {
		t.Fatalf("Attach Bob: (%s, %v)", pidB, err)
	}

	// Check Alice received session_snapshot first (seq=N) before player_connection (seq=N+1).
	aliceEvts := subAlice1.Events()
	if len(aliceEvts) < 2 || aliceEvts[0].Type != EventSessionSnapshot {
		t.Fatalf("expected session_snapshot first, got %+v", aliceEvts)
	}
	snapSeq := aliceEvts[0].Seq
	if aliceEvts[1].Type != EventPlayerConnection || aliceEvts[1].Seq != snapSeq+1 {
		t.Fatalf("expected player_connection at seq=%d, got %+v", snapSeq+1, aliceEvts[1])
	}

	// Single-marshal check: broadcast SettingsUpdated to 2 connected players calls PrepareEvent once.
	beforeCalls := prepareCalls.Load()
	intP := func(v int) *int { return &v }
	if _, err := sess.PatchSettings(context.Background(), hostRes.PlayerToken, SettingsPatch{RoundCount: intP(4)}); err != nil {
		t.Fatalf("PatchSettings: %v", err)
	}
	if diff := prepareCalls.Load() - beforeCalls; diff != 1 {
		t.Fatalf("PrepareEvent called %d times for 2-player broadcast, want 1", diff)
	}

	// 4008 replacement: Alice attaches subAlice2 -> subAlice1 closed with 4008, no player_connection emitted.
	subAlice2 := &mockSubscriber{}
	beforeAlice2 := len(subBob.Events())
	if _, err := sess.Attach(context.Background(), hostRes.PlayerToken, subAlice2); err != nil {
		t.Fatalf("Attach subAlice2: %v", err)
	}
	closed, code, _ := subAlice1.ClosedState()
	if !closed || code != CloseReplaced {
		t.Fatalf("subAlice1 closed=(%v, %d), want (true, 4008)", closed, code)
	}
	bobAfter := subBob.Events()
	if len(bobAfter) != beforeAlice2 {
		t.Fatalf("expected no broadcast on 4008 replacement, Bob saw %+v", bobAfter[beforeAlice2:])
	}

	// Stale Detach of subAlice1 MUST be a no-op and keep Alice connected.
	sess.Detach(hostRes.PlayerID, subAlice1)
	snap, err := sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if err != nil {
		t.Fatalf("Snapshot: %v", err)
	}
	for _, pv := range snap.Players {
		if pv.ID == hostRes.PlayerID && !pv.Connected {
			t.Fatal("stale Detach of subAlice1 disconnected subAlice2")
		}
	}

	// Verify Preview & DebugSnapshot never leak raw tokens.
	prev, err := mgr.Preview(context.Background(), sess.Code())
	if err != nil {
		t.Fatalf("Preview: %v", err)
	}
	prevJSON, _ := json.Marshal(prev)
	if strings.Contains(string(prevJSON), hostRes.PlayerToken) || strings.Contains(string(prevJSON), bobRes.PlayerToken) {
		t.Fatal("Preview leaked player token")
	}

	dbg, err := mgr.DebugSnapshot(context.Background())
	if err != nil {
		t.Fatalf("DebugSnapshot: %v", err)
	}
	dbgJSON, _ := json.Marshal(dbg)
	if strings.Contains(string(dbgJSON), hostRes.PlayerToken) || strings.Contains(string(dbgJSON), bobRes.PlayerToken) {
		t.Fatal("DebugSnapshot leaked player token")
	}
}
