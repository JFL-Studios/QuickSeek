package config

import (
	"fmt"
	"log/slog"
	"net/url"
	"os"
	"path"
	"strconv"
	"strings"
	"time"
)

// Config holds validated runtime configuration for the QuickSeek backend.
type Config struct {
	// Server / HTTP / Logging / Seed
	Port            int
	PublicBaseURL   string
	AllowedOrigins  []string
	AdminToken      string
	LogLevel        string
	MissionSeed     *uint64 // MISSION_SEED (primary) or RANDOM_SEED (fallback); nil => random
	CatalogPath     string
	ShutdownTimeout time.Duration

	// Lifecycle TTLs & Grace Periods
	FinishedTTL          time.Duration
	LobbyIdleTTL         time.Duration
	AbandonedTTL         time.Duration
	LobbyDisconnectGrace time.Duration
	HostGrace            time.Duration
	LobbyHostGrace       time.Duration
	CleanupInterval      time.Duration

	// WebSocket & Actor Timing
	WSPingInterval      time.Duration
	WSPongTimeout       time.Duration
	WSWriteTimeout      time.Duration
	WSSendQueueSize     int
	MinCompletionDelay  time.Duration
	ActorCommandTimeout time.Duration

	// Rate Limiting & Global Capacity Caps
	RateLimitDisabled            bool
	MaxWSConnsPerIP              int
	RateLimitJoinPreviewPerMin   int
	RateLimitSessionCreatePerMin int
	RateLimitCompletionPerMin    int
	RateLimitCompletionBurst     int
	RateLimitGeneralPerMin       int
	MaxGlobalSessions            int
	MaxGlobalWSConns             int
}

// Default returns a Config populated with local-friendly defaults matching R1-R5.
func Default() Config {
	return Config{
		Port:          8080,
		PublicBaseURL: "https://quickseek.fly.dev",
		AllowedOrigins: []string{
			"http://localhost",
			"http://localhost:*",
			"http://127.0.0.1",
			"http://127.0.0.1:*",
		},
		AdminToken:      "",
		LogLevel:        "info",
		MissionSeed:     nil,
		CatalogPath:     "",
		ShutdownTimeout: 10 * time.Second,

		FinishedTTL:          10 * time.Minute,
		LobbyIdleTTL:         30 * time.Minute,
		AbandonedTTL:         5 * time.Minute,
		LobbyDisconnectGrace: 10 * time.Minute,
		HostGrace:            30 * time.Second,
		LobbyHostGrace:       3 * time.Minute,
		CleanupInterval:      30 * time.Second,

		WSPingInterval:      15 * time.Second,
		WSPongTimeout:       10 * time.Second,
		WSWriteTimeout:      5 * time.Second,
		WSSendQueueSize:     64,
		MinCompletionDelay:  1 * time.Second,
		ActorCommandTimeout: 2 * time.Second,

		RateLimitDisabled:            false,
		MaxWSConnsPerIP:              100,
		RateLimitJoinPreviewPerMin:   120,
		RateLimitSessionCreatePerMin: 30,
		RateLimitCompletionPerMin:    30,
		RateLimitCompletionBurst:     5,
		RateLimitGeneralPerMin:       300,
		MaxGlobalSessions:            1000,
		MaxGlobalWSConns:             5000,
	}
}

// Load reads and validates Config from the process environment.
func Load() (Config, error) {
	return LoadFromLookup(os.LookupEnv)
}

