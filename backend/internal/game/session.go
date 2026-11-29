package game

import (
	"context"
	"fmt"
	"log/slog"
	"math"
	"runtime/debug"
	"strings"
	"sync"
	"time"

	"github.com/jayson-poirier/QuickSeek/backend/internal/auth"
	"github.com/jayson-poirier/QuickSeek/backend/internal/clock"
	"github.com/jayson-poirier/QuickSeek/backend/internal/mission"
)

const sessionCmdBuffer = 64

// Session is a single-goroutine actor owning all mutable state for one game session.
type Session struct {
	mgr       *Manager
	code      string
	clk       clock.Clock
	cat       *mission.Catalog
	gen       *mission.Generator
	cfg       ManagerConfig
	prepare   EventPreparer
	createdAt time.Time

	cmds         chan actorCmd
	shutdownCh   chan struct{}
	shutdownOnce sync.Once
	done         chan struct{}

	// Mutable state owned exclusively by the Session.run goroutine:
	state              SessionState
	hostID             string
	settings           Settings
	players            map[string]*Player
	playerOrder        []string
	subscribers        map[string]Subscriber
	round              *Round
	roundCompletions   map[string]Completion
	history            []Round
	usedTargets        map[string]bool
	seq                uint64
	lastActivityAt     time.Time
	finishedAt         *time.Time
	nextTransitionAt   *time.Time
	countdownStartsAt  *time.Time
	gameEndReason      GameEndReason
	hostDisconnectedAt *time.Time
	abandonedSince     *time.Time

	phaseTimer clock.Timer
	phaseID    uint64
	graceTimer clock.Timer
	graceSeq   uint64
}

func newSession(
	mgr *Manager,
	code string,
	hostID string,
	hostNickname string,
	hostTokenHash [32]byte,
	settings Settings,
	now time.Time,
) *Session {
	host := &Player{
		ID:        hostID,
		Nickname:  hostNickname,
		TokenHash: hostTokenHash,
		Status:    PlayerStatusActive,
		Connected: false,
		JoinedAt:  now,
	}
	return &Session{
		mgr:            mgr,
		code:           code,
		clk:            mgr.clk,
		cat:            mgr.cat,
		gen:            mgr.gen,
		cfg:            mgr.cfg,
		prepare:        mgr.prepare,
		createdAt:      now,
		cmds:           make(chan actorCmd, sessionCmdBuffer),
		shutdownCh:     make(chan struct{}),
		done:           make(chan struct{}),
		state:          StateLobby,
		hostID:         hostID,
		settings:       settings.Clone(),
		players:        map[string]*Player{hostID: host},
		playerOrder:    []string{hostID},
		subscribers:    make(map[string]Subscriber),
		usedTargets:    make(map[string]bool),
		lastActivityAt: now,
	}
}

// Code returns the immutable 6-character session code.
func (s *Session) Code() string {
	return s.code
}

func (s *Session) run(wg *sync.WaitGroup) {
	defer wg.Done()
	defer close(s.done)
	defer func() {
		if r := recover(); r != nil {
			slog.Error("game: session actor panic", "session", s.code, "panic", fmt.Sprint(r), "stack", string(debug.Stack()))
			s.closeSessionLocked(s.clk.Now(), CloseReasonServerShutdown)
		}
	}()

	for {
		select {
		case <-s.shutdownCh:
			s.shutdownLocked()
			return
		default:
		}

		select {
		case <-s.shutdownCh:
			s.shutdownLocked()
			return
		case cmd := <-s.cmds:
			s.handleCmd(cmd)
			if s.state == StateClosed {
				return
			}
		}
	}
}

func (s *Session) handleCmd(cmd actorCmd) {
	switch c := cmd.(type) {
	case cmdJoin:
		res, err := s.joinLocked(c.nickname)
		c.reply <- joinReply{res: res, err: err}
	case cmdLeave:
		c.reply <- s.leaveLocked(c.token)
	case cmdKick:
		c.reply <- s.kickLocked(c.token, c.targetID)
	case cmdPatchSettings:
		st, err := s.patchSettingsLocked(c.token, c.patch)
		c.reply <- settingsReply{settings: st, err: err}
	case cmdStart:
		c.reply <- s.startLocked(c.token)
	case cmdSkip:
		c.reply <- s.skipLocked(c.token)
	case cmdEnd:
		c.reply <- s.endLocked(c.token)
	case cmdRestart:
		c.reply <- s.restartLocked(c.token)
	case cmdComplete:
		res, err := s.completeLocked(c.cmd)
		c.reply <- completeReply{res: res, err: err}
	case cmdSnapshot:
		snap, err := s.snapshotForTokenLocked(c.token)
		c.reply <- snapshotReply{snap: snap, err: err}
	case cmdPreview:
		prev, err := s.previewLocked()
		c.reply <- previewReply{preview: prev, err: err}
	case cmdScoreboard:
		entries, err := s.scoreboardForTokenLocked(c.token)
		c.reply <- scoreboardReply{entries: entries, err: err}
	case cmdAuthenticate:
		view, err := s.authenticateLocked(c.token)
		c.reply <- authReply{player: view, err: err}
	case cmdAttach:
		pid, err := s.attachLocked(c.token, c.sub)
		c.reply <- attachReply{playerID: pid, err: err}
	case cmdDetach:
		s.detachLocked(c.playerID, c.sub)
		close(c.done)
	case cmdDebugInfo:
		c.reply <- s.debugInfoLocked()
	case cmdPhaseTimeout:
		if c.phaseID == s.phaseID {
			s.onPhaseTimeoutLocked()
		}
		close(c.done)
	case cmdGraceCheck:
		if c.seq == s.graceSeq {
			s.processGraceDeadlinesLocked(s.clk.Now())
		}
		close(c.done)
	case cmdTick:
		s.tickLocked(c.now)
		close(c.done)
	}
}

// --- Public Actor Methods ---

// Join adds a new player to the session.
func (s *Session) Join(ctx context.Context, nickname string) (JoinResult, error) {
	trimmed, err := ValidateNickname(nickname)
	if err != nil {
		return JoinResult{}, err
	}
	reply := make(chan joinReply, 1)
	if err := s.sendCmd(ctx, cmdJoin{nickname: trimmed, reply: reply}); err != nil {
		return JoinResult{}, err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return JoinResult{}, err
	}
	return res.res, res.err
}

// Leave removes the authenticated player from the session.
func (s *Session) Leave(ctx context.Context, rawToken string) error {
	reply := make(chan error, 1)
	if err := s.sendCmd(ctx, cmdLeave{token: rawToken, reply: reply}); err != nil {
		return err
	}
	err, waitErr := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if waitErr != nil {
		return waitErr
	}
	return err
}

