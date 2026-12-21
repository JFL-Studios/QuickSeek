package game

import (
	"strings"
	"time"
	"unicode"
	"unicode/utf8"
)

const (
	// MinNicknameRunes is the minimum trimmed rune length of a player nickname.
	MinNicknameRunes = 1
	// MaxNicknameRunes is the maximum trimmed rune length of a player nickname.
	MaxNicknameRunes = 24
)

// PlayerStatus represents a player's membership status in a session.
type PlayerStatus string

const (
	PlayerStatusActive PlayerStatus = "active"
	PlayerStatusLeft   PlayerStatus = "left"
	PlayerStatusKicked PlayerStatus = "kicked"
)

// PlayerLeftReason identifies why a player left a session.
type PlayerLeftReason string

const (
	PlayerLeftReasonLeft    PlayerLeftReason = "left"
	PlayerLeftReasonKicked  PlayerLeftReason = "kicked"
	PlayerLeftReasonTimeout PlayerLeftReason = "timeout"
)

// HostChangeReason identifies why session host ownership changed.
type HostChangeReason string

const (
	HostChangeReasonLeft         HostChangeReason = "host_left"
	HostChangeReasonDisconnected HostChangeReason = "host_disconnected"
)

// Player holds per-player domain state inside a Session actor.
type Player struct {
	ID             string
	Nickname       string
	TokenHash      [32]byte
	Status         PlayerStatus
	Connected      bool
	DisconnectedAt *time.Time
	JoinedAt       time.Time
	Score          int
	MissionsFound  int
	TotalFindMs    int64
}

func (p *Player) view() PlayerView {
	return PlayerView{
		ID:            p.ID,
		Nickname:      p.Nickname,
		Status:        p.Status,
		Connected:     p.Connected,
		JoinedAt:      FormatTime(p.JoinedAt),
		Score:         p.Score,
		MissionsFound: p.MissionsFound,
	}
}

func (p *Player) summary() PlayerSummary {
	return PlayerSummary{
		ID:        p.ID,
		Nickname:  p.Nickname,
		Status:    p.Status,
		Connected: p.Connected,
		JoinedAt:  FormatTime(p.JoinedAt),
	}
}

// ValidateNickname trims surrounding whitespace and verifies length (1..24 runes)
// and absence of control or newline characters.
func ValidateNickname(raw string) (string, error) {
	trimmed := strings.TrimSpace(raw)
	count := utf8.RuneCountInString(trimmed)
	if count < MinNicknameRunes || count > MaxNicknameRunes {
		return "", validationErr("nickname", "nickname must be between 1 and 24 characters")
	}
	for _, r := range trimmed {
		if unicode.IsControl(r) {
			return "", validationErr("nickname", "nickname must not contain control characters")
		}
	}
	return trimmed, nil
}
