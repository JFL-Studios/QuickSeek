# QuickSeek — Backend Go

Serveur backend temps réel de **QuickSeek** (chasse aux objets multijoueur assistée par détection ML côté mobile).  
Le contrat d'API complet destiné à l'équipe Flutter est dans [`docs/api.md`](docs/api.md).

---

## 1. Architecture et choix d'implémentation

### Vue d'ensemble

Le backend est un **binaire Go unique, sans base de données** : toutes les sessions vivent en mémoire vive et sont nettoyées automatiquement après expiration.

```text
HTTP / REST (internal/api)  ──┐
                              ├──▶  game.Manager ──▶ game.Session (1 goroutine acteur / session)
WebSocket   (internal/ws)   ──┘                            │
                                                           ├── internal/mission (catalogue JSON + tirage)
                                                           ├── internal/auth    (codes & jetons SHA-256)
                                                           └── internal/clock   (horloge réelle / factice)
```

### Décisions techniques clés

| Sujet | Choix retenu | Raison |
| --- | --- | --- |
| **Stack** | Go 1.22+ (`net/http.ServeMux`), `github.com/coder/websocket`, `golang.org/x/time/rate`, `log/slog` | 2 dépendances externes seulement, binaire statique minimal (~10 Mo) |
| **Concurrence** | Modèle **acteur** : 1 goroutine par `game.Session` | Toute mutation passe par un canal unique ; aucune race condition entre minuteurs, requêtes REST et WebSocket |
| **Découplage** | `api` et `ws` dépendent de `game`, jamais l'inverse | `internal/game` est 100 % testable sans serveur HTTP ni `time.Sleep` grâce à `clock.Fake` |
| **Temps réel** | Actions par **REST**, diffusion par **WebSocket** | Les actions critiques (validation de mission) sont idempotentes, retentables et indépendantes de l'état du socket |
| **Reconnexion** | `session_snapshot` complet envoyé atomiquement à l'attachement | Le client remplace tout son état local à chaque reconnexion sans logique de resynchronisation complexe |
| **Sérialisation WS** | `ws.PrepareEvent` encode chaque événement JSON **une seule fois** par diffusion | Évite de re-sérialiser N fois pour N joueurs ; file bornée (64 messages) avec fermeture `4009` pour les clients lents |
| **Identité** | Jeton secret par joueur (`crypto/rand`, 32 octets base64url), seul le **SHA-256** est stocké | Zéro compte requis, reconnexion immédiate, aucun secret logué |
| **Souplesse ML** | `modelClass` + `acceptedClasses` optionnel, comparaison normalisée (`trim` + insensible à la casse), surcharge possible via `CATALOG_PATH` | Permet de changer ou d'ajuster le modèle ML Flutter (YOLO, ML Kit, MobileCLIP…) sans casser l'API |
| **Schéma dynamique** | `GET /v1/settings/schema` expose types, bornes, `visibleWhen`, `minItems`/`maxItems` et `presets` résolus | L'écran de configuration Flutter peut être piloté par le serveur |
| **Résilience** | `recover()` dans l'acteur de session et les boucles WS ; arrêt propre (`SIGINT`/`SIGTERM` → `server_shutdown` + fermeture `1012`) | Une panique isolée ne fait jamais tomber le serveur ; les clients savent distinguer un redémarrage d'une coupure réseau |
| **Déploiement** | `Dockerfile` multi-stage (`distroless/static:nonroot`), Fly.io (`quickseek`, région `yul`, 1 machine, `auto_stop_machines = "off"`), GitHub Actions (CI sur `main`/`prod`, deploy sur `prod`) | État en mémoire garanti sur une instance unique |

---

## 2. Lancer, tester et déployer

```bash
cd backend

# Démarrer le serveur en local (port 8080 par défaut)
go run ./cmd/server

# Lancer une partie complète simulée avec 3 bots sur 2 manches
go run ./cmd/fakeplayer -bots 3 -rounds 2

# Faire rejoindre des bots dans une session existante
go run ./cmd/fakeplayer -code 7KXQ2M -bots 3

# Vérifications statiques et tests unitaires
go vet ./...
go test ./...

# Tests avec détecteur de race (nécessite gcc, ou via Docker)
make race-docker

# Construire l'image Docker
docker build -t quickseek-backend .
```

---

## 3. Comment utiliser l'API (exemples complets)

Toutes les routes métier sont sous `/v1`, en JSON UTF-8 `camelCase`.  
Les routes authentifiées attendent `Authorization: Bearer <playerToken>`.

### Liste des endpoints

| Méthode | Route | Auth | Rôle |
| --- | --- | --- | --- |
| `GET` | `/healthz` | — | État du serveur (`sessions`, `connections`, `uptimeSec`) |
| `GET` | `/debug/sessions` | `ADMIN_TOKEN` (sinon `404`) | Diagnostic des sessions actives |
| `GET` | `/v1/settings/schema` | — | Schéma des 15 paramètres + presets (`classic`, `quick`, `demo`) |
| `GET` | `/v1/missions/catalog` | — | Catalogue des missions (`label`/`hint` en `{fr, en}`) |
| `POST` | `/v1/sessions` | — | Créer une session (le créateur devient hôte) |
| `GET` | `/v1/sessions/{code}/preview` | — | Vérifier un code avant de rejoindre |
| `POST` | `/v1/sessions/{code}/players` | — | Rejoindre une session |
| `GET` | `/v1/sessions/{code}` | joueur | Instantané complet (`SessionSnapshot`) |
| `DELETE` | `/v1/sessions/{code}/players/me` | joueur | Quitter la session |
| `DELETE` | `/v1/sessions/{code}/players/{playerId}` | hôte | Exclure un joueur |
| `PATCH` | `/v1/sessions/{code}/settings` | hôte | Modifier les paramètres (en lobby) |
| `POST` | `/v1/sessions/{code}/start` | hôte | Démarrer la partie (`202 Accepted`) |
| `POST` | `/v1/sessions/{code}/skip` | hôte | Passer la manche en cours (`round_active`) |
| `POST` | `/v1/sessions/{code}/completions` | joueur | Valider la mission en cours (idempotent) |
| `GET` | `/v1/sessions/{code}/scoreboard` | joueur | Classement courant |
| `POST` | `/v1/sessions/{code}/end` | hôte | Terminer la partie immédiatement |
| `POST` | `/v1/sessions/{code}/restart` | hôte | Revenir au lobby avec les mêmes joueurs |
| `GET` | `/v1/sessions/{code}/ws` | joueur | Connexion WebSocket temps réel |

