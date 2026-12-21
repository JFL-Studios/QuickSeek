package game

import "time"

// CreateSessionResult is returned when a new session is created.
type CreateSessionResult struct {
	Session     SessionSnapshot `json:"session"`
	PlayerID    string          `json:"playerId"`
	PlayerToken string          `json:"playerToken"`
}

// JoinResult is returned when a player joins a session.
type JoinResult struct {
	Session     SessionSnapshot `json:"session"`
	PlayerID    string          `json:"playerId"`
	PlayerToken string          `json:"playerToken"`
}

// CompleteCommand carries a player's mission completion submission.
type CompleteCommand struct {
	PlayerToken     string
	RoundNumber     int
	MissionID       string
	DetectedClass   string
	Confidence      float64
	ClientRequestID string
}

// CompleteResult is returned on a successful or idempotent completion submission.
type CompleteResult struct {
	AlreadyCompleted bool           `json:"alreadyCompleted"`
	Completion       CompletionView `json:"completion"`
	TotalScore       int            `json:"totalScore"`
	MissionsFound    int            `json:"missionsFound"`
}

type actorCmd interface {
	isActorCmd()
}

type joinReply struct {
	res JoinResult
	err error
}

type cmdJoin struct {
	nickname string
	reply    chan<- joinReply
}

func (cmdJoin) isActorCmd() {}

type cmdLeave struct {
	token string
	reply chan<- error
}

func (cmdLeave) isActorCmd() {}

type cmdKick struct {
	token    string
	targetID string
	reply    chan<- error
}

func (cmdKick) isActorCmd() {}

type settingsReply struct {
	settings Settings
	err      error
}

type cmdPatchSettings struct {
	token string
	patch SettingsPatch
	reply chan<- settingsReply
}

func (cmdPatchSettings) isActorCmd() {}

type cmdStart struct {
	token string
	reply chan<- error
}

func (cmdStart) isActorCmd() {}

type cmdSkip struct {
	token string
	reply chan<- error
}

func (cmdSkip) isActorCmd() {}

type cmdEnd struct {
	token string
	reply chan<- error
}

func (cmdEnd) isActorCmd() {}

type cmdRestart struct {
	token string
	reply chan<- error
}

func (cmdRestart) isActorCmd() {}

type completeReply struct {
	res CompleteResult
	err error
}

type cmdComplete struct {
	cmd   CompleteCommand
	reply chan<- completeReply
}

func (cmdComplete) isActorCmd() {}

type snapshotReply struct {
	snap SessionSnapshot
	err  error
}

type cmdSnapshot struct {
	token string
	reply chan<- snapshotReply
}

func (cmdSnapshot) isActorCmd() {}

type previewReply struct {
	preview SessionPreview
	err     error
}

type cmdPreview struct {
	reply chan<- previewReply
}

func (cmdPreview) isActorCmd() {}

type scoreboardReply struct {
	entries []ScoreEntry
	err     error
}

type cmdScoreboard struct {
	token string
	reply chan<- scoreboardReply
}

func (cmdScoreboard) isActorCmd() {}

type authReply struct {
	player PlayerView
	err    error
}

type cmdAuthenticate struct {
	token string
	reply chan<- authReply
}

func (cmdAuthenticate) isActorCmd() {}

type attachReply struct {
	playerID string
	err      error
}

type cmdAttach struct {
	token string
	sub   Subscriber
	reply chan<- attachReply
}

func (cmdAttach) isActorCmd() {}

type cmdDetach struct {
	playerID string
	sub      Subscriber
	done     chan struct{}
}

func (cmdDetach) isActorCmd() {}

type cmdDebugInfo struct {
	reply chan<- DebugSessionInfo
}

func (cmdDebugInfo) isActorCmd() {}

type cmdPhaseTimeout struct {
	phaseID uint64
	done    chan struct{}
}

func (cmdPhaseTimeout) isActorCmd() {}

type cmdGraceCheck struct {
	seq  uint64
	done chan struct{}
}

func (cmdGraceCheck) isActorCmd() {}

type cmdTick struct {
	now  time.Time
	done chan struct{}
}

func (cmdTick) isActorCmd() {}
