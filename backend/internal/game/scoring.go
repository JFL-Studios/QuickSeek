package game

import (
	"cmp"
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

// ComputePoints calculates points awarded for a completion at the given 1-based rank.
// Ranked is the only scoring mode: pointsByRank for the first ranks, findPoints after.
func ComputePoints(settings Settings, rank int, _ int64) int {
	if rank >= 1 && rank <= len(settings.PointsByRank) {
		return settings.PointsByRank[rank-1]
	}
	return settings.FindPoints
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
