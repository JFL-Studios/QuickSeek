package api

import (
	"context"
	"net/http"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/config"
	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

// Server holds the HTTP dependencies.
type Server struct {
	cfg     config.Config
	mgr     *game.Manager
	cat     *mission.Catalog
	started time.Time

	general    *keyedLimiter
	create     *keyedLimiter
	joinPrev   *keyedLimiter
	completion *keyedLimiter
	wsConns    *connCounter
}

// NewRouter builds the full HTTP handler. wsHandler serves GET /v1/sessions/{code}/ws.
func NewRouter(cfg config.Config, mgr *game.Manager, cat *mission.Catalog, wsHandler http.Handler) http.Handler {
	off := cfg.RateLimitDisabled
	s := &Server{
		cfg: cfg, mgr: mgr, cat: cat, started: time.Now(),
		general:    newKeyedLimiter(cfg.RateLimitGeneralPerMin, 0, off),
		create:     newKeyedLimiter(cfg.RateLimitSessionCreatePerMin, 0, off),
		joinPrev:   newKeyedLimiter(cfg.RateLimitJoinPreviewPerMin, 0, off),
		completion: newKeyedLimiter(cfg.RateLimitCompletionPerMin, cfg.RateLimitCompletionBurst, off),
		wsConns: &connCounter{
			perIP: map[string]int{}, maxPerIP: cfg.MaxWSConnsPerIP,
			maxTotal: cfg.MaxGlobalWSConns, disabled: off,
		},
	}

	mux := http.NewServeMux()
	g := func(h http.HandlerFunc) http.HandlerFunc { return limitByIP(s.general, h) }

	mux.HandleFunc("GET /healthz", s.health)
	mux.HandleFunc("GET /debug/sessions", s.debugSessions)
	mux.HandleFunc("GET /v1/settings/schema", g(s.settingsSchema))
	mux.HandleFunc("GET /v1/missions/catalog", g(s.missionCatalog))

	mux.HandleFunc("POST /v1/sessions", limitByIP(s.create, s.createSession))
	mux.HandleFunc("GET /v1/sessions/{code}/preview", limitByIP(s.joinPrev, s.preview))
	mux.HandleFunc("POST /v1/sessions/{code}/players", limitByIP(s.joinPrev, s.join))
	mux.HandleFunc("GET /v1/sessions/{code}", g(s.getSession))
	mux.HandleFunc("DELETE /v1/sessions/{code}/players/me", g(s.leave))
	mux.HandleFunc("DELETE /v1/sessions/{code}/players/{playerId}", g(s.kick))

	mux.HandleFunc("PATCH /v1/sessions/{code}/settings", g(s.patchSettings))
	mux.HandleFunc("POST /v1/sessions/{code}/start", g(s.hostAction(http.StatusAccepted, (*game.Session).Start)))
	mux.HandleFunc("POST /v1/sessions/{code}/skip", g(s.hostAction(http.StatusOK, (*game.Session).Skip)))
	mux.HandleFunc("POST /v1/sessions/{code}/end", g(s.hostAction(http.StatusOK, (*game.Session).End)))
	mux.HandleFunc("POST /v1/sessions/{code}/restart", g(s.hostAction(http.StatusOK, (*game.Session).Restart)))
	// Completions are rate limited per player inside the handler, before any business check.
	mux.HandleFunc("POST /v1/sessions/{code}/completions", s.complete)
	mux.HandleFunc("GET /v1/sessions/{code}/scoreboard", g(s.scoreboard))

	mux.Handle("GET /v1/sessions/{code}/ws", s.wsGate(wsHandler))

	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		writeError(w, r, http.StatusNotFound, "NOT_FOUND", "route not found", "")
	})

	return withCommon(mux, cfg.AllowedOrigins)
}

func (s *Server) health(w http.ResponseWriter, r *http.Request) {
	st := s.mgr.Stats()
	writeJSON(w, http.StatusOK, HealthResponse{
		Status: "ok", Sessions: st.ActiveSessions, Connections: st.ActiveConnections,
		UptimeSec: int64(time.Since(s.started).Seconds()),
	})
}

func (s *Server) debugSessions(w http.ResponseWriter, r *http.Request) {
	if s.cfg.AdminToken == "" {
		writeError(w, r, http.StatusNotFound, "NOT_FOUND", "debug endpoint disabled", "")
		return
	}
	if !checkAdmin(r, s.cfg.AdminToken) {
		writeError(w, r, http.StatusUnauthorized, "UNAUTHORIZED", "invalid admin token", "")
		return
	}
	info, err := s.mgr.DebugSnapshot(r.Context())
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"sessions": info})
}

func (s *Server) settingsSchema(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, http.StatusOK, game.SettingsSchemaFunc())
}

func (s *Server) missionCatalog(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, http.StatusOK, CatalogResponse{Missions: s.cat.All()})
}

// wsGate enforces origin and connection caps before delegating to the WebSocket handler.
func (s *Server) wsGate(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if origin := r.Header.Get("Origin"); origin != "" && !originAllowed(origin, s.cfg.AllowedOrigins) {
			writeError(w, r, http.StatusForbidden, "FORBIDDEN_ORIGIN", "origin not allowed", "")
			return
		}
		ip := clientIP(r)
		ok, global := s.wsConns.acquire(ip)
		if !ok {
			if global {
				writeError(w, r, http.StatusServiceUnavailable, "SERVER_FULL", "too many connections", "")
			} else {
				writeRateLimited(w, r, 10*time.Second)
			}
			return
		}
		defer s.wsConns.release(ip)
		next.ServeHTTP(w, r)
	})
}

// sessionFrom resolves {code} or writes SESSION_NOT_FOUND.
func (s *Server) sessionFrom(w http.ResponseWriter, r *http.Request) *game.Session {
	sess, err := s.mgr.GetSession(r.PathValue("code"))
	if err != nil {
		writeGameError(w, r, err)
		return nil
	}
	return sess
}

func (s *Server) hostAction(status int, fn func(*game.Session, context.Context, string) error) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		tok := requireToken(w, r)
		if tok == "" {
			return
		}
		sess := s.sessionFrom(w, r)
		if sess == nil {
			return
		}
		if err := fn(sess, r.Context(), tok); err != nil {
			writeGameError(w, r, err)
			return
		}
		snap, err := sess.Snapshot(r.Context(), tok)
		if err != nil {
			writeGameError(w, r, err)
			return
		}
		writeJSON(w, status, map[string]any{"session": snap})
	}
}
