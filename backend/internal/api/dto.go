package api

import (
	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

// CreateSessionRequest is the body of POST /v1/sessions.
type CreateSessionRequest struct {
	Nickname string              `json:"nickname"`
	Preset   *string             `json:"preset,omitempty"`
	Settings *game.SettingsPatch `json:"settings,omitempty"`
}

// JoinRequest is the body of POST /v1/sessions/{code}/players.
type JoinRequest struct {
	Nickname string `json:"nickname"`
}

// PlayerCredentials is returned on create/join (201).
type PlayerCredentials struct {
	Session     game.SessionSnapshot `json:"session"`
	PlayerID    string               `json:"playerId"`
	PlayerToken string               `json:"playerToken"`
	WSURL       string               `json:"wsUrl"`
}

// CompletionRequest is the body of POST /v1/sessions/{code}/completions.
type CompletionRequest struct {
	RoundNumber     int     `json:"roundNumber,omitempty"`
	MissionID       string  `json:"missionId"`
	DetectedClass   string  `json:"detectedClass"`
	Confidence      float64 `json:"confidence"`
	ClientRequestID string  `json:"clientRequestId,omitempty"`
}

// SettingsResponse is returned by PATCH /settings.
type SettingsResponse struct {
	Settings game.Settings `json:"settings"`
}

// ScoreboardResponse is returned by GET /scoreboard.
type ScoreboardResponse struct {
	Scoreboard []game.ScoreEntry `json:"scoreboard"`
}

// CatalogResponse is returned by GET /v1/missions/catalog.
type CatalogResponse struct {
	Missions []mission.Mission `json:"missions"`
}

// HealthResponse is returned by GET /healthz.
type HealthResponse struct {
	Status      string `json:"status"`
	Sessions    int    `json:"sessions"`
	Connections int    `json:"connections"`
	UptimeSec   int64  `json:"uptimeSec"`
}
