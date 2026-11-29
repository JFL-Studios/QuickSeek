package config

import (
	"bytes"
	"log/slog"
	"slices"
	"strings"
	"testing"
	"time"
)

func mapLookup(env map[string]string) func(string) (string, bool) {
	return func(k string) (string, bool) {
		v, ok := env[k]
		return v, ok
	}
}

func TestLoadDefaults(t *testing.T) {
	t.Parallel()

	cfg, err := LoadFromLookup(mapLookup(map[string]string{}))
	if err != nil {
		t.Fatalf("LoadFromLookup(empty) error = %v", err)
	}

	if cfg.Port != 8080 {
		t.Errorf("Port = %d, want 8080", cfg.Port)
	}
	if cfg.PublicBaseURL != "https://quickseek.fly.dev" {
		t.Errorf("PublicBaseURL = %q, want https://quickseek.fly.dev", cfg.PublicBaseURL)
	}
	wantOrigins := []string{"http://localhost", "http://localhost:*", "http://127.0.0.1", "http://127.0.0.1:*"}
	if !slices.Equal(cfg.AllowedOrigins, wantOrigins) {
		t.Errorf("AllowedOrigins = %v, want %v", cfg.AllowedOrigins, wantOrigins)
	}
	if cfg.AdminToken != "" {
		t.Errorf("AdminToken = %q, want empty", cfg.AdminToken)
	}
	if cfg.LogLevel != "info" || cfg.LogSlogLevel() != slog.LevelInfo {
		t.Errorf("LogLevel = %q / %v, want info", cfg.LogLevel, cfg.LogSlogLevel())
	}
	if cfg.MissionSeed != nil {
		t.Errorf("MissionSeed = %v, want nil", *cfg.MissionSeed)
	}
	if cfg.FinishedTTL != 10*time.Minute {
		t.Errorf("FinishedTTL = %v, want 10m", cfg.FinishedTTL)
	}
	if cfg.LobbyIdleTTL != 30*time.Minute {
		t.Errorf("LobbyIdleTTL = %v, want 30m", cfg.LobbyIdleTTL)
	}
	if cfg.AbandonedTTL != 5*time.Minute {
		t.Errorf("AbandonedTTL = %v, want 5m", cfg.AbandonedTTL)
	}
	if cfg.LobbyDisconnectGrace != 10*time.Minute {
		t.Errorf("LobbyDisconnectGrace = %v, want 10m", cfg.LobbyDisconnectGrace)
	}
	if cfg.HostGrace != 30*time.Second {
		t.Errorf("HostGrace = %v, want 30s", cfg.HostGrace)
	}
	if cfg.LobbyHostGrace != 3*time.Minute {
		t.Errorf("LobbyHostGrace = %v, want 3m", cfg.LobbyHostGrace)
	}
	if cfg.CleanupInterval != 30*time.Second {
		t.Errorf("CleanupInterval = %v, want 30s", cfg.CleanupInterval)
	}
	if cfg.ShutdownTimeout != 10*time.Second {
		t.Errorf("ShutdownTimeout = %v, want 10s", cfg.ShutdownTimeout)
	}
	if cfg.WSPingInterval != 15*time.Second || cfg.WSPongTimeout != 10*time.Second || cfg.WSWriteTimeout != 5*time.Second || cfg.WSSendQueueSize != 64 {
		t.Errorf("WS defaults mismatch: %+v", cfg)
	}
	if cfg.MinCompletionDelay != 1*time.Second || cfg.ActorCommandTimeout != 2*time.Second {
		t.Errorf("Actor timing defaults mismatch: %+v", cfg)
	}
	if cfg.RateLimitDisabled {
		t.Errorf("RateLimitDisabled = true, want false")
	}
	if cfg.MaxWSConnsPerIP != 100 || cfg.RateLimitJoinPreviewPerMin != 120 {
		t.Errorf("IP rate limit defaults mismatch: ws=%d join=%d", cfg.MaxWSConnsPerIP, cfg.RateLimitJoinPreviewPerMin)
	}
	if cfg.RateLimitSessionCreatePerMin != 30 || cfg.RateLimitCompletionPerMin != 30 || cfg.RateLimitCompletionBurst != 5 || cfg.RateLimitGeneralPerMin != 300 {
		t.Errorf("Rate limit defaults mismatch: %+v", cfg)
	}
	if cfg.MaxGlobalSessions != 1000 || cfg.MaxGlobalWSConns != 5000 {
		t.Errorf("Global cap defaults mismatch: sessions=%d ws=%d", cfg.MaxGlobalSessions, cfg.MaxGlobalWSConns)
	}
}

