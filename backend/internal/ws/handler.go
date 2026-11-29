package ws

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"strings"
	"time"

	"github.com/coder/websocket"

	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
)

// Options configures WebSocket timing.
type Options struct {
	PingInterval  time.Duration
	PongTimeout   time.Duration
	WriteTimeout  time.Duration
	SendQueueSize int
}

// Handler serves GET /v1/sessions/{code}/ws.
// Origin and connection caps are enforced upstream by the api router (ALLOWED_ORIGINS).
type Handler struct {
	mgr  *game.Manager
	opts Options
}

// NewHandler returns a WebSocket handler bound to mgr.
func NewHandler(mgr *game.Manager, opts Options) *Handler {
	if opts.SendQueueSize <= 0 {
		opts.SendQueueSize = 64
	}
	if opts.PingInterval <= 0 {
		opts.PingInterval = 15 * time.Second
	}
	if opts.PongTimeout <= 0 {
		opts.PongTimeout = 10 * time.Second
	}
	if opts.WriteTimeout <= 0 {
		opts.WriteTimeout = 5 * time.Second
	}
	return &Handler{mgr: mgr, opts: opts}
}

func tokenFrom(r *http.Request) string {
	h := strings.TrimSpace(r.Header.Get("Authorization"))
	if len(h) > 7 && strings.EqualFold(h[:7], "bearer ") {
		return strings.TrimSpace(h[7:])
	}
	return r.URL.Query().Get("token")
}

func (h *Handler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	// Accept first, then authenticate, so the client always receives a proper close code.
	c, err := websocket.Accept(w, r, &websocket.AcceptOptions{InsecureSkipVerify: true})
	if err != nil {
		return
	}
	c.SetReadLimit(4096)

	sess, err := h.mgr.GetSession(r.PathValue("code"))
	if err != nil {
		_ = c.Close(game.CloseSessionNotFound, "session not found")
		return
	}
	token := tokenFrom(r)
	if token == "" {
		_ = c.Close(game.CloseUnauthorized, "missing token")
		return
	}

	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	conn := newConn(c, h.opts)

	// Attach and initial session_snapshot happen atomically inside the session actor.
	playerID, err := sess.Attach(r.Context(), token, conn)
	if err != nil {
		code := game.CloseUnauthorized
		if errors.Is(err, game.ErrSessionNotFound) {
			code = game.CloseSessionNotFound
		}
		_ = c.Close(websocket.StatusCode(code), "unauthorized")
		return
	}
	slog.Debug("ws attached", "session", sess.Code(), "player", playerID)

	go conn.writeLoop(ctx, cancel)
	conn.readLoop(ctx)
	cancel()
	sess.Detach(playerID, conn)
	_ = c.CloseNow()
	slog.Debug("ws detached", "session", sess.Code(), "player", playerID)
}
