package api

import (
	"crypto/subtle"
	"net/http"
	"strings"
)

// bearerToken extracts the raw player token from "Authorization: Bearer <token>".
func bearerToken(r *http.Request) string {
	h := strings.TrimSpace(r.Header.Get("Authorization"))
	if len(h) > 7 && strings.EqualFold(h[:7], "bearer ") {
		return strings.TrimSpace(h[7:])
	}
	return ""
}

// requireToken writes 401 and returns "" when no bearer token is present.
func requireToken(w http.ResponseWriter, r *http.Request) string {
	tok := bearerToken(r)
	if tok == "" {
		writeError(w, r, http.StatusUnauthorized, "UNAUTHORIZED", "missing bearer token", "")
	}
	return tok
}

// checkAdmin returns true only when adminToken is non-empty and matches the bearer / X-Admin-Token header.
func checkAdmin(r *http.Request, adminToken string) bool {
	if adminToken == "" {
		return false
	}
	got := bearerToken(r)
	if got == "" {
		got = r.Header.Get("X-Admin-Token")
	}
	return subtle.ConstantTimeCompare([]byte(got), []byte(adminToken)) == 1
}
