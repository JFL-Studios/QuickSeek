package auth

import (
	"bytes"
	"crypto/sha256"
	"encoding/base64"
	"errors"
	"io"
	"regexp"
	"strings"
	"testing"
)

type failingReader struct {
	err error
}

func (f failingReader) Read([]byte) (int, error) {
	return 0, f.err
}

type zeroReader struct{}

func (zeroReader) Read([]byte) (int, error) {
	return 0, nil
}

func TestNewPlayerID(t *testing.T) {
	re := regexp.MustCompile(`^p_[A-Z2-7]{8}$`)
	seen := make(map[string]struct{}, 1000)

	for i := 0; i < 1000; i++ {
		id, err := NewPlayerID()
		if err != nil {
			t.Fatalf("NewPlayerID() error = %v", err)
		}
		if len(id) != 10 {
			t.Fatalf("len(%q) = %d, want 10", id, len(id))
		}
		if !re.MatchString(id) {
			t.Fatalf("id %q does not match %s", id, re)
		}
		if _, dup := seen[id]; dup {
			t.Fatalf("duplicate player id %q", id)
		}
		seen[id] = struct{}{}
	}
}

func TestNewSessionCodeAndValidation(t *testing.T) {
	counts := make(map[byte]int, len(SessionCodeAlphabet))
	const samples = 5000

	for i := 0; i < samples; i++ {
		code, err := NewSessionCode()
		if err != nil {
			t.Fatalf("NewSessionCode() error = %v", err)
		}
		if len(code) != SessionCodeLength {
			t.Fatalf("len(%q) = %d, want %d", code, len(code), SessionCodeLength)
		}
		if !IsValidSessionCode(code) {
			t.Fatalf("IsValidSessionCode(%q) = false, want true", code)
		}
		if strings.ContainsAny(code, "ILO01") {
			t.Fatalf("session code %q contains ambiguous character", code)
		}
		for j := 0; j < len(code); j++ {
			counts[code[j]]++
		}
	}

	// Across 5000 * 6 = 30,000 chars (~968 per symbol), every symbol in the 31-char alphabet
	// should appear well within reasonable statistical bounds.
	if len(counts) != len(SessionCodeAlphabet) {
		t.Fatalf("observed %d distinct alphabet chars, want %d", len(counts), len(SessionCodeAlphabet))
	}
	for i := 0; i < len(SessionCodeAlphabet); i++ {
		ch := SessionCodeAlphabet[i]
		if counts[ch] < 700 || counts[ch] > 1250 {
			t.Fatalf("char %c count = %d outside expected uniform range [700, 1250]", ch, counts[ch])
		}
	}

	if NormalizeSessionCode("  a2b3c4 \n") != "A2B3C4" {
		t.Fatalf("NormalizeSessionCode unexpected result: %q", NormalizeSessionCode("  a2b3c4 \n"))
	}
	for _, bad := range []string{"", "ABCDE", "ABCDEFG", "ABCDI2", "ABCDL2", "ABCDO2", "ABCD02", "ABCD12", "abcdef"} {
		if IsValidSessionCode(bad) {
			t.Fatalf("IsValidSessionCode(%q) = true, want false", bad)
		}
	}
}

func TestSessionCodeRejectionSamplingBoundary(t *testing.T) {
	// Bytes 248..255 must be rejected; byte 247 must be accepted (247 % 31 == 30 -> '9')
	// and bytes 0..4 map to SessionCodeAlphabet[0..4] = "ABCDE".
	input := []byte{248, 249, 250, 251, 252, 253, 254, 255, 247, 0, 1, 2, 3, 4}
	code, err := newSessionCodeFrom(bytes.NewReader(input))
	if err != nil {
		t.Fatalf("newSessionCodeFrom error = %v", err)
	}
	want := "9ABCDE"
	if code != want {
		t.Fatalf("code = %q, want %q", code, want)
	}
}

func TestNewPlayerTokenHashAndVerify(t *testing.T) {
	raw, hash, err := NewPlayerToken()
	if err != nil {
		t.Fatalf("NewPlayerToken() error = %v", err)
	}
	if len(raw) != TokenEncodedLength {
		t.Fatalf("len(raw) = %d, want %d", len(raw), TokenEncodedLength)
	}
	if strings.ContainsAny(raw, "=+/") {
		t.Fatalf("token contains non-rawurl base64 characters")
	}
	if hash == ([32]byte{}) {
		t.Fatal("returned zero hash")
	}

	gotHash, ok := HashToken(raw)
	if !ok {
		t.Fatal("HashToken(raw) returned ok=false")
	}
	if gotHash != hash {
		t.Fatal("HashToken digest mismatch with NewPlayerToken")
	}
	if !VerifyToken(raw, hash) {
		t.Fatal("VerifyToken(raw, hash) returned false")
	}

	// Single-bit flip in hash or token fails verification.
	badHash := hash
	badHash[0] ^= 0x01
	if EqualTokenHash(hash, badHash) {
		t.Fatal("EqualTokenHash returned true after bit flip")
	}
	if VerifyToken(raw, badHash) {
		t.Fatal("VerifyToken returned true for modified hash")
	}
	if VerifyToken(raw, [32]byte{}) {
		t.Fatal("VerifyToken returned true for zero hash")
	}

	// Modify first character of valid token -> fails VerifyToken.
	altChar := byte('A')
	if raw[0] == 'A' {
		altChar = 'B'
	}
	badRaw := string(altChar) + raw[1:]
	if VerifyToken(badRaw, hash) {
		t.Fatal("VerifyToken returned true for different token")
	}
}