// Kick removes targetPlayerID when requested by the host.
func (s *Session) Kick(ctx context.Context, hostToken, targetPlayerID string) error {
	reply := make(chan error, 1)
	if err := s.sendCmd(ctx, cmdKick{token: hostToken, targetID: targetPlayerID, reply: reply}); err != nil {
		return err
	}
	err, waitErr := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if waitErr != nil {
		return waitErr
	}
	return err
}

// PatchSettings updates session settings atomically in lobby state when requested by the host.
func (s *Session) PatchSettings(ctx context.Context, hostToken string, patch SettingsPatch) (Settings, error) {
	reply := make(chan settingsReply, 1)
	if err := s.sendCmd(ctx, cmdPatchSettings{token: hostToken, patch: patch, reply: reply}); err != nil {
		return Settings{}, err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return Settings{}, err
	}
	return res.settings, res.err
}

// Start transitions the session from lobby to countdown (or round_active if countdownSec == 0).
func (s *Session) Start(ctx context.Context, hostToken string) error {
	reply := make(chan error, 1)
	if err := s.sendCmd(ctx, cmdStart{token: hostToken, reply: reply}); err != nil {
		return err
	}
	err, waitErr := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if waitErr != nil {
		return waitErr
	}
	return err
}

// Skip ends the active round early with reason host_skipped.
func (s *Session) Skip(ctx context.Context, hostToken string) error {
	reply := make(chan error, 1)
	if err := s.sendCmd(ctx, cmdSkip{token: hostToken, reply: reply}); err != nil {
		return err
	}
	err, waitErr := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if waitErr != nil {
		return waitErr
	}
	return err
}

// End stops an active game early when requested by the host.
func (s *Session) End(ctx context.Context, hostToken string) error {
	reply := make(chan error, 1)
	if err := s.sendCmd(ctx, cmdEnd{token: hostToken, reply: reply}); err != nil {
		return err
	}
	err, waitErr := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if waitErr != nil {
		return waitErr
	}
	return err
}

// Restart resets a finished session back to lobby with active players and zeroed scores.
func (s *Session) Restart(ctx context.Context, hostToken string) error {
	reply := make(chan error, 1)
	if err := s.sendCmd(ctx, cmdRestart{token: hostToken, reply: reply}); err != nil {
		return err
	}
	err, waitErr := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if waitErr != nil {
		return waitErr
	}
	return err
}

// Complete records a player's mission detection submission.
func (s *Session) Complete(ctx context.Context, cmd CompleteCommand) (CompleteResult, error) {
	if err := validateCompleteInput(cmd); err != nil {
		return CompleteResult{}, err
	}
	reply := make(chan completeReply, 1)
	if err := s.sendCmd(ctx, cmdComplete{cmd: cmd, reply: reply}); err != nil {
		return CompleteResult{}, err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return CompleteResult{}, err
	}
	return res.res, res.err
}

// Snapshot returns a player-authenticated SessionSnapshot.
func (s *Session) Snapshot(ctx context.Context, rawToken string) (SessionSnapshot, error) {
	reply := make(chan snapshotReply, 1)
	if err := s.sendCmd(ctx, cmdSnapshot{token: rawToken, reply: reply}); err != nil {
		return SessionSnapshot{}, err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return SessionSnapshot{}, err
	}
	return res.snap, res.err
}

// Preview returns an unauthenticated public SessionPreview.
func (s *Session) Preview(ctx context.Context) (SessionPreview, error) {
	reply := make(chan previewReply, 1)
	if err := s.sendCmd(ctx, cmdPreview{reply: reply}); err != nil {
		return SessionPreview{}, err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return SessionPreview{}, err
	}
	return res.preview, res.err
}

// Scoreboard returns the current sorted scoreboard for an authenticated active player.
func (s *Session) Scoreboard(ctx context.Context, rawToken string) ([]ScoreEntry, error) {
	reply := make(chan scoreboardReply, 1)
	if err := s.sendCmd(ctx, cmdScoreboard{token: rawToken, reply: reply}); err != nil {
		return nil, err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return nil, err
	}
	return res.entries, res.err
}

// Authenticate validates rawToken for an active player in the session.
func (s *Session) Authenticate(ctx context.Context, rawToken string) (PlayerView, error) {
	reply := make(chan authReply, 1)
	if err := s.sendCmd(ctx, cmdAuthenticate{token: rawToken, reply: reply}); err != nil {
		return PlayerView{}, err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return PlayerView{}, err
	}
	return res.player, res.err
}

// Attach atomically authenticates rawToken, replaces any prior Subscriber (4008),
// delivers session_snapshot to sub first, and broadcasts player_connection if newly connected.
func (s *Session) Attach(ctx context.Context, rawToken string, sub Subscriber) (string, error) {
	if sub == nil {
		return "", validationErr("subscriber", "subscriber must not be nil")
	}
	reply := make(chan attachReply, 1)
	if err := s.sendCmd(ctx, cmdAttach{token: rawToken, sub: sub, reply: reply}); err != nil {
		return "", err
	}
	res, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return "", err
	}
	return res.playerID, res.err
}

// Detach disconnects sub for playerID only if sub is still the current subscriber.
// Never triggers endRoundWhenAllFound.
func (s *Session) Detach(playerID string, sub Subscriber) {
	if playerID == "" || sub == nil {
		return
	}
	done := make(chan struct{})
	select {
	case s.cmds <- cmdDetach{playerID: playerID, sub: sub, done: done}:
	case <-s.done:
		return
	}
	select {
	case <-done:
	case <-s.done:
	}
}

// DebugInfo returns non-secret session diagnostics.
func (s *Session) DebugInfo(ctx context.Context) (DebugSessionInfo, error) {
	reply := make(chan DebugSessionInfo, 1)
	if err := s.sendCmd(ctx, cmdDebugInfo{reply: reply}); err != nil {
		return DebugSessionInfo{}, err
	}
	info, err := awaitReply(ctx, s.done, s.cfg.ActorCommandTimeout, reply)
	if err != nil {
		return DebugSessionInfo{}, err
	}
	return info, nil
}

// --- Internal Dispatch & Timer Synchronization ---

func (s *Session) sendCmd(ctx context.Context, cmd actorCmd) error {
	var ctxDone <-chan struct{}
	if ctx != nil {
		if err := ctx.Err(); err != nil {
			return ErrTimeout
		}
		ctxDone = ctx.Done()
	}

	timer := time.NewTimer(s.cfg.ActorCommandTimeout)
	defer timer.Stop()

	select {
	case s.cmds <- cmd:
		return nil
	case <-s.done:
		return ErrSessionNotFound
	case <-ctxDone:
		return ErrTimeout
	case <-timer.C:
		return ErrTimeout
	}
}