// LoadFromLookup reads and validates Config using the provided env lookup function.
func LoadFromLookup(lookup func(string) (string, bool)) (Config, error) {
	if lookup == nil {
		return Config{}, fmt.Errorf("config: lookup function must not be nil")
	}
	cfg := Default()

	if v, ok := lookupTrimmed(lookup, "PORT"); ok {
		n, err := strconv.Atoi(v)
		if err != nil || n < 1 || n > 65535 {
			return Config{}, fmt.Errorf("config: PORT must be an integer in [1, 65535], got %q", v)
		}
		cfg.Port = n
	}

	if v, ok := lookupTrimmed(lookup, "PUBLIC_BASE_URL"); ok {
		u, err := url.Parse(v)
		if err != nil || u == nil {
			return Config{}, fmt.Errorf("config: PUBLIC_BASE_URL must be a valid http/https URL with host, got %q", v)
		}
		scheme := strings.ToLower(u.Scheme)
		if (scheme != "http" && scheme != "https") || u.Host == "" {
			return Config{}, fmt.Errorf("config: PUBLIC_BASE_URL must be a valid http/https URL with host, got %q", v)
		}
		if u.RawQuery != "" || u.ForceQuery || u.Fragment != "" || u.User != nil || strings.ContainsAny(v, "?#") {
			return Config{}, fmt.Errorf("config: PUBLIC_BASE_URL must not contain userinfo, query, or fragment, got %q", v)
		}
		cfg.PublicBaseURL = strings.TrimRight(v, "/")
	}

	if v, ok := lookupTrimmed(lookup, "ALLOWED_ORIGINS"); ok {
		parts := strings.Split(v, ",")
		origins := make([]string, 0, len(parts))
		for _, part := range parts {
			token := strings.TrimSpace(part)
			if token == "" {
				continue
			}
			if strings.ContainsAny(token, " \t\r\n") {
				return Config{}, fmt.Errorf("config: ALLOWED_ORIGINS entry %q must not contain whitespace", token)
			}
			if _, err := path.Match(token, ""); err != nil {
				return Config{}, fmt.Errorf("config: ALLOWED_ORIGINS invalid pattern %q: %w", token, err)
			}
			origins = append(origins, token)
		}
		if len(origins) == 0 {
			return Config{}, fmt.Errorf("config: ALLOWED_ORIGINS yielded no valid origin patterns")
		}
		cfg.AllowedOrigins = origins
	}

	if v, ok := lookupTrimmed(lookup, "ADMIN_TOKEN"); ok {
		cfg.AdminToken = v
	}

	if v, ok := lookupTrimmed(lookup, "LOG_LEVEL"); ok {
		lvl := strings.ToLower(v)
		switch lvl {
		case "debug", "info", "warn", "warning", "error":
			cfg.LogLevel = lvl
		default:
			return Config{}, fmt.Errorf("config: LOG_LEVEL must be debug, info, warn, warning, or error, got %q", v)
		}
	}

	if v, ok := lookupTrimmed(lookup, "MISSION_SEED"); ok {
		seed, err := strconv.ParseUint(v, 10, 64)
		if err != nil {
			return Config{}, fmt.Errorf("config: MISSION_SEED must be an unsigned 64-bit integer, got %q", v)
		}
		cfg.MissionSeed = &seed
	} else if v, ok := lookupTrimmed(lookup, "RANDOM_SEED"); ok {
		seed, err := strconv.ParseUint(v, 10, 64)
		if err != nil {
			return Config{}, fmt.Errorf("config: RANDOM_SEED must be an unsigned 64-bit integer, got %q", v)
		}
		cfg.MissionSeed = &seed
	}

	if v, ok := lookupTrimmed(lookup, "CATALOG_PATH"); ok {
		cfg.CatalogPath = v
	}

	durationPositive := []struct {
		key string
		dst *time.Duration
	}{
		{"FINISHED_TTL", &cfg.FinishedTTL},
		{"LOBBY_IDLE_TTL", &cfg.LobbyIdleTTL},
		{"ABANDONED_TTL", &cfg.AbandonedTTL},
		{"LOBBY_DISCONNECT_GRACE", &cfg.LobbyDisconnectGrace},
		{"HOST_GRACE", &cfg.HostGrace},
		{"LOBBY_HOST_GRACE", &cfg.LobbyHostGrace},
		{"CLEANUP_INTERVAL", &cfg.CleanupInterval},
		{"SHUTDOWN_TIMEOUT", &cfg.ShutdownTimeout},
		{"WS_PING_INTERVAL", &cfg.WSPingInterval},
		{"WS_PONG_TIMEOUT", &cfg.WSPongTimeout},
		{"WS_WRITE_TIMEOUT", &cfg.WSWriteTimeout},
		{"ACTOR_COMMAND_TIMEOUT", &cfg.ActorCommandTimeout},
	}
	for _, spec := range durationPositive {
		if v, ok := lookupTrimmed(lookup, spec.key); ok {
			d, err := time.ParseDuration(v)
			if err != nil || d <= 0 {
				return Config{}, fmt.Errorf("config: %s must be a positive duration, got %q", spec.key, v)
			}
			*spec.dst = d
		}
	}

	if v, ok := lookupTrimmed(lookup, "MIN_COMPLETION_DELAY"); ok {
		d, err := time.ParseDuration(v)
		if err != nil || d < 0 {
			return Config{}, fmt.Errorf("config: MIN_COMPLETION_DELAY must be a non-negative duration, got %q", v)
		}
		cfg.MinCompletionDelay = d
	}

	if v, ok := lookupTrimmed(lookup, "RATE_LIMIT_DISABLED"); ok {
		b, err := strconv.ParseBool(v)
		if err != nil {
			return Config{}, fmt.Errorf("config: RATE_LIMIT_DISABLED must be a boolean, got %q", v)
		}
		cfg.RateLimitDisabled = b
	}

	intPositive := []struct {
		key string
		dst *int
	}{
		{"WS_SEND_QUEUE_SIZE", &cfg.WSSendQueueSize},
		{"MAX_WS_CONNS_PER_IP", &cfg.MaxWSConnsPerIP},
		{"RATE_LIMIT_JOIN_PREVIEW_PER_MIN", &cfg.RateLimitJoinPreviewPerMin},
		{"RATE_LIMIT_SESSION_CREATE_PER_MIN", &cfg.RateLimitSessionCreatePerMin},
		{"RATE_LIMIT_COMPLETION_PER_MIN", &cfg.RateLimitCompletionPerMin},
		{"RATE_LIMIT_COMPLETION_BURST", &cfg.RateLimitCompletionBurst},
		{"RATE_LIMIT_GENERAL_PER_MIN", &cfg.RateLimitGeneralPerMin},
		{"MAX_GLOBAL_SESSIONS", &cfg.MaxGlobalSessions},
		{"MAX_GLOBAL_WS_CONNS", &cfg.MaxGlobalWSConns},
	}
	for _, spec := range intPositive {
		if v, ok := lookupTrimmed(lookup, spec.key); ok {
			n, err := strconv.Atoi(v)
			if err != nil || n <= 0 {
				return Config{}, fmt.Errorf("config: %s must be a positive integer, got %q", spec.key, v)
			}
			*spec.dst = n
		}
	}

	return cfg, nil
}

