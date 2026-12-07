# QuickSeek — Go backend

Real-time server for **QuickSeek**, a multiplayer scavenger hunt where objects are recognized on the phone.
The full API contract used by the Flutter app is in [`docs/api.md`](docs/api.md) (in French).

---

## 1. Architecture and design choices

### Overview

The backend is a **single Go binary with no database**: every session lives in memory and is cleaned up automatically once it expires.

```text
HTTP / REST (internal/api)  ──┐
                              ├──▶  game.Manager ──▶ game.Session (1 actor goroutine per session)
WebSocket   (internal/ws)   ──┘                            │
                                                           ├── internal/mission (JSON catalog + draw)
                                                           ├── internal/auth    (codes & SHA-256 tokens)
                                                           └── internal/clock   (real / fake clock)
```

### Key technical decisions

| Topic | Choice | Reason |
| --- | --- | --- |
| **Stack** | Go 1.27 (`net/http.ServeMux`), `github.com/coder/websocket`, `golang.org/x/time/rate`, `log/slog` | Only 2 external dependencies, small static binary (~10 MB) |
| **Concurrency** | **Actor** model: 1 goroutine per `game.Session` | Every change goes through a single channel; no race between timers, REST requests and WebSocket |
| **Decoupling** | `api` and `ws` depend on `game`, never the other way around | `internal/game` is fully testable without an HTTP server or `time.Sleep`, thanks to `clock.Fake` |
| **Real time** | Actions over **REST**, broadcast over **WebSocket** | Critical actions (submitting a find) are idempotent, retryable and independent of the socket state |
| **Reconnection** | Full `session_snapshot` sent atomically on attach | The client replaces its whole local state on every reconnection, with no complex resync logic |
| **WS serialization** | `ws.PrepareEvent` encodes each JSON event **once** per broadcast | Avoids serializing N times for N players; bounded queue (64 messages) with close code `4009` for slow clients |
| **Identity** | Secret token per player (`crypto/rand`, 32 bytes base64url); only its **SHA-256** is stored | No account needed, instant reconnection, no secret ever logged |
| **ML flexibility** | `modelClass` + optional `acceptedClasses`, normalized comparison (trimmed, case-insensitive), overridable with `CATALOG_PATH` | The on-device model can change or be tuned without breaking the API |
| **Dynamic schema** | `GET /v1/settings/schema` exposes types, bounds, `visibleWhen`, `minItems`/`maxItems` and resolved `presets` | The Flutter settings screen is driven by the server |
| **Resilience** | `recover()` in the session actor and WS loops; graceful shutdown (`SIGINT`/`SIGTERM` → `server_shutdown` + close code `1012`) | A single panic never brings the server down; clients can tell a restart from a network drop |
| **Deployment** | Multi-stage `Dockerfile` (`distroless/static:nonroot`), Fly.io (`quickseek` app, 1 machine, `auto_stop_machines = "off"`), GitHub Actions (CI on `main`/`prod`, deploy on `prod`) | In-memory state requires a single instance |

---

## 2. Run, test and deploy

```bash
cd backend

# Start the server locally (port 8080 by default)
go run ./cmd/server

# Play a full simulated game with 3 bots over 2 rounds
go run ./cmd/fakeplayer -bots 3 -rounds 2

# Make bots join an existing session
go run ./cmd/fakeplayer -code 7KXQ2M -bots 3

# Static checks and unit tests
go vet ./...
go test ./...

# Tests with the race detector (needs gcc, or use Docker)
make race-docker

# Build the Docker image
docker build -t quickseek-backend .
```

Deployment: a push to the `prod` branch deploys to Fly.io through GitHub Actions. Manual deploy: `fly deploy --remote-only --ha=false`. The app must always run on exactly **one** machine.

---

## 3. Using the API (full examples)

All game routes live under `/v1`, in UTF-8 JSON with `camelCase` keys.
Authenticated routes expect `Authorization: Bearer <playerToken>`.

### Endpoints

| Method | Route | Auth | Role |
| --- | --- | --- | --- |
| `GET` | `/healthz` | — | Server status (`sessions`, `connections`, `uptimeSec`) |
| `GET` | `/debug/sessions` | `ADMIN_TOKEN` (otherwise `404`) | Active session diagnostics |
| `GET` | `/v1/settings/schema` | — | Schema of the 9 settings + presets (`classic`, `quick`, `demo`) |
| `GET` | `/v1/missions/catalog` | — | Mission catalog (`label`/`hint` as `{fr, en}`) |
| `POST` | `/v1/sessions` | — | Create a session (the creator becomes host) |
| `GET` | `/v1/sessions/{code}/preview` | — | Check a code before joining |
| `POST` | `/v1/sessions/{code}/players` | — | Join a session |
| `GET` | `/v1/sessions/{code}` | player | Full snapshot (`SessionSnapshot`) |
| `DELETE` | `/v1/sessions/{code}/players/me` | player | Leave the session |
| `DELETE` | `/v1/sessions/{code}/players/{playerId}` | host | Kick a player |
| `PATCH` | `/v1/sessions/{code}/settings` | host | Change settings (in the lobby) |
| `POST` | `/v1/sessions/{code}/start` | host | Start the game (`202 Accepted`) |
| `POST` | `/v1/sessions/{code}/skip` | host | Skip the current round (`round_active`) |
| `POST` | `/v1/sessions/{code}/completions` | player | Submit the current mission (idempotent) |
| `GET` | `/v1/sessions/{code}/scoreboard` | player | Current ranking |
| `POST` | `/v1/sessions/{code}/end` | host | End the game immediately |
| `POST` | `/v1/sessions/{code}/restart` | host | Go back to the lobby with the same players |
| `GET` | `/v1/sessions/{code}/ws` | player | Real-time WebSocket connection |

