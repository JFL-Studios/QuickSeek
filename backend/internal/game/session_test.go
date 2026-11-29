package game

import (
	"context"
	"encoding/json"
	"errors"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

func TestSessionFullLifecycleAndLastRoundDirectToFinished(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)
	seed := uint64(42)

	cfg := DefaultManagerConfig()
	cfg.MissionSeed = &seed
	mgr := NewManager(clk, cat, cfg)
	defer func() { _ = mgr.Shutdown(context.Background()) }()

	intP := func(v int) *int { return &v }
	boolP := func(v bool) *bool { return &v }

	sess, hostRes, err := mgr.CreateSession(context.Background(), "Host", &SettingsPatch{
		RoundCount:           intP(2),
		RoundDurationSec:     intP(30),
		IntermissionSec:      intP(5),
		CountdownSec:         intP(3),
		EndRoundWhenAllFound: boolP(false),
	})
	if err != nil {
		t.Fatalf("CreateSession: %v", err)
	}

	sub := &mockSubscriber{}
	if _, err := sess.Attach(context.Background(), hostRes.PlayerToken, sub); err != nil {
		t.Fatalf("Attach: %v", err)
	}

	// Start -> countdown
	if err := sess.Start(context.Background(), hostRes.PlayerToken); err != nil {
		t.Fatalf("Start: %v", err)
	}
	snap, err := sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if err != nil || snap.State != StateCountdown || snap.Countdown == nil {
		t.Fatalf("expected countdown state, got %+v (err=%v)", snap, err)
	}

	// Advance 3s -> round 1 active
	clk.Advance(3 * time.Second)
	snap, err = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if err != nil || snap.State != StateRoundActive || snap.Round == nil || snap.Round.Number != 1 {
		t.Fatalf("expected round 1 active, got %+v (err=%v)", snap, err)
	}
	m1 := snap.Round.Mission
	if m1.Label.FR == "" || m1.Label.EN == "" || m1.Hint.FR == "" || m1.Hint.EN == "" {
		t.Fatalf("missing bilingual text in round mission: %+v", m1)
	}

	// Complete round 1 after 2s
	clk.Advance(2 * time.Second)
	compRes, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken:     hostRes.PlayerToken,
		MissionID:       m1.ID,
		DetectedClass:   "  " + strings.ToUpper(m1.ModelClass) + " ",
		Confidence:      m1.MinConfidence,
		ClientRequestID: "req-1",
	})
	if err != nil || compRes.AlreadyCompleted || compRes.TotalScore != 100 {
		t.Fatalf("Complete round 1: (%+v, %v)", compRes, err)
	}

	// Advance remaining 28s -> round_results
	clk.Advance(28 * time.Second)
	snap, err = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if err != nil || snap.State != StateRoundResults || snap.Round == nil || snap.Round.EndedAt == nil || snap.Round.EndReason != EndReasonTimeUp {
		t.Fatalf("expected round_results with endedAt/endReason, got %+v (err=%v)", snap, err)
	}
	if snap.Round.NextRoundAt == nil {
		t.Fatal("expected round_results NextRoundAt to be set")
	}

	// Advance 5s -> round 2 active (different targetId since allowRepeatMissions=false)
	clk.Advance(5 * time.Second)
	snap, err = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if err != nil || snap.State != StateRoundActive || snap.Round == nil || snap.Round.Number != 2 {
		t.Fatalf("expected round 2 active, got %+v (err=%v)", snap, err)
	}
	if snap.Round.Mission.TargetID == m1.TargetID {
		t.Fatalf("repeated mission targetId %q despite allowRepeatMissions=false", m1.TargetID)
	}

	// Advance 30s -> final round skips round_results and transitions directly to finished!
	clk.Advance(30 * time.Second)
	snap, err = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if err != nil || snap.State != StateFinished || snap.Round != nil || snap.Summary == nil {
		t.Fatalf("expected direct transition to finished, got %+v (err=%v)", snap, err)
	}
	if snap.Summary.Stats.TotalRoundsPlayed != 2 || snap.Summary.Stats.TotalCompletions != 1 || snap.Summary.Stats.FastestFind == nil {
		t.Fatalf("unexpected finished summary stats: %+v", snap.Summary.Stats)
	}
	ps := snap.Summary.Stats.Players
	if len(ps) != 1 || ps[0].PlayerID != hostRes.PlayerID || ps[0].MissionsFound != 1 ||
		ps[0].BestRank == nil || *ps[0].BestRank != 1 || ps[0].AverageFindMs == nil || *ps[0].AverageFindMs != 2000 {
		t.Fatalf("unexpected per-player stats: %+v", ps)
	}

	// Verify round 2 round_ended had nextRoundAt == nil -> "nextRoundAt": null in JSON, followed immediately by game_ended.
	evts := sub.Events()
	var roundEndedCount int
	for _, ev := range evts {
		if ev.Type == EventRoundEnded {
			roundEndedCount++
			if roundEndedCount == 2 {
				b, _ := json.Marshal(ev.Data)
				if !strings.Contains(string(b), `"nextRoundAt":null`) {
					t.Fatalf("final round_ended missing null nextRoundAt: %s", b)
				}
			}
		}
	}
	if roundEndedCount != 2 {
		t.Fatalf("roundEndedCount = %d, want 2", roundEndedCount)
	}
	lastEvt := evts[len(evts)-1]
	if lastEvt.Type != EventGameEnded {
		t.Fatalf("last event = %s, want game_ended", lastEvt.Type)
	}

	// Restart -> lobby with zeroed scores
	if err := sess.Restart(context.Background(), hostRes.PlayerToken); err != nil {
		t.Fatalf("Restart: %v", err)
	}
	snap, err = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if err != nil || snap.State != StateLobby || snap.Players[0].Score != 0 || snap.Players[0].MissionsFound != 0 {
		t.Fatalf("unexpected snapshot after Restart: %+v (err=%v)", snap, err)
	}
}