### Parcours type avec `curl`

#### 1. Créer une session (avec preset `demo`)
```bash
curl -s -X POST http://localhost:8080/v1/sessions \
  -H "Content-Type: application/json" \
  -d '{"nickname":"Alice","preset":"demo","settings":{"roundCount":3}}'
```
Réponse `201 Created` :
```json
{
  "session": { "code": "7KXQ2M", "state": "lobby", "hostId": "p_...", "...": "..." },
  "playerId": "p_K3M9QZ7A",
  "playerToken": "q3Zr...43_caracteres...",
  "wsUrl": "wss://quickseek.fly.dev/v1/sessions/7KXQ2M/ws"
}
```

#### 2. Vérifier le code puis rejoindre
```bash
curl -s http://localhost:8080/v1/sessions/7KXQ2M/preview

curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/players \
  -H "Content-Type: application/json" \
  -d '{"nickname":"Bob"}'
```

#### 3. Modifier les paramètres (hôte uniquement, en lobby)
```bash
curl -s -X PATCH http://localhost:8080/v1/sessions/7KXQ2M/settings \
  -H "Authorization: Bearer $HOST_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"roundDurationSec":60,"scoringMode":"ranked"}'
```

#### 4. Démarrer la partie
```bash
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/start \
  -H "Authorization: Bearer $HOST_TOKEN"
```

#### 5. Valider une mission détectée par la caméra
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
Réponse `200 OK` :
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

#### 6. Passer une manche, consulter le classement, terminer ou rejouer
```bash
# Passer la manche en cours (hôte)
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/skip -H "Authorization: Bearer $HOST_TOKEN"

# Lire le classement
curl -s http://localhost:8080/v1/sessions/7KXQ2M/scoreboard -H "Authorization: Bearer $BOB_TOKEN"

# Terminer / Rejouer (hôte)
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/end     -H "Authorization: Bearer $HOST_TOKEN"
curl -s -X POST http://localhost:8080/v1/sessions/7KXQ2M/restart -H "Authorization: Bearer $HOST_TOKEN"
```

---

## 4. Connexion WebSocket (temps réel)

URL : `GET /v1/sessions/{code}/ws`  
Auth : en-tête `Authorization: Bearer <playerToken>` (ou `?token=<playerToken>` en secours).

1. Dès la connexion, le serveur envoie `session_snapshot` (état complet + `selfPlayerId`).
2. Tous les événements suivent l'enveloppe `{ "type": "...", "seq": 42, "serverTime": "...", "data": { ... } }`.
3. Le client peut envoyer `{"type":"ping"}` → reçoit `{"type":"pong", ...}`.
4. **Codes de fermeture importants** :
   - `4001` (jeton invalide), `4004` (session introuvable), `4010` (exclu), `4011` (session fermée) → **définitifs** (effacer la session locale et revenir au menu).
   - `4008` (remplacé par une connexion plus récente du même joueur) → ne rien faire.
   - `4009` (file pleine), `1001` (ping expiré), `1012` (redémarrage serveur) → se reconnecter.

---

## 5. Variables d'environnement principales

| Variable | Défaut | Usage |
| --- | --- | --- |
| `PORT` | `8080` | Port d'écoute HTTP |
| `PUBLIC_BASE_URL` | `https://quickseek.fly.dev` | Base pour générer `wsUrl` |
| `ALLOWED_ORIGINS` | `http://localhost`, `http://localhost:*`, `http://127.0.0.1`, `http://127.0.0.1:*` | CORS HTTP + origines WS autorisées (`*` pour tout autoriser) |
| `ADMIN_TOKEN` | vide | Active `GET /debug/sessions` quand défini (`404` sinon) |
| `CATALOG_PATH` | vide | Chemin d'un `catalog.json` externe surchargeant le catalogue embarqué |
| `RATE_LIMIT_DISABLED` | `false` | Mettre `true` pour désactiver les limites de débit en tests de charge |
| `MIN_COMPLETION_DELAY` | `1s` | Délai minimum entre début de manche et validation |
| `LOBBY_DISCONNECT_GRACE` | `10m` | En lobby, durée pendant laquelle un joueur déconnecté (téléphone verrouillé) garde sa place |
| `LOBBY_HOST_GRACE` / `HOST_GRACE` | `3m` / `30s` | Délai avant de transférer le rôle d'hôte déconnecté, en lobby / pendant la partie |
| `LOG_LEVEL` | `info` | `debug`, `info`, `warn`, `error` |

La liste exhaustive des variables (TTL, délais de grâce, limites par IP/joueur) est documentée dans [`docs/api.md`](docs/api.md).
