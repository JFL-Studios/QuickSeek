package game

import (
	"testing"
	"time"
)

func TestComputePointsModes(t *testing.T) {
	s := DefaultSettings()

	// Ranked mode: [100, 75, 50], fallback 25
	if got := ComputePoints(s, 1, 1000); got != 100 {
		t.Fatalf("ranked rank 1 = %d, want 100", got)
	}
	if got := ComputePoints(s, 2, 1000); got != 75 {
		t.Fatalf("ranked rank 2 = %d, want 75", got)
	}
	if got := ComputePoints(s, 3, 1000); got != 50 {
		t.Fatalf("ranked rank 3 = %d, want 50", got)
	}
	if got := ComputePoints(s, 4, 1000); got != 25 {
		t.Fatalf("ranked rank 4 = %d, want 25", got)
	}

	// First-only mode
	s.ScoringMode = ScoringFirstOnly
	s.MaxPoints = 150
	if got := ComputePoints(s, 1, 5000); got != 150 {
		t.Fatalf("first_only rank 1 = %d, want 150", got)
	}
	if got := ComputePoints(s, 2, 5000); got != 0 {
		t.Fatalf("first_only rank 2 = %d, want 0", got)
	}

	// Time-based mode: max(10, round(maxPoints * remaining / duration))
	s.ScoringMode = ScoringTimeBased
	s.RoundDurationSec = 100
	s.MaxPoints = 100
	if got := ComputePoints(s, 1, 0); got != 100 {
		t.Fatalf("time_based elapsed=0 = %d, want 100", got)
	}
	if got := ComputePoints(s, 1, 50000); got != 50 {
		t.Fatalf("time_based half = %d, want 50", got)
	}
	if got := ComputePoints(s, 1, 99000); got != 10 {
		t.Fatalf("time_based near-end clamp = %d, want 10", got)
	}
	if got := ComputePoints(s, 1, 120000); got != 10 {
		t.Fatalf("time_based over-duration clamp = %d, want 10", got)
	}
}

func TestBuildScoreboardTieBreakersAndPodium(t *testing.T) {
	t0 := time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC)

	players := []*Player{
		{ID: "p_00000004", Nickname: "JoinedSecond", Status: PlayerStatusActive, Connected: true, JoinedAt: t0.Add(2 * time.Second), Score: 100, MissionsFound: 2, TotalFindMs: 3000},
		{ID: "p_00000003", Nickname: "JoinedFirst", Status: PlayerStatusActive, Connected: true, JoinedAt: t0.Add(1 * time.Second), Score: 100, MissionsFound: 2, TotalFindMs: 3000},
		{ID: "p_00000002", Nickname: "FasterFind", Status: PlayerStatusActive, Connected: true, JoinedAt: t0.Add(5 * time.Second), Score: 100, MissionsFound: 2, TotalFindMs: 2500},
		{ID: "p_00000001", Nickname: "MoreMissions", Status: PlayerStatusActive, Connected: true, JoinedAt: t0.Add(6 * time.Second), Score: 100, MissionsFound: 3, TotalFindMs: 9000},
		{ID: "p_00000000", Nickname: "LeftLeader", Status: PlayerStatusLeft, Connected: false, JoinedAt: t0, Score: 250, MissionsFound: 3, TotalFindMs: 1000},
		{ID: "p_00000005", Nickname: "KickedMid", Status: PlayerStatusKicked, Connected: false, JoinedAt: t0, Score: 150, MissionsFound: 2, TotalFindMs: 1000},
	}

	sb := BuildScoreboard(players)
	wantOrder := []string{"p_00000000", "p_00000005", "p_00000001", "p_00000002", "p_00000003", "p_00000004"}
	if len(sb) != len(wantOrder) {
		t.Fatalf("len(sb) = %d, want %d", len(sb), len(wantOrder))
	}
	for i, wantID := range wantOrder {
		if sb[i].PlayerID != wantID || sb[i].Rank != i+1 {
			t.Fatalf("sb[%d] = (%s, rank=%d), want (%s, rank=%d)", i, sb[i].PlayerID, sb[i].Rank, wantID, i+1)
		}
	}

	podium := BuildPodium(sb)
	wantPodium := []string{"p_00000001", "p_00000002", "p_00000003"}
	if len(podium) != 3 {
		t.Fatalf("len(podium) = %d, want 3", len(podium))
	}
	for i, wantID := range wantPodium {
		if podium[i].PlayerID != wantID || podium[i].Rank != i+1 {
			t.Fatalf("podium[%d] = (%s, rank=%d), want (%s, rank=%d)", i, podium[i].PlayerID, podium[i].Rank, wantID, i+1)
		}
	}
}