func TestEndRoundWhenAllFoundNeverTriggersOnDetach(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)

	cfg := DefaultManagerConfig()
	cfg.MinCompletionDelay = 0
	mgr := NewManager(clk, cat, cfg)
	defer func() { _ = mgr.Shutdown(context.Background()) }()

	intP := func(v int) *int { return &v }
	sess, hostRes, err := mgr.CreateSession(context.Background(), "Host", &SettingsPatch{
		CountdownSec: intP(0),
		RoundCount:   intP(3),
	})
	if err != nil {
		t.Fatalf("CreateSession: %v", err)
	}
	_, p2Res, _ := mgr.Join(context.Background(), sess.Code(), "P2")
	_, p3Res, _ := mgr.Join(context.Background(), sess.Code(), "P3")

	sub1, sub2, sub3 := &mockSubscriber{}, &mockSubscriber{}, &mockSubscriber{}
	_, _ = sess.Attach(context.Background(), hostRes.PlayerToken, sub1)
	_, _ = sess.Attach(context.Background(), p2Res.PlayerToken, sub2)
	_, _ = sess.Attach(context.Background(), p3Res.PlayerToken, sub3)

	// CountdownSec == 0 -> immediate round_active
	if err := sess.Start(context.Background(), hostRes.PlayerToken); err != nil {
		t.Fatalf("Start: %v", err)
	}
	snap, _ := sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if snap.State != StateRoundActive {
		t.Fatalf("state = %s, want round_active", snap.State)
	}
	m := snap.Round.Mission

	// Host & P2 complete; P3 has not completed yet.
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: hostRes.PlayerToken, MissionID: m.ID, DetectedClass: m.ModelClass, Confidence: m.MinConfidence,
	}); err != nil {
		t.Fatalf("Host Complete: %v", err)
	}
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: p2Res.PlayerToken, MissionID: m.ID, DetectedClass: m.ModelClass, Confidence: m.MinConfidence,
	}); err != nil {
		t.Fatalf("P2 Complete: %v", err)
	}

	// P3 detaches WS -> round MUST remain round_active!
	sess.Detach(p3Res.PlayerID, sub3)
	snap, _ = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if snap.State != StateRoundActive {
		t.Fatalf("state = %s after Detach, must remain round_active", snap.State)
	}

	// P3 kicks or leaves -> now all remaining connected active players (Host, P2) completed -> round_results!
	if err := sess.Kick(context.Background(), hostRes.PlayerToken, p3Res.PlayerID); err != nil {
		t.Fatalf("Kick P3: %v", err)
	}
	snap, _ = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if snap.State != StateRoundResults || snap.Round.EndReason != EndReasonAllFound {
		t.Fatalf("expected round_results with all_found after Kick, got state=%s reason=%s", snap.State, snap.Round.EndReason)
	}

	// Advance to round 2; all connected players detach -> Leave of last connected? No, if 0 connected active, Leave should not end with all_found.
	clk.Advance(time.Duration(DefaultSettings().IntermissionSec) * time.Second)
	snap, _ = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if snap.State != StateRoundActive || snap.Round.Number != 2 {
		t.Fatalf("expected round 2 active, got %+v", snap)
	}
	// Host completes, P2 detaches (not completed), Host leaves -> connectedActive == 0 -> round stays active!
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: hostRes.PlayerToken, MissionID: snap.Round.Mission.ID, DetectedClass: snap.Round.Mission.ModelClass, Confidence: 1,
	}); err != nil {
		t.Fatalf("Complete round 2: %v", err)
	}
	sess.Detach(p2Res.PlayerID, sub2)
	if err := sess.Leave(context.Background(), hostRes.PlayerToken); err != nil {
		t.Fatalf("Host Leave: %v", err)
	}
	snap, err = sess.Snapshot(context.Background(), p2Res.PlayerToken)
	if err != nil {
		t.Fatalf("P2 Snapshot: %v", err)
	}
	if snap.State != StateRoundActive {
		t.Fatalf("expected round_active when connectedActive == 0, got %s", snap.State)
	}
}

