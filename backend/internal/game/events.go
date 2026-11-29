package game

import "github.com/jayson-poirier/QuickSeek/backend/internal/mission"

// WebSocket close codes shared with internal/ws.
const (
	CloseNormal          = 1000
	CloseGoingAway       = 1001
	CloseServiceRestart  = 1012
	CloseUnauthorized    = 4001
	CloseSessionNotFound = 4004
	CloseReplaced        = 4008
	CloseSlowConsumer    = 4009
	CloseKicked          = 4010
	CloseSessionClosed   = 4011
)

// EventType identifies a server-to-app WebSocket envelope type.
type EventType string

const (
	EventSessionSnapshot   EventType = "session_snapshot"
	EventPlayerJoined      EventType = "player_joined"
	EventPlayerLeft        EventType = "player_left"
	EventPlayerConnection  EventType = "player_connection"
	EventHostChanged       EventType = "host_changed"
	EventSettingsUpdated   EventType = "settings_updated"
	EventGameStarting      EventType = "game_starting"
	EventRoundStarted      EventType = "round_started"
	EventMissionCompleted  EventType = "mission_completed"
	EventScoreboardUpdated EventType = "scoreboard_updated"
	EventRoundEnded        EventType = "round_ended"
	EventGameEnded         EventType = "game_ended"
	EventSessionClosed     EventType = "session_closed"
	EventServerShutdown    EventType = "server_shutdown"
	EventPong              EventType = "pong"
)

// Event is the canonical WebSocket envelope sent from server to app.
type Event struct {
	Type       EventType `json:"type"`
	Seq        uint64    `json:"seq"`
	ServerTime string    `json:"serverTime"`
	Data       any       `json:"data"`
}

// PreparedEvent is an opaque event container allowing internal/ws to JSON-marshal
// an Event once per broadcast without internal/game importing internal/ws.
type PreparedEvent interface {
	RawEvent() Event
}

// EventPreparer prepares an Event once before fanning out to Subscribers.
type EventPreparer func(evt Event) PreparedEvent

type rawPreparedEvent struct {
	evt Event
}

func (r rawPreparedEvent) RawEvent() Event {
	return r.evt
}

func defaultEventPreparer(evt Event) PreparedEvent {
	return rawPreparedEvent{evt: evt}
}

// Subscriber receives events for one connected player WebSocket.
// Implementations live in internal/ws and must be non-blocking in Send and Close.
type Subscriber interface {
	Send(msg PreparedEvent)
	Close(code int, reason string)
}

// PlayerSummary is the player metadata payload carried inside PlayerJoinedData.
type PlayerSummary struct {
	ID        string       `json:"id"`
	Nickname  string       `json:"nickname"`
	Status    PlayerStatus `json:"status"`
	Connected bool         `json:"connected"`
	JoinedAt  string       `json:"joinedAt"`
}

// PlayerJoinedData is the payload for EventPlayerJoined.
type PlayerJoinedData struct {
	Player      PlayerSummary `json:"player"`
	PlayerCount int           `json:"playerCount"`
}

// PlayerLeftData is the payload for EventPlayerLeft.
type PlayerLeftData struct {
	PlayerID    string           `json:"playerId"`
	Nickname    string           `json:"nickname"`
	Reason      PlayerLeftReason `json:"reason"`
	PlayerCount int              `json:"playerCount"`
}

// PlayerConnectionData is the payload for EventPlayerConnection.
type PlayerConnectionData struct {
	PlayerID  string `json:"playerId"`
	Nickname  string `json:"nickname"`
	Connected bool   `json:"connected"`
}

// HostChangedData is the payload for EventHostChanged.
type HostChangedData struct {
	PreviousHostID  string           `json:"previousHostId"`
	NewHostID       string           `json:"newHostId"`
	NewHostNickname string           `json:"newHostNickname"`
	Reason          HostChangeReason `json:"reason"`
}

// SettingsUpdatedData is the payload for EventSettingsUpdated.
type SettingsUpdatedData struct {
	Settings Settings `json:"settings"`
}

// GameStartingData is the payload for EventGameStarting.
type GameStartingData struct {
	CountdownSec int    `json:"countdownSec"`
	StartsAt     string `json:"startsAt"`
	RoundCount   int    `json:"roundCount"`
}

// RoundStartedData is the payload for EventRoundStarted.
type RoundStartedData struct {
	RoundNumber int             `json:"roundNumber"`
	TotalRounds int             `json:"totalRounds"`
	Mission     mission.Mission `json:"mission"`
	StartedAt   string          `json:"startedAt"`
	EndsAt      string          `json:"endsAt"`
}

// MissionCompletedData is the payload for EventMissionCompleted.
type MissionCompletedData struct {
	RoundNumber      int     `json:"roundNumber"`
	PlayerID         string  `json:"playerId"`
	Nickname         string  `json:"nickname"`
	Rank             int     `json:"rank"`
	Points           int     `json:"points"`
	ElapsedMs        int64   `json:"elapsedMs"`
	Confidence       float64 `json:"confidence"`
	TotalScore       int     `json:"totalScore"`
	CompletionsCount int     `json:"completionsCount"`
}

// ScoreboardUpdatedData is the payload for EventScoreboardUpdated.
type ScoreboardUpdatedData struct {
	Scoreboard []ScoreEntry `json:"scoreboard"`
}

// RoundEndedData is the payload for EventRoundEnded.
// NextRoundAt omits `omitempty` so final-round and host_ended emit `"nextRoundAt": null`.
type RoundEndedData struct {
	RoundNumber int              `json:"roundNumber"`
	Mission     mission.Mission  `json:"mission"`
	Reason      EndReason        `json:"reason"`
	EndedAt     string           `json:"endedAt"`
	NextRoundAt *string          `json:"nextRoundAt"`
	Completions []CompletionView `json:"completions"`
	Scoreboard  []ScoreEntry     `json:"scoreboard"`
}

// GameEndedData is the payload for EventGameEnded.
type GameEndedData struct {
	Reason     GameEndReason `json:"reason"`
	FinishedAt string        `json:"finishedAt"`
	Scoreboard []ScoreEntry  `json:"scoreboard"`
	Podium     []ScoreEntry  `json:"podium"`
	Stats      GameStats     `json:"stats"`
}

// SessionClosedData is the payload for EventSessionClosed.
type SessionClosedData struct {
	Reason CloseReason `json:"reason"`
}

// ServerShutdownData is the payload for EventServerShutdown.
type ServerShutdownData struct {
	Reason CloseReason `json:"reason"`
}