func awaitReply[T any](ctx context.Context, done <-chan struct{}, timeout time.Duration, reply <-chan T) (T, error) {
	var zero T
	var ctxDone <-chan struct{}
	if ctx != nil {
		ctxDone = ctx.Done()
	}

	timer := time.NewTimer(timeout)
	defer timer.Stop()

	select {
	case v := <-reply:
		return v, nil
	case <-done:
		return zero, ErrSessionNotFound
	case <-ctxDone:
		return zero, ErrTimeout
	case <-timer.C:
		return zero, ErrTimeout
	}
}

func (s *Session) tick(now time.Time) {
	done := make(chan struct{})
	select {
	case s.cmds <- cmdTick{now: now, done: done}:
	case <-s.done:
		return
	}
	select {
	case <-done:
	case <-s.done:
	}
}

func (s *Session) shutdown() {
	s.shutdownOnce.Do(func() {
		close(s.shutdownCh)
	})
}

func (s *Session) sendPhaseTimeout(id uint64) {
	done := make(chan struct{})
	select {
	case s.cmds <- cmdPhaseTimeout{phaseID: id, done: done}:
	case <-s.done:
		return
	}
	select {
	case <-done:
	case <-s.done:
	}
}

func (s *Session) sendGraceCheck(seq uint64) {
	done := make(chan struct{})
	select {
	case s.cmds <- cmdGraceCheck{seq: seq, done: done}:
	case <-s.done:
		return
	}
	select {
	case <-done:
	case <-s.done:
	}
}

func (s *Session) schedulePhaseTimerLocked(d time.Duration) {
	s.stopPhaseTimerLocked()
	id := s.phaseID
	s.phaseTimer = s.clk.AfterFunc(d, func() {
		s.sendPhaseTimeout(id)
	})
}

func (s *Session) stopPhaseTimerLocked() {
	s.phaseID++
	if s.phaseTimer != nil {
		s.phaseTimer.Stop()
		s.phaseTimer = nil
	}
}

func (s *Session) stopGraceTimerLocked() {
	s.graceSeq++
	if s.graceTimer != nil {
		s.graceTimer.Stop()
		s.graceTimer = nil
	}
}

// hostGraceLocked returns how long a disconnected host keeps the role.
// The lobby is more lenient (phones are often locked while waiting);
// during a game the role moves faster so someone can still end or skip.
func (s *Session) hostGraceLocked() time.Duration {
	if s.state == StateLobby {
		return s.cfg.LobbyHostGrace
	}
	return s.cfg.HostGrace
}

func (s *Session) rescheduleGraceTimerLocked(now time.Time) {
	s.stopGraceTimerLocked()
	if s.state == StateClosed {
		return
	}

	var earliest *time.Time
	consider := func(t time.Time) {
		if earliest == nil || t.Before(*earliest) {
			cp := t
			earliest = &cp
		}
	}

	if s.hostDisconnectedAt != nil {
		deadline := s.hostDisconnectedAt.Add(s.hostGraceLocked())
		// Schedule only if still in the future OR another connected active player exists to receive host transfer.
		if deadline.After(now) || s.findConnectedNonHostLocked() != nil {
			consider(deadline)
		}
	}

	if s.state == StateLobby {
		for _, pid := range s.playerOrder {
			p := s.players[pid]
			if p.Status == PlayerStatusActive && !p.Connected && p.DisconnectedAt != nil {
				consider(p.DisconnectedAt.Add(s.cfg.LobbyDisconnectGrace))
			}
		}
	}

	if earliest == nil {
		return
	}
	wait := earliest.Sub(now)
	if wait < 0 {
		wait = 0
	}
	seq := s.graceSeq
	s.graceTimer = s.clk.AfterFunc(wait, func() {
		s.sendGraceCheck(seq)
	})
}

// --- Actor State Handlers ---

func (s *Session) authActivePlayerLocked(rawToken string) (*Player, error) {
	if s.state == StateClosed {
		return nil, ErrSessionNotFound
	}
	hash, ok := auth.HashToken(rawToken)
	if !ok {
		return nil, ErrUnauthorized
	}
	for _, pid := range s.playerOrder {
		p := s.players[pid]
		if auth.EqualTokenHash(p.TokenHash, hash) {
			if p.Status != PlayerStatusActive {
				return nil, ErrPlayerNotActive
			}
			return p, nil
		}
	}
	return nil, ErrUnauthorized
}

func (s *Session) authenticateLocked(rawToken string) (PlayerView, error) {
	p, err := s.authActivePlayerLocked(rawToken)
	if err != nil {
		return PlayerView{}, err
	}
	return p.view(), nil
}

func (s *Session) joinLocked(trimmedNickname string) (JoinResult, error) {
	switch s.state {
	case StateClosed:
		return JoinResult{}, ErrSessionNotFound
	case StateFinished:
		return JoinResult{}, ErrSessionFinished
	case StateLobby:
	default:
		if !s.settings.AllowLateJoin {
			return JoinResult{}, ErrGameInProgress
		}
	}

	if s.activeCountLocked() >= s.settings.MaxPlayers {
		return JoinResult{}, ErrSessionFull
	}

	for _, pid := range s.playerOrder {
		if strings.EqualFold(s.players[pid].Nickname, trimmedNickname) {
			return JoinResult{}, ErrNicknameTaken
		}
	}

	pid, err := auth.NewPlayerID()
	if err != nil {
		return JoinResult{}, err
	}
	rawToken, tokenHash, err := auth.NewPlayerToken()
	if err != nil {
		return JoinResult{}, err
	}

	now := s.clk.Now()
	p := &Player{
		ID:        pid,
		Nickname:  trimmedNickname,
		TokenHash: tokenHash,
		Status:    PlayerStatusActive,
		Connected: false,
		JoinedAt:  now,
	}
	s.players[pid] = p
	s.playerOrder = append(s.playerOrder, pid)
	s.lastActivityAt = now

	s.broadcastLocked(now, EventPlayerJoined, PlayerJoinedData{
		Player:      p.summary(),
		PlayerCount: s.activeCountLocked(),
	})

	snap := s.buildSnapshotLocked(now)
	snap.SelfPlayerID = pid
	return JoinResult{
		Session:     snap,
		PlayerID:    pid,
		PlayerToken: rawToken,
	}, nil
}

func (s *Session) leaveLocked(rawToken string) error {
	p, err := s.authActivePlayerLocked(rawToken)
	if err != nil {
		return err
	}
	now := s.clk.Now()
	s.removePlayerLocked(now, p, PlayerStatusLeft, PlayerLeftReasonLeft, CloseNormal, "player left session")
	return nil
}

