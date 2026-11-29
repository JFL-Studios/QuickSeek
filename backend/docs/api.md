# QuickSeek — Contrat d'API backend (v1)

Référence commune entre le backend Go (`backend/`) et l'app Flutter (`app/`).

- Base URL prod : `https://quickseek.fly.dev` (configurable via `PUBLIC_BASE_URL`). Local : `http://localhost:8080`.
- Toutes les routes métier sont sous `/v1`. JSON UTF-8, clés en camelCase.
- Dates : RFC 3339 UTC en millisecondes, ex. `2026-11-29T15:04:05.123Z`. **Le serveur fait foi pour l'heure.**
- Corps de requête : 8 Ko max, champs inconnus refusés (`VALIDATION_ERROR`).
- Chaque réponse porte `X-Request-Id` (renvoyé si fourni par le client, sinon généré).
- Champs traduisibles (`label`, `hint`, `description`) : toujours un objet `{ "fr": "...", "en": "..." }`. L'app choisit la langue.

## Authentification

Pas de compte. Créer ou rejoindre une session renvoie `playerId` + `playerToken` (secret, 43 caractères base64url).
L'app le garde localement et l'envoie :

- REST : `Authorization: Bearer <playerToken>`
- WebSocket : même en-tête, ou `?token=<playerToken>` en secours (jamais logué).

Le serveur ne stocke que le SHA-256 du jeton. Pour revenir après une coupure, l'app se reconnecte simplement au WebSocket avec le même jeton : elle reçoit un `session_snapshot` complet.

## Format d'erreur

```json
{ "error": { "code": "NICKNAME_TAKEN", "message": "nickname is already taken", "field": "nickname", "requestId": "a1b2c3d4e5f60718" } }
```

| Code | HTTP | Sens |
| --- | --- | --- |
| `VALIDATION_ERROR` | 400 | Corps ou paramètre invalide (`field` indique lequel) |
| `UNAUTHORIZED` | 401 | Jeton absent ou invalide |
| `NOT_HOST` | 403 | Action réservée à l'hôte |
| `PLAYER_NOT_ACTIVE` | 403 | Joueur parti ou exclu |
| `SESSION_NOT_FOUND` | 404 | Code inconnu ou session fermée |
| `PLAYER_NOT_FOUND` | 404 | `playerId` inconnu |
| `NICKNAME_TAKEN` | 409 | Pseudo déjà utilisé dans la session |
| `SESSION_FULL` | 409 | `maxPlayers` atteint |
| `GAME_IN_PROGRESS` | 409 | Partie commencée et `allowLateJoin = false` |
| `SESSION_FINISHED` | 409 | Partie terminée |
| `INVALID_STATE` | 409 | Action interdite dans l'état courant |
| `NOT_ENOUGH_PLAYERS` | 409 | Moins de `minPlayers` joueurs actifs |
| `NOT_ENOUGH_MISSIONS` | 409 | Pas assez de missions pour `roundCount` sans répétition |
| `ROUND_NOT_ACTIVE` | 409 | Aucune manche en cours |
| `MISSION_MISMATCH` | 409 | `missionId` ≠ mission de la manche courante |
| `WRONG_CLASS` | 422 | `detectedClass` ne correspond pas à la mission |
| `LOW_CONFIDENCE` | 422 | `confidence` < `minConfidence` de la mission |
| `TOO_FAST` | 422 | Validation envoyée avant `MIN_COMPLETION_DELAY` (1 s) |
| `RATE_LIMITED` | 429 | Trop de requêtes (en-tête `Retry-After` en secondes) |
| `INTERNAL` | 500 | Erreur serveur |
| `SERVER_FULL` | 503 | Capacité globale atteinte |
| `TIMEOUT` | 503 | La session n'a pas répondu à temps |

## Routes REST

