package auth

import (
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/base32"
	"encoding/base64"
	"errors"
	"fmt"
	"io"
	"strings"
)

const (
	// PlayerIDPrefix is prepended to generated player identifiers.
	PlayerIDPrefix = "p_"
	// PlayerIDRandomBytes is the number of random bytes encoded into a player ID (40 bits -> 8 base32 chars).
	PlayerIDRandomBytes = 5
	// SessionCodeLength is the fixed length of a session join code.
	SessionCodeLength = 6
	// SessionCodeAlphabet is the unambiguous 31-character alphabet (omitting I, L, O, 0, 1).
	SessionCodeAlphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"
	// TokenRawBytes is the raw entropy size in bytes for player bearer tokens.
	TokenRawBytes = 32
	// TokenEncodedLength is the canonical unpadded base64url length of a 32-byte token.
	TokenEncodedLength = 43

	maxSessionCodeByte = 256 - (256 % len(SessionCodeAlphabet)) // 248: largest multiple of 31 <= 256
)

var (
	base32NoPad  = base32.StdEncoding.WithPadding(base32.NoPadding)
	errNilReader = errors.New("auth: nil random reader")
)

// NewPlayerID generates a unique player identifier of the form "p_" + 8 uppercase base32 chars.
func NewPlayerID() (string, error) {
	return newPlayerIDFrom(rand.Reader)
}

func newPlayerIDFrom(r io.Reader) (string, error) {
	if r == nil {
		return "", errNilReader
	}
	var buf [PlayerIDRandomBytes]byte
	if _, err := io.ReadFull(r, buf[:]); err != nil {
		return "", fmt.Errorf("auth: generate player id: %w", err)
	}
	return PlayerIDPrefix + base32NoPad.EncodeToString(buf[:]), nil
}

// NewSessionCode generates a 6-character session code uniformly sampled from SessionCodeAlphabet.
func NewSessionCode() (string, error) {
	return newSessionCodeFrom(rand.Reader)
}

func newSessionCodeFrom(r io.Reader) (string, error) {
	if r == nil {
		return "", errNilReader
	}
	var out [SessionCodeLength]byte
	var buf [16]byte
	idx := 0
	emptyReads := 0

	for idx < SessionCodeLength {
		n, err := r.Read(buf[:])
		if n == 0 && err == nil {
			emptyReads++
			if emptyReads > 16 {
				return "", fmt.Errorf("auth: generate session code: %w", io.ErrNoProgress)
			}
			continue
		}
		emptyReads = 0

		for i := 0; i < n && idx < SessionCodeLength; i++ {
			b := buf[i]
			if int(b) >= maxSessionCodeByte {
				continue
			}
			out[idx] = SessionCodeAlphabet[int(b)%len(SessionCodeAlphabet)]
			idx++
		}
		if idx == SessionCodeLength {
			return string(out[:]), nil
		}
		if err != nil {
			return "", fmt.Errorf("auth: generate session code: %w", err)
		}
	}

	return string(out[:]), nil
}

// NormalizeSessionCode trims surrounding whitespace and uppercases a session code.
func NormalizeSessionCode(code string) string {
	return strings.ToUpper(strings.TrimSpace(code))
}

// IsValidSessionCode reports whether code is exactly 6 characters from SessionCodeAlphabet.
func IsValidSessionCode(code string) bool {
	if len(code) != SessionCodeLength {
		return false
	}
	for i := 0; i < len(code); i++ {
		if strings.IndexByte(SessionCodeAlphabet, code[i]) < 0 {
			return false
		}
	}
	return true
}

// NewPlayerToken generates a 256-bit bearer token encoded as 43-char unpadded base64url
// together with its SHA-256 digest. Callers should store only the returned hash.
func NewPlayerToken() (raw string, hash [32]byte, err error) {
	return newPlayerTokenFrom(rand.Reader)
}

func newPlayerTokenFrom(r io.Reader) (raw string, hash [32]byte, err error) {
	if r == nil {
		return "", [32]byte{}, errNilReader
	}
	var buf [TokenRawBytes]byte
	if _, err := io.ReadFull(r, buf[:]); err != nil {
		return "", [32]byte{}, fmt.Errorf("auth: generate player token: %w", err)
	}
	raw = base64.RawURLEncoding.EncodeToString(buf[:])
	hash = sha256.Sum256([]byte(raw))
	return raw, hash, nil
}

// HashToken validates that raw is a canonical 43-character unpadded base64url encoding
// of 32 bytes and returns its SHA-256 digest.
func HashToken(raw string) ([32]byte, bool) {
	if len(raw) != TokenEncodedLength {
		return [32]byte{}, false
	}
	decoded, err := base64.RawURLEncoding.Strict().DecodeString(raw)
	if err != nil || len(decoded) != TokenRawBytes {
		return [32]byte{}, false
	}
	return sha256.Sum256([]byte(raw)), true
}

// EqualTokenHash compares two SHA-256 token digests in constant time.
func EqualTokenHash(a, b [32]byte) bool {
	return subtle.ConstantTimeCompare(a[:], b[:]) == 1
}

// VerifyToken validates raw and compares its SHA-256 digest to expectedHash in constant time.
func VerifyToken(raw string, expectedHash [32]byte) bool {
	gotHash, ok := HashToken(raw)
	if !ok {
		return false
	}
	return EqualTokenHash(gotHash, expectedHash)
}