### Typical flow with `curl`

#### 1. Create a session (with the `demo` preset)
```bash
curl -s -X POST http://localhost:8080/v1/sessions \
  -H "Content-Type: application/json" \
  -d '{"nickname":"Alice","preset":"demo","settings":{"roundCount":3}}'
```
`201 Created` response:
```json
{
  "session": { "code": "7KXQ2M", "state": "lobby", "hostId": "p_...", "...": "..." },
  "playerId": "p_K3M9QZ7A",
  "playerToken": "q3Zr...43_characters...",
  "wsUrl": "wss://quickseek.fly.dev/v1/sessions/7KXQ2M/ws"
}
```

#### 2. Check the code, then join
```bash
curl -s http://localhost:8080/v1/sessions/7KXQ2M/preview

curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/players \
  -H "Content-Type: application/json" \
  -d '{"nickname":"Bob"}'
```

#### 3. Change settings (host only, in the lobby)
```bash
curl -s -X PATCH http://localhost:8080/v1/sessions/7KXQ2M/settings \
  -H "Authorization: Bearer $HOST_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"roundDurationSec":60,"scoringMode":"ranked"}'
```

#### 4. Start the game
```bash
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/start \
  -H "Authorization: Bearer $HOST_TOKEN"
```

#### 5. Submit a mission detected by the camera
```bash
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/completions \
  -H "Authorization: Bearer $BOB_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "roundNumber": 1,
    "missionId": "m_X3P9QZ7A",
    "detectedClass": "cup",
    "confidence": 0.85,
    "clientRequestId": "8f14e45f-ceea-4e7a-9e6b-1c0d3a2b5f10"
  }'
```
`200 OK` response:
```json
{
  "alreadyCompleted": false,
  "completion": {
    "playerId": "p_...",
    "nickname": "Bob",
    "receivedAt": "2026-11-29T15:05:12.340Z",
    "elapsedMs": 12340,
    "rank": 1,
    "points": 100,
    "confidence": 0.85
  },
  "totalScore": 100,
  "missionsFound": 1
}
```

#### 6. Skip a round, read the ranking, end or replay
```bash
# Skip the current round (host)
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/skip -H "Authorization: Bearer $HOST_TOKEN"

# Read the ranking
curl -s http://localhost:8080/v1/sessions/7KXQ2M/scoreboard -H "Authorization: Bearer $BOB_TOKEN"

# End / replay (host)
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/end     -H "Authorization: Bearer $HOST_TOKEN"
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/restart -H "Authorization: Bearer $HOST_TOKEN"
```

---

## 4. WebSocket connection (real time)

URL: `GET /v1/sessions/{code}/ws`
Auth: `Authorization: Bearer <playerToken>` header (or `?token=<playerToken>` as a fallback).

1. On connection, the server sends `session_snapshot` (full state + `selfPlayerId`).
2. Every event uses the envelope `{ "type": "...", "seq": 42, "serverTime": "...", "data": { ... } }`.
3. The client can send `{"type":"ping"}` and receives `{"type":"pong", ...}`.
4. **Important close codes**:
   - `4001` (invalid token), `4004` (session not found), `4010` (kicked), `4011` (session closed) → **final** (clear the local session and go back to the menu).
   - `4008` (replaced by a newer connection from the same player) → do nothing.
   - `4009` (queue full), `1001` (ping timeout), `1012` (server restart) → reconnect.

---

## 5. Main environment variables

| Variable | Default | Use |
| --- | --- | --- |
| `PORT` | `8080` | HTTP listen port |
| `PUBLIC_BASE_URL` | `https://quickseek.fly.dev` | Base used to build `wsUrl` |
| `ALLOWED_ORIGINS` | `http://localhost`, `http://localhost:*`, `http://127.0.0.1`, `http://127.0.0.1:*` | HTTP CORS + allowed WS origins (`*` allows everything) |
| `ADMIN_TOKEN` | empty | Enables `GET /debug/sessions` when set (`404` otherwise) |
| `CATALOG_PATH` | empty | Path to an external `catalog.json` that overrides the embedded catalog |
| `RATE_LIMIT_DISABLED` | `false` | Set to `true` to disable rate limits during load tests |
| `MIN_COMPLETION_DELAY` | `1s` | Minimum delay between round start and a submission |
| `LOBBY_DISCONNECT_GRACE` | `10m` | In the lobby, how long a disconnected player (locked phone) keeps their spot |
| `LOBBY_HOST_GRACE` / `HOST_GRACE` | `3m` / `30s` | Delay before handing a disconnected host's role to someone else, in the lobby / during the game |
| `LOG_LEVEL` | `info` | `debug`, `info`, `warn`, `error` |

The full list of variables (TTLs, grace periods, per-IP and per-player limits) is documented in [`docs/api.md`](docs/api.md).