| Méthode et route | Auth | Succès | Description |
| --- | --- | --- | --- |
| `GET /healthz` | — | 200 | `{"status":"ok","sessions":3,"connections":9,"uptimeSec":120}` |
| `GET /debug/sessions` | `ADMIN_TOKEN` (requis ; `404` si non défini) | 200 | Diagnostic des sessions (sans secret) |
| `GET /v1/settings/schema` | — | 200 | Schéma des paramètres + presets |
| `GET /v1/missions/catalog` | — | 200 | `{"missions":[Mission…]}` |
| `POST /v1/sessions` | — | 201 | Créer une session (l'appelant devient hôte) |
| `GET /v1/sessions/{code}/preview` | — | 200 | Aperçu public avant de rejoindre |
| `POST /v1/sessions/{code}/players` | — | 201 | Rejoindre |
| `GET /v1/sessions/{code}` | joueur | 200 | `{"session": SessionSnapshot}` |
| `DELETE /v1/sessions/{code}/players/me` | joueur | 204 | Quitter |
| `DELETE /v1/sessions/{code}/players/{playerId}` | hôte | 204 | Exclure un joueur |
| `PATCH /v1/sessions/{code}/settings` | hôte | 200 | Modifier les paramètres (lobby) |
| `POST /v1/sessions/{code}/start` | hôte | 202 | Démarrer → `{"session": SessionSnapshot}` |
| `POST /v1/sessions/{code}/skip` | hôte | 200 | Passer la manche en cours (`round_active` seulement) |
| `POST /v1/sessions/{code}/completions` | joueur | 200 | Valider la mission |
| `GET /v1/sessions/{code}/scoreboard` | joueur | 200 | `{"scoreboard":[ScoreEntry…]}` |
| `POST /v1/sessions/{code}/end` | hôte | 200 | Terminer la partie |
| `POST /v1/sessions/{code}/restart` | hôte | 200 | Revenir au lobby (scores remis à zéro) |
| `GET /v1/sessions/{code}/ws` | joueur | 101 | WebSocket temps réel |

Le code de session (6 caractères parmi `ABCDEFGHJKMNPQRSTUVWXYZ23456789`) est insensible à la casse.

### Créer / rejoindre

```http
POST /v1/sessions
{ "nickname": "Alice", "preset": "quick", "settings": { "missionPools": ["indoor"] } }
```

`preset` et `settings` sont optionnels (`preset` est accepté au premier niveau comme dans `settings`). Rejoindre : `POST /v1/sessions/{code}/players` avec `{ "nickname": "Bob" }`.

Réponse 201 (création et ajout) :

```json
{
  "session": { "...": "SessionSnapshot" },
  "playerId": "p_K3M9QZ7A",
  "playerToken": "q3J…43 caractères…",
  "wsUrl": "wss://quickseek.fly.dev/v1/sessions/7KXQ2M/ws"
}
```

Pseudo : 1 à 24 caractères après suppression des espaces autour (sans caractères de contrôle), unique dans la session (insensible à la casse).
En lobby, un joueur qui part ou est exclu est retiré tout de suite ; un joueur déconnecté (téléphone verrouillé, réseau coupé) garde sa place 10 min (`LOBBY_DISCONNECT_GRACE`) et revient avec son jeton sans rien refaire. Au-delà, il est retiré et son pseudo est libéré.
En partie, il reste au classement (statut `left`/`kicked`) et son pseudo reste réservé jusqu'au `restart`.

### Aperçu

```json
{ "code": "7KXQ2M", "state": "lobby", "joinable": true, "playerCount": 3, "maxPlayers": 12,
  "allowLateJoin": true, "hostNickname": "Alice", "settings": { }, "createdAt": "…" }
```

### Paramètres (`PATCH /settings`)

Mise à jour partielle, tout ou rien. Option `"preset": "classic" | "quick" | "demo"` appliquée en premier, puis les autres champs.
Réponse : `{ "settings": Settings }` + événement `settings_updated`.

| Clé | Type | Défaut | Bornes |
| --- | --- | --- | --- |
| `roundCount` | int | 5 | 1–20 |
| `roundDurationSec` | int | 120 | 15–900 |
| `intermissionSec` | int | 5 | 3–60 |
| `countdownSec` | int | 3 | 0–10 |
| `minPlayers` | int | 1 | 1–`maxPlayers` |
| `maxPlayers` | int | 12 | 1–50, ≥ joueurs actifs |
| `allowLateJoin` | bool | true | |
| `scoringMode` | enum | `ranked` | `ranked` seulement (toujours présent dans la réponse ; absent du schéma) |
| `missionPools` | enum[] | [`outdoor`] | 1–3 valeurs sans doublon : `outdoor`, `indoor`, `motion` |
| `allowRepeatMissions` | bool | false | |

`Settings` contient aussi `preset` (le dernier preset appliqué, `classic` par défaut ; il reste quand on change un réglage isolé) et quatre valeurs **fixes**, en lecture seule :

| Clé | Valeur | Effet |
| --- | --- | --- |
| `pointsByRank` | [100, 75, 50] | Points des premiers rangs |
| `findPoints` | 25 | Points des rangs suivants |
| `endRoundWhenAllFound` | true | La manche finit quand tous les joueurs connectés ont réussi |
| `maxDifficulty` | 3 | Toutes les difficultés sont tirées |

Elles sont absentes du schéma, et un `PATCH` (ou une création) qui les envoie répond `VALIDATION_ERROR` (champ inconnu).

Presets : `classic` (défauts), `quick` (3 manches de 60 s), `demo` (`indoor` + `motion`, 12 manches de 45 s). Il n'y a plus de preset `motion` : les mouvements sont seulement un type d'objectif (`missionPools`).

**Mode démo** (`settings.preset = "demo"`) : seuls 12 objectifs (`targetId`) sont possibles, une fois chacun avec les réglages par défaut du preset :

- objets : `clock`, `wallet`, `phone`, `book`, `water_bottle`, `keyboard`, `watch`, `backpack` ;
- mouvements : `push_ups`, `jumps`, `six_seven`, `jumping_jacks`.

La restriction s'ajoute à `missionPools` et tient jusqu'au choix d'un autre preset (elle survit à `restart`). Plus de 12 manches sans répétition, ou `outdoor` seul, donnent donc `NOT_ENOUGH_MISSIONS`.

`GET /v1/settings/schema` permet de générer l'écran de configuration :

```json
{
  "version": 1,
  "settings": [
    { "key": "roundCount", "type": "int", "label": {"fr":"…","en":"…"}, "description": {"fr":"…","en":"…"},
      "default": 5, "min": 1, "max": 20 },
    { "key": "missionPools", "type": "enum_list", "default": ["outdoor"],
      "options": [ { "value": "outdoor", "label": {"fr":"…","en":"…"} } ] }
  ],
  "presets": [ { "id": "quick", "label": {"fr":"…","en":"…"}, "description": {"fr":"…","en":"…"}, "settings": { "...": "Settings complets" } } ]
}
```

Le schéma décrit 9 réglages : `roundCount`, `roundDurationSec`, `intermissionSec`, `countdownSec`, `minPlayers`, `maxPlayers`, `allowLateJoin`, `missionPools`, `allowRepeatMissions`.

Types : `int`, `bool`, `enum`, `int_list`, `enum_list`. Un champ avec `visibleWhen` n'est affiché que si les autres champs ont l'une des valeurs listées (aucun réglage actuel n'a besoin de `visibleWhen`, `enum` ni `int_list`, le client doit quand même les gérer).

### Valider une mission (`POST /completions`)

```json
{ "missionId": "m_X3P9QZ7A", "detectedClass": "stop sign", "confidence": 0.82,
  "roundNumber": 2, "clientRequestId": "6f1c…" }
```

- `roundNumber` et `clientRequestId` sont optionnels (corrélation dans les logs).
- Ordre des contrôles : limite de débit par joueur → jeton → manche active → `missionId` → classe → confiance → délai minimum.
- `detectedClass` est comparé sans tenir compte des espaces autour ni de la casse, à `modelClass` ou à l'une des `acceptedClasses`.
- Idempotent par (joueur, manche) : renvoyer la validation renvoie 200 avec `alreadyCompleted: true` et la validation d'origine.

```json
{ "alreadyCompleted": false,
  "completion": { "playerId": "p_…", "nickname": "Alice", "receivedAt": "…", "elapsedMs": 18342, "rank": 1, "points": 100, "confidence": 0.82 },
  "totalScore": 175, "missionsFound": 2 }
```

Points (mode unique « Classement », `ranked`) : `pointsByRank[rank-1]` pour les premiers rangs, puis `findPoints`. Les anciens modes `first_only` et `time_based` et le réglage `maxPoints` ont été retirés : un `PATCH` avec un autre `scoringMode` que `ranked` répond `VALIDATION_ERROR` (`field: "scoringMode"`), et `maxPoints` est refusé comme champ inconnu.

## Objets partagés

**Mission**

```json
{ "id": "m_X3P9QZ7A", "targetId": "stop_sign", "pool": "outdoor", "difficulty": 2,
  "label": { "fr": "Panneau stop", "en": "Stop sign" }, "hint": { "fr": "…", "en": "…" },
  "modelClass": "stop sign", "acceptedClasses": ["stop"], "minConfidence": 0.6 }
```

- `pool` : `outdoor` (extérieur), `indoor` (intérieur) ou `motion` (défis de mouvements).

**ScoreEntry** (identique partout : snapshot, scoreboard, `scoreboard_updated`, `round_ended`, `game_ended`)

```json
{ "rank": 1, "playerId": "p_…", "nickname": "Alice", "score": 175, "missionsFound": 2, "connected": true, "status": "active" }
```

Ordre : score ↓, missions trouvées ↓, temps cumulé ↑, arrivée ↑. Les joueurs `left`/`kicked` figurent au classement mais pas au podium.

**SessionSnapshot**

```json
{
  "code": "7KXQ2M", "state": "round_active", "hostId": "p_…", "selfPlayerId": "p_…",
  "settings": { }, "players": [ { "id": "p_…", "nickname": "Alice", "status": "active", "connected": true, "joinedAt": "…", "score": 100, "missionsFound": 1 } ],
  "scoreboard": [ ScoreEntry ],
  "countdown": { "countdownSec": 3, "startsAt": "…" },
  "round": { "number": 2, "totalRounds": 5, "mission": Mission, "startedAt": "…", "endsAt": "…",
             "endedAt": "…", "endReason": "all_found", "nextRoundAt": "…", "completions": [ … ] },
  "summary": { "reason": "completed", "finishedAt": "…", "podium": [ ScoreEntry ], "stats": GameStats },
  "seq": 42, "serverTime": "…", "createdAt": "…", "lastActivityAt": "…", "finishedAt": "…", "nextTransitionAt": "…"
}
```

- `countdown` seulement en `countdown`. `round` est `null` en lobby ; en `round_results` il contient `endedAt`, `endReason` et les résultats.
- `summary` n'est rempli qu'en `finished`.

**GameStats**

```json
{ "totalRoundsPlayed": 5, "totalCompletions": 12, "averageFindMs": 23110,
  "fastestFind": { "playerId": "p_…", "nickname": "Léo", "roundNumber": 2, "missionLabel": {"fr":"Tasse","en":"Cup"}, "elapsedMs": 12400 },
  "players": [ { "playerId": "p_…", "nickname": "Maya", "missionsFound": 4, "bestRank": 1, "averageFindMs": 31250 } ] }
```

- `fastestFind` vaut `null` si personne n'a rien trouvé.
- `players` contient tous les joueurs de la partie (y compris `left`/`kicked`) dans l'ordre d'arrivée ; `bestRank` et `averageFindMs` valent `null` pour un joueur qui n'a rien trouvé. Rien n'est conservé après la fermeture de la session.

## États de session

`lobby → countdown → round_active ⇄ round_results → finished`, plus `closed`.

- `start` (hôte, ≥ `minPlayers`) → `countdown` (direct en `round_active` si `countdownSec = 0`).
- Fin de manche : temps écoulé (`time_up`), `skip` (`host_skipped`), tous les joueurs actifs **connectés** ont trouvé (`all_found`, réévalué à chaque validation, départ ou exclusion — jamais sur une simple coupure réseau).
- Dernière manche : `round_ended` (`nextRoundAt: null`) puis immédiatement `game_ended`, sans entracte.
- `end` (hôte) → `finished` depuis `countdown`, `round_active` ou `round_results`. `restart` → `lobby`.
- Hôte déconnecté plus de 3 min en lobby (`LOBBY_HOST_GRACE`) ou plus de 30 s pendant la partie (`HOST_GRACE`) → l'hôte passe au joueur actif connecté arrivé le plus tôt. Hôte qui quitte → transfert immédiat. Un ancien hôte qui revient reste simple joueur.

## WebSocket

`GET /v1/sessions/{code}/ws` avec le jeton. Le serveur accepte la connexion puis vérifie la session et le jeton (fermeture `4004` / `4001` si invalide). Premier message : toujours `session_snapshot`.

Enveloppe : `{ "type": "round_started", "seq": 42, "serverTime": "…", "data": { } }`.
`seq` augmente à chaque événement de la session. Après une reconnexion, l'état complet arrive dans `session_snapshot` : l'app remplace son état local.

| Type | `data` |
| --- | --- |
| `session_snapshot` | SessionSnapshot |
| `player_joined` | `{ "player": { "id", "nickname", "status", "connected", "joinedAt" }, "playerCount" }` |
| `player_left` | `{ "playerId", "nickname", "reason": "left" \| "kicked" \| "timeout", "playerCount" }` |
| `player_connection` | `{ "playerId", "nickname", "connected" }` |
| `host_changed` | `{ "previousHostId", "newHostId", "newHostNickname", "reason": "host_left" \| "host_disconnected" }` |
| `settings_updated` | `{ "settings" }` |
| `game_starting` | `{ "countdownSec", "startsAt", "roundCount" }` |
| `round_started` | `{ "roundNumber", "totalRounds", "mission", "startedAt", "endsAt" }` |
| `mission_completed` | `{ "roundNumber", "playerId", "nickname", "rank", "points", "elapsedMs", "confidence", "totalScore", "completionsCount" }` |
| `scoreboard_updated` | `{ "scoreboard": [ScoreEntry] }` |
| `round_ended` | `{ "roundNumber", "mission", "reason", "endedAt", "nextRoundAt" \| null, "completions", "scoreboard" }` |
| `game_ended` | `{ "reason": "completed" \| "host_ended", "finishedAt", "scoreboard", "podium", "stats" }` |
| `session_closed` | `{ "reason": "all_players_left" \| "lobby_idle" \| "abandoned" \| "finished_ttl" }` |
| `server_shutdown` | `{ "reason": "server_shutdown" }` |
| `pong` | `{}` (réponse à `{"type":"ping"}`) |

App → serveur : seul `{"type":"ping"}` est utilisé ; tout autre message est ignoré sans fermer. Le serveur envoie aussi des pings WebSocket toutes les 15 s (pong attendu sous 10 s).

Codes de fermeture :

| Code | Sens | Que faire |
| --- | --- | --- |
| 1000 | Fermeture normale | — |
| 1001 | Ping sans réponse | Se reconnecter |
| 1012 | Redémarrage serveur | Se reconnecter après quelques secondes |
| 4001 | Jeton invalide / joueur inactif | Retour à l'accueil |
| 4004 | Session introuvable | Retour à l'accueil |
| 4008 | Remplacé par une autre connexion du même joueur | Ne pas se reconnecter |
| 4009 | Client trop lent (file de 64 messages pleine) | Se reconnecter |
| 4010 | Exclu par l'hôte | Retour à l'accueil |
| 4011 | Session fermée | Retour à l'accueil |

## Limites de débit (par défaut, configurables)

| Limite | Défaut | Variable |
| --- | --- | --- |
| Connexions WS ouvertes par IP | 100 | `MAX_WS_CONNS_PER_IP` |
| Aperçu + rejoindre par IP | 120 / min | `RATE_LIMIT_JOIN_PREVIEW_PER_MIN` |
| Création de session par IP | 30 / min | `RATE_LIMIT_SESSION_CREATE_PER_MIN` |
| Validations par joueur | 30 / min, rafale 5 | `RATE_LIMIT_COMPLETION_PER_MIN`, `RATE_LIMIT_COMPLETION_BURST` |
| Autres routes par IP | 300 / min | `RATE_LIMIT_GENERAL_PER_MIN` |
| Sessions simultanées | 1000 | `MAX_GLOBAL_SESSIONS` |
| WebSockets simultanés | 5000 | `MAX_GLOBAL_WS_CONNS` |

`RATE_LIMIT_DISABLED=true` désactive les limites par IP et par joueur (dev, tests de charge).

## Configuration serveur

| Variable | Défaut |
| --- | --- |
| `PORT` | 8080 |
| `PUBLIC_BASE_URL` | `https://quickseek.fly.dev` |
| `ALLOWED_ORIGINS` | `http://localhost`, `http://localhost:*`, `http://127.0.0.1`, `http://127.0.0.1:*` (liste séparée par des virgules, motifs `*`, `*` seul = tout). S'applique au CORS et aux WebSockets. Les apps mobiles n'envoient pas d'`Origin` et ne sont pas concernées. |
| `ADMIN_TOKEN` | vide (`/debug/sessions` désactivé, `404`) |
| `LOG_LEVEL` | `info` |
| `CATALOG_PATH` | vide (catalogue embarqué) — chemin d'un `catalog.json` de remplacement |
| `MISSION_SEED` | aléatoire |
| `MIN_COMPLETION_DELAY` | `1s` |
| `FINISHED_TTL` / `LOBBY_IDLE_TTL` / `ABANDONED_TTL` | `10m` / `30m` / `5m` |
| `LOBBY_DISCONNECT_GRACE` / `LOBBY_HOST_GRACE` / `HOST_GRACE` / `CLEANUP_INTERVAL` | `10m` / `3m` / `30s` / `30s` |
| `WS_PING_INTERVAL` / `WS_PONG_TIMEOUT` / `WS_WRITE_TIMEOUT` / `WS_SEND_QUEUE_SIZE` | `15s` / `10s` / `5s` / 64 |
| `SHUTDOWN_TIMEOUT` | `10s` |

## Développement

```sh
cd backend
go run ./cmd/server                       # serveur local
go run ./cmd/fakeplayer -bots 4 -rounds 2 # partie complète simulée (exit 0 si OK)
go run ./cmd/fakeplayer -code 7KXQ2M -bots 3   # bots qui rejoignent une session existante
go test ./...                             # tests (go test -race nécessite gcc, ou Docker : make race-docker)
docker build -t quickseek-backend .
```
