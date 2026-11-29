package api

import (
	"errors"
	"log/slog"
	"net/http"

	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
)

// APIError is the JSON error body: {"error": {...}}.
type APIError struct {
	Code      string `json:"code"`
	Message   string `json:"message"`
	Field     string `json:"field,omitempty"`
	RequestID string `json:"requestId,omitempty"`
}

type errorBody struct {
	Error APIError `json:"error"`
}

type errMapping struct {
	err    error
	status int
	code   string
}

// Only this file translates game errors into HTTP statuses and codes.
var errTable = []errMapping{
	{game.ErrValidation, http.StatusBadRequest, "VALIDATION_ERROR"},
	{game.ErrUnauthorized, http.StatusUnauthorized, "UNAUTHORIZED"},
	{game.ErrNotHost, http.StatusForbidden, "NOT_HOST"},
	{game.ErrPlayerNotActive, http.StatusForbidden, "PLAYER_NOT_ACTIVE"},
	{game.ErrSessionNotFound, http.StatusNotFound, "SESSION_NOT_FOUND"},
	{game.ErrPlayerNotFound, http.StatusNotFound, "PLAYER_NOT_FOUND"},
	{game.ErrNicknameTaken, http.StatusConflict, "NICKNAME_TAKEN"},
	{game.ErrSessionFull, http.StatusConflict, "SESSION_FULL"},
	{game.ErrGameInProgress, http.StatusConflict, "GAME_IN_PROGRESS"},
	{game.ErrSessionFinished, http.StatusConflict, "SESSION_FINISHED"},
	{game.ErrInvalidState, http.StatusConflict, "INVALID_STATE"},
	{game.ErrNotEnoughPlayers, http.StatusConflict, "NOT_ENOUGH_PLAYERS"},
	{game.ErrNotEnoughMissions, http.StatusConflict, "NOT_ENOUGH_MISSIONS"},
	{game.ErrRoundNotActive, http.StatusConflict, "ROUND_NOT_ACTIVE"},
	{game.ErrMissionMismatch, http.StatusConflict, "MISSION_MISMATCH"},
	{game.ErrWrongClass, http.StatusUnprocessableEntity, "WRONG_CLASS"},
	{game.ErrLowConfidence, http.StatusUnprocessableEntity, "LOW_CONFIDENCE"},
	{game.ErrTooFast, http.StatusUnprocessableEntity, "TOO_FAST"},
	{game.ErrServerFull, http.StatusServiceUnavailable, "SERVER_FULL"},
	{game.ErrTimeout, http.StatusServiceUnavailable, "TIMEOUT"},
}

func writeError(w http.ResponseWriter, r *http.Request, status int, code, msg, field string) {
	writeJSON(w, status, errorBody{Error: APIError{
		Code: code, Message: msg, Field: field, RequestID: requestIDFrom(r.Context()),
	}})
}

// writeGameError converts a domain error into the API error format.
func writeGameError(w http.ResponseWriter, r *http.Request, err error) {
	var ve *game.ValidationError
	if errors.As(err, &ve) {
		writeError(w, r, http.StatusBadRequest, "VALIDATION_ERROR", ve.Message, ve.Field)
		return
	}
	for _, m := range errTable {
		if errors.Is(err, m.err) {
			writeError(w, r, m.status, m.code, m.err.Error(), "")
			return
		}
	}
	slog.ErrorContext(r.Context(), "internal error", "err", err, "requestId", requestIDFrom(r.Context()))
	writeError(w, r, http.StatusInternalServerError, "INTERNAL", "internal server error", "")
}