func TestLoadOverrides(t *testing.T) {
	t.Parallel()

	env := map[string]string{
		"PORT":                              "9090",
		"PUBLIC_BASE_URL":                   "http://localhost:9090/",
		"ALLOWED_ORIGINS":                   " https://app.example.com , http://127.0.0.1:3000 ",
		"ADMIN_TOKEN":                       "  super-secret-token  ",
		"LOG_LEVEL":                         "WARN",
		"MISSION_SEED":                      "0",
		"RANDOM_SEED":                       "999",
		"CATALOG_PATH":                      "/etc/quickseek/catalog.json",
		"FINISHED_TTL":                      "20m",
		"LOBBY_IDLE_TTL":                    "45m",
		"ABANDONED_TTL":                     "8m",
		"LOBBY_DISCONNECT_GRACE":            "90s",
		"HOST_GRACE":                        "45s",
		"LOBBY_HOST_GRACE":                  "2m",
		"CLEANUP_INTERVAL":                  "15s",
		"SHUTDOWN_TIMEOUT":                  "12s",
		"WS_PING_INTERVAL":                  "20s",
		"WS_PONG_TIMEOUT":                   "11s",
		"WS_WRITE_TIMEOUT":                  "6s",
		"WS_SEND_QUEUE_SIZE":                "128",
		"MIN_COMPLETION_DELAY":              "0s",
		"ACTOR_COMMAND_TIMEOUT":             "3s",
		"RATE_LIMIT_DISABLED":               "true",
		"MAX_WS_CONNS_PER_IP":               "200",
		"RATE_LIMIT_JOIN_PREVIEW_PER_MIN":   "240",
		"RATE_LIMIT_SESSION_CREATE_PER_MIN": "60",
		"RATE_LIMIT_COMPLETION_PER_MIN":     "40",
		"RATE_LIMIT_COMPLETION_BURST":       "10",
		"RATE_LIMIT_GENERAL_PER_MIN":        "600",
		"MAX_GLOBAL_SESSIONS":               "2500",
		"MAX_GLOBAL_WS_CONNS":               "10000",
	}

	cfg, err := LoadFromLookup(mapLookup(env))
	if err != nil {
		t.Fatalf("LoadFromLookup(overrides) error = %v", err)
	}

	if cfg.Port != 9090 || cfg.ListenAddr() != ":9090" {
		t.Errorf("Port/ListenAddr = %d/%q, want 9090/:9090", cfg.Port, cfg.ListenAddr())
	}
	if cfg.PublicBaseURL != "http://localhost:9090" {
		t.Errorf("PublicBaseURL = %q, want http://localhost:9090", cfg.PublicBaseURL)
	}
	if !slices.Equal(cfg.AllowedOrigins, []string{"https://app.example.com", "http://127.0.0.1:3000"}) {
		t.Errorf("AllowedOrigins = %v", cfg.AllowedOrigins)
	}
	if cfg.AdminToken != "super-secret-token" {
		t.Errorf("AdminToken = %q", cfg.AdminToken)
	}
	if cfg.LogSlogLevel() != slog.LevelWarn {
		t.Errorf("LogSlogLevel() = %v, want LevelWarn", cfg.LogSlogLevel())
	}
	if cfg.MissionSeed == nil || *cfg.MissionSeed != 0 {
		t.Fatalf("MissionSeed = %v, want *0 (MISSION_SEED precedence over RANDOM_SEED)", cfg.MissionSeed)
	}
	if cfg.CatalogPath != "/etc/quickseek/catalog.json" {
		t.Errorf("CatalogPath = %q", cfg.CatalogPath)
	}
	if cfg.FinishedTTL != 20*time.Minute || cfg.LobbyIdleTTL != 45*time.Minute || cfg.AbandonedTTL != 8*time.Minute {
		t.Errorf("TTL overrides mismatch: %+v", cfg)
	}
	if cfg.LobbyDisconnectGrace != 90*time.Second || cfg.HostGrace != 45*time.Second || cfg.CleanupInterval != 15*time.Second || cfg.ShutdownTimeout != 12*time.Second {
		t.Errorf("Grace/cleanup overrides mismatch: %+v", cfg)
	}
	if cfg.LobbyHostGrace != 2*time.Minute {
		t.Errorf("LobbyHostGrace = %v, want 2m", cfg.LobbyHostGrace)
	}
	if cfg.WSPingInterval != 20*time.Second || cfg.WSPongTimeout != 11*time.Second || cfg.WSWriteTimeout != 6*time.Second || cfg.WSSendQueueSize != 128 {
		t.Errorf("WS overrides mismatch: %+v", cfg)
	}
	if cfg.MinCompletionDelay != 0 || cfg.ActorCommandTimeout != 3*time.Second {
		t.Errorf("Actor timing overrides mismatch: %+v", cfg)
	}
	if !cfg.RateLimitDisabled || cfg.MaxWSConnsPerIP != 200 || cfg.RateLimitJoinPreviewPerMin != 240 ||
		cfg.RateLimitSessionCreatePerMin != 60 || cfg.RateLimitCompletionPerMin != 40 ||
		cfg.RateLimitCompletionBurst != 10 || cfg.RateLimitGeneralPerMin != 600 ||
		cfg.MaxGlobalSessions != 2500 || cfg.MaxGlobalWSConns != 10000 {
		t.Errorf("Rate limit / global cap overrides mismatch: %+v", cfg)
	}

	// RANDOM_SEED fallback when MISSION_SEED is unset.
	cfg2, err := LoadFromLookup(mapLookup(map[string]string{"RANDOM_SEED": "12345"}))
	if err != nil {
		t.Fatalf("RANDOM_SEED fallback error = %v", err)
	}
	if cfg2.MissionSeed == nil || *cfg2.MissionSeed != 12345 {
		t.Fatalf("RANDOM_SEED fallback got %v, want 12345", cfg2.MissionSeed)
	}
}