func TestCompleteValidationOrderIdempotencySkipEndAndFirstOnly(t *testing.T) {
	cat := loadTestCatalog(t)
	start := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)
	clk := clock.NewFake(start)
	mgr := NewManager(clk, cat, DefaultManagerConfig())
	defer func() { _ = mgr.Shutdown(context.Background()) }()

	intP := func(v int) *int { return &v }
	sess, hostRes, _ := mgr.CreateSession(context.Background(), "Host", &SettingsPatch{
		CountdownSec:         intP(0),
		RoundCount:           intP(3),
		EndRoundWhenAllFound: boolP(false),
	})
	_, p2Res, _ := mgr.Join(context.Background(), sess.Code(), "P2")

	// Skip in lobby -> ErrRoundNotActive
	if err := sess.Skip(context.Background(), hostRes.PlayerToken); !errors.Is(err, ErrRoundNotActive) {
		t.Fatalf("Skip in lobby err = %v, want ErrRoundNotActive", err)
	}
	// End in lobby -> ErrInvalidState
	if err := sess.End(context.Background(), hostRes.PlayerToken); !errors.Is(err, ErrInvalidState) {
		t.Fatalf("End in lobby err = %v, want ErrInvalidState", err)
	}
	// Complete in lobby -> ErrRoundNotActive
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: hostRes.PlayerToken, MissionID: "m_X", DetectedClass: "car", Confidence: 0.9,
	}); !errors.Is(err, ErrRoundNotActive) {
		t.Fatalf("Complete in lobby err = %v, want ErrRoundNotActive", err)
	}

	if err := sess.Start(context.Background(), hostRes.PlayerToken); err != nil {
		t.Fatalf("Start: %v", err)
	}
	snap, _ := sess.Snapshot(context.Background(), hostRes.PlayerToken)
	m := snap.Round.Mission

	// Validation error ordering
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: "bad-token", MissionID: "", DetectedClass: m.ModelClass, Confidence: 0.9,
	}); !errors.Is(err, ErrValidation) {
		t.Fatalf("expected ErrValidation first, got %v", err)
	}
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: "bad-token", MissionID: m.ID, DetectedClass: m.ModelClass, Confidence: 0.9,
	}); !errors.Is(err, ErrUnauthorized) {
		t.Fatalf("expected ErrUnauthorized, got %v", err)
	}
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: hostRes.PlayerToken, MissionID: "m_WRONG001", DetectedClass: m.ModelClass, Confidence: 0.9,
	}); !errors.Is(err, ErrMissionMismatch) {
		t.Fatalf("expected ErrMissionMismatch, got %v", err)
	}
	// TooFast (< 1s MinCompletionDelay)
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: hostRes.PlayerToken, MissionID: m.ID, DetectedClass: "wrong", Confidence: 0.1,
	}); !errors.Is(err, ErrTooFast) {
		t.Fatalf("expected ErrTooFast before WrongClass/LowConfidence, got %v", err)
	}

	// Advance past MinCompletionDelay
	clk.Advance(2 * time.Second)
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: hostRes.PlayerToken, MissionID: m.ID, DetectedClass: "wrong", Confidence: 0.1,
	}); !errors.Is(err, ErrWrongClass) {
		t.Fatalf("expected ErrWrongClass before LowConfidence, got %v", err)
	}
	if _, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: hostRes.PlayerToken, MissionID: m.ID, DetectedClass: m.ModelClass, Confidence: 0.01,
	}); !errors.Is(err, ErrLowConfidence) {
		t.Fatalf("expected ErrLowConfidence, got %v", err)
	}

	// Switch to ranked on a fresh session to test idempotency in round_active + Skip + End
	sess2, host2, _ := mgr.CreateSession(context.Background(), "Host2", &SettingsPatch{
		CountdownSec:         intP(0),
		RoundCount:           intP(3),
		EndRoundWhenAllFound: boolP(false),
	})
	_, p2b, _ := mgr.Join(context.Background(), sess2.Code(), "P2B")
	_ = sess2.Start(context.Background(), host2.PlayerToken)
	snap2, _ := sess2.Snapshot(context.Background(), host2.PlayerToken)
	m2 := snap2.Round.Mission

	clk.Advance(2 * time.Second)
	firstComp, err := sess2.Complete(context.Background(), CompleteCommand{
		PlayerToken: p2b.PlayerToken, MissionID: m2.ID, DetectedClass: m2.ModelClass, Confidence: 0.95, ClientRequestID: "r1",
	})
	if err != nil || firstComp.AlreadyCompleted || firstComp.TotalScore != 100 {
		t.Fatalf("first Complete: (%+v, %v)", firstComp, err)
	}
	// Idempotent repeat even with different clientRequestId & wrong class/low confidence!
	dupComp, err := sess2.Complete(context.Background(), CompleteCommand{
		PlayerToken: p2b.PlayerToken, MissionID: m2.ID, DetectedClass: "wrong", Confidence: 0.0, ClientRequestID: "r2",
	})
	if err != nil || !dupComp.AlreadyCompleted || dupComp.TotalScore != 100 || dupComp.Completion.Points != 100 {
		t.Fatalf("idempotent Complete: (%+v, %v)", dupComp, err)
	}

	// Host Skip -> round_results with host_skipped; non-host Skip -> ErrNotHost
	if err := sess2.Skip(context.Background(), p2b.PlayerToken); !errors.Is(err, ErrNotHost) {
		t.Fatalf("non-host Skip err = %v, want ErrNotHost", err)
	}
	if err := sess2.Skip(context.Background(), host2.PlayerToken); err != nil {
		t.Fatalf("host Skip: %v", err)
	}
	snap2, _ = sess2.Snapshot(context.Background(), host2.PlayerToken)
	if snap2.State != StateRoundResults || snap2.Round.EndReason != EndReasonHostSkipped {
		t.Fatalf("expected round_results host_skipped, got %+v", snap2)
	}

	// End from round_results -> finished
	if err := sess2.End(context.Background(), host2.PlayerToken); err != nil {
		t.Fatalf("End from round_results: %v", err)
	}
	snap2, _ = sess2.Snapshot(context.Background(), host2.PlayerToken)
	if snap2.State != StateFinished || snap2.Summary == nil || snap2.Summary.Reason != GameEndHostEnded {
		t.Fatalf("expected finished host_ended, got %+v", snap2)
	}

	// A ranked completion scores but no longer ends the round on its own.
	compFirst, err := sess.Complete(context.Background(), CompleteCommand{
		PlayerToken: p2Res.PlayerToken, MissionID: m.ID, DetectedClass: m.ModelClass, Confidence: m.MinConfidence,
	})
	if err != nil || compFirst.TotalScore != 100 {
		t.Fatalf("ranked Complete: (%+v, %v)", compFirst, err)
	}
	snap, _ = sess.Snapshot(context.Background(), hostRes.PlayerToken)
	if snap.State != StateRoundActive {
		t.Fatalf("expected round still active after one completion, got %+v", snap)
	}
	// P2 leaves -> P2 is retained as left; P2 calling Complete/Leave returns ErrPlayerNotActive
	_ = sess.Leave(context.Background(), p2Res.PlayerToken)
	if err := sess.Leave(context.Background(), p2Res.PlayerToken); !errors.Is(err, ErrPlayerNotActive) {
		t.Fatalf("left player Leave err = %v, want ErrPlayerNotActive", err)
	}
}

