package api

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
	"github.com/jayson-poirier/QuickSeek/backend/internal/config"
	"github.com/jayson-poirier/QuickSeek/backend/internal/game"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

func newTestRouter(t *testing.T, mut func(*config.Config)) (http.Handler, *clock.Fake, *game.Manager) {
	t.Helper()
	cfg := config.Default()
	cfg.RateLimitDisabled = true
	if mut != nil {
		mut(&cfg)
	}
	cat, err := mission.Load("")
	if err != nil {
		t.Fatalf("mission.Load: %v", err)
	}
	clk := clock.NewFake(time.Date(2026, 11, 29, 15, 0, 0, 0, time.UTC))
	seed := uint64(42)
	mgr := game.NewManager(clk, cat, game.ManagerConfig{
		MinCompletionDelay: cfg.MinCompletionDelay,
		MissionSeed:        &seed,
	})
	t.Cleanup(func() { _ = mgr.Shutdown(context.Background()) })
	h := NewRouter(cfg, mgr, cat, http.NotFoundHandler())
	return h, clk, mgr
}

func doReq(t *testing.T, h http.Handler, method, path, token string, body any, headers map[string]string) *httptest.ResponseRecorder {
	t.Helper()
	var buf bytes.Buffer
	if body != nil {
		if err := json.NewEncoder(&buf).Encode(body); err != nil {
			t.Fatalf("encode body: %v", err)
		}
	}
	req := httptest.NewRequest(method, path, &buf)
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	for k, v := range headers {
		req.Header.Set(k, v)
	}
	rr := httptest.NewRecorder()
	h.ServeHTTP(rr, req)
	return rr
}

func TestHealthDebugSchemaCatalogAndCORS(t *testing.T) {
	h, _, _ := newTestRouter(t, nil)

	rr := doReq(t, h, http.MethodGet, "/healthz", "", nil, nil)
	if rr.Code != http.StatusOK || rr.Header().Get("X-Request-Id") == "" {
		t.Fatalf("healthz = %d, rid=%q", rr.Code, rr.Header().Get("X-Request-Id"))
	}

	// /debug/sessions must be disabled (404) when ADMIN_TOKEN is empty.
	if rr := doReq(t, h, http.MethodGet, "/debug/sessions", "", nil, nil); rr.Code != http.StatusNotFound {
		t.Fatalf("debug without ADMIN_TOKEN = %d, want 404", rr.Code)
	}

	// With ADMIN_TOKEN set: 401 without token, 200 with token.
	hAdmin, _, _ := newTestRouter(t, func(c *config.Config) { c.AdminToken = "secret-admin" })
	if rr := doReq(t, hAdmin, http.MethodGet, "/debug/sessions", "", nil, nil); rr.Code != http.StatusUnauthorized {
		t.Fatalf("debug bad token = %d, want 401", rr.Code)
	}
	if rr := doReq(t, hAdmin, http.MethodGet, "/debug/sessions", "secret-admin", nil, nil); rr.Code != http.StatusOK {
		t.Fatalf("debug valid token = %d, want 200", rr.Code)
	}

	// Schema has settings and presets; catalog has localized fr/en.
	rr = doReq(t, h, http.MethodGet, "/v1/settings/schema", "", nil, nil)
	if rr.Code != http.StatusOK || !bytes.Contains(rr.Body.Bytes(), []byte(`"settings"`)) || !bytes.Contains(rr.Body.Bytes(), []byte(`"presets"`)) {
		t.Fatalf("schema = %d, body missing settings/presets", rr.Code)
	}
	rr = doReq(t, h, http.MethodGet, "/v1/missions/catalog", "", nil, nil)
	if rr.Code != http.StatusOK || !bytes.Contains(rr.Body.Bytes(), []byte(`"fr"`)) || !bytes.Contains(rr.Body.Bytes(), []byte(`"en"`)) {
		t.Fatalf("catalog = %d, body missing fr/en", rr.Code)
	}

	// CORS: allowed localhost origin gets ACAO; unknown origin does not.
	rr = doReq(t, h, http.MethodOptions, "/v1/settings/schema", "", nil, map[string]string{"Origin": "http://localhost:3000"})
	if rr.Code != http.StatusNoContent || rr.Header().Get("Access-Control-Allow-Origin") != "http://localhost:3000" {
		t.Fatalf("cors allowed = %d, acao=%q", rr.Code, rr.Header().Get("Access-Control-Allow-Origin"))
	}
	rr = doReq(t, h, http.MethodGet, "/v1/settings/schema", "", nil, map[string]string{"Origin": "https://evil.example"})
	if rr.Header().Get("Access-Control-Allow-Origin") != "" {
		t.Fatalf("cors disallowed got acao=%q", rr.Header().Get("Access-Control-Allow-Origin"))
	}
}