func TestLoadInvalidValues(t *testing.T) {
	t.Parallel()

	cases := []struct {
		name string
		env  map[string]string
	}{
		{"port_zero", map[string]string{"PORT": "0"}},
		{"port_too_high", map[string]string{"PORT": "70000"}},
		{"port_non_int", map[string]string{"PORT": "abc"}},
		{"url_invalid", map[string]string{"PUBLIC_BASE_URL": "not-a-url"}},
		{"url_ftp", map[string]string{"PUBLIC_BASE_URL": "ftp://example.com"}},
		{"url_missing_host", map[string]string{"PUBLIC_BASE_URL": "https:///path"}},
		{"url_parse_err_missing_scheme", map[string]string{"PUBLIC_BASE_URL": "://bad"}},
		{"url_parse_err_namedport", map[string]string{"PUBLIC_BASE_URL": "http://[::1]:namedport"}},
		{"url_parse_err_bad_escape", map[string]string{"PUBLIC_BASE_URL": "http://example.com/%zz"}},
		{"url_with_query", map[string]string{"PUBLIC_BASE_URL": "https://quickseek.fly.dev?foo=bar"}},
		{"url_with_fragment", map[string]string{"PUBLIC_BASE_URL": "https://quickseek.fly.dev#frag"}},
		{"url_with_userinfo", map[string]string{"PUBLIC_BASE_URL": "https://user:pass@quickseek.fly.dev"}},
		{"origins_empty_tokens", map[string]string{"ALLOWED_ORIGINS": ",,,"}},
		{"origins_bad_pattern", map[string]string{"ALLOWED_ORIGINS": "http://[bad"}},
		{"origins_internal_space", map[string]string{"ALLOWED_ORIGINS": "http://local host"}},
		{"log_level_trace", map[string]string{"LOG_LEVEL": "trace"}},
		{"mission_seed_negative", map[string]string{"MISSION_SEED": "-1"}},
		{"random_seed_invalid", map[string]string{"RANDOM_SEED": "xyz"}},
		{"finished_ttl_zero", map[string]string{"FINISHED_TTL": "0s"}},
		{"host_grace_negative", map[string]string{"HOST_GRACE": "-5s"}},
		{"host_grace_bad", map[string]string{"HOST_GRACE": "bad"}},
		{"min_completion_delay_neg", map[string]string{"MIN_COMPLETION_DELAY": "-1ms"}},
		{"rate_limit_disabled_bad", map[string]string{"RATE_LIMIT_DISABLED": "maybe"}},
		{"max_ws_conns_zero", map[string]string{"MAX_WS_CONNS_PER_IP": "0"}},
		{"max_global_sessions_neg", map[string]string{"MAX_GLOBAL_SESSIONS": "-1"}},
		{"ws_queue_zero", map[string]string{"WS_SEND_QUEUE_SIZE": "0"}},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()
			if _, err := LoadFromLookup(mapLookup(tc.env)); err == nil {
				t.Fatalf("expected error for %s (%v), got nil", tc.name, tc.env)
			}
		})
	}

	if _, err := LoadFromLookup(nil); err == nil {
		t.Fatal("expected error for nil lookup function")
	}
}

