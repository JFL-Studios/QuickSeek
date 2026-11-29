package api

import (
	"net/http"
	"strings"

	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
)

func (s *Server) wsURL(code string) string {
	base := s.cfg.PublicBaseURL
	switch {
	case strings.HasPrefix(base, "https://"):
		base = "wss://" + strings.TrimPrefix(base, "https://")
	case strings.HasPrefix(base, "http://"):
		base = "ws://" + strings.TrimPrefix(base, "http://")
	}
	return base + "/v1/sessions/" + code + "/ws"
}

func (s *Server) createSession(w http.ResponseWriter, r *http.Request) {
	var req CreateSessionRequest
	if !decodeJSON(w, r, &req, false) {
		return
	}
	patch := req.Settings
	if req.Preset != nil {
		if patch == nil {
			patch = &game.SettingsPatch{Preset: req.Preset}
		} else if patch.Preset == nil {
			cp := *patch
			cp.Preset = req.Preset
			patch = &cp
		}
	}
	_, res, err := s.mgr.CreateSession(r.Context(), req.Nickname, patch)
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	writeJSON(w, http.StatusCreated, PlayerCredentials{
		Session: res.Session, PlayerID: res.PlayerID, PlayerToken: res.PlayerToken,
		WSURL: s.wsURL(res.Session.Code),
	})
}

func (s *Server) preview(w http.ResponseWriter, r *http.Request) {
	p, err := s.mgr.Preview(r.Context(), r.PathValue("code"))
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	writeJSON(w, http.StatusOK, p)
}

func (s *Server) join(w http.ResponseWriter, r *http.Request) {
	var req JoinRequest
	if !decodeJSON(w, r, &req, false) {
		return
	}
	_, res, err := s.mgr.Join(r.Context(), r.PathValue("code"), req.Nickname)
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	writeJSON(w, http.StatusCreated, PlayerCredentials{
		Session: res.Session, PlayerID: res.PlayerID, PlayerToken: res.PlayerToken,
		WSURL: s.wsURL(res.Session.Code),
	})
}

func (s *Server) getSession(w http.ResponseWriter, r *http.Request) {
	tok := requireToken(w, r)
	if tok == "" {
		return
	}
	sess := s.sessionFrom(w, r)
	if sess == nil {
		return
	}
	snap, err := sess.Snapshot(r.Context(), tok)
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"session": snap})
}

func (s *Server) leave(w http.ResponseWriter, r *http.Request) {
	tok := requireToken(w, r)
	if tok == "" {
		return
	}
	sess := s.sessionFrom(w, r)
	if sess == nil {
		return
	}
	if err := sess.Leave(r.Context(), tok); err != nil {
		writeGameError(w, r, err)
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

func (s *Server) kick(w http.ResponseWriter, r *http.Request) {
	tok := requireToken(w, r)
	if tok == "" {
		return
	}
	sess := s.sessionFrom(w, r)
	if sess == nil {
		return
	}
	if err := sess.Kick(r.Context(), tok, r.PathValue("playerId")); err != nil {
		writeGameError(w, r, err)
		return
	}
	w.WriteHeader(http.StatusNoContent)
}

func (s *Server) patchSettings(w http.ResponseWriter, r *http.Request) {
	tok := requireToken(w, r)
	if tok == "" {
		return
	}
	var patch game.SettingsPatch
	if !decodeJSON(w, r, &patch, false) {
		return
	}
	sess := s.sessionFrom(w, r)
	if sess == nil {
		return
	}
	st, err := sess.PatchSettings(r.Context(), tok, patch)
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	writeJSON(w, http.StatusOK, SettingsResponse{Settings: st})
}

func (s *Server) scoreboard(w http.ResponseWriter, r *http.Request) {
	tok := requireToken(w, r)
	if tok == "" {
		return
	}
	sess := s.sessionFrom(w, r)
	if sess == nil {
		return
	}
	sb, err := sess.Scoreboard(r.Context(), tok)
	if err != nil {
		writeGameError(w, r, err)
		return
	}
	writeJSON(w, http.StatusOK, ScoreboardResponse{Scoreboard: sb})
}