func TestRESTLifecycleAndCompletionRateLimit(t *testing.T) {
	h, clk, _ := newTestRouter(t, func(c *config.Config) {
		c.RateLimitDisabled = false
		c.RateLimitCompletionPerMin = 1
		c.RateLimitCompletionBurst = 3
		c.RateLimitGeneralPerMin = 600
		c.RateLimitJoinPreviewPerMin = 600
		c.RateLimitSessionCreatePerMin = 600
	})

	// Create session with top-level preset "demo" + countdownSec 0.
	rr := doReq(t, h, http.MethodPost, "/v1/sessions", "", map[string]any{
		"nickname": "Alice",
		"preset":   "demo",
		"settings": map[string]any{"countdownSec": 0, "roundCount": 2},
	}, nil)
	if rr.Code != http.StatusCreated {
		t.Fatalf("create = %d: %s", rr.Code, rr.Body.String())
	}
	var host PlayerCredentials
	_ = json.NewDecoder(rr.Body).Decode(&host)
	code := host.Session.Code
	if st := host.Session.Settings; st.Preset != game.PresetDemo || st.RoundDurationSec != 45 || st.RoundCount != 2 {
		t.Fatalf("preset demo not applied: %+v", st)
	}

	// Preview & join & duplicate nickname.
	if rr := doReq(t, h, http.MethodGet, "/v1/sessions/"+code+"/preview", "", nil, nil); rr.Code != http.StatusOK {
		t.Fatalf("preview = %d", rr.Code)
	}
	rr = doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/players", "", map[string]any{"nickname": "Bob"}, nil)
	if rr.Code != http.StatusCreated {
		t.Fatalf("join Bob = %d: %s", rr.Code, rr.Body.String())
	}
	var bob PlayerCredentials
	_ = json.NewDecoder(rr.Body).Decode(&bob)

	if rr := doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/players", "", map[string]any{"nickname": "alice"}, nil); rr.Code != http.StatusConflict {
		t.Fatalf("duplicate nickname = %d, want 409", rr.Code)
	}

	// PATCH settings: unknown field -> 400; non-host -> 403.
	if rr := doReq(t, h, http.MethodPatch, "/v1/sessions/"+code+"/settings", host.PlayerToken, map[string]any{"unknownKey": 1}, nil); rr.Code != http.StatusBadRequest {
		t.Fatalf("unknown field = %d, want 400", rr.Code)
	}
	for _, body := range []map[string]any{
		{"pointsByRank": []int{10}}, {"findPoints": 1}, {"endRoundWhenAllFound": false}, {"maxDifficulty": 1}, {"preset": "motion"},
	} {
		rr := doReq(t, h, http.MethodPatch, "/v1/sessions/"+code+"/settings", host.PlayerToken, body, nil)
		if rr.Code != http.StatusBadRequest || !bytes.Contains(rr.Body.Bytes(), []byte("VALIDATION_ERROR")) {
			t.Fatalf("removed setting %v = %d: %s", body, rr.Code, rr.Body.String())
		}
	}
	if rr := doReq(t, h, http.MethodPatch, "/v1/sessions/"+code+"/settings", bob.PlayerToken, map[string]any{"roundCount": 3}, nil); rr.Code != http.StatusForbidden {
		t.Fatalf("non-host patch = %d, want 403", rr.Code)
	}

	// Start (202) -> immediately in round_active (countdownSec=0).
	rr = doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/start", host.PlayerToken, nil, nil)
	if rr.Code != http.StatusAccepted {
		t.Fatalf("start = %d: %s", rr.Code, rr.Body.String())
	}
	var snapWrap struct {
		Session game.SessionSnapshot `json:"session"`
	}
	_ = json.NewDecoder(rr.Body).Decode(&snapWrap)
	if snapWrap.Session.Round == nil {
		t.Fatalf("expected active round after start")
	}
	m := snapWrap.Session.Round.Mission
	clk.Advance(2 * time.Second)

	// Wrong roundNumber -> 409 MISSION_MISMATCH (consumes 1 of burst=3).
	rr = doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/completions", host.PlayerToken, map[string]any{
		"roundNumber": 99, "missionId": m.ID, "detectedClass": m.ModelClass, "confidence": 0.9,
	}, nil)
	if rr.Code != http.StatusConflict {
		t.Fatalf("wrong roundNumber = %d, want 409: %s", rr.Code, rr.Body.String())
	}

	// Valid completion (consumes 2 of burst=3) + idempotent repeat (consumes 3 of burst=3).
	rr = doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/completions", host.PlayerToken, map[string]any{
		"roundNumber": 1, "missionId": m.ID, "detectedClass": m.ModelClass, "confidence": 0.9,
	}, nil)
	if rr.Code != http.StatusOK {
		t.Fatalf("complete = %d: %s", rr.Code, rr.Body.String())
	}
	rr = doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/completions", host.PlayerToken, map[string]any{
		"roundNumber": 1, "missionId": m.ID, "detectedClass": m.ModelClass, "confidence": 0.9,
	}, nil)
	if rr.Code != http.StatusOK || !bytes.Contains(rr.Body.Bytes(), []byte(`"alreadyCompleted":true`)) {
		t.Fatalf("idempotent complete = %d: %s", rr.Code, rr.Body.String())
	}

	// 4th completion hits per-player rate limit FIRST -> 429 + Retry-After.
	rr = doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/completions", host.PlayerToken, map[string]any{
		"missionId": "anything", "detectedClass": "x", "confidence": 0.9,
	}, nil)
	if rr.Code != http.StatusTooManyRequests || rr.Header().Get("Retry-After") == "" {
		t.Fatalf("rate limit = %d, retry-after=%q", rr.Code, rr.Header().Get("Retry-After"))
	}

	// Skip, scoreboard, end, restart, kick.
	if rr := doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/skip", host.PlayerToken, nil, nil); rr.Code != http.StatusOK {
		t.Fatalf("skip = %d: %s", rr.Code, rr.Body.String())
	}
	if rr := doReq(t, h, http.MethodGet, "/v1/sessions/"+code+"/scoreboard", host.PlayerToken, nil, nil); rr.Code != http.StatusOK {
		t.Fatalf("scoreboard = %d", rr.Code)
	}
	if rr := doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/end", host.PlayerToken, nil, nil); rr.Code != http.StatusOK {
		t.Fatalf("end = %d: %s", rr.Code, rr.Body.String())
	}
	if rr := doReq(t, h, http.MethodPost, "/v1/sessions/"+code+"/restart", host.PlayerToken, nil, nil); rr.Code != http.StatusOK {
		t.Fatalf("restart = %d: %s", rr.Code, rr.Body.String())
	}
	if rr := doReq(t, h, http.MethodDelete, "/v1/sessions/"+code+"/players/"+bob.PlayerID, host.PlayerToken, nil, nil); rr.Code != http.StatusNoContent {
		t.Fatalf("kick = %d", rr.Code)
	}
}
