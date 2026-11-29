# Queek Seek — Plan d'implémentation du backend Go

> ⚠️ **Document historique.** Plan initial publié sur claude.ai (https://claude.ai/artifact/8JvAsyNRKY4th11czH2rGP), exporté le 2026-11-29.  
> Le backend est **implémenté** : la vérité est le code, `backend/README.md` et `backend/docs/api.md`. Plusieurs détails ci-dessous ont changé (ex. pseudonyme 1–24, `MIN_COMPLETION_DELAY` 1 s, délais du lobby 10 min / 3 min, région Fly). Ne pas implémenter depuis ce fichier sans vérifier le code.

## Vue d'ensemble

Le backend est un serveur Go unique qui garde toutes les sessions en mémoire. Il expose une API REST pour les actions et un WebSocket par session pour le temps réel. Rien n'est persisté : une session disparaît quelques minutes après la fin de sa partie.

**Ce que le backend doit faire**

- Créer une session identifiée par un code court, et permettre de la rejoindre avec ce code.
- Configurer la partie dans le lobby (durée et nombre de manches, score, missions…), avec des paramètres faciles à ajouter.
- Démarrer la partie, puis envoyer chaque mission à tous les appareils connectés par WebSocket.
- Recevoir la validation d'une mission par REST, la dater côté serveur et attribuer les points.
- Tenir le classement à jour et le diffuser après chaque changement.
- Laisser un joueur dont la connexion a coupé revenir en une seconde, sans rien ressaisir.

**Hors périmètre pour l'instant** : comptes utilisateurs, historique des parties, plusieurs instances du serveur, vérification des images côté serveur. La section Évolutions futures explique comment les ajouter.

**Décisions clés**

| Sujet | Décision | Pourquoi |
| --- | --- | --- |
| Langage | Go, bibliothèque standard + 2 dépendances | Simple, rapide, WebSockets naturels |
| État | En mémoire, une seule instance | Aucune base de données à gérer pendant le hackathon |
| Concurrence | Une goroutine « acteur » par session | Aucune course entre les minuteurs et les requêtes |
| Temps réel | WebSocket du serveur vers le client | Les actions passent par REST et peuvent être renvoyées sans risque |
| Identité | Un jeton secret par joueur, sans compte | Reconnexion immédiate ; des comptes pourront s'y greffer |
| Autorité | Le serveur fixe l'heure, la mission et les points | Le téléphone ne peut pas tricher sur le temps |
| Reconnexion | Instantané complet de l'état à chaque connexion | Le client n'a jamais d'état à réparer |
| Versionnage | Toutes les routes sous `/v1` | Faire évoluer l'API sans casser les anciennes versions de l'app |
| Hébergement | Fly.io, 1 machine, déploiement par GitHub Actions | Choix fait plus tôt dans le projet |

## Architecture et stack technique

Un seul processus Go contient tout : le routeur HTTP, le gestionnaire WebSocket, un registre des sessions et une goroutine par session qui fait tourner la partie. Les handlers HTTP et les connexions WebSocket ne modifient jamais l'état eux-mêmes : ils envoient des commandes à l'acteur de la session, qui est seul à écrire.

*(schéma omis : voir la section « Architecture » de `backend/README.md`)*

Les requêtes REST deviennent des commandes pour l'acteur ; l'acteur renvoie ses événements aux appareils par le WebSocket.

**Composants**

- **Routeur HTTP** (`internal/api`) : décode et valide les requêtes, vérifie le jeton, traduit chaque appel en commande pour la session, puis renvoie le résultat en JSON.
- **Gestionnaire WebSocket** (`internal/ws`) : authentifie la connexion, l'attache à la session et gère deux goroutines par appareil (lecture et écriture, avec les pings).
- **Registre des sessions** (`game.Manager`) : table `code → session`, génération des codes, nettoyage périodique.
- **Acteur de session** (`game.Session`) : la machine à états de la partie, les minuteurs, le score et la diffusion des événements.
- **Catalogue de missions** (`internal/mission`) : la liste des objets reconnaissables, embarquée dans le binaire, et le tirage aléatoire.

**Stack**

| Besoin | Choix | Notes |
| --- | --- | --- |
| Langage | Go 1.22 minimum, idéalement la dernière version stable | 1.22 apporte le routage par méthode et par motif dans `net/http` |
| Routage HTTP | `net/http.ServeMux` | Motifs comme `POST /v1/sessions/{code}/start`, lus avec `r.PathValue("code")` |
| WebSocket | `github.com/coder/websocket` | API basée sur `context`, ping intégré, aide `wsjson` |
| Limitation de débit | `golang.org/x/time/rate` | Un limiteur par adresse IP et par joueur |
| Logs | `log/slog`, sortie JSON | Lisibles dans `fly logs` |
| Aléatoire | `crypto/rand` pour les codes et les jetons ; `math/rand/v2` avec graine pour les missions | La graine fixe rend les tests reproductibles |
| Tests | `testing`, `net/http/httptest`, `go test -race` | Aucun framework de test |
| Configuration | Variables d'environnement | Valeurs par défaut utilisables en local |

Le dépôt est un monorepo : `app/` pour Flutter et `backend/` pour le serveur. Le contrat d'API vit dans `backend/docs/api.md` et c'est la référence commune aux deux équipes.

## Structure du projet

Le code se divise en trois couches : `api` et `ws` parlent HTTP, `game` contient toutes les règles, `mission` fournit les objets. Le package `game` n'importe rien de HTTP : on peut le tester sans serveur.

```text
backend/
├── cmd/
│   ├── server/main.go        # config, dépendances, serveur HTTP, arrêt propre
│   └── fakeplayer/main.go    # bots qui rejoignent et jouent (tests et démo)
├── internal/
│   ├── config/config.go      # lecture des variables d'environnement
│   ├── api/
│   │   ├── router.go         # déclaration des routes /v1
│   │   ├── middleware.go     # logs, recover, taille max, rate limit, request id
│   │   ├── auth.go           # lecture et vérification du jeton
│   │   ├── sessions.go       # créer, aperçu, rejoindre, lire, quitter, exclure
│   │   ├── game.go           # paramètres, démarrer, valider, terminer, rejouer
│   │   ├── dto.go            # structures JSON des requêtes et réponses
│   │   └── errors.go         # format d'erreur, codes, conversion depuis game
│   ├── ws/
│   │   ├── handler.go        # upgrade, authentification, attache à la session
│   │   └── conn.go           # goroutines de lecture et d'écriture, pings
│   ├── game/
│   │   ├── manager.go        # registre des sessions, codes, nettoyage
│   │   ├── session.go        # acteur : boucle, minuteurs
│   │   ├── commands.go       # une commande par action (Join, Start, Complete…)
│   │   ├── state.go          # états et transitions autorisées
│   │   ├── player.go         # joueur, statut, connexion
│   │   ├── events.go         # événements diffusés
│   │   ├── snapshot.go       # instantané envoyé à la connexion
│   │   ├── scoring.go        # points et classement
│   │   ├── settings.go       # paramètres, défauts, validation, schéma
│   │   └── errors.go         # erreurs métier (ErrNotHost, ErrSessionFull…)
│   ├── mission/
│   │   ├── catalog.go        # chargement du catalogue embarqué (go:embed)
│   │   ├── catalog.json      # objets disponibles et classes du modèle
│   │   └── generator.go      # tirage des missions
│   ├── auth/token.go         # génération, hachage et comparaison des jetons
│   └── clock/clock.go        # horloge réelle et horloge factice pour les tests
├── docs/api.md               # contrat d'API partagé avec l'équipe Flutter
├── Dockerfile
├── fly.toml
├── Makefile                  # run, test, lint, deploy
└── go.mod
```

**Règles de dépendance**

- `api` et `ws` dépendent de `game` ; jamais l'inverse.
- `game` dépend de `mission`, `auth` et `clock` seulement.
- `game` produit des erreurs typées (`game.ErrNotHost`) ; seul `api/errors.go` les traduit en statuts HTTP et en codes d'erreur.
- `game` produit des événements sous forme de structures Go ; `ws` les sérialise en JSON une seule fois par diffusion.

## Modèle de domaine et machine à états

Une session passe par cinq états visibles, `lobby → countdown → round_active ⇄ round_results → finished`, plus un état interne `closed` quand elle est supprimée. Toute action est refusée (`INVALID_STATE`) si l'état courant ne l'autorise pas.

*(schéma omis)* `lobby → countdown → round_active ⇄ round_results → finished`, plus `closed` (détails : `backend/docs/api.md`, « États de session »).

La boucle `round_active ⇄ round_results` se répète `roundCount` fois ; seuls `start`, `end` et `restart` demandent une action de l'hôte.

**Entités**

| Entité | Champs principaux | Notes |
| --- | --- | --- |
| `Session` | `code`, `state`, `hostID`, `settings`, `players` (table + ordre d'arrivée), `round` courant, `history []Round`, `usedTargets`, `seq`, `createdAt`, `lastActivityAt`, `finishedAt`, `nextTransitionAt` | Vit entièrement dans la goroutine de son acteur |
| `Player` | `id`, `nickname`, `tokenHash`, `status` (`active`, `left`, `kicked`), `connected`, `disconnectedAt`, `joinedAt`, `score`, `missionsFound`, `totalFindMs` | `id` est public ; seul le hachage du jeton est stocké |
| `Round` | `number`, `mission`, `startedAt`, `endsAt`, `endedAt`, `endReason`, `completions []Completion` | Une manche = une mission |
| `Mission` | `id` (unique par manche, ex. `m_X3P9QZ7A`), `targetID` (catalogue), `label`, `modelClass`, `minConfidence`, `difficulty` | `id` empêche de valider une ancienne mission |
| `Completion` | `playerID`, `receivedAt`, `elapsedMs`, `rank`, `points`, `confidence`, `clientRequestID` | Datée à la réception par le serveur |
| `ScoreEntry` | `rank`, `playerID`, `nickname`, `score`, `missionsFound`, `connected`, `status` | Calculée à la demande, jamais stockée |

**Transitions**

| De | Vers | Déclencheur |
| --- | --- | --- |
| `lobby` | `countdown` | L'hôte appelle `start` avec au moins `minPlayers` joueurs actifs |
| `countdown` | `round_active` | Fin du compte à rebours ; début de la manche 1 (direct si `countdownSec = 0`) |
| `round_active` | `round_results` | Durée écoulée, ou tous les joueurs actifs connectés ont trouvé (`endRoundWhenAllFound`), ou premier trouvé en mode `first_only` |
| `round_results` | `round_active` | Fin de l'entracte (`intermissionSec`), s'il reste des manches |
| `round_results` | `finished` | La dernière manche vient de se terminer |
| `countdown`, `round_active`, `round_results` | `finished` | L'hôte appelle `end` |
| `finished` | `lobby` | L'hôte appelle `restart` : mêmes joueurs, scores remis à zéro |
| tous | `closed` | Nettoyage (délais d'inactivité) ou plus aucun joueur actif |

**Ce que chaque état autorise**

| Action | `lobby` | `countdown` | `round_active` | `round_results` | `finished` |
| --- | --- | --- | --- | --- | --- |
| Rejoindre | oui | si `allowLateJoin` | si `allowLateJoin` | si `allowLateJoin` | non |
| Modifier les paramètres | oui (hôte) | non | non | non | non |
| Démarrer | oui (hôte) | non | non | non | non |
| Valider une mission | non | non | oui | non | non |
| Terminer | non | oui (hôte) | oui (hôte) | oui (hôte) | non |
| Rejouer | non | non | non | non | oui (hôte) |
| Quitter, se reconnecter | oui | oui | oui | oui | oui |

Un joueur qui arrive en cours de partie commence à 0 point et participe dès la manche en cours si elle est active.

## Paramètres de partie configurables

Les paramètres sont déclarés une seule fois dans un registre côté serveur. L'app Flutter lit ce registre par `GET /v1/settings/schema` et construit l'écran de configuration toute seule : ajouter un paramètre ne demande alors aucune nouvelle version de l'app.

**Paramètres de départ**

| Clé | Type | Défaut | Bornes ou valeurs | Effet |
| --- | --- | --- | --- | --- |
| `roundCount` | int | 5 | 1 à 20 | Nombre de manches |
| `roundDurationSec` | int | 120 | 15 à 900 | Durée maximale d'une manche |
| `intermissionSec` | int | 10 | 3 à 60 | Pause entre deux manches, pendant l'affichage des résultats |
| `countdownSec` | int | 3 | 0 à 10 | Compte à rebours avant la première manche |
| `minPlayers` | int | 1 | 1 à `maxPlayers` | Joueurs actifs requis pour démarrer (1 permet de tester seul) |
| `maxPlayers` | int | 12 | 1 à 50 | Taille maximale de la session |
| `allowLateJoin` | bool | true | — | Rejoindre une partie déjà commencée |
| `scoringMode` | enum | `ranked` | `ranked`, `first_only`, `time_based` | Manière de compter les points (section Moteur de jeu) |
| `pointsByRank` | liste d'int | \[100, 75, 50\] | 1 à 5 valeurs, 0 à 1000, décroissantes | Points des premiers en mode `ranked` |
| `findPoints` | int | 25 | 0 à 1000 | Points des joueurs suivants en mode `ranked` |
| `maxPoints` | int | 100 | 10 à 1000 | Points maximum en modes `first_only` et `time_based` |
| `endRoundWhenAllFound` | bool | true | — | Termine la manche dès que tous les joueurs actifs connectés ont trouvé |
| `missionPools` | liste d'enum | \[`outdoor`\] | `outdoor`, `indoor` | Familles d'objets tirées ; `indoor` sert au mode démo |
| `maxDifficulty` | int | 3 | 1 à 3 | Exclut les objets plus difficiles |
| `allowRepeatMissions` | bool | false | — | Autorise le même objet deux fois dans une partie |

**Presets.** `POST /v1/sessions` accepte un `preset` appliqué avant les `settings` envoyés :

- `classic` : les valeurs par défaut.
- `quick` : 3 manches de 60 s, entracte de 5 s.
- `demo` : objets `indoor` seulement, 3 manches de 45 s, `maxDifficulty` = 1. Pensez à l'utiliser devant le jury.

**Validation**

- `PATCH` partiel : seules les clés envoyées changent. Une clé inconnue ou de mauvais type renvoie `VALIDATION_ERROR` avec le détail par clé.
- Règles croisées après fusion : `minPlayers ≤ maxPlayers`, `maxPlayers ≥` nombre de joueurs déjà présents, `pointsByRank` décroissante.
- Assez de missions : si `allowRepeatMissions` vaut false, le nombre d'objets disponibles après filtrage doit être au moins égal à `roundCount`, sinon `NOT_ENOUGH_MISSIONS`.
- La validation est tout ou rien : si une clé est invalide, rien n'est modifié.

**Registre en Go**

```go
type Settings struct {
    RoundCount           int      `json:"roundCount"`
    RoundDurationSec     int      `json:"roundDurationSec"`
    IntermissionSec      int      `json:"intermissionSec"`
    CountdownSec         int      `json:"countdownSec"`
    MinPlayers           int      `json:"minPlayers"`
    MaxPlayers           int      `json:"maxPlayers"`
    AllowLateJoin        bool     `json:"allowLateJoin"`
    ScoringMode          string   `json:"scoringMode"`
    PointsByRank         []int    `json:"pointsByRank"`
    FindPoints           int      `json:"findPoints"`
    MaxPoints            int      `json:"maxPoints"`
    EndRoundWhenAllFound bool     `json:"endRoundWhenAllFound"`
    MissionPools         []string `json:"missionPools"`
    MaxDifficulty        int      `json:"maxDifficulty"`
    AllowRepeatMissions  bool     `json:"allowRepeatMissions"`
}

// Def décrit un paramètre pour la validation ET pour le schéma envoyé à l'app.
type Def struct {
    Key         string   `json:"key"`
    Type        string   `json:"type"` // int | bool | enum | enum_list | int_list
    Default     any      `json:"default"`
    Min         *int     `json:"min,omitempty"`
    Max         *int     `json:"max,omitempty"`
    Options     []string `json:"options,omitempty"`
    Group       string   `json:"group"` // Manches, Joueurs, Score, Missions
    Label       string   `json:"label"`
    Description string   `json:"description"`
    // apply décode la valeur reçue, la valide et l'écrit dans s.
    apply func(s *Settings, raw json.RawMessage) error
}

var Registry = []Def{ /* une entrée par paramètre */ }
```

Le `PATCH` décode le corps en `map[string]json.RawMessage`, applique chaque clé sur une **copie** des paramètres via `Def.apply`, lance les règles croisées, puis remplace les paramètres seulement si tout est valide.

**Pour ajouter un paramètre**

1. Ajouter le champ dans `Settings` avec son tag JSON.
2. Ajouter son `Def` dans `Registry` (type, défaut, bornes, libellé).
3. L'utiliser dans le moteur de jeu.
4. Ajouter un cas de test de validation.

L'app l'affiche automatiquement au prochain chargement du schéma.

## Identité des joueurs et reconnexion

Chaque joueur reçoit un jeton secret quand il crée ou rejoint une session. Tant que la session existe, ce jeton suffit à revenir : une déconnexion ne retire jamais un joueur d'une partie en cours, elle le marque seulement `connected: false`.

**Identifiants**

| Valeur | Format | Visibilité | Usage |
| --- | --- | --- | --- |
| `playerId` | `p_` + 8 caractères base32 (ex. `p_7KQ2M9XA`) | Publique, envoyée à tous | Désigner un joueur dans les événements et le classement |
| `playerToken` | 32 octets de `crypto/rand` en base64url (43 caractères) | Secrète, connue du seul appareil | S'authentifier en REST et en WebSocket |
| Code de session | 6 caractères parmi `ABCDEFGHJKMNPQRSTUVWXYZ23456789` | Partagé à voix haute ou par QR code | Trouver la session |

Le serveur ne stocke que le hachage SHA-256 du jeton, dans une table `hash → playerId` propre à chaque session. La recherche par hachage rend inutile une comparaison à temps constant. Le jeton n'apparaît jamais dans les logs.

**Transport du jeton**

- REST : en-tête `Authorization: Bearer <playerToken>`.
- WebSocket : le même en-tête (`IOWebSocketChannel.connect(url, headers: ...)` en Dart), ou `?token=<playerToken>` en secours. Le middleware de logs masque ce paramètre.
- Le jeton reste valide jusqu'à ce que le joueur quitte, soit exclu, ou que la session soit fermée.

**Une seule connexion par joueur.** Une nouvelle connexion WebSocket du même joueur remplace l'ancienne, fermée avec le code `4008`. C'est le cas courant quand un téléphone passe du Wi-Fi au réseau mobile : l'ancien socket est à moitié mort et le serveur ne s'en est pas encore aperçu.

**Règles de présence**

| Situation | Règle |
| --- | --- |
| Déconnexion pendant la partie | Le joueur reste dans la partie, garde ses points et peut valider dès son retour |
| Déconnexion dans le lobby | Retiré après `LOBBY_DISCONNECT_GRACE` (2 min) pour ne pas encombrer le lobby |
| Hôte déconnecté | Après `HOST_GRACE` (30 s), le rôle passe au joueur actif connecté arrivé le plus tôt ; événement `host_changed` |
| Hôte qui quitte | Transfert immédiat selon la même règle |
| Fin anticipée de manche | Seuls les joueurs **connectés** comptent : un téléphone hors ligne ne bloque pas les autres |

La partie elle-même ne dépend pas de l'hôte : les minuteurs tournent sur le serveur. L'hôte ne sert qu'à configurer, démarrer, terminer et relancer.

**Détection d'une connexion morte.** Le serveur envoie un ping WebSocket toutes les 15 s et attend le pong 10 s au maximum. Une connexion morte est donc détectée en 25 s au pire. `dart:io` répond aux pings automatiquement.

**Contrat de reconnexion côté app** (à transmettre à l'équipe Flutter)

1. À la création ou à l'arrivée dans une session, l'app enregistre `{apiBaseUrl, sessionCode, playerId, playerToken}` avec `shared_preferences`.
2. Quand le WebSocket se ferme, l'app garde le dernier état à l'écran, affiche un bandeau « Reconnexion… » et laisse la caméra tourner.
3. Elle réessaie après 0 s, 0,5 s, 1 s, 2 s, 4 s, puis toutes les 5 s, avec ±20 % d'aléatoire. Elle réessaie aussi tout de suite quand le réseau revient (`connectivity_plus`) et quand l'app revient au premier plan (`AppLifecycleState.resumed`).
4. Dès la connexion, le serveur envoie `session_snapshot`. L'app remplace **tout** son état par celui-ci, sans fusion.
5. Si le joueur a scanné pendant la coupure, l'app garde la requête de validation en file avec le même `clientRequestId` et la renvoie jusqu'à obtenir une réponse HTTP. Le serveur compte l'heure d'**arrivée** : scanner hors ligne ne donne aucun avantage.
6. Les codes de fermeture `4001`, `4004`, `4010` et `4011` sont définitifs : l'app efface la session enregistrée, revient au menu et affiche la raison. Elle ne réessaie pas.
7. Au redémarrage de l'app, s'il reste une session enregistrée, elle appelle `GET /v1/sessions/{code}` avec le jeton. Réponse 200 : elle propose « Reprendre la partie ». Réponse 401 ou 404 : elle efface la session.

Une app qui a perdu son jeton (réinstallation) rejoint comme un nouveau joueur. Si son pseudonyme est déjà pris par son ancien profil, le serveur renvoie `NICKNAME_TAKEN` et l'app propose un suffixe (« Alice 2 »).

## API REST

Toutes les actions passent par des endpoints REST sous `/v1`. Le WebSocket ne sert qu'à recevoir des événements. Chaque action réussie qui change l'état déclenche aussi l'événement WebSocket correspondant pour tous les joueurs, y compris celui qui a fait l'appel.

**Conventions**

- JSON en UTF-8, clés en camelCase, dates en RFC 3339 UTC avec millisecondes (`2026-11-29T15:04:05.123Z`).
- Codes de session insensibles à la casse : le serveur les met en majuscules.
- Authentification : `Authorization: Bearer <playerToken>` sur toutes les routes marquées « jeton ».
- Corps limités à 8 Ko ; un champ inconnu renvoie `VALIDATION_ERROR` (détecte vite les bugs de l'app).
- Chaque réponse porte un en-tête `X-Request-Id`, repris dans les logs.

**Résumé des endpoints**

| Méthode | Chemin | Auth | Réservé à | Rôle |
| --- | --- | --- | --- | --- |
| GET | `/healthz` | — | — | Santé du serveur |
| GET | `/v1/settings/schema` | — | — | Définitions des paramètres et des presets |
| GET | `/v1/missions/catalog` | — | — | Objets disponibles et classes du modèle |
| POST | `/v1/sessions` | — | — | Créer une session ; le créateur devient hôte |
| GET | `/v1/sessions/{code}/preview` | — | — | Vérifier un code avant de rejoindre |
| POST | `/v1/sessions/{code}/players` | — | — | Rejoindre |
| GET | `/v1/sessions/{code}` | jeton | joueur | Instantané complet |
| DELETE | `/v1/sessions/{code}/players/me` | jeton | joueur | Quitter |
| DELETE | `/v1/sessions/{code}/players/{playerId}` | jeton | hôte | Exclure un joueur |
| PATCH | `/v1/sessions/{code}/settings` | jeton | hôte | Modifier les paramètres (lobby) |
| POST | `/v1/sessions/{code}/start` | jeton | hôte | Démarrer la partie |
| POST | `/v1/sessions/{code}/completions` | jeton | joueur | Valider la mission en cours |
| GET | `/v1/sessions/{code}/scoreboard` | jeton | joueur | Classement |
| POST | `/v1/sessions/{code}/end` | jeton | hôte | Terminer la partie maintenant |
| POST | `/v1/sessions/{code}/restart` | jeton | hôte | Rejouer avec les mêmes joueurs |
| GET | `/v1/sessions/{code}/ws` | jeton | joueur | Connexion WebSocket (section suivante) |

### Créer une session — `POST /v1/sessions`

```json
{ "nickname": "Alice", "preset": "classic", "settings": { "roundCount": 3 } }
```

`preset` et `settings` sont facultatifs. Réponse `201 Created` :

```json
{
  "player": { "id": "p_7KQ2M9XA", "token": "q3Zr…(43 caractères)", "isHost": true },
  "session": { "…": "instantané complet, voir la section WebSocket" },
  "wsUrl": "wss://queek-seek.fly.dev/v1/sessions/K7QF3X/ws"
}
```

Erreurs : `400 VALIDATION_ERROR` (pseudonyme, preset ou paramètres), `429 RATE_LIMITED`, `503 SERVER_FULL` (trop de sessions).

### Vérifier un code — `GET /v1/sessions/{code}/preview`

Permet à l'écran « Rejoindre » de valider le code avant de demander un pseudonyme.

```json
{ "code": "K7QF3X", "state": "lobby", "playerCount": 4, "maxPlayers": 12, "joinable": true, "reason": null }
```

`reason` vaut `SESSION_FULL`, `GAME_IN_PROGRESS` ou `SESSION_FINISHED` quand `joinable` est false. Code inconnu : `404 SESSION_NOT_FOUND`.

### Rejoindre — `POST /v1/sessions/{code}/players`

```json
{ "nickname": "Bob" }
```

Réponse `201` de même forme que la création, avec `isHost: false`. Événement diffusé : `player_joined`.

Erreurs : `404 SESSION_NOT_FOUND`, `400 VALIDATION_ERROR`, `409 NICKNAME_TAKEN`, `409 SESSION_FULL`, `409 GAME_IN_PROGRESS` (arrivée tardive désactivée), `409 SESSION_FINISHED`.

### Lire la session — `GET /v1/sessions/{code}`

Renvoie l'instantané complet, identique à `session_snapshot`. Sert à reprendre une partie au redémarrage de l'app et au débogage. Erreurs : `401 UNAUTHORIZED`, `404 SESSION_NOT_FOUND`.

### Quitter et exclure — `DELETE …/players/me` et `DELETE …/players/{playerId}`

Réponse `204`. Le joueur passe en statut `left` ou `kicked`, son jeton est invalidé et son WebSocket fermé (`4010` s'il est exclu). Il reste dans le classement final avec ses points. Événement : `player_left` avec `reason`. Si l'hôte quitte, le rôle est transféré. S'il ne reste aucun joueur actif, la session est fermée.

Erreurs d'exclusion : `403 NOT_HOST`, `404 PLAYER_NOT_FOUND`, `400 VALIDATION_ERROR` si l'hôte tente de s'exclure lui-même.

### Modifier les paramètres — `PATCH /v1/sessions/{code}/settings`

```json
{ "roundDurationSec": 90, "missionPools": ["outdoor", "indoor"] }
```

Réponse `200` avec l'objet `settings` complet. Événement : `settings_updated`. En cas d'erreur de validation, rien ne change :

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Paramètres invalides",
    "details": [ { "key": "roundDurationSec", "message": "doit être entre 15 et 900" } ]
  }
}
```

Autres erreurs : `403 NOT_HOST`, `409 INVALID_STATE` (hors lobby), `409 NOT_ENOUGH_MISSIONS`.

### Démarrer — `POST /v1/sessions/{code}/start`

Sans corps. Réponse `202 Accepted` :

```json
{ "state": "countdown", "startsAt": "2026-11-29T15:04:08.000Z" }
```

Événement : `game_starting`, puis `round_started` à `startsAt`. Erreurs : `403 NOT_HOST`, `409 INVALID_STATE`, `409 NOT_ENOUGH_PLAYERS`, `409 NOT_ENOUGH_MISSIONS`.

### Valider la mission — `POST /v1/sessions/{code}/completions`

```json
{
  "roundNumber": 2,
  "missionId": "m_X3P9QZ7A",
  "detectedClass": "stop sign",
  "confidence": 0.82,
  "clientRequestId": "8f14e45f-ceea-4e7a-9e6b-1c0d3a2b5f10"
}
```

Réponse `200` :

```json
{ "accepted": true, "alreadyCompleted": false, "rank": 1, "points": 100, "elapsedMs": 42350, "totalScore": 175 }
```

- **Idempotent** : si le joueur a déjà validé cette manche, le serveur renvoie `200` avec `alreadyCompleted: true` et le résultat d'origine. L'app peut donc réessayer sans risque après une coupure.
- Événements : `mission_completed` puis `scoreboard_updated` ; éventuellement `round_ended` si la manche se termine.
- Erreurs : `409 ROUND_NOT_ACTIVE` (avec l'état courant dans `details`), `409 MISSION_MISMATCH` (ancienne mission : l'app doit se resynchroniser), `422 WRONG_CLASS`, `422 LOW_CONFIDENCE`, `422 TOO_FAST`, `403 PLAYER_NOT_ACTIVE`, `429 RATE_LIMITED`.

La validation passe par REST plutôt que par WebSocket : la requête a une réponse claire, se réessaie sans danger et fonctionne même pendant que le WebSocket se reconnecte.

### Classement — `GET /v1/sessions/{code}/scoreboard`

```json
{
  "round": 2,
  "entries": [
    { "rank": 1, "playerId": "p_7KQ2M9XA", "nickname": "Alice", "score": 175, "missionsFound": 2, "connected": true, "status": "active" },
    { "rank": 2, "playerId": "p_Q8ZT4W2C", "nickname": "Bob", "score": 100, "missionsFound": 1, "connected": false, "status": "active" }
  ]
}
```

### Terminer et rejouer — `POST …/end` et `POST …/restart`

- `end` : réponse `200` ; la manche en cours se termine avec la raison `host_ended`, puis `game_ended`. Erreurs : `403 NOT_HOST`, `409 INVALID_STATE`.
- `restart` : réponse `200` ; seulement depuis `finished`. Les joueurs actifs restent, les scores, manches et missions tirées sont remis à zéro, l'état repasse à `lobby`. Chaque joueur reçoit un nouveau `session_snapshot`.

### Format d'erreur et codes

```json
{ "error": { "code": "SESSION_FULL", "message": "La session est pleine (12/12).", "details": null } }
```

`message` est lisible par un humain ; l'app se base toujours sur `code`.

| Code | HTTP | Signification |
| --- | --- | --- |
| `VALIDATION_ERROR` | 400 | Corps mal formé, champ inconnu ou valeur hors bornes |
| `UNAUTHORIZED` | 401 | Jeton absent ou inconnu dans cette session |
| `NOT_HOST` | 403 | Action réservée à l'hôte |
| `PLAYER_NOT_ACTIVE` | 403 | Le joueur a quitté ou a été exclu |
| `SESSION_NOT_FOUND` | 404 | Code inconnu ou session fermée |
| `PLAYER_NOT_FOUND` | 404 | Joueur inconnu dans cette session |
| `NICKNAME_TAKEN` | 409 | Pseudonyme déjà utilisé (comparaison sans casse) |
| `SESSION_FULL` | 409 | `maxPlayers` atteint |
| `GAME_IN_PROGRESS` | 409 | Partie commencée et arrivée tardive désactivée |
| `SESSION_FINISHED` | 409 | Partie terminée |
| `INVALID_STATE` | 409 | Action impossible dans l'état courant |
| `NOT_ENOUGH_PLAYERS` | 409 | Moins de `minPlayers` joueurs actifs |
| `NOT_ENOUGH_MISSIONS` | 409 | Trop peu d'objets pour le nombre de manches |
| `ROUND_NOT_ACTIVE` | 409 | Aucune manche en cours |
| `MISSION_MISMATCH` | 409 | `roundNumber` ou `missionId` périmé |
| `WRONG_CLASS` | 422 | `detectedClass` différent de la classe attendue |
| `LOW_CONFIDENCE` | 422 | Confiance sous le seuil de l'objet |
| `TOO_FAST` | 422 | Validation reçue moins de `MIN_FIND_MS` après le début de manche |
| `RATE_LIMITED` | 429 | Trop de requêtes ; en-tête `Retry-After` |
| `INTERNAL` | 500 | Erreur inattendue (loguée avec le request id) |
| `SERVER_FULL` | 503 | Nombre maximal de sessions atteint |
| `TIMEOUT` | 503 | La session n'a pas répondu à temps (2 s) |

## Protocole WebSocket

Chaque appareil ouvre un seul WebSocket vers `GET /v1/sessions/{code}/ws`. Le premier message reçu est toujours `session_snapshot`, l'état complet de la partie. Viennent ensuite les événements, dans l'ordre où l'acteur les a produits.

**Connexion**

1. L'app se connecte avec `Authorization: Bearer <playerToken>`, ou `?token=` en secours.
2. Le serveur **accepte d'abord** l'upgrade, puis vérifie la session et le jeton. En cas d'échec, il ferme aussitôt avec un code `4001` ou `4004`. Une erreur HTTP pendant le handshake n'arriverait à Dart que sous forme d'exception générique ; un code de fermeture est lisible par l'app.
3. L'acteur attache la connexion et place `session_snapshot` dans sa file d'envoi, **dans la même opération**. Aucun événement ne peut donc se glisser entre l'instantané et la suite.
4. Si le joueur avait déjà une connexion, l'ancienne est fermée avec `4008`.
5. Les autres joueurs reçoivent `player_connection` avec `connected: true`.

`coder/websocket` refuse un en-tête `Origin` qui ne correspond pas à l'hôte. Les apps mobiles n'en envoient pas, donc rien à configurer ; il faudra `OriginPatterns` seulement si une version web de l'app voit le jour.

**Enveloppe commune**

```json
{ "type": "round_started", "seq": 42, "serverTime": "2026-11-29T15:04:05.123Z", "data": { } }
```

- `seq` augmente de 1 à chaque événement de la session. L'instantané porte le `seq` courant ; l'app ignore tout événement de `seq` inférieur ou égal.
- `serverTime` permet à l'app d'estimer le décalage de son horloge : `offset = serverTime − heure locale à la réception`. Le temps restant affiché vaut `endsAt − (heure locale + offset)`.
- Le serveur envoie des instants absolus (`startsAt`, `endsAt`, `nextRoundAt`), jamais des durées relatives. Un message reçu en retard reste juste.

**Messages du serveur vers l'app**

| `type` | Quand | Contenu de `data` |
| --- | --- | --- |
| `session_snapshot` | À chaque connexion, et après `restart` | État complet (exemple ci-dessous) |
| `player_joined` | Un joueur arrive | `player` |
| `player_left` | Un joueur quitte, est exclu ou retiré du lobby | `playerId`, `reason` (`left`, `kicked`, `timeout`) |
| `player_connection` | Un appareil se connecte ou se déconnecte | `playerId`, `connected` |
| `host_changed` | Transfert du rôle d'hôte | `hostId` |
| `settings_updated` | L'hôte modifie les paramètres | `settings` |
| `game_starting` | L'hôte démarre | `startsAt`, `countdownSec`, `totalRounds` |
| `round_started` | Début d'une manche | `round` : `number`, `total`, `mission`, `startedAt`, `endsAt` |
| `mission_completed` | Un joueur valide | `playerId`, `nickname`, `rank`, `points`, `elapsedMs`, `foundCount`, `activeCount` |
| `scoreboard_updated` | Après chaque changement de score | `entries` (comme `GET /scoreboard`) |
| `round_ended` | Fin d'une manche | `number`, `reason` (`timeout`, `all_found`, `first_found`, `host_ended`), `mission`, `results`, `scoreboard`, `nextRoundAt` (null si dernière manche) |
| `game_ended` | Fin de la partie | `reason` (`completed`, `host_ended`), `scoreboard`, `podium` (3 premiers), `stats` |
| `session_closed` | Juste avant la suppression | `reason` (`expired`, `empty`) |
| `server_shutdown` | Le serveur s'arrête (déploiement) | `{}` |
| `pong` | Réponse à un `ping` de l'app | `{}` |

`results` liste tous les joueurs actifs de la manche, y compris ceux qui n'ont pas trouvé (`found: false`, 0 point).

**Exemple d'instantané**

```json
{
  "type": "session_snapshot",
  "seq": 57,
  "serverTime": "2026-11-29T15:06:12.480Z",
  "data": {
    "code": "K7QF3X",
    "state": "round_active",
    "hostId": "p_7KQ2M9XA",
    "settings": { "roundCount": 5, "roundDurationSec": 120, "scoringMode": "ranked" },
    "players": [
      { "id": "p_7KQ2M9XA", "nickname": "Alice", "isHost": true, "connected": true, "status": "active", "score": 175 },
      { "id": "p_Q8ZT4W2C", "nickname": "Bob", "isHost": false, "connected": false, "status": "active", "score": 100 }
    ],
    "round": {
      "number": 3,
      "total": 5,
      "mission": {
        "id": "m_X3P9QZ7A",
        "targetId": "stop_sign",
        "label": "Panneau stop",
        "modelClass": "stop sign",
        "minConfidence": 0.55
      },
      "startedAt": "2026-11-29T15:05:30.000Z",
      "endsAt": "2026-11-29T15:07:30.000Z",
      "completions": [ { "playerId": "p_7KQ2M9XA", "rank": 1, "points": 100, "elapsedMs": 31800 } ]
    },
    "scoreboard": [ { "rank": 1, "playerId": "p_7KQ2M9XA", "score": 175 } ],
    "nextTransitionAt": "2026-11-29T15:07:30.000Z",
    "you": { "playerId": "p_Q8ZT4W2C", "isHost": false, "completedCurrentRound": false }
  }
}
```

`round` vaut `null` dans le lobby et pendant le compte à rebours. `you` est propre à chaque destinataire : l'instantané est construit par joueur.

**Messages de l'app vers le serveur**

Aucun n'est obligatoire en v1. Le serveur lit quand même en continu (c'est nécessaire pour traiter les pongs et les fermetures). Il accepte `{"type":"ping"}`, auquel il répond `pong`, et ignore tout autre type sans fermer la connexion, ce qui laisse la place à de futurs messages.

**Battements et file d'envoi**

- Ping WebSocket toutes les 15 s, pong attendu sous 10 s. Ces pings maintiennent aussi la connexion ouverte à travers le proxy de Fly.io.
- Chaque écriture a un délai de 5 s.
- Chaque connexion a une file d'envoi de 64 messages. Si elle est pleine (appareil trop lent ou réseau bloqué), le serveur ferme avec `4009` ; l'app se reconnecte et repart d'un instantané propre.

**Codes de fermeture**

| Code | Signification | L'app doit |
| --- | --- | --- |
| `1000` | Fermeture normale | Rien |
| `1001` | Le serveur s'en va | Se reconnecter avec délai |
| `1012` | Redémarrage du serveur | Se reconnecter avec délai ; la session aura sans doute disparu (`4004`) |
| `4001` | Jeton invalide | Effacer la session, revenir au menu |
| `4004` | Session introuvable | Effacer la session, revenir au menu |
| `4008` | Remplacée par une connexion plus récente | Ne rien faire : l'autre connexion est la bonne |
| `4009` | File d'envoi pleine | Se reconnecter immédiatement |
| `4010` | Joueur exclu | Effacer la session, afficher « Vous avez été exclu » |
| `4011` | Session fermée | Effacer la session, revenir au menu |
| autre ou coupure sans code | Réseau perdu | Se reconnecter avec délai |

## Moteur de jeu

Le serveur fait avancer la partie seul, avec un minuteur par étape : aucune action de l'hôte n'est nécessaire entre `start` et la fin. Chaque manche tire une mission, attend les validations, attribue les points, puis enchaîne sur l'entracte ou la fin.

### Déroulement

1. **`start`** : l'acteur vérifie `minPlayers` et le nombre de missions, passe en `countdown`, fixe `nextTransitionAt = maintenant + countdownSec` et diffuse `game_starting`. Si `countdownSec` vaut 0, il lance la manche 1 tout de suite.
2. **Début de manche `n`** : il tire une mission, crée la manche avec `startedAt = maintenant` et `endsAt = maintenant + roundDurationSec`, passe en `round_active`, programme le minuteur sur `endsAt` et diffuse `round_started`.
3. **Validation** : il vérifie la requête (section Sécurité), calcule `elapsedMs = receivedAt − startedAt` et `rank = nombre de validations + 1`, puis les points. Il met à jour le joueur et diffuse `mission_completed` puis `scoreboard_updated`.
4. **Fin anticipée** : après chaque validation, la manche se termine si `scoringMode = first_only`, ou si `endRoundWhenAllFound` est vrai et que tous les joueurs actifs **connectés** ont trouvé.
5. **Fin de manche** (minuteur, fin anticipée ou `end`) : passage en `round_results`, `endedAt` et `endReason` renseignés, diffusion de `round_ended` avec les résultats. S'il reste des manches, le minuteur est programmé sur `nextRoundAt = maintenant + intermissionSec` ; sinon la partie se termine.
6. **Fin de partie** : passage en `finished`, `finishedAt` renseigné (pour le nettoyage), diffusion de `game_ended`.
7. **`end` par l'hôte** : si une manche est en cours, elle se termine avec la raison `host_ended`, sans entracte, puis la partie se termine.
8. **`restart`** : scores, manches et missions tirées remis à zéro (le compteur `seq` continue d'augmenter), joueurs `left` et `kicked` retirés, passage en `lobby`, nouvel instantané pour chacun.

### Minuteurs

- Un seul minuteur actif par session : la prochaine transition. Chaque programmation incrémente un compteur `phaseID`.
- Quand le minuteur expire, il envoie son `phaseID` à l'acteur. Si ce numéro ne correspond plus au compteur (la manche s'est déjà terminée plus tôt), le signal est ignoré. Cela élimine les doubles fins de manche.
- Le minuteur passe par l'interface `clock.Clock` (`Now()`, `AfterFunc()`). Les tests utilisent une horloge factice qu'on avance à la main : une partie de 5 manches se teste en quelques millisecondes.

### Génération des missions

Le catalogue est un fichier JSON embarqué dans le binaire avec `//go:embed`. Chaque entrée décrit un objet que le modèle embarqué dans l'app sait reconnaître :

```json
{
  "id": "stop_sign",
  "label": { "fr": "Panneau stop", "en": "Stop sign" },
  "modelClass": "stop sign",
  "pools": ["outdoor"],
  "difficulty": 2,
  "minConfidence": 0.55,
  "hint": { "fr": "Souvent aux intersections" }
}
```

`modelClass` doit être **exactement** l'étiquette produite par le modèle de l'app (ici les classes COCO de YOLO). Le serveur la transmet dans la mission, et l'app compare ses détections à cette valeur.

**Catalogue de départ** (seuils de confiance à ajuster après des tests réels)

| Famille | Difficulté 1 | Difficulté 2 | Difficulté 3 |
| --- | --- | --- | --- |
| `outdoor` | bicycle, car | stop sign, traffic light, bench, bus, dog | fire hydrant, parking meter |
| `indoor` | cup, bottle, chair, laptop, backpack, book, cell phone, keyboard | potted plant, clock, umbrella | scissors, teddy bear |

**Tirage**

1. Filtrer le catalogue par `missionPools` et `maxDifficulty`.
2. Mélanger avec un `rand.Rand` propre à la session, initialisé depuis `crypto/rand` (une graine fixe dans les tests).
3. Tirer sans remise. Si `allowRepeatMissions` est vrai et la liste épuisée, re-mélanger en évitant de reprendre le dernier objet.
4. Donner à chaque manche un `missionId` aléatoire neuf, même si l'objet a déjà servi.

Plus tard, une mission en vocabulaire ouvert (MobileCLIP) pourra porter un vecteur de texte au lieu d'une `modelClass` : seul le générateur et le contrôle de validation changeront.

### Calcul des points

| Mode | Points pour une validation | Fin de manche |
| --- | --- | --- |
| `ranked` (défaut) | `pointsByRank[rank−1]` pour les premiers, puis `findPoints` | Durée écoulée ou tous trouvé |
| `first_only` | `maxPoints` pour le premier seulement | Dès la première validation |
| `time_based` | `max(10, arrondi(maxPoints × temps restant ÷ durée))` | Durée écoulée ou tous trouvé |

Avec les valeurs par défaut en `ranked`, les trois premiers gagnent 100, 75 et 50 points, et tous les suivants 25.

```go
func pointsFor(s Settings, rank int, elapsed, duration time.Duration) int {
    switch s.ScoringMode {
    case "first_only":
        if rank == 1 {
            return s.MaxPoints
        }
        return 0
    case "time_based":
        remaining := max(duration-elapsed, 0)
        p := int(math.Round(float64(s.MaxPoints) * float64(remaining) / float64(duration)))
        return max(p, 10)
    default: // ranked
        if rank <= len(s.PointsByRank) {
            return s.PointsByRank[rank-1]
        }
        return s.FindPoints
    }
}
```

**Ordre du classement** : score décroissant, puis nombre de missions trouvées, puis temps total de recherche le plus court (`totalFindMs`), puis arrivée la plus ancienne. Les joueurs `left` ou `kicked` restent dans le classement avec leur statut, mais sont exclus du podium.

Comme l'acteur traite les validations une par une, deux joueurs ne peuvent jamais obtenir le même rang dans une manche.

## Concurrence et état en mémoire

Chaque session est un acteur : une goroutine unique possède tout son état et traite les commandes une par une. Seule la table des sessions du `Manager` est protégée par un mutex ; l'état d'une partie n'a besoin d'aucun verrou.

**Pourquoi un acteur plutôt qu'un mutex.** Les requêtes HTTP, les connexions WebSocket et les minuteurs touchent tous la même partie. Avec un mutex, il faut penser à chaque endroit à verrouiller, et un minuteur qui expire pendant une validation devient un cas délicat. Avec un acteur, tout arrive dans un seul canal et s'exécute dans l'ordre : la validation et la fin de manche ne peuvent jamais se chevaucher.

**Le registre**

```go
type Manager struct {
    mu       sync.RWMutex
    sessions map[string]*Session // code -> session
    clock    clock.Clock
    catalog  *mission.Catalog
    cfg      config.Game
}

func (m *Manager) Create(host NewPlayer, preset string, s map[string]json.RawMessage) (*Session, JoinResult, error)
func (m *Manager) Get(code string) (*Session, bool)
func (m *Manager) remove(code string) // appelé par la session quand elle se ferme
```

Le code est tiré au hasard et retiré jusqu'à être libre. Avec 31 caractères sur 6 positions, il y a près de 900 millions de codes : les collisions sont rarissimes.

**La boucle de l'acteur**

```go
type Session struct {
    cmds    chan command  // tampon de 64
    timerC  chan uint64   // phaseID du minuteur qui expire
    done    chan struct{}
    // état : lu et écrit uniquement dans run()
    state   State
    players map[string]*Player
    clients map[string]*Client // une connexion par playerID
    phaseID uint64
    seq     uint64
    // ...
}

func (s *Session) run() {
    defer s.recoverAndClose() // une panique ferme cette session, pas le serveur
    for {
        select {
        case cmd := <-s.cmds:
            cmd.apply(s)
        case id := <-s.timerC:
            if id == s.phaseID {
                s.onPhaseTimer()
            }
        case <-s.done:
            return
        }
    }
}
```

**Commandes.** Chaque action est une structure qui implémente `apply(*Session)` et contient un canal de réponse : `Join`, `Leave`, `Kick`, `UpdateSettings`, `Start`, `Complete`, `End`, `Restart`, `Snapshot`, `Attach`, `Detach`, `Tick`. Les handlers HTTP passent par une aide commune :

```go
func (s *Session) do(ctx context.Context, cmd command) error {
    ctx, cancel := context.WithTimeout(ctx, 2*time.Second)
    defer cancel()
    select {
    case s.cmds <- cmd:
    case <-s.done:
        return ErrSessionClosed
    case <-ctx.Done():
        return ErrTimeout
    }
    select {
    case <-cmd.replied():
        return nil
    case <-ctx.Done():
        return ErrTimeout
    }
}
```

**Diffusion**

- L'acteur sérialise chaque événement en JSON **une seule fois**, puis place les octets dans la file de chaque client connecté.
- L'envoi dans une file est non bloquant. Si la file est pleine, le client est détaché et sa connexion fermée avec `4009`. Un téléphone lent ne ralentit jamais les autres.
- L'instantané est construit par joueur (champ `you`) et placé dans la file pendant la commande `Attach`.

**Connexion WebSocket : deux goroutines par appareil**

- **Écriture** : lit sa file, écrit chaque message avec un délai de 5 s, envoie un ping toutes les 15 s.
- **Lecture** : lit en continu (pongs, `ping` applicatif, fermeture). À la sortie, elle envoie `Detach{playerID, conn}` à l'acteur.
- `Detach` compare la connexion à celle enregistrée : une ancienne connexion déjà remplacée ne déconnecte donc pas le joueur par erreur.
- Les deux goroutines ont un `recover` : une panique dans une connexion ne fait pas tomber le processus.

**Coût.** Une goroutine par session plus deux par appareil. Même avec 500 sessions de 10 joueurs, cela fait environ 10 500 goroutines, ce qu'une machine de 256 Mo supporte sans problème.

## Sécurité, validation et anti-triche

Le serveur ne fait confiance au téléphone que pour une chose : dire qu'il a vu l'objet. L'heure, la mission en cours, le rang et les points sont toujours décidés côté serveur.

**Validation des entrées**

| Donnée | Règle |
| --- | --- |
| Pseudonyme | 1 à 20 caractères après suppression des espaces aux extrémités ; lettres Unicode, chiffres, espace, `_` et `-` ; aucun caractère de contrôle ; unique dans la session sans tenir compte de la casse |
| Code de session | Mis en majuscules, puis contrôlé par `^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{6}$` avant toute recherche |
| Corps JSON | 8 Ko maximum (`http.MaxBytesReader`), `DisallowUnknownFields` |
| `clientRequestId` | UUID, 64 caractères maximum |
| `confidence` | Nombre entre 0 et 1 |
| `detectedClass` | 64 caractères maximum |

**Contrôles d'une validation de mission**, dans cet ordre :

1. Le jeton correspond à un joueur au statut `active`.
2. L'état est `round_active`.
3. `roundNumber` et `missionId` correspondent à la manche courante. Une validation tardive de la manche précédente est refusée (`MISSION_MISMATCH`).
4. Si le joueur a déjà validé cette manche : réponse idempotente, rien ne change.
5. `detectedClass` vaut exactement la `modelClass` de la mission.
6. `confidence` atteint au moins le `minConfidence` de l'objet.
7. La requête arrive au moins `MIN_FIND_MS` (1 500 ms) après `startedAt`.
8. Le limiteur du joueur l'autorise (1 requête par seconde, rafale de 3).

Les refus aux étapes 5 à 8 sont logués avec le joueur et la session, pour repérer un comportement suspect.

**Limites de cette protection.** Une app modifiée peut envoyer `detectedClass` et `confidence` sans rien filmer. C'est acceptable pour un hackathon. Pour aller plus loin : faire envoyer par l'app un recadrage de l'image ou son vecteur MobileCLIP, vérifié côté serveur, et ajouter Play Integrity et App Attest.

**Jetons et autorisations**

- Jetons générés par `crypto/rand`, seuls leurs hachages sont stockés, jamais écrits dans les logs.
- Toute route `/v1/sessions/{code}/…` qui demande un jeton vérifie qu'il appartient à **cette** session.
- Les routes réservées à l'hôte comparent `playerId` à `hostId` dans l'acteur, au moment où la commande s'exécute.

**Limitation de débit** (par adresse IP, lue dans l'en-tête `Fly-Client-IP` derrière Fly.io)

| Cible | Limite |
| --- | --- |
| Création de session | 10 par minute |
| Rejoindre et aperçu | 30 par minute |
| Toutes les requêtes | 20 par seconde, rafale de 40 |
| Connexions WebSocket ouvertes | 20 par IP |
| Validations | 1 par seconde par joueur, rafale de 3 |

Les limiteurs inutilisés depuis 10 minutes sont supprimés par le nettoyage périodique. Au-delà de la limite : `429 RATE_LIMITED` avec `Retry-After`.

Le Wi-Fi d'un hackathon met souvent tous les téléphones derrière une seule adresse IP. Les limites ci-dessus restent larges pour cette raison ; si besoin, elles se règlent par variables d'environnement.

**Limites globales** : `MAX_SESSIONS` (500 par défaut) et `maxPlayers` (50 au plus). Au-delà : `503 SERVER_FULL` ou `409 SESSION_FULL`.

**Transport** : HTTPS et WSS imposés par Fly.io (`force_https`). Pas de CORS à configurer pour une app mobile ; à ajouter seulement pour une version web.

## Cycle de vie, configuration et déploiement

Les sessions se suppriment seules : un nettoyage toutes les 30 s ferme celles qui sont terminées, abandonnées ou inactives. Aucune session n'est sauvegardée ; un redémarrage du serveur les efface toutes.

**Nettoyage**

| Situation | Délai | Action |
| --- | --- | --- |
| Partie terminée | 10 min après `game_ended` | Fermer (laisse le temps de voir les résultats ou de rejouer) |
| Lobby sans activité | 30 min | Fermer |
| Tous les joueurs déconnectés | 5 min | Fermer |
| Plus aucun joueur actif | Immédiat | Fermer |
| Joueur déconnecté dans le lobby | 2 min | Le retirer du lobby |
| Hôte déconnecté | 30 s | Transférer le rôle d'hôte |

Le `Manager` envoie une commande `Tick` à chaque session ; c'est l'acteur qui vérifie ses propres délais. Pour fermer, il diffuse `session_closed`, ferme les connexions avec `4011`, se retire du registre et arrête sa goroutine.

**Variables d'environnement**

| Variable | Défaut | Rôle |
| --- | --- | --- |
| `PORT` | 8080 | Port d'écoute |
| `PUBLIC_BASE_URL` | `http://localhost:8080` | Sert à construire `wsUrl` dans les réponses |
| `LOG_LEVEL` | `info` | `debug`, `info`, `warn`, `error` |
| `MAX_SESSIONS` | 500 | Sessions simultanées maximum |
| `FINISHED_TTL` | 10m | Durée de vie après la fin de partie |
| `LOBBY_IDLE_TTL` | 30m | Lobby sans activité |
| `ABANDONED_TTL` | 5m | Session sans aucun appareil connecté |
| `LOBBY_DISCONNECT_GRACE` | 2m | Avant de retirer un joueur déconnecté du lobby |
| `HOST_GRACE` | 30s | Avant de transférer le rôle d'hôte |
| `WS_PING_INTERVAL` | 15s | Intervalle des pings |
| `WS_PING_TIMEOUT` | 10s | Attente maximale du pong |
| `WS_WRITE_TIMEOUT` | 5s | Délai d'écriture d'un message |
| `MIN_FIND_MS` | 1500 | Délai minimum avant une validation |
| `CLIENT_IP_HEADER` | `Fly-Client-IP` | En-tête qui porte l'IP réelle |
| `ADMIN_TOKEN` | vide | Active `/debug/sessions` quand il est défini |

Les durées se lisent avec `time.ParseDuration`. Une valeur invalide arrête le serveur au démarrage avec un message clair.

**Observabilité**

- Logs JSON avec `slog` : chaque ligne porte `requestId`, `session` et `player` quand ils existent. On logue chaque transition d'état, chaque validation (acceptée ou refusée) et chaque connexion ou déconnexion.
- `GET /healthz` renvoie `{"status":"ok","sessions":12,"connections":47,"uptimeSec":3600}`.
- `GET /debug/sessions`, protégé par `ADMIN_TOKEN`, liste les sessions avec leur état, leurs joueurs et leur manche. Très utile pendant la démo.

**Arrêt propre.** À la réception de `SIGINT` ou `SIGTERM`, le serveur arrête d'accepter des requêtes, diffuse `server_shutdown`, ferme les WebSockets avec `1012`, puis appelle `http.Server.Shutdown` avec 10 s de délai. L'app sait alors pourquoi la connexion a coupé.

**Dockerfile**

```dockerfile
# Étape de compilation (épingler la version de Go indiquée dans go.mod)
FROM golang:alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/server ./cmd/server

# Image finale minimale, sans shell
FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/server /server
EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/server"]
```

**fly.toml**

```toml
app = "queek-seek"
primary_region = "yyz"   # la région la plus proche : voir `fly platform regions`
kill_signal = "SIGINT"
kill_timeout = "15s"

[env]
  PUBLIC_BASE_URL = "https://queek-seek.fly.dev"

[http_service]
  internal_port = 8080
  force_https = true
  auto_stop_machines = "off"   # l'état est en mémoire : la machine ne doit jamais s'arrêter
  auto_start_machines = false
  min_machines_running = 1
  [http_service.concurrency]
    type = "connections"
    soft_limit = 1000
    hard_limit = 2000

[[http_service.checks]]
  grace_period = "5s"
  interval = "15s"
  method = "GET"
  path = "/healthz"
  timeout = "2s"

[[vm]]
  size = "shared-cpu-1x"
  memory = "256mb"
```

**Une seule machine, toujours.** Au premier déploiement, Fly.io peut créer deux machines pour la haute disponibilité, ce qui répartirait les sessions. Déployez avec `fly deploy --ha=false`, puis vérifiez avec `fly scale count 1` et `fly machines list`.

**GitHub Actions.** On garde le workflow défini plus tôt : déclenchement sur la branche `prod` (et `workflow_dispatch`), `working-directory: backend`, `go test -race ./...` avant `flyctl deploy --remote-only --ha=false`. Rappel : chaque déploiement efface les parties en cours, donc pas de fusion dans `prod` pendant qu'une partie est jouée.

## Stratégie de tests

L'horloge factice et le tirage avec graine fixe permettent de tester une partie complète en quelques millisecondes, sans aucun `time.Sleep`. Tous les tests tournent avec `go test -race ./...`, en local et dans GitHub Actions avant chaque déploiement.

| Niveau | Ce qu'on teste | Outils |
| --- | --- | --- |
| Unitaires | Validation des paramètres, presets, calcul des points dans les 3 modes, ordre du classement, générateur de missions, codes et jetons, conversion des erreurs | `testing`, tests par tables |
| Acteur de session | Toutes les transitions : `start` → compte à rebours → manches → fin ; fin anticipée ; `end` ; `restart` ; transfert d'hôte ; délais de nettoyage | `clock.Fake` |
| API REST | Chaque endpoint, chaque code d'erreur, authentification, réservé à l'hôte, idempotence des validations | `httptest` |
| WebSocket | Partie complète avec 3 vrais clients ; instantané en premier ; ordre et `seq` des événements | `httptest.NewServer` + `websocket.Dial` |
| Reconnexion | Coupure en pleine manche puis retour ; remplacement (`4008`) ; client lent (`4009`) ; codes définitifs | Idem |
| Concurrence | 50 validations simultanées donnent les rangs 1 à 50 sans doublon ; validation pile à la fin du minuteur | `-race` |
| Charge (facultatif) | 50 sessions de 8 bots en parallèle | `cmd/fakeplayer` |
| Manuel | 2 à 3 vrais téléphones sur données mobiles, Wi-Fi coupé en pleine manche, app tuée puis relancée | Fly.io |

**Scénarios indispensables**

- [ ] Créer, rejoindre avec un pseudonyme déjà pris (`NICKNAME_TAKEN`), rejoindre une session pleine (`SESSION_FULL`).
- [ ] Un non-hôte tente `start`, `PATCH settings`, `end` : `403 NOT_HOST` pour chacun.
- [ ] `PATCH` avec une clé invalide parmi des clés valides : rien ne change.
- [ ] Partie de 3 manches où tout le monde trouve : chaque manche se termine tôt avec `all_found`, puis `game_ended`.
- [ ] Partie où personne ne trouve : chaque manche se termine avec `timeout` à `endsAt` exactement.
- [ ] La même validation envoyée deux fois : un seul score, deuxième réponse `alreadyCompleted: true`.
- [ ] Validation avec le `missionId` de la manche précédente : `MISSION_MISMATCH`.
- [ ] Validation arrivée juste après la fin de manche : `ROUND_NOT_ACTIVE`, aucun point.
- [ ] Joueur déconnecté en pleine manche : les autres finissent, la manche se termine tôt sans l'attendre ; à son retour, l'instantané montre la bonne manche, le bon `endsAt` et son score.
- [ ] Hôte déconnecté 30 s dans le lobby : `host_changed` vers le joueur suivant.
- [ ] Deux connexions du même joueur : la première reçoit `4008`, le joueur reste connecté.
- [ ] `restart` après une partie : scores à 0, état `lobby`, `seq` toujours croissant.
- [ ] Session terminée depuis 10 min : supprimée, connexion fermée avec `4011`, `GET` renvoie `404`.

**Le client de test `fakeplayer`**

Un petit programme Go qui simule des joueurs. Il sert à tester l'app Flutter seul, à générer de la charge et à remplir un lobby pendant la démo.

```bash
# 3 bots rejoignent la session K7QF3X et valident entre 5 et 40 s après chaque début de manche
go run ./cmd/fakeplayer -url https://queek-seek.fly.dev -code K7QF3X -bots 3 -delay 5s-40s

# Un bot crée une session, attend 2 joueurs, puis démarre en preset demo
go run ./cmd/fakeplayer -url http://localhost:8080 -host -preset demo -wait 2
```

Chaque bot gère la reconnexion comme l'app : c'est aussi un test vivant du contrat de reconnexion.

## Plan de travail par étapes

Le backend se construit en 6 étapes d'environ 1 à 4 heures. Chacune se termine par quelque chose qui marche de bout en bout et qu'on peut montrer. Les durées supposent une personne sur le backend ; à deux, les étapes 2 et 3 peuvent avancer en parallèle une fois l'étape 1 finie.

### Étape 0 — Fondations (environ 1 h, idéalement avant l'événement)

- [ ] `go mod init`, arborescence, `Makefile` (`run`, `test`, `deploy`).
- [ ] `config`, logs `slog`, `GET /healthz`, arrêt propre.
- [ ] `Dockerfile`, `fly.toml`, premier `fly deploy --ha=false`.
- [ ] Workflow GitHub Actions sur la branche `prod`.
- [ ] `docs/api.md` : endpoints et messages WebSocket de ce plan, validés avec l'équipe Flutter.

Terminé quand : un push sur `prod` met à jour `https://queek-seek.fly.dev/healthz`.

### Étape 1 — Sessions et lobby (environ 3 h)

- [ ] `Manager`, génération des codes, acteur de session avec ses commandes de base.
- [ ] Jetons, middleware d'authentification, format d'erreur et codes.
- [ ] Registre des paramètres, presets, `GET /v1/settings/schema`.
- [ ] Créer, aperçu, rejoindre, lire, quitter, exclure, `PATCH settings`.
- [ ] Tests unitaires et tests d'API de ces routes.

Terminé quand : avec `curl`, on crée une session, deux joueurs la rejoignent, l'hôte change un paramètre et chaque erreur prévue renvoie le bon code.

### Étape 2 — WebSocket et reconnexion (environ 3 h)

- [ ] Handler WebSocket, goroutines de lecture et d'écriture, pings, file d'envoi.
- [ ] Instantané à la connexion, événements du lobby, enveloppe avec `seq` et `serverTime`.
- [ ] Remplacement de connexion (`4008`), client lent (`4009`), codes de fermeture définitifs.
- [ ] Présence : `player_connection`, délai de grâce du lobby, transfert d'hôte.

Terminé quand : deux clients (`websocat` ou l'app) se voient arriver ; un client coupé puis reconnecté reçoit un instantané exact.

### Étape 3 — Moteur de jeu (environ 4 h)

- [ ] `catalog.json` et générateur de missions.
- [ ] `start`, compte à rebours, manches, minuteurs avec `phaseID`.
- [ ] Validations avec tous les contrôles, calcul des points, classement.
- [ ] `round_ended`, entracte, `game_ended`, `end`, `restart`.
- [ ] `cmd/fakeplayer`.
- [ ] Tests de l'acteur avec l'horloge factice.

Terminé quand : 3 bots jouent une partie complète de 5 manches sur Fly.io, et le classement final est juste.

### Étape 4 — Robustesse (environ 2 h)

- [ ] Limitation de débit, limites globales, validation stricte des entrées.
- [ ] Nettoyage périodique et ses délais.
- [ ] `recover` dans l'acteur et les connexions, `server_shutdown`.
- [ ] Tests d'intégration WebSocket, de reconnexion et de concurrence avec `-race`.
- [ ] `/debug/sessions`.

Terminé quand : tous les scénarios indispensables passent dans GitHub Actions.

### Étape 5 — Intégration Flutter et démo (le temps restant)

- [ ] Brancher l'app sur l'API déployée, corriger les écarts avec `docs/api.md`.
- [ ] Ajuster les `minConfidence` du catalogue avec de vrais objets.
- [ ] Préparer le preset `demo` avec les objets de la salle.
- [ ] Répétition : 3 téléphones sur données mobiles, Wi-Fi coupé en pleine manche.
- [ ] Plus aucun déploiement dans l'heure qui précède la démo.

Terminé quand : une partie complète se joue sur de vrais téléphones sans intervention.

### Si le temps manque

Ces éléments peuvent être coupés sans casser le jeu, dans cet ordre : le mode `time_based`, l'aperçu de session, l'exclusion de joueur, `/debug/sessions`, `restart`, la limitation de débit fine (garder seulement la limite globale). Le noyau à protéger : créer, rejoindre, démarrer, missions par WebSocket, validation, classement et reconnexion.

## Évolutions futures

L'architecture laisse la place à ces ajouts sans réécrire le cœur du jeu :

| Évolution | Comment l'ajouter | Ce qui change |
| --- | --- | --- |
| Comptes utilisateurs | Firebase Auth (ou un service maison) ; le serveur vérifie le jeton Firebase et relie `playerId` à un `userId` | `auth` et la création et l'arrivée dans une session ; le jeton de session reste |
| Historique et meilleurs scores | Postgres (Neon, Supabase) ; écrire le classement final à `game_ended` | Une écriture en fin de partie, hors de l'acteur |
| Plusieurs instances | Interface `SessionStore` ; version Redis avec Pub/Sub, ou routage de chaque code vers une machine (`fly-replay`) | Le registre et la diffusion |
| Notifications | Firebase Cloud Messaging à `round_started` pour les téléphones en arrière-plan | Un envoi de plus à chaque début de manche |
| Vérification des images | L'app envoie un recadrage ou un vecteur MobileCLIP ; le serveur compare | Les contrôles de validation |
| Missions en vocabulaire ouvert | Missions décrites par un texte et son vecteur, calculé côté serveur | Le générateur et le catalogue |
| Modes de jeu | Nouveaux paramètres : équipes, missions simultanées, zone géographique | Registre des paramètres et moteur de jeu |
| Langues | `label` et `hint` déjà traduits dans le catalogue ; l'app choisit la langue | Aucun côté serveur |