func TestHashTokenRejectsInvalid(t *testing.T) {
	validRaw, _, err := NewPlayerToken()
	if err != nil {
		t.Fatalf("NewPlayerToken() error = %v", err)
	}

	// Construct non-canonical trailing bits: 43rd char in raw base64url encodes 4 data bits + 2 padding bits.
	// Taking a valid 43-char token and flipping bit 0 of the last 6-bit value makes it non-canonical.
	rawBytes, err := base64.RawURLEncoding.DecodeString(validRaw)
	if err != nil {
		t.Fatalf("decode valid token: %v", err)
	}
	const urlAlphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
	lastIdx := strings.IndexByte(urlAlphabet, validRaw[42])
	nonCanonical := validRaw[:42] + string(urlAlphabet[lastIdx^0x01])
	_ = rawBytes

	cases := []struct {
		name  string
		token string
	}{
		{"empty", ""},
		{"too_short", validRaw[:42]},
		{"too_long", validRaw + "A"},
		{"padded", validRaw[:42] + "="},
		{"std_plus", "+" + validRaw[1:]},
		{"std_slash", "/" + validRaw[1:]},
		{"newline", "\n" + validRaw[1:]},
		{"cr", "\r" + validRaw[1:]},
		{"non_canonical_padding_bits", nonCanonical},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			h, ok := HashToken(tc.token)
			if ok || h != ([32]byte{}) {
				t.Fatalf("HashToken(%q) = (%x, %v), want (zero, false)", tc.name, h, ok)
			}
			if VerifyToken(tc.token, sha256.Sum256([]byte(tc.token))) {
				t.Fatalf("VerifyToken(%q) = true, want false", tc.name)
			}
		})
	}
}

func TestRandomErrorPropagationWithoutSecretLeak(t *testing.T) {
	sentinel := errors.New("entropy failure")

	if id, err := newPlayerIDFrom(failingReader{err: sentinel}); err == nil || id != "" {
		t.Fatalf("newPlayerIDFrom expected error, got id=%q err=%v", id, err)
	}
	if code, err := newSessionCodeFrom(failingReader{err: sentinel}); err == nil || code != "" {
		t.Fatalf("newSessionCodeFrom expected error, got code=%q err=%v", code, err)
	}
	if code, err := newSessionCodeFrom(bytes.NewReader([]byte{250, 251})); !errors.Is(err, io.EOF) || code != "" {
		t.Fatalf("newSessionCodeFrom partial EOF expected io.EOF, got code=%q err=%v", code, err)
	}
	if code, err := newSessionCodeFrom(zeroReader{}); !errors.Is(err, io.ErrNoProgress) || code != "" {
		t.Fatalf("newSessionCodeFrom zeroReader expected io.ErrNoProgress, got code=%q err=%v", code, err)
	}

	// Provide partial bytes then EOF -> must fail and return empty raw/zero hash.
	partial := bytes.NewReader([]byte("secret-prefix-must-not-leak"))
	raw, hash, err := newPlayerTokenFrom(partial)
	if err == nil {
		t.Fatal("newPlayerTokenFrom expected error on short read")
	}
	if raw != "" || hash != ([32]byte{}) {
		t.Fatalf("newPlayerTokenFrom leaked partial output on error: raw=%q hash=%x", raw, hash)
	}
	if strings.Contains(err.Error(), "secret-prefix") {
		t.Fatalf("error message leaked input bytes: %v", err)
	}

	// Nil reader checks.
	if _, err := newPlayerIDFrom(nil); err == nil {
		t.Fatal("expected error for nil reader in newPlayerIDFrom")
	}
	if _, err := newSessionCodeFrom(nil); err == nil {
		t.Fatal("expected error for nil reader in newSessionCodeFrom")
	}
	if _, _, err := newPlayerTokenFrom(nil); err == nil {
		t.Fatal("expected error for nil reader in newPlayerTokenFrom")
	}
}
