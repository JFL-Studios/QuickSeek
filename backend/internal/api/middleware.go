package api

import (
	"bufio"
	"context"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"net"
	"net/http"
	"path"
	"runtime/debug"
	"strconv"
	"strings"
	"sync"
	"time"

	"golang.org/x/time/rate"
)

const maxBodyBytes = 8 << 10

type ctxKey int

const requestIDKey ctxKey = 1

func requestIDFrom(ctx context.Context) string {
	v, _ := ctx.Value(requestIDKey).(string)
	return v
}

func newRequestID() string {
	var b [8]byte
	_, _ = rand.Read(b[:])
	return hex.EncodeToString(b[:])
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	if v != nil {
		_ = json.NewEncoder(w).Encode(v)
	}
}

// decodeJSON reads a body of at most 8 KB, rejecting unknown fields. An empty body is allowed if allowEmpty.
func decodeJSON(w http.ResponseWriter, r *http.Request, dst any, allowEmpty bool) bool {
	r.Body = http.MaxBytesReader(w, r.Body, maxBodyBytes)
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()
	if err := dec.Decode(dst); err != nil {
		if errors.Is(err, io.EOF) && allowEmpty {
			return true
		}
		var mbe *http.MaxBytesError
		if errors.As(err, &mbe) {
			writeError(w, r, http.StatusRequestEntityTooLarge, "VALIDATION_ERROR", "request body too large", "")
			return false
		}
		writeError(w, r, http.StatusBadRequest, "VALIDATION_ERROR", "invalid JSON body: "+err.Error(), "")
		return false
	}
	if dec.More() {
		writeError(w, r, http.StatusBadRequest, "VALIDATION_ERROR", "unexpected data after JSON body", "")
		return false
	}
	return true
}

// statusRecorder captures the response status while still supporting WebSocket hijacking.
type statusRecorder struct {
	http.ResponseWriter
	status int
}

func (s *statusRecorder) WriteHeader(code int) {
	if s.status == 0 {
		s.status = code
	}
	s.ResponseWriter.WriteHeader(code)
}

func (s *statusRecorder) Write(b []byte) (int, error) {
	if s.status == 0 {
		s.status = http.StatusOK
	}
	return s.ResponseWriter.Write(b)
}

func (s *statusRecorder) Unwrap() http.ResponseWriter { return s.ResponseWriter }

func (s *statusRecorder) Hijack() (net.Conn, *bufio.ReadWriter, error) {
	h, ok := s.ResponseWriter.(http.Hijacker)
	if !ok {
		return nil, nil, fmt.Errorf("hijack not supported")
	}
	if s.status == 0 {
		s.status = http.StatusSwitchingProtocols
	}
	return h.Hijack()
}

// withCommon applies request id, recover, logging and CORS.
func withCommon(next http.Handler, origins []string) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		start := time.Now()
		rid := r.Header.Get("X-Request-Id")
		if rid == "" || len(rid) > 64 {
			rid = newRequestID()
		}
		w.Header().Set("X-Request-Id", rid)
		r = r.WithContext(context.WithValue(r.Context(), requestIDKey, rid))
		rec := &statusRecorder{ResponseWriter: w}

		defer func() {
			if p := recover(); p != nil {
				slog.Error("panic", "panic", fmt.Sprint(p), "stack", string(debug.Stack()), "requestId", rid)
				if rec.status == 0 {
					writeError(rec, r, http.StatusInternalServerError, "INTERNAL", "internal server error", "")
				}
			}
			// r.URL.Path never contains the query string, so ?token= is never logged.
			slog.Info("http", "method", r.Method, "path", r.URL.Path, "status", rec.status,
				"durMs", time.Since(start).Milliseconds(), "ip", clientIP(r), "requestId", rid)
		}()

		if origin := r.Header.Get("Origin"); origin != "" && originAllowed(origin, origins) {
			h := w.Header()
			h.Set("Access-Control-Allow-Origin", origin)
			h.Add("Vary", "Origin")
			h.Set("Access-Control-Allow-Headers", "Authorization, Content-Type, X-Request-Id")
			h.Set("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS")
			h.Set("Access-Control-Expose-Headers", "X-Request-Id, Retry-After")
			h.Set("Access-Control-Max-Age", "600")
			if r.Method == http.MethodOptions {
				rec.WriteHeader(http.StatusNoContent)
				return
			}
		}
		next.ServeHTTP(rec, r)
	})
}

