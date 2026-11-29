package game

import "github.com/jayson-poirier/QuickSeek/backend/internal/mission"

// CountdownSnapshot captures countdown timing inside SessionSnapshot.
type CountdownSnapshot struct {
	CountdownSec int    `json:"countdownSec"`
	StartsAt     string `json:"startsAt"`
}

// CompletionView is the public completion projection inside snapshots and round_ended.
type CompletionView struct {
	PlayerID   string  `json:"playerId"`
	Nickname   string  `json:"nickname"`
	ReceivedAt string  `json:"receivedAt"`
	ElapsedMs  int64   `json:"elapsedMs"`
	Rank       int     `json:"rank"`
	Points     int     `json:"points"`
	Confidence float64 `json:"confidence"`
}

// RoundSnapshot represents the active or recently ended round inside SessionSnapshot.
type RoundSnapshot struct {
	Number      int              `json:"number"`
	TotalRounds int              `json:"totalRounds"`
	Mission     mission.Mission  `json:"mission"`
	StartedAt   string           `json:"startedAt"`
	EndsAt      string           `json:"endsAt"`
	EndedAt     *string          `json:"endedAt,omitempty"`
	EndReason   EndReason        `json:"endReason,omitempty"`
	NextRoundAt *string          `json:"nextRoundAt,omitempty"`
	Completions []CompletionView `json:"completions"`
}

// FastestFind describes the single fastest verified completion in a finished game.
type FastestFind struct {
	PlayerID     string                `json:"playerId"`
	Nickname     string                `json:"nickname"`
	RoundNumber  int                   `json:"roundNumber"`
	MissionLabel mission.LocalizedText `json:"missionLabel"`
	ElapsedMs    int64                 `json:"elapsedMs"`
}

// GameStats summarizes completion metrics for a finished game.
// FastestFind omits `omitempty` so zero completions emits `"fastestFind": null`.
type GameStats struct {
	TotalRoundsPlayed int          `json:"totalRoundsPlayed"`
	TotalCompletions  int          `json:"totalCompletions"`
	FastestFind       *FastestFind `json:"fastestFind"`
	AverageFindMs     int64        `json:"averageFindMs"`
	// Players lists every player of the game (left/kicked included) in join order.
	Players []PlayerGameStats `json:"players"`
}

// PlayerGameStats holds one player's results for a finished game.
// BestRank and AverageFindMs are null when the player found nothing.
type PlayerGameStats struct {
	PlayerID      string `json:"playerId"`
	Nickname      string `json:"nickname"`
	MissionsFound int    `json:"missionsFound"`
	BestRank      *int   `json:"bestRank"`
	AverageFindMs *int64 `json:"averageFindMs"`
}

// GameSummary holds end-of-game summary data for finished sessions.
type GameSummary struct {
	Reason     GameEndReason `json:"reason"`
	FinishedAt string        `json:"finishedAt"`
	Podium     []ScoreEntry  `json:"podium"`
	Stats      GameStats     `json:"stats"`
}

// PlayerView represents a player inside SessionSnapshot.
type PlayerView struct {
	ID            string       `json:"id"`
	Nickname      string       `json:"nickname"`
	Status        PlayerStatus `json:"status"`
	Connected     bool         `json:"connected"`
	JoinedAt      string       `json:"joinedAt"`
	Score         int          `json:"score"`
	MissionsFound int          `json:"missionsFound"`
}

// SessionSnapshot is the complete session view returned by GET /v1/sessions/{code}
// and sent over WebSocket as session_snapshot.
type SessionSnapshot struct {
	Code             string             `json:"code"`
	State            SessionState       `json:"state"`
	HostID           string             `json:"hostId"`
	SelfPlayerID     string             `json:"selfPlayerId,omitempty"`
	Settings         Settings           `json:"settings"`
	Players          []PlayerView       `json:"players"`
	Scoreboard       []ScoreEntry       `json:"scoreboard"`
	Countdown        *CountdownSnapshot `json:"countdown,omitempty"`
	Round            *RoundSnapshot     `json:"round"`
	Summary          *GameSummary       `json:"summary"`
	Seq              uint64             `json:"seq"`
	ServerTime       string             `json:"serverTime"`
	CreatedAt        string             `json:"createdAt"`
	LastActivityAt   string             `json:"lastActivityAt"`
	FinishedAt       *string            `json:"finishedAt,omitempty"`
	NextTransitionAt *string            `json:"nextTransitionAt,omitempty"`
}

// SessionPreview is the public unauthenticated preview returned by GET /v1/sessions/{code}/preview.
type SessionPreview struct {
	Code          string       `json:"code"`
	State         SessionState `json:"state"`
	Joinable      bool         `json:"joinable"`
	PlayerCount   int          `json:"playerCount"`
	MaxPlayers    int          `json:"maxPlayers"`
	AllowLateJoin bool         `json:"allowLateJoin"`
	HostNickname  string       `json:"hostNickname"`
	Settings      Settings     `json:"settings"`
	CreatedAt     string       `json:"createdAt"`
}

// DebugSessionInfo exposes non-secret diagnostics for GET /debug/sessions.
type DebugSessionInfo struct {
	Code             string       `json:"code"`
	State            SessionState `json:"state"`
	HostID           string       `json:"hostId"`
	ActivePlayers    int          `json:"activePlayers"`
	ConnectedPlayers int          `json:"connectedPlayers"`
	TotalPlayers     int          `json:"totalPlayers"`
	CurrentRound     int          `json:"currentRound"`
	TotalRounds      int          `json:"totalRounds"`
	Seq              uint64       `json:"seq"`
	CreatedAt        string       `json:"createdAt"`
	LastActivityAt   string       `json:"lastActivityAt"`
	FinishedAt       *string      `json:"finishedAt,omitempty"`
	NextTransitionAt *string      `json:"nextTransitionAt,omitempty"`
}

func buildCompletionViews(completions []Completion) []CompletionView {
	views := make([]CompletionView, len(completions))
	for i, c := range completions {
		views[i] = CompletionView{
			PlayerID:   c.PlayerID,
			Nickname:   c.Nickname,
			ReceivedAt: FormatTime(c.ReceivedAt),
			ElapsedMs:  c.ElapsedMs,
			Rank:       c.Rank,
			Points:     c.Points,
			Confidence: c.Confidence,
		}
	}
	return views
}
