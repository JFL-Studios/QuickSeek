package game

import (
	"context"
	"errors"
	"slices"
	"sync"
	"sync/atomic"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/auth"
	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

// ManagerConfig configures lifecycle TTLs, grace windows, capacity, and event serialization.
type ManagerConfig struct {
	FinishedTTL          time.Duration
	LobbyIdleTTL         time.Duration
	AbandonedTTL         time.Duration
	LobbyDisconnectGrace time.Duration
	HostGrace            time.Duration
	LobbyHostGrace       time.Duration
	MinCompletionDelay   time.Duration
	ActorCommandTimeout  time.Duration
	MaxGlobalSessions    int
	MissionSeed          *uint64
	PrepareEvent         EventPreparer
}

// DefaultManagerConfig returns production defaults aligned with config.Default().
func DefaultManagerConfig() ManagerConfig {
	return ManagerConfig{
		FinishedTTL:          10 * time.Minute,
		LobbyIdleTTL:         30 * time.Minute,
		AbandonedTTL:         5 * time.Minute,
		LobbyDisconnectGrace: 10 * time.Minute,
		HostGrace:            30 * time.Second,
		LobbyHostGrace:       3 * time.Minute,
		MinCompletionDelay:   1 * time.Second,
		ActorCommandTimeout:  2 * time.Second,
		MaxGlobalSessions:    1000,
	}
}

// ManagerStats holds live session and WebSocket connection counters.
type ManagerStats struct {
	ActiveSessions    int `json:"sessions"`
	ActiveConnections int `json:"connections"`
}

// Manager maintains the registry of active game Sessions and drives lifecycle sweeps.
type Manager struct {
	clk     clock.Clock
	cat     *mission.Catalog
	gen     *mission.Generator
	cfg     ManagerConfig
	prepare EventPreparer

	mu           sync.RWMutex
	sessions     map[string]*Session
	shuttingDown bool

	activeConns atomic.Int64
	wg          sync.WaitGroup
}

// NewManager creates a Manager using clk, cat, and normalized cfg.
func NewManager(clk clock.Clock, cat *mission.Catalog, cfg ManagerConfig) *Manager {
	if clk == nil {
		clk = clock.Real{}
	}
	if cat == nil {
		panic("game: catalog must not be nil")
	}

	def := DefaultManagerConfig()
	if cfg.FinishedTTL <= 0 {
		cfg.FinishedTTL = def.FinishedTTL
	}
	if cfg.LobbyIdleTTL <= 0 {
		cfg.LobbyIdleTTL = def.LobbyIdleTTL
	}
	if cfg.AbandonedTTL <= 0 {
		cfg.AbandonedTTL = def.AbandonedTTL
	}
	if cfg.LobbyDisconnectGrace <= 0 {
		cfg.LobbyDisconnectGrace = def.LobbyDisconnectGrace
	}
	if cfg.HostGrace <= 0 {
		cfg.HostGrace = def.HostGrace
	}
	if cfg.LobbyHostGrace <= 0 {
		cfg.LobbyHostGrace = def.LobbyHostGrace
	}
	if cfg.MinCompletionDelay < 0 {
		cfg.MinCompletionDelay = 0
	}
	if cfg.ActorCommandTimeout <= 0 {
		cfg.ActorCommandTimeout = def.ActorCommandTimeout
	}
	if cfg.MaxGlobalSessions <= 0 {
		cfg.MaxGlobalSessions = def.MaxGlobalSessions
	}

	prepare := cfg.PrepareEvent
	if prepare == nil {
		prepare = defaultEventPreparer
	}

	var gen *mission.Generator
	if cfg.MissionSeed != nil {
		gen = mission.NewGenerator(cat, *cfg.MissionSeed)
	} else {
		var err error
		gen, err = mission.NewRandomGenerator(cat)
		if err != nil {
			gen = mission.NewGenerator(cat, uint64(clk.Now().UnixNano()))
		}
	}

	return &Manager{
		clk:      clk,
		cat:      cat,
		gen:      gen,
		cfg:      cfg,
		prepare:  prepare,
		sessions: make(map[string]*Session),
	}
}

// CreateSession validates hostNickname and optional initial settings patch,
// registers a new Session with a unique 6-character code, and starts its actor goroutine.
func (m *Manager) CreateSession(ctx context.Context, hostNickname string, patch *SettingsPatch) (*Session, CreateSessionResult, error) {
	if ctx != nil && ctx.Err() != nil {
		return nil, CreateSessionResult{}, ErrTimeout
	}

	trimmedNick, err := ValidateNickname(hostNickname)
	if err != nil {
		return nil, CreateSessionResult{}, err
	}

	settings := DefaultSettings()
	if patch != nil {
		settings, err = ApplyPatch(settings, *patch, 1, m.cat)
		if err != nil {
			return nil, CreateSessionResult{}, err
		}
	}

	hostID, err := auth.NewPlayerID()
	if err != nil {
		return nil, CreateSessionResult{}, err
	}
	rawToken, tokenHash, err := auth.NewPlayerToken()
	if err != nil {
		return nil, CreateSessionResult{}, err
	}

	now := m.clk.Now()

	m.mu.Lock()
	if m.shuttingDown {
		m.mu.Unlock()
		return nil, CreateSessionResult{}, ErrServerFull
	}
	if len(m.sessions) >= m.cfg.MaxGlobalSessions {
		m.mu.Unlock()
		return nil, CreateSessionResult{}, ErrServerFull
	}

	var code string
	for i := 0; i < 32; i++ {
		cand, genErr := auth.NewSessionCode()
		if genErr != nil {
			m.mu.Unlock()
			return nil, CreateSessionResult{}, genErr
		}
		if _, exists := m.sessions[cand]; !exists {
			code = cand
			break
		}
	}
	if code == "" {
		m.mu.Unlock()
		return nil, CreateSessionResult{}, ErrServerFull
	}

	sess := newSession(m, code, hostID, trimmedNick, tokenHash, settings, now)
	snap := sess.buildSnapshotLocked(now)
	snap.SelfPlayerID = hostID

	m.sessions[code] = sess
	m.wg.Add(1)
	m.mu.Unlock()

	go sess.run(&m.wg)

	return sess, CreateSessionResult{
		Session:     snap,
		PlayerID:    hostID,
		PlayerToken: rawToken,
	}, nil
}

// GetSession normalizes code and returns the active Session or ErrSessionNotFound.
func (m *Manager) GetSession(code string) (*Session, error) {
	norm := auth.NormalizeSessionCode(code)
	if !auth.IsValidSessionCode(norm) {
		return nil, ErrSessionNotFound
	}
	m.mu.RLock()
	s := m.sessions[norm]
	m.mu.RUnlock()
	if s == nil {
		return nil, ErrSessionNotFound
	}
	return s, nil
}

// Join joins an existing session by code and nickname.
func (m *Manager) Join(ctx context.Context, code, nickname string) (*Session, JoinResult, error) {
	s, err := m.GetSession(code)
	if err != nil {
		return nil, JoinResult{}, err
	}
	res, err := s.Join(ctx, nickname)
	if err != nil {
		return nil, JoinResult{}, err
	}
	return s, res, nil
}

// Preview returns the public SessionPreview for code.
func (m *Manager) Preview(ctx context.Context, code string) (SessionPreview, error) {
	s, err := m.GetSession(code)
	if err != nil {
		return SessionPreview{}, err
	}
	return s.Preview(ctx)
}

// Tick evaluates grace deadlines and TTL expirations across all registered sessions.
// Manager.mu is never held while communicating with Session actors.
func (m *Manager) Tick(now time.Time) {
	sessions := m.snapshotSessions()
	for _, s := range sessions {
		s.tick(now)
	}
}

// Shutdown stops accepting new sessions, sends server_shutdown and closes all subscribers
// with WS 1012 across all sessions, and waits until all actors exit or ctx expires.
func (m *Manager) Shutdown(ctx context.Context) error {
	m.mu.Lock()
	m.shuttingDown = true
	sessions := m.snapshotSessionsLocked()
	m.mu.Unlock()

	for _, s := range sessions {
		s.shutdown()
	}

	done := make(chan struct{})
	go func() {
		m.wg.Wait()
		close(done)
	}()

	var ctxDone <-chan struct{}
	if ctx != nil {
		ctxDone = ctx.Done()
	}

	select {
	case <-done:
		return nil
	case <-ctxDone:
		return ctx.Err()
	}
}

// Stats returns the current number of registered sessions and attached WebSocket connections.
func (m *Manager) Stats() ManagerStats {
	m.mu.RLock()
	n := len(m.sessions)
	m.mu.RUnlock()
	conns := int(m.activeConns.Load())
	if conns < 0 {
		conns = 0
	}
	return ManagerStats{
		ActiveSessions:    n,
		ActiveConnections: conns,
	}
}

// DebugSnapshot returns non-secret diagnostics for all active sessions sorted by code.
func (m *Manager) DebugSnapshot(ctx context.Context) ([]DebugSessionInfo, error) {
	sessions := m.snapshotSessions()
	out := make([]DebugSessionInfo, 0, len(sessions))
	for _, s := range sessions {
		info, err := s.DebugInfo(ctx)
		if err != nil {
			if errors.Is(err, ErrSessionNotFound) {
				continue
			}
			return nil, err
		}
		out = append(out, info)
	}
	slices.SortFunc(out, func(a, b DebugSessionInfo) int {
		if a.Code < b.Code {
			return -1
		}
		if a.Code > b.Code {
			return 1
		}
		return 0
	})
	return out, nil
}

func (m *Manager) snapshotSessions() []*Session {
	m.mu.RLock()
	defer m.mu.RUnlock()
	return m.snapshotSessionsLocked()
}

func (m *Manager) snapshotSessionsLocked() []*Session {
	out := make([]*Session, 0, len(m.sessions))
	for _, s := range m.sessions {
		out = append(out, s)
	}
	return out
}

func (m *Manager) removeSession(code string, target *Session) {
	m.mu.Lock()
	if m.sessions[code] == target {
		delete(m.sessions, code)
	}
	m.mu.Unlock()
}