func (s *Session) kickLocked(hostToken, targetID string) error {
	actor, err := s.authActivePlayerLocked(hostToken)
	if err != nil {
		return err
	}
	if actor.ID != s.hostID {
		return ErrNotHost
	}
	targetID = strings.TrimSpace(targetID)
	if targetID == "" || targetID == s.hostID {
		return validationErr("playerId", "invalid target playerId")
	}
	target, ok := s.players[targetID]
	if !ok {
		return ErrPlayerNotFound
	}
	if target.Status != PlayerStatusActive {
		return ErrPlayerNotActive
	}
	now := s.clk.Now()
	s.removePlayerLocked(now, target, PlayerStatusKicked, PlayerLeftReasonKicked, CloseKicked, "kicked by host")
	return nil
}

func (s *Session) removePlayerLocked(
	now time.Time,
	target *Player,
	newStatus PlayerStatus,
	leftReason PlayerLeftReason,
	closeCode int,
	closeReason string,
) {
	wasHost := target.ID == s.hostID

	if sub, ok := s.subscribers[target.ID]; ok {
		delete(s.subscribers, target.ID)
		s.mgr.activeConns.Add(-1)
		sub.Close(closeCode, closeReason)
	}

	if s.state == StateLobby {
		s.deletePlayerFromMapsLocked(target.ID)
	} else {
		target.Status = newStatus
		target.Connected = false
		target.DisconnectedAt = nil
	}

	s.lastActivityAt = now
	s.broadcastLocked(now, EventPlayerLeft, PlayerLeftData{
		PlayerID:    target.ID,
		Nickname:    target.Nickname,
		Reason:      leftReason,
		PlayerCount: s.activeCountLocked(),
	})

	if s.activeCountLocked() == 0 {
		s.closeSessionLocked(now, CloseReasonAllPlayersLeft)
		return
	}

	if wasHost {
		s.hostDisconnectedAt = nil
		s.transferHostLocked(now, HostChangeReasonLeft)
	}

	if s.state == StateRoundActive && s.settings.EndRoundWhenAllFound && s.allConnectedActiveCompletedLocked() {
		s.endRoundLocked(now, EndReasonAllFound)
	}

	if s.isInGameStateLocked() && s.connectedActiveCountLocked() == 0 && s.abandonedSince == nil {
		t := now
		s.abandonedSince = &t
	}

	s.rescheduleGraceTimerLocked(now)
}

func (s *Session) deletePlayerFromMapsLocked(playerID string) {
	delete(s.players, playerID)
	for i, id := range s.playerOrder {
		if id == playerID {
			s.playerOrder = append(s.playerOrder[:i], s.playerOrder[i+1:]...)
			break
		}
	}
}

func (s *Session) patchSettingsLocked(hostToken string, patch SettingsPatch) (Settings, error) {
	actor, err := s.authActivePlayerLocked(hostToken)
	if err != nil {
		return Settings{}, err
	}
	if actor.ID != s.hostID {
		return Settings{}, ErrNotHost
	}
	if s.state != StateLobby {
		return Settings{}, ErrInvalidState
	}

	next, err := ApplyPatch(s.settings, patch, s.activeCountLocked(), s.cat)
	if err != nil {
		return Settings{}, err
	}

	now := s.clk.Now()
	s.settings = next
	s.lastActivityAt = now

	s.broadcastLocked(now, EventSettingsUpdated, SettingsUpdatedData{
		Settings: next.Clone(),
	})
	return next.Clone(), nil
}

func (s *Session) startLocked(hostToken string) error {
	actor, err := s.authActivePlayerLocked(hostToken)
	if err != nil {
		return err
	}
	if actor.ID != s.hostID {
		return ErrNotHost
	}
	if s.state != StateLobby {
		return ErrInvalidState
	}
	if s.activeCountLocked() < s.settings.MinPlayers {
		return ErrNotEnoughPlayers
	}
	if err := s.settings.ValidateCatalog(s.cat); err != nil {
		return err
	}

	now := s.clk.Now()
	s.history = nil
	s.usedTargets = make(map[string]bool)
	s.round = nil
	s.roundCompletions = nil
	s.finishedAt = nil
	s.countdownStartsAt = nil
	s.nextTransitionAt = nil
	s.lastActivityAt = now

	if s.connectedActiveCountLocked() == 0 {
		t := now
		s.abandonedSince = &t
	} else {
		s.abandonedSince = nil
	}

	if s.settings.CountdownSec == 0 {
		s.stopGraceTimerLocked()
		if s.hostDisconnectedAt != nil {
			s.rescheduleGraceTimerLocked(now)
		}
		s.broadcastLocked(now, EventGameStarting, GameStartingData{
			CountdownSec: 0,
			StartsAt:     FormatTime(now),
			RoundCount:   s.settings.RoundCount,
		})
		s.startNextRoundLocked(now)
		return nil
	}

	startsAt := now.Add(time.Duration(s.settings.CountdownSec) * time.Second)
	s.state = StateCountdown
	s.countdownStartsAt = &startsAt
	s.nextTransitionAt = &startsAt
	s.rescheduleGraceTimerLocked(now)
	s.schedulePhaseTimerLocked(time.Duration(s.settings.CountdownSec) * time.Second)
	s.broadcastLocked(now, EventGameStarting, GameStartingData{
		CountdownSec: s.settings.CountdownSec,
		StartsAt:     FormatTime(startsAt),
		RoundCount:   s.settings.RoundCount,
	})
	return nil
}

func (s *Session) skipLocked(hostToken string) error {
	actor, err := s.authActivePlayerLocked(hostToken)
	if err != nil {
		return err
	}
	if actor.ID != s.hostID {
		return ErrNotHost
	}
	if s.state != StateRoundActive || s.round == nil {
		return ErrRoundNotActive
	}
	now := s.clk.Now()
	s.lastActivityAt = now
	s.endRoundLocked(now, EndReasonHostSkipped)
	return nil
}

func (s *Session) endLocked(hostToken string) error {
	actor, err := s.authActivePlayerLocked(hostToken)
	if err != nil {
		return err
	}
	if actor.ID != s.hostID {
		return ErrNotHost
	}
	switch s.state {
	case StateCountdown, StateRoundActive, StateRoundResults:
	default:
		return ErrInvalidState
	}

	now := s.clk.Now()
	s.lastActivityAt = now
	s.stopPhaseTimerLocked()

	if s.state == StateRoundActive && s.round != nil {
		s.endRoundLocked(now, EndReasonHostEnded)
	}
	s.finishGameLocked(now, GameEndHostEnded, nil)
	return nil
}

