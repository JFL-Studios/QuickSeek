package game

import (
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

// TimeFormatMillis formats UTC timestamps with fixed millisecond precision (RFC 3339 UTC ms).
const TimeFormatMillis = "2006-01-02T15:04:05.000Z"

// FormatTime returns t formatted in UTC with fixed millisecond precision.
func FormatTime(t time.Time) string {
	return t.UTC().Format(TimeFormatMillis)
}

// FormatTimePtr returns a formatted UTC millisecond timestamp pointer, or nil if t is nil or zero.
func FormatTimePtr(t *time.Time) *string {
	if t == nil || t.IsZero() {
		return nil
	}
	s := FormatTime(*t)
	return &s
}

// SessionState represents the lifecycle state of a game session.
type SessionState string

const (
	StateLobby        SessionState = "lobby"
	StateCountdown    SessionState = "countdown"
	StateRoundActive  SessionState = "round_active"
	StateRoundResults SessionState = "round_results"
	StateFinished     SessionState = "finished"
	StateClosed       SessionState = "closed"
)

// EndReason identifies why a round ended.
type EndReason string

const (
	EndReasonTimeUp      EndReason = "time_up"
	EndReasonHostSkipped EndReason = "host_skipped"
	EndReasonFirstFound  EndReason = "first_found"
	EndReasonAllFound    EndReason = "all_found"
	EndReasonHostEnded   EndReason = "host_ended"
)

// GameEndReason identifies why a game ended.
type GameEndReason string

const (
	GameEndCompleted GameEndReason = "completed"
	GameEndHostEnded GameEndReason = "host_ended"
)

// CloseReason identifies why a session was closed.
type CloseReason string

const (
	CloseReasonAllPlayersLeft CloseReason = "all_players_left"
	CloseReasonLobbyIdle      CloseReason = "lobby_idle"
	CloseReasonAbandoned      CloseReason = "abandoned"
	CloseReasonFinishedTTL    CloseReason = "finished_ttl"
	CloseReasonServerShutdown CloseReason = "server_shutdown"
)

// Completion records a verified mission completion by a player in a round.
type Completion struct {
	PlayerID        string    `json:"playerId"`
	Nickname        string    `json:"nickname"`
	ReceivedAt      time.Time `json:"receivedAt"`
	ElapsedMs       int64     `json:"elapsedMs"`
	Rank            int       `json:"rank"`
	Points          int       `json:"points"`
	Confidence      float64   `json:"confidence"`
	ClientRequestID string    `json:"clientRequestId,omitempty"`
}

// Round holds the state and results of a single game round.
type Round struct {
	Number      int             `json:"number"`
	Mission     mission.Mission `json:"mission"`
	StartedAt   time.Time       `json:"startedAt"`
	EndsAt      time.Time       `json:"endsAt"`
	EndedAt     *time.Time      `json:"endedAt,omitempty"`
	EndReason   EndReason       `json:"endReason,omitempty"`
	Completions []Completion    `json:"completions"`
}

func (r *Round) clone() Round {
	cp := *r
	if r.EndedAt != nil {
		t := *r.EndedAt
		cp.EndedAt = &t
	}
	if r.Completions != nil {
		cp.Completions = make([]Completion, len(r.Completions))
		copy(cp.Completions, r.Completions)
	}
	if r.Mission.AcceptedClasses != nil {
		ac := make([]string, len(r.Mission.AcceptedClasses))
		copy(ac, r.Mission.AcceptedClasses)
		cp.Mission.AcceptedClasses = ac
	}
	return cp
}
