package game

import (
	"cmp"
	"math"
	"slices"
)

// ScoreEntry is the unified leaderboard row used across snapshots, REST, and WS events.
type ScoreEntry struct {
	Rank          int          `json:"rank"`
	PlayerID      string       `json:"playerId"`
	Nickname      string       `json:"nickname"`
	Score         int          `json:"score"`
	MissionsFound int          `json:"missionsFound"`
	Connected     bool         `json:"connected"`
	Status        PlayerStatus `json:"status"`
}

// ComputePoints calculates points awarded for a completion at the given 1-based rank and elapsedMs.
func ComputePoints(settings Settings, rank int, elapsedMs int64) int {
	switch settings.ScoringMode {
	case ScoringRanked:
		if rank >= 1 && rank <= len(settings.PointsByRank) {
			return settings.PointsByRank[rank-1]
		}
		return settings.FindPoints
	case ScoringFirstOnly:
		if rank == 1 {
			return settings.MaxPoints
		}
		return 0
	case ScoringTimeBased:
		durationMs := int64(settings.RoundDurationSec) * 1000
		if durationMs <= 0 {
			return 10
		}
		if elapsedMs < 0 {
			elapsedMs = 0
		}
		remainingMs := durationMs - elapsedMs
		if remainingMs < 0 {
			remainingMs = 0
		} else if remainingMs > durationMs {
			remainingMs = durationMs
		}
		pts := int(math.Round(float64(settings.MaxPoints) * float64(remainingMs) / float64(durationMs)))
		if pts < 10 {
			pts = 10
		}
		return pts
	default:
		return 0
	}
}

// BuildScoreboard constructs a sorted leaderboard across all tracked players (including left/kicked).
// Order: score desc, missionsFound desc, totalFindMs asc, joinedAt asc, playerID asc.
func BuildScoreboard(players []*Player) []ScoreEntry {
	if len(players) == 0 {
		return []ScoreEntry{}
	}

	sorted := make([]*Player, len(players))
	copy(sorted, players)

	slices.SortFunc(sorted, func(a, b *Player) int {
		if c := cmp.Compare(b.Score, a.Score); c != 0 {
			return c
		}
		if c := cmp.Compare(b.MissionsFound, a.MissionsFound); c != 0 {
			return c
		}
		if c := cmp.Compare(a.TotalFindMs, b.TotalFindMs); c != 0 {
			return c
		}
		if a.JoinedAt.Before(b.JoinedAt) {
			return -1
		}
		if b.JoinedAt.Before(a.JoinedAt) {
			return 1
		}
		return cmp.Compare(a.ID, b.ID)
	})

	entries := make([]ScoreEntry, len(sorted))
	for i, p := range sorted {
		entries[i] = ScoreEntry{
			Rank:          i + 1,
			PlayerID:      p.ID,
			Nickname:      p.Nickname,
			Score:         p.Score,
			MissionsFound: p.MissionsFound,
			Connected:     p.Connected,
			Status:        p.Status,
		}
	}
	return entries
}

// BuildPodium returns the top 3 active players from scoreboard, re-ranked 1..3.
// Left and kicked players are excluded from the podium.
func BuildPodium(scoreboard []ScoreEntry) []ScoreEntry {
	podium := make([]ScoreEntry, 0, 3)
	for _, entry := range scoreboard {
		if entry.Status != PlayerStatusActive {
			continue
		}
		entry.Rank = len(podium) + 1
		podium = append(podium, entry)
		if len(podium) == 3 {
			break
		}
	}
	return podium
}