func (s *Session) restartLocked(hostToken string) error {
	actor, err := s.authActivePlayerLocked(hostToken)
	if err != nil {
		return err
	}
	if actor.ID != s.hostID {
		return ErrNotHost
	}
	if s.state != StateFinished {
		return ErrInvalidState
	}

	now := s.clk.Now()

	keptOrder := make([]string, 0, len(s.playerOrder))
	for _, pid := range s.playerOrder {
		p := s.players[pid]
		if p.Status != PlayerStatusActive {
			delete(s.players, pid)
			continue
		}
		p.Score = 0
		p.MissionsFound = 0
		p.TotalFindMs = 0
		if !p.Connected && p.DisconnectedAt != nil {
			t := now
			p.DisconnectedAt = &t
		}
		keptOrder = append(keptOrder, pid)
	}
	s.playerOrder = keptOrder

	s.round = nil
	s.roundCompletions = nil
	s.history = nil
	s.usedTargets = make(map[string]bool)
	s.finishedAt = nil
	s.nextTransitionAt = nil
	s.countdownStartsAt = nil
	s.abandonedSince = nil
	s.state = StateLobby
	s.lastActivityAt = now

	s.rescheduleGraceTimerLocked(now)

	s.seq++
	seq := s.seq
	serverTime := FormatTime(now)
	baseSnap := s.buildSnapshotLocked(now)
	for pid, sub := range s.subscribers {
		snap := baseSnap
		snap.SelfPlayerID = pid
		sub.Send(s.prepare(Event{
			Type:       EventSessionSnapshot,
			Seq:        seq,
			ServerTime: serverTime,
			Data:       snap,
		}))
	}
	return nil
}

func validateCompleteInput(cmd CompleteCommand) error {
	if strings.TrimSpace(cmd.MissionID) == "" {
		return validationErr("missionId", "missionId is required")
	}
	if strings.TrimSpace(cmd.DetectedClass) == "" {
		return validationErr("detectedClass", "detectedClass is required")
	}
	if math.IsNaN(cmd.Confidence) || math.IsInf(cmd.Confidence, 0) || cmd.Confidence < 0 || cmd.Confidence > 1 {
		return validationErr("confidence", "confidence must be between 0 and 1")
	}
	return nil
}

func (s *Session) completeLocked(cmd CompleteCommand) (CompleteResult, error) {
	p, err := s.authActivePlayerLocked(cmd.PlayerToken)
	if err != nil {
		return CompleteResult{}, err
	}
	if s.state != StateRoundActive || s.round == nil {
		return CompleteResult{}, ErrRoundNotActive
	}
	if cmd.RoundNumber > 0 && cmd.RoundNumber != s.round.Number {
		return CompleteResult{}, ErrMissionMismatch
	}
	if cmd.MissionID != s.round.Mission.ID {
		return CompleteResult{}, ErrMissionMismatch
	}
	if prev, ok := s.roundCompletions[p.ID]; ok {
		return CompleteResult{
			AlreadyCompleted: true,
			Completion:       buildCompletionViews([]Completion{prev})[0],
			TotalScore:       p.Score,
			MissionsFound:    p.MissionsFound,
		}, nil
	}

	now := s.clk.Now()
	if now.Sub(s.round.StartedAt) < s.cfg.MinCompletionDelay {
		return CompleteResult{}, ErrTooFast
	}
	if !s.round.Mission.MatchesClass(cmd.DetectedClass) {
		return CompleteResult{}, ErrWrongClass
	}
	if cmd.Confidence < s.round.Mission.MinConfidence {
		return CompleteResult{}, ErrLowConfidence
	}

	elapsedMs := now.Sub(s.round.StartedAt).Milliseconds()
	if elapsedMs < 0 {
		elapsedMs = 0
	}
	rank := len(s.round.Completions) + 1
	points := ComputePoints(s.settings, rank, elapsedMs)

	comp := Completion{
		PlayerID:        p.ID,
		Nickname:        p.Nickname,
		ReceivedAt:      now,
		ElapsedMs:       elapsedMs,
		Rank:            rank,
		Points:          points,
		Confidence:      cmd.Confidence,
		ClientRequestID: strings.TrimSpace(cmd.ClientRequestID),
	}
	s.roundCompletions[p.ID] = comp
	s.round.Completions = append(s.round.Completions, comp)
	p.Score += points
	p.MissionsFound++
	p.TotalFindMs += elapsedMs
	s.lastActivityAt = now

	s.broadcastLocked(now, EventMissionCompleted, MissionCompletedData{
		RoundNumber:      s.round.Number,
		PlayerID:         p.ID,
		Nickname:         p.Nickname,
		Rank:             rank,
		Points:           points,
		ElapsedMs:        elapsedMs,
		Confidence:       cmd.Confidence,
		TotalScore:       p.Score,
		CompletionsCount: len(s.round.Completions),
	})
	s.broadcastLocked(now, EventScoreboardUpdated, ScoreboardUpdatedData{
		Scoreboard: s.buildScoreboardLocked(),
	})

	if s.settings.ScoringMode == ScoringFirstOnly {
		s.endRoundLocked(now, EndReasonFirstFound)
	} else if s.settings.EndRoundWhenAllFound && s.allConnectedActiveCompletedLocked() {
		s.endRoundLocked(now, EndReasonAllFound)
	}

	return CompleteResult{
		AlreadyCompleted: false,
		Completion:       buildCompletionViews([]Completion{comp})[0],
		TotalScore:       p.Score,
		MissionsFound:    p.MissionsFound,
	}, nil
}

func (s *Session) attachLocked(rawToken string, sub Subscriber) (string, error) {
	p, err := s.authActivePlayerLocked(rawToken)
	if err != nil {
		return "", err
	}

	now := s.clk.Now()
	if old, ok := s.subscribers[p.ID]; ok {
		if old != sub {
			old.Close(CloseReplaced, "replaced by new connection")
		}
	} else {
		s.mgr.activeConns.Add(1)
	}
	s.subscribers[p.ID] = sub

	wasConnected := p.Connected
	p.Connected = true
	p.DisconnectedAt = nil
	s.abandonedSince = nil

	hostTransferred := false
	var hostChangeData HostChangedData
	if p.ID == s.hostID {
		s.hostDisconnectedAt = nil
	} else if s.hostDisconnectedAt != nil && now.Sub(*s.hostDisconnectedAt) >= s.hostGraceLocked() {
		if prevHostID, newHost := s.reassignHostLocked(now); newHost != nil {
			hostTransferred = true
			hostChangeData = HostChangedData{
				PreviousHostID:  prevHostID,
				NewHostID:       newHost.ID,
				NewHostNickname: newHost.Nickname,
				Reason:          HostChangeReasonDisconnected,
			}
		}
	}

	s.rescheduleGraceTimerLocked(now)

	snap := s.buildSnapshotLocked(now)
	snap.SelfPlayerID = p.ID
	snapEvt := Event{
		Type:       EventSessionSnapshot,
		Seq:        s.seq,
		ServerTime: FormatTime(now),
		Data:       snap,
	}
	sub.Send(s.prepare(snapEvt))

	if !wasConnected {
		s.broadcastLocked(now, EventPlayerConnection, PlayerConnectionData{
			PlayerID:  p.ID,
			Nickname:  p.Nickname,
			Connected: true,
		})
	}
	if hostTransferred {
		s.broadcastLocked(now, EventHostChanged, hostChangeData)
	}

	return p.ID, nil
}

