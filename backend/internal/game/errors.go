package game

import (
	"errors"
	"fmt"
)

// Domain sentinel errors translated into HTTP/WS status codes by internal/api and internal/ws.
var (
	ErrValidation        = errors.New("validation error")
	ErrUnauthorized      = errors.New("unauthorized")
	ErrNotHost           = errors.New("only the host can perform this action")
	ErrPlayerNotActive   = errors.New("player is not active in session")
	ErrSessionNotFound   = errors.New("session not found")
	ErrPlayerNotFound    = errors.New("player not found")
	ErrNicknameTaken     = errors.New("nickname is already taken")
	ErrSessionFull       = errors.New("session is full")
	ErrGameInProgress    = errors.New("game is already in progress")
	ErrSessionFinished   = errors.New("session has already finished")
	ErrInvalidState      = errors.New("action not allowed in current session state")
	ErrNotEnoughPlayers  = errors.New("not enough players to start")
	ErrNotEnoughMissions = errors.New("not enough eligible missions in catalog")
	ErrRoundNotActive    = errors.New("round is not active")
	ErrMissionMismatch   = errors.New("missionId does not match current round")
	ErrWrongClass        = errors.New("detected class does not match round mission")
	ErrLowConfidence     = errors.New("detection confidence is below minimum threshold")
	ErrTooFast           = errors.New("completion submitted before minimum completion delay")
	ErrServerFull        = errors.New("server session capacity reached")
	ErrTimeout           = errors.New("session command timed out")
)

// ValidationError wraps ErrValidation with field-level detail for API error responses.
type ValidationError struct {
	Field   string
	Message string
}

// Error implements error.
func (e *ValidationError) Error() string {
	if e.Field == "" {
		return fmt.Sprintf("validation error: %s", e.Message)
	}
	return fmt.Sprintf("validation error on %s: %s", e.Field, e.Message)
}

// Unwrap returns ErrValidation so errors.Is(err, ErrValidation) is always true.
func (e *ValidationError) Unwrap() error {
	return ErrValidation
}

func validationErr(field, message string) error {
	return &ValidationError{
		Field:   field,
		Message: message,
	}
}