func TestConfigHelpersAndRedaction(t *testing.T) {
	t.Parallel()

	def := Default()
	if def.AllowAllOrigins() {
		t.Fatal("Default().AllowAllOrigins() = true, want false")
	}
	if def.ListenAddr() != ":8080" {
		t.Fatalf("Default().ListenAddr() = %q, want :8080", def.ListenAddr())
	}

	// Ensure Default() returns an independent slice.
	def.AllowedOrigins[0] = "mutated"
	if Default().AllowedOrigins[0] == "mutated" {
		t.Fatal("mutating Default().AllowedOrigins affected subsequent Default() call")
	}

	cfg, err := LoadFromLookup(mapLookup(map[string]string{
		"ALLOWED_ORIGINS": "https://a.example, *",
		"ADMIN_TOKEN":     "my-top-secret-admin-key",
		"LOG_LEVEL":       "debug",
	}))
	if err != nil {
		t.Fatalf("LoadFromLookup error = %v", err)
	}
	if !cfg.AllowAllOrigins() {
		t.Fatal("AllowAllOrigins() = false, want true when * is present")
	}
	if cfg.LogSlogLevel() != slog.LevelDebug {
		t.Fatalf("LogSlogLevel() = %v, want debug", cfg.LogSlogLevel())
	}

	var buf bytes.Buffer
	logger := slog.New(slog.NewJSONHandler(&buf, nil))
	logger.Info("config loaded", "config", cfg)
	logged := buf.String()
	if strings.Contains(logged, "my-top-secret-admin-key") {
		t.Fatalf("logged output exposed AdminToken: %s", logged)
	}
	if !strings.Contains(logged, "[REDACTED]") {
		t.Fatalf("logged output did not contain [REDACTED]: %s", logged)
	}
}

func TestLoadFromProcessEnv(t *testing.T) {
	t.Setenv("PORT", "7777")
	t.Setenv("LOG_LEVEL", "error")

	cfg, err := Load()
	if err != nil {
		t.Fatalf("Load() error = %v", err)
	}
	if cfg.Port != 7777 {
		t.Errorf("Port = %d, want 7777", cfg.Port)
	}
	if cfg.LogSlogLevel() != slog.LevelError {
		t.Errorf("LogSlogLevel() = %v, want LevelError", cfg.LogSlogLevel())
	}
}