func (s *Session) detachLocked(playerID string, sub Subscriber) {
	if s.state == StateClosed {
		return
	}
	cur, ok := s.subscribers[playerID]
	if !ok || cur != sub {
		return
	}
	delete(s.subscribers, playerID)
	s.mgr.activeConns.Add(-1)

	p, ok := s.players[playerID]
	if !ok || p.Status != PlayerStatusActive {
		return
	}

	now := s.clk.Now()
	p.Connected = false
	t := now
	p.DisconnectedAt = &t

	if p.ID == s.hostID && s.hostDisconnectedAt == nil {
		ht := now
		s.hostDisconnectedAt = &ht
	}
	if s.isInGameStateLocked() && s.connectedActiveCountLocked() == 0 && s.abandonedSince == nil {
		at := now
		s.abandonedSince = &at
	}

	s.rescheduleGraceTimerLocked(now)

	s.broadcastLocked(now, EventPlayerConnection, PlayerConnectionData{
		PlayerID:  p.ID,
		Nickname:  p.Nickname,
		Connected: false,
	})
}

func (s *Session) onPhaseTimeoutLocked() {
	now := s.clk.Now()
	switch s.state {
	case StateCountdown:
		s.countdownStartsAt = nil
		s.startNextRoundLocked(now)
	case StateRoundActive:
		if s.round != nil {
			s.endRoundLocked(now, EndReasonTimeUp)
		}
	case StateRoundResults:
		s.startNextRoundLocked(now)
	}
}

func (s *Session) startNextRoundLocked(now time.Time) {
	roundNumber := len(s.history) + 1
	m, err := s.gen.Next(s.settings.MissionPools, s.settings.MaxDifficulty, s.usedTargets, s.settings.AllowRepeatMissions)
	if err != nil {
		// Defensive fallback if catalog was somehow exhausted unexpectedly.
		s.finishGameLocked(now, GameEndCompleted, nil)
		return
	}
	s.usedTargets[m.TargetID] = true

	dur := time.Duration(s.settings.RoundDurationSec) * time.Second
	endsAt := now.Add(dur)

	s.round = &Round{
		Number:      roundNumber,
		Mission:     m,
		StartedAt:   now,
		EndsAt:      endsAt,
		Completions: []Completion{},
	}
	s.roundCompletions = make(map[string]Completion)
	s.countdownStartsAt = nil
	s.state = StateRoundActive
	s.nextTransitionAt = &endsAt
	s.schedulePhaseTimerLocked(dur)

	s.broadcastLocked(now, EventRoundStarted, RoundStartedData{
		RoundNumber: roundNumber,
		TotalRounds: s.settings.RoundCount,
		Mission:     m,
		StartedAt:   FormatTime(now),
		EndsAt:      FormatTime(endsAt),
	})
}

func (s *Session) endRoundLocked(now time.Time, reason EndReason) {
	s.stopPhaseTimerLocked()

	s.round.EndedAt = &now
	s.round.EndReason = reason
	s.history = append(s.history, s.round.clone())

	isLastRound := s.round.Number >= s.settings.RoundCount
	scoreboard := s.buildScoreboardLocked()
	compViews := buildCompletionViews(s.round.Completions)

	if isLastRound || reason == EndReasonHostEnded {
		s.broadcastLocked(now, EventRoundEnded, RoundEndedData{
			RoundNumber: s.round.Number,
			Mission:     s.round.Mission,
			Reason:      reason,
			EndedAt:     FormatTime(now),
			NextRoundAt: nil,
			Completions: compViews,
			Scoreboard:  scoreboard,
		})
		if reason != EndReasonHostEnded {
			s.finishGameLocked(now, GameEndCompleted, scoreboard)
		}
		return
	}

	intermission := time.Duration(s.settings.IntermissionSec) * time.Second
	nextRoundAt := now.Add(intermission)
	nextRoundAtStr := FormatTime(nextRoundAt)

	s.state = StateRoundResults
	s.nextTransitionAt = &nextRoundAt
	s.schedulePhaseTimerLocked(intermission)

	s.broadcastLocked(now, EventRoundEnded, RoundEndedData{
		RoundNumber: s.round.Number,
		Mission:     s.round.Mission,
		Reason:      reason,
		EndedAt:     FormatTime(now),
		NextRoundAt: &nextRoundAtStr,
		Completions: compViews,
		Scoreboard:  scoreboard,
	})
}

func (s *Session) finishGameLocked(now time.Time, reason GameEndReason, scoreboard []ScoreEntry) {
	s.stopPhaseTimerLocked()
	s.state = StateFinished
	t := now
	s.finishedAt = &t
	s.nextTransitionAt = nil
	s.countdownStartsAt = nil
	s.round = nil
	s.roundCompletions = nil
	s.abandonedSince = nil
	s.gameEndReason = reason

	if scoreboard == nil {
		scoreboard = s.buildScoreboardLocked()
	}
	podium := BuildPodium(scoreboard)
	stats := s.buildGameStatsLocked()

	s.broadcastLocked(now, EventGameEnded, GameEndedData{
		Reason:     reason,
		FinishedAt: FormatTime(now),
		Scoreboard: scoreboard,
		Podium:     podium,
		Stats:      stats,
	})
}