func lookupTrimmed(lookup func(string) (string, bool), key string) (string, bool) {
	raw, ok := lookup(key)
	if !ok {
		return "", false
	}
	trimmed := strings.TrimSpace(raw)
	if trimmed == "" {
		return "", false
	}
	return trimmed, true
}

// ListenAddr returns the HTTP listen address formatted as ":<port>".
func (c Config) ListenAddr() string {
	return fmt.Sprintf(":%d", c.Port)
}

// LogSlogLevel converts LogLevel into the corresponding slog.Level.
func (c Config) LogSlogLevel() slog.Level {
	switch strings.ToLower(strings.TrimSpace(c.LogLevel)) {
	case "debug":
		return slog.LevelDebug
	case "warn", "warning":
		return slog.LevelWarn
	case "error":
		return slog.LevelError
	default:
		return slog.LevelInfo
	}
}

// AllowAllOrigins reports whether AllowedOrigins contains the wildcard "*".
func (c Config) AllowAllOrigins() bool {
	for _, origin := range c.AllowedOrigins {
		if origin == "*" {
			return true
		}
	}
	return false
}

// LogValue implements slog.LogValuer and redacts AdminToken if set.
func (c Config) LogValue() slog.Value {
	adminToken := ""
	if c.AdminToken != "" {
		adminToken = "[REDACTED]"
	}
	return slog.GroupValue(
		slog.Int("port", c.Port),
		slog.String("publicBaseURL", c.PublicBaseURL),
		slog.Any("allowedOrigins", c.AllowedOrigins),
		slog.String("adminToken", adminToken),
		slog.String("logLevel", c.LogLevel),
		slog.String("catalogPath", c.CatalogPath),
		slog.Duration("shutdownTimeout", c.ShutdownTimeout),
		slog.Duration("finishedTTL", c.FinishedTTL),
		slog.Duration("lobbyIdleTTL", c.LobbyIdleTTL),
		slog.Duration("abandonedTTL", c.AbandonedTTL),
		slog.Duration("lobbyDisconnectGrace", c.LobbyDisconnectGrace),
		slog.Duration("hostGrace", c.HostGrace),
		slog.Duration("lobbyHostGrace", c.LobbyHostGrace),
		slog.Duration("cleanupInterval", c.CleanupInterval),
		slog.Bool("rateLimitDisabled", c.RateLimitDisabled),
		slog.Int("maxWSConnsPerIP", c.MaxWSConnsPerIP),
		slog.Int("rateLimitJoinPreviewPerMin", c.RateLimitJoinPreviewPerMin),
		slog.Int("maxGlobalSessions", c.MaxGlobalSessions),
		slog.Int("maxGlobalWSConns", c.MaxGlobalWSConns),
	)
}