// originAllowed matches the full origin (scheme://host[:port]) against ALLOWED_ORIGINS patterns.
func originAllowed(origin string, patterns []string) bool {
	origin = strings.ToLower(strings.TrimRight(origin, "/"))
	for _, p := range patterns {
		if p == "*" {
			return true
		}
		if ok, _ := path.Match(strings.ToLower(p), origin); ok {
			return true
		}
	}
	return false
}

// clientIP prefers Fly-Client-IP (set by the Fly proxy), then the socket address.
func clientIP(r *http.Request) string {
	if ip := strings.TrimSpace(r.Header.Get("Fly-Client-IP")); ip != "" {
		return ip
	}
	host, _, err := net.SplitHostPort(r.RemoteAddr)
	if err != nil {
		return r.RemoteAddr
	}
	return host
}

// keyedLimiter holds one token bucket per key (IP or player) and evicts idle entries.
type keyedLimiter struct {
	mu       sync.Mutex
	limit    rate.Limit
	burst    int
	disabled bool
	m        map[string]*limEntry
	lastGC   time.Time
}

type limEntry struct {
	l    *rate.Limiter
	seen time.Time
}

func newKeyedLimiter(perMin, burst int, disabled bool) *keyedLimiter {
	if burst <= 0 {
		burst = max(1, perMin/6)
	}
	return &keyedLimiter{
		limit: rate.Limit(float64(perMin) / 60), burst: burst, disabled: disabled,
		m: make(map[string]*limEntry),
	}
}

// allow reports whether key may proceed; otherwise returns the suggested retry delay.
func (k *keyedLimiter) allow(key string) (bool, time.Duration) {
	if k.disabled {
		return true, 0
	}
	now := time.Now()
	k.mu.Lock()
	defer k.mu.Unlock()
	if now.Sub(k.lastGC) > 5*time.Minute {
		for key, e := range k.m {
			if now.Sub(e.seen) > 10*time.Minute {
				delete(k.m, key)
			}
		}
		k.lastGC = now
	}
	e := k.m[key]
	if e == nil {
		e = &limEntry{l: rate.NewLimiter(k.limit, k.burst)}
		k.m[key] = e
	}
	e.seen = now
	res := e.l.ReserveN(now, 1)
	if !res.OK() {
		return false, time.Minute
	}
	if d := res.DelayFrom(now); d > 0 {
		res.CancelAt(now)
		return false, d
	}
	return true, 0
}

func writeRateLimited(w http.ResponseWriter, r *http.Request, retry time.Duration) {
	secs := int(retry.Seconds() + 0.999)
	if secs < 1 {
		secs = 1
	}
	w.Header().Set("Retry-After", strconv.Itoa(secs))
	writeError(w, r, http.StatusTooManyRequests, "RATE_LIMITED", "too many requests", "")
}

// limitByIP wraps h with a per-IP limiter.
func limitByIP(l *keyedLimiter, h http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if ok, retry := l.allow(clientIP(r)); !ok {
			writeRateLimited(w, r, retry)
			return
		}
		h(w, r)
	}
}

// connCounter caps concurrent WebSocket connections per IP and globally.
type connCounter struct {
	mu       sync.Mutex
	perIP    map[string]int
	total    int
	maxPerIP int
	maxTotal int
	disabled bool
}

func (c *connCounter) acquire(ip string) (ok bool, global bool) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.total >= c.maxTotal {
		return false, true
	}
	if !c.disabled && c.perIP[ip] >= c.maxPerIP {
		return false, false
	}
	c.perIP[ip]++
	c.total++
	return true, false
}

func (c *connCounter) release(ip string) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.total--
	if c.perIP[ip]--; c.perIP[ip] <= 0 {
		delete(c.perIP, ip)
	}
}