func (s *Session) processGraceDeadlinesLocked(now time.Time) {
	if s.state == StateClosed {
		return
	}

	if s.state == StateLobby {
		var timedOutIDs []string
		for _, pid := range s.playerOrder {
			p := s.players[pid]
			if p.Status == PlayerStatusActive && !p.Connected && p.DisconnectedAt != nil && now.Sub(*p.DisconnectedAt) >= s.cfg.LobbyDisconnectGrace {
				timedOutIDs = append(timedOutIDs, pid)
			}
		}

		hostTimedOut := false
		for _, pid := range timedOutIDs {
			p := s.players[pid]
			if p == nil {
				continue
			}
			if sub, ok := s.subscribers[pid]; ok {
				delete(s.subscribers, pid)
				s.mgr.activeConns.Add(-1)
				sub.Close(CloseSessionClosed, "lobby disconnect timeout")
			}
			if pid == s.hostID {
				hostTimedOut = true
				s.hostDisconnectedAt = nil
			}
			s.deletePlayerFromMapsLocked(pid)
			s.lastActivityAt = now
			s.broadcastLocked(now, EventPlayerLeft, PlayerLeftData{
				PlayerID:    p.ID,
				Nickname:    p.Nickname,
				Reason:      PlayerLeftReasonTimeout,
				PlayerCount: s.activeCountLocked(),
			})
		}

		if s.activeCountLocked() == 0 {
			s.closeSessionLocked(now, CloseReasonAllPlayersLeft)
			return
		}
		if hostTimedOut {
			s.transferHostLocked(now, HostChangeReasonDisconnected)
		}
	}

	if s.hostDisconnectedAt != nil && now.Sub(*s.hostDisconnectedAt) >= s.hostGraceLocked() {
		if s.findConnectedNonHostLocked() != nil {
			s.transferHostLocked(now, HostChangeReasonDisconnected)
		}
	}

	s.rescheduleGraceTimerLocked(now)
}

func (s *Session) tickLocked(now time.Time) {
	if s.state == StateClosed {
		return
	}
	s.processGraceDeadlinesLocked(now)
	if s.state == StateClosed {
		return
	}

	switch s.state {
	case StateLobby:
		if now.Sub(s.lastActivityAt) >= s.cfg.LobbyIdleTTL {
			s.closeSessionLocked(now, CloseReasonLobbyIdle)
		}
	case StateFinished:
		if s.finishedAt != nil && now.Sub(*s.finishedAt) >= s.cfg.FinishedTTL {
			s.closeSessionLocked(now, CloseReasonFinishedTTL)
		}
	case StateCountdown, StateRoundActive, StateRoundResults:
		if s.abandonedSince != nil && now.Sub(*s.abandonedSince) >= s.cfg.AbandonedTTL {
			s.closeSessionLocked(now, CloseReasonAbandoned)
		}
	}
}

func (s *Session) closeSessionLocked(now time.Time, reason CloseReason) {
	if s.state == StateClosed {
		return
	}
	s.stopPhaseTimerLocked()
	s.stopGraceTimerLocked()
	s.state = StateClosed

	s.broadcastLocked(now, EventSessionClosed, SessionClosedData{Reason: reason})
	s.closeAllSubscribersLocked(CloseSessionClosed, string(reason))
	s.mgr.removeSession(s.code, s)
}

func (s *Session) shutdownLocked() {
	if s.state == StateClosed {
		return
	}
	now := s.clk.Now()
	s.stopPhaseTimerLocked()
	s.stopGraceTimerLocked()
	s.state = StateClosed

	s.broadcastLocked(now, EventServerShutdown, ServerShutdownData{Reason: CloseReasonServerShutdown})
	s.closeAllSubscribersLocked(CloseServiceRestart, string(CloseReasonServerShutdown))
	s.mgr.removeSession(s.code, s)
}

func (s *Session) closeAllSubscribersLocked(code int, reason string) {
	for pid, sub := range s.subscribers {
		delete(s.subscribers, pid)
		s.mgr.activeConns.Add(-1)
		sub.Close(code, reason)
	}
}

func (s *Session) findConnectedNonHostLocked() *Player {
	for _, pid := range s.playerOrder {
		if pid == s.hostID {
			continue
		}
		p := s.players[pid]
		if p.Status == PlayerStatusActive && p.Connected {
			return p
		}
	}
	return nil
}

func (s *Session) reassignHostLocked(now time.Time) (string, *Player) {
	next := s.findConnectedNonHostLocked()
	if next == nil {
		for _, pid := range s.playerOrder {
			if pid == s.hostID {
				continue
			}
			p := s.players[pid]
			if p.Status == PlayerStatusActive {
				next = p
				break
			}
		}
	}
	if next == nil {
		return "", nil
	}

	prevHostID := s.hostID
	s.hostID = next.ID
	if next.Connected {
		s.hostDisconnectedAt = nil
	} else {
		t := now
		s.hostDisconnectedAt = &t
	}
	return prevHostID, next
}

func (s *Session) transferHostLocked(now time.Time, reason HostChangeReason) {
	prevHostID, next := s.reassignHostLocked(now)
	if next == nil {
		return
	}
	s.broadcastLocked(now, EventHostChanged, HostChangedData{
		PreviousHostID:  prevHostID,
		NewHostID:       next.ID,
		NewHostNickname: next.Nickname,
		Reason:          reason,
	})
}

func (s *Session) broadcastLocked(now time.Time, typ EventType, data any) {
	if len(s.subscribers) == 0 {
		s.seq++
		return
	}
	s.seq++
	prepared := s.prepare(Event{
		Type:       typ,
		Seq:        s.seq,
		ServerTime: FormatTime(now),
		Data:       data,
	})
	for _, pid := range s.playerOrder {
		if sub, ok := s.subscribers[pid]; ok {
			sub.Send(prepared)
		}
	}
}

// --- Queries & Snapshot Builders ---

func (s *Session) activeCountLocked() int {
	n := 0
	for _, pid := range s.playerOrder {
		if s.players[pid].Status == PlayerStatusActive {
			n++
		}
	}
	return n
}

func (s *Session) connectedActiveCountLocked() int {
	n := 0
	for _, pid := range s.playerOrder {
		p := s.players[pid]
		if p.Status == PlayerStatusActive && p.Connected {
			n++
		}
	}
	return n
}

func (s *Session) allConnectedActiveCompletedLocked() bool {
	connectedActive := 0
	for _, pid := range s.playerOrder {
		p := s.players[pid]
		if p.Status == PlayerStatusActive && p.Connected {
			connectedActive++
			if _, ok := s.roundCompletions[pid]; !ok {
				return false
			}
		}
	}
	return connectedActive >= 1
}

func (s *Session) isInGameStateLocked() bool {
	return s.state == StateCountdown || s.state == StateRoundActive || s.state == StateRoundResults
}

func (s *Session) buildScoreboardLocked() []ScoreEntry {
	list := make([]*Player, 0, len(s.playerOrder))
	for _, pid := range s.playerOrder {
		list = append(list, s.players[pid])
	}
	return BuildScoreboard(list)
}

