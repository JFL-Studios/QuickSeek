package api

import (
	"crypto/sha256"
	"encoding/hex"
	"log/slog"
	"net/http"

	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
)

// complete handles POST /v1/sessions/{code}/completions.
// Order: per-player rate limit first, then decoding and all business checks in the actor.
func (s *Server) complete(w http.ResponseWriter, r *http.Request) {
	tok := requireToken(w, r)
	if tok == "" {
		return
	}
	sum := sha256.Sum256([]byte(tok))
	if ok, retry := s.completion.allow(hex.EncodeToString(sum[:])); !ok {
		writeRateLimited(w, r, retry)
		return
	}

	var req CompletionRequest
	if !decodeJSON(w, r, &req, false) {
		return
	}
	if req.MissionID == "" {
		writeError(w, r, http.StatusBadRequest, "VALIDATION_ERROR", "missionId is required", "missionId")
		return
	}
	if req.Confidence < 0 || req.Confidence > 1 {
		writeError(w, r, http.StatusBadRequest, "VALIDATION_ERROR", "confidence must be within [0, 1]", "confidence")
		return
	}
	sess := s.sessionFrom(w, r)
	if sess == nil {
		return
	}
	res, err := sess.Complete(r.Context(), game.CompleteCommand{
		PlayerToken: tok, RoundNumber: req.RoundNumber, MissionID: req.MissionID, DetectedClass: req.DetectedClass,
		Confidence: req.Confidence, ClientRequestID: req.ClientRequestID,
	})
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	slog.InfoContext(r.Context(), "completion", "session", sess.Code(), "missionId", req.MissionID,
		"clientRequestId", req.ClientRequestID, "already", res.AlreadyCompleted,
		"points", res.Completion.Points, "requestId", requestIDFrom(r.Context()))
	writeJSON(w, http.StatusOK, res)
}