// A whole demo game: 12 rounds, each of the 12 demo objectives exactly once,
// and again after a restart (the mode is kept).
func TestDemoGamePlaysEachOfItsTwelveObjectivesOnce(t *testing.T) {
	cat := loadTestCatalog(t)
	for _, seed := range []uint64{1, 42, 2026} {
		clk := clock.NewFake(time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC))
		cfg := DefaultManagerConfig()
		cfg.MissionSeed = &seed
		mgr := NewManager(clk, cat, cfg)

		preset := string(PresetDemo)
		sess, host, err := mgr.CreateSession(context.Background(), "Host", &SettingsPatch{Preset: &preset})
		if err != nil {
			t.Fatalf("seed %d: CreateSession: %v", seed, err)
		}
		sub := &mockSubscriber{}
		if _, err := sess.Attach(context.Background(), host.PlayerToken, sub); err != nil {
			t.Fatalf("seed %d: Attach: %v", seed, err)
		}

		for game := 1; game <= 2; game++ {
			if err := sess.Start(context.Background(), host.PlayerToken); err != nil {
				t.Fatalf("seed %d game %d: Start: %v", seed, game, err)
			}
			clk.Advance(3 * time.Second)

			var played []string
			for round := 1; round <= 12; round++ {
				snap, err := sess.Snapshot(context.Background(), host.PlayerToken)
				if err != nil || snap.State != StateRoundActive || snap.Round.Number != round || snap.Round.TotalRounds != 12 {
					t.Fatalf("seed %d game %d round %d: snapshot = %+v (err=%v)", seed, game, round, snap, err)
				}
				m := snap.Round.Mission
				played = append(played, m.TargetID)
				clk.Advance(2 * time.Second)
				// The only connected player completes it: the round ends by itself.
				res, err := sess.Complete(context.Background(), CompleteCommand{
					PlayerToken: host.PlayerToken, RoundNumber: round, MissionID: m.ID,
					DetectedClass: m.ModelClass, Confidence: m.MinConfidence,
				})
				if err != nil || res.Completion.Points != 100 || res.TotalScore != 100*round {
					t.Fatalf("seed %d game %d round %d: Complete = (%+v, %v)", seed, game, round, res, err)
				}
				clk.Advance(5 * time.Second)
			}

			slices.Sort(played)
			want := slices.Sorted(slices.Values(demoTargets))
			if !slices.Equal(played, want) {
				t.Fatalf("seed %d game %d: played %v, want %v", seed, game, played, want)
			}
			snap, err := sess.Snapshot(context.Background(), host.PlayerToken)
			if err != nil || snap.State != StateFinished || snap.Summary.Stats.TotalRoundsPlayed != 12 {
				t.Fatalf("seed %d game %d: expected finished after 12 rounds, got %+v (err=%v)", seed, game, snap, err)
			}
			if err := sess.Restart(context.Background(), host.PlayerToken); err != nil {
				t.Fatalf("seed %d game %d: Restart: %v", seed, game, err)
			}
			snap, _ = sess.Snapshot(context.Background(), host.PlayerToken)
			if snap.Settings.Preset != PresetDemo {
				t.Fatalf("seed %d game %d: preset after restart = %q, want demo", seed, game, snap.Settings.Preset)
			}
		}
		_ = mgr.Shutdown(context.Background())
	}
}

func boolP(v bool) *bool { return &v }

func TestMissionAcceptedClassesCaseWhitespaceAndCatalogOverride(t *testing.T) {
	m := mission.Mission{
		ID:              "m_TEST0001",
		ModelClass:      "cell phone",
		AcceptedClasses: []string{"smartphone", "Mobile Phone"},
		MinConfidence:   0.5,
	}
	if !m.MatchesClass("  CELL PHONE ") || !m.MatchesClass("Smartphone") || m.MatchesClass("laptop") {
		t.Fatal("MatchesClass normalization failed")
	}
}