func (s *Session) buildGameStatsLocked() GameStats {
	totalRounds := len(s.history)
	totalCompletions := 0
	var totalElapsed int64
	var fastest *FastestFind

	for _, r := range s.history {
		for _, c := range r.Completions {
			totalCompletions++
			totalElapsed += c.ElapsedMs
			if fastest == nil || c.ElapsedMs < fastest.ElapsedMs {
				fastest = &FastestFind{
					PlayerID:     c.PlayerID,
					Nickname:     c.Nickname,
					RoundNumber:  r.Number,
					MissionLabel: r.Mission.Label,
					ElapsedMs:    c.ElapsedMs,
				}
			}
		}
	}

	var avg int64
	if totalCompletions > 0 {
		avg = int64(math.Round(float64(totalElapsed) / float64(totalCompletions)))
	}

	return GameStats{
		TotalRoundsPlayed: totalRounds,
		TotalCompletions:  totalCompletions,
		FastestFind:       fastest,
		AverageFindMs:     avg,
		Players:           s.buildPlayerStatsLocked(),
	}
}

// buildPlayerStatsLocked returns per-player results for the finished game,
// in join order, including players who left or were kicked.
func (s *Session) buildPlayerStatsLocked() []PlayerGameStats {
	type acc struct {
		found    int
		bestRank int
		total    int64
	}
	byPlayer := make(map[string]*acc, len(s.playerOrder))
	for _, r := range s.history {
		for _, c := range r.Completions {
			a := byPlayer[c.PlayerID]
			if a == nil {
				a = &acc{}
				byPlayer[c.PlayerID] = a
			}
			a.found++
			a.total += c.ElapsedMs
			if a.bestRank == 0 || c.Rank < a.bestRank {
				a.bestRank = c.Rank
			}
		}
	}

	out := make([]PlayerGameStats, 0, len(s.playerOrder))
	for _, pid := range s.playerOrder {
		p := s.players[pid]
		if p == nil {
			continue
		}
		ps := PlayerGameStats{PlayerID: p.ID, Nickname: p.Nickname}
		if a := byPlayer[pid]; a != nil && a.found > 0 {
			ps.MissionsFound = a.found
			rank := a.bestRank
			ps.BestRank = &rank
			avg := int64(math.Round(float64(a.total) / float64(a.found)))
			ps.AverageFindMs = &avg
		}
		out = append(out, ps)
	}
	return out
}

func (s *Session) buildSnapshotLocked(now time.Time) SessionSnapshot {
	players := make([]PlayerView, 0, len(s.playerOrder))
	for _, pid := range s.playerOrder {
		players = append(players, s.players[pid].view())
	}
	scoreboard := s.buildScoreboardLocked()

	var countdownSnap *CountdownSnapshot
	if s.state == StateCountdown && s.countdownStartsAt != nil {
		countdownSnap = &CountdownSnapshot{
			CountdownSec: s.settings.CountdownSec,
			StartsAt:     FormatTime(*s.countdownStartsAt),
		}
	}

	var roundSnap *RoundSnapshot
	if (s.state == StateRoundActive || s.state == StateRoundResults) && s.round != nil {
		rs := &RoundSnapshot{
			Number:      s.round.Number,
			TotalRounds: s.settings.RoundCount,
			Mission:     s.round.Mission,
			StartedAt:   FormatTime(s.round.StartedAt),
			EndsAt:      FormatTime(s.round.EndsAt),
			EndedAt:     FormatTimePtr(s.round.EndedAt),
			EndReason:   s.round.EndReason,
			Completions: buildCompletionViews(s.round.Completions),
		}
		if s.state == StateRoundResults {
			rs.NextRoundAt = FormatTimePtr(s.nextTransitionAt)
		}
		roundSnap = rs
	}

	var summary *GameSummary
	if s.state == StateFinished && s.finishedAt != nil {
		summary = &GameSummary{
			Reason:     s.gameEndReason,
			FinishedAt: FormatTime(*s.finishedAt),
			Podium:     BuildPodium(scoreboard),
			Stats:      s.buildGameStatsLocked(),
		}
	}

	return SessionSnapshot{
		Code:             s.code,
		State:            s.state,
		HostID:           s.hostID,
		Settings:         s.settings.Clone(),
		Players:          players,
		Scoreboard:       scoreboard,
		Countdown:        countdownSnap,
		Round:            roundSnap,
		Summary:          summary,
		Seq:              s.seq,
		ServerTime:       FormatTime(now),
		CreatedAt:        FormatTime(s.createdAt),
		LastActivityAt:   FormatTime(s.lastActivityAt),
		FinishedAt:       FormatTimePtr(s.finishedAt),
		NextTransitionAt: FormatTimePtr(s.nextTransitionAt),
	}
}

func (s *Session) snapshotForTokenLocked(rawToken string) (SessionSnapshot, error) {
	p, err := s.authActivePlayerLocked(rawToken)
	if err != nil {
		return SessionSnapshot{}, err
	}
	snap := s.buildSnapshotLocked(s.clk.Now())
	snap.SelfPlayerID = p.ID
	return snap, nil
}

func (s *Session) scoreboardForTokenLocked(rawToken string) ([]ScoreEntry, error) {
	if _, err := s.authActivePlayerLocked(rawToken); err != nil {
		return nil, err
	}
	return s.buildScoreboardLocked(), nil
}

func (s *Session) previewLocked() (SessionPreview, error) {
	if s.state == StateClosed {
		return SessionPreview{}, ErrSessionNotFound
	}
	activeCount := s.activeCountLocked()
	joinable := activeCount < s.settings.MaxPlayers &&
		(s.state == StateLobby || (s.settings.AllowLateJoin && s.isInGameStateLocked()))

	hostNickname := ""
	if host, ok := s.players[s.hostID]; ok {
		hostNickname = host.Nickname
	}

	return SessionPreview{
		Code:          s.code,
		State:         s.state,
		Joinable:      joinable,
		PlayerCount:   activeCount,
		MaxPlayers:    s.settings.MaxPlayers,
		AllowLateJoin: s.settings.AllowLateJoin,
		HostNickname:  hostNickname,
		Settings:      s.settings.Clone(),
		CreatedAt:     FormatTime(s.createdAt),
	}, nil
}

func (s *Session) debugInfoLocked() DebugSessionInfo {
	currentRound := 0
	if s.round != nil {
		currentRound = s.round.Number
	}
	return DebugSessionInfo{
		Code:             s.code,
		State:            s.state,
		HostID:           s.hostID,
		ActivePlayers:    s.activeCountLocked(),
		ConnectedPlayers: s.connectedActiveCountLocked(),
		TotalPlayers:     len(s.players),
		CurrentRound:     currentRound,
		TotalRounds:      s.settings.RoundCount,
		Seq:              s.seq,
		CreatedAt:        FormatTime(s.createdAt),
		LastActivityAt:   FormatTime(s.lastActivityAt),
		FinishedAt:       FormatTimePtr(s.finishedAt),
		NextTransitionAt: FormatTimePtr(s.nextTransitionAt),
	}
}
