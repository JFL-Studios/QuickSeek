# QuickSeek — Plan d'implémentation de l'app Flutter

> **Copie de travail** du plan publié sur claude.ai : https://claude.ai/artifact/LGVhkjzQZYYGQmcd2463JB  
> Exporté le 2026-11-29. Le dépôt fait foi : si tu modifies le plan, modifie **ce fichier** et note-le dans `docs/context/STATUS.md`.  
> Contrat d'API : `backend/docs/api.md` (prioritaire sur ce plan en cas d'écart).

## Vue d'ensemble

L'app Flutter suit le thème Exploration (sable, lin, un seul vert forêt pour agir, orange balise pour la cible). Elle parle au backend Go par REST pour les actions et par un WebSocket par session pour le temps réel, selon le contrat de `backend/docs/api.md`. **Phase 1 (ce plan) : tout le jeu, sans caméra ni détection d'objets.** Le joueur valide une balise au toucher, et l'app envoie une validation simulée. La caméra et YOLO26 arriveront dans une phase ultérieure, derrière la même interface, sans changer les écrans ni le contrat avec le serveur.

**Ce que l'app doit faire**

- Créer une expédition ou en rejoindre une avec un code de 6 caractères ou un QR code.
- Afficher le camp de base (lobby) en direct ; l'hôte peut modifier les paramètres et lancer la partie.
- Recevoir chaque balise par WebSocket et envoyer la validation au toucher (simulée en phase 1 ; caméra et détection plus tard).
- Montrer le classement en direct, les résultats de chaque balise et le sommet final.
- Survivre aux coupures : se reconnecter seule, repartir de l'instantané du serveur, renvoyer une validation en attente.

**Hors périmètre** : comptes utilisateurs, historique de parties et statistiques entre parties (les joueurs choisissent un pseudonyme sur le moment, rien n'est conservé après la partie), notifications push, mode sombre. Reportés à une phase ultérieure : la caméra, la détection d'objets et le scan de QR code.

**Décisions clés**

| Sujet | Décision | Pourquoi |
| --- | --- | --- |
| Gestion d'état | Riverpod, un contrôleur de partie qui applique les événements serveur | Testable sans widgets, réactif, pas de `BuildContext` dans la logique |
| Navigation | go\_router, avec des redirections pilotées par l'état de la partie | L'écran affiché découle toujours de l'état serveur, jamais d'un `push` oublié |
| Réseau REST | `dio` avec un intercepteur pour le jeton et les erreurs | Délais, nouvelles tentatives et format d'erreur au même endroit |
| Temps réel | `web_socket_channel` + un service de reconnexion maison | Contrôle total sur les codes de fermeture et le délai entre tentatives |
| Vérité de l'état | Le serveur : `session_snapshot` remplace tout l'état local | Aucune fusion fragile après une coupure |
| Détection | Phase 1 : validation simulée derrière une interface ObjectDetector. Plus tard : `ultralytics_yolo` (YOLO26n), modèle livré dans l'app | Toute la boucle de jeu se teste sans caméra ; YOLO se branchera ensuite sans toucher aux écrans |
| Modèles de données | `freezed` + `json_serializable` | Égalité, `copyWith` et unions scellées pour les événements |
| Design | Un `ThemeExtension` QuickSeek qui reprend les jetons du canvas Exploration | Les écrans n'utilisent jamais une couleur en dur |

## Architecture

L'app a trois couches : l'interface (écrans et widgets), la logique (contrôleurs Riverpod) et les données (REST, WebSocket, stockage local ; la caméra viendra plus tard). Un écran ne parle jamais directement au réseau : il lit l'état d'un contrôleur et appelle ses méthodes.

```text
┌──────────────────────── Interface (features/*/view) ────────────────────────┐
│  Accueil · Camp de base · Compte à rebours · Balise · Trouvée · Sommet       │
└───────────────▲─────────────────────────────────────────────┬────────────────┘
                │ lit l'état (ref.watch)                       │ appelle des méthodes
┌───────────────┴──────────── Logique (controllers Riverpod) ──▼────────────────┐
│  SessionController · GameController (reduce) · MissionController             │
└───────────────▲─────────────────────────────────────────────┬────────────────┘
                │ ServerEvent (WebSocket)                      │ actions (REST)
┌───────────────┴──────────────────── Données (data/) ─────────▼───────────────┐
│  GameSocket · ApiClient · SessionStore · CompletionQueue · ObjectDetector    │
└───────────────▲─────────────────────────────────────────────┬────────────────┘
                │ wss://…/v1/sessions/{code}/ws                │ https://…/v1/…
                └──────────────── Backend Go (Fly.io) ◄────────┘
```

Les actions descendent vers le backend par REST ; les événements remontent par le WebSocket jusqu'au GameController, qui est le seul à modifier l'état de la partie.

- **Interface** (`features/*/view`) : widgets sans logique métier, construits avec les composants du design system.
- **Logique** (`features/*/controller`) :
  - `SessionController` : créer, rejoindre, reprendre, quitter.
  - `GameController` : l'état de la partie, reconstruit à partir des événements du serveur.
  - `MissionController` : la balise en cours et l'envoi de la validation (simulée en phase 1 ; le verrouillage caméra s'y ajoutera).
- **Données** (`data/`) :
  - `ApiClient` (REST) et `GameSocket` (WebSocket avec reconnexion).
  - `SessionStore` : session en cours (pour la reprendre après une fermeture de l'app), dans `shared_preferences`.
  - `CompletionQueue` : validations en attente, renvoyées après une coupure.
  - `ObjectDetector` : interface de détection. Phase 1 : SimulatedDetector ; plus tard : YoloDetector.

Le sens du flux ne change jamais : le serveur envoie un événement, le `GameController` met à jour l'état, puis l'interface et le routeur réagissent. Une action de l'utilisateur part en REST, et son effet revient par le WebSocket comme pour tous les autres joueurs.

## Stack et paquets

Flutter stable récent avec Dart 3, en ciblant Android 8 et plus, et iOS 15 et plus. Les versions exactes sont fixées dans `pubspec.lock` au premier `flutter pub get`.

| Besoin | Paquet | Notes |
| --- | --- | --- |
| État et injection | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` | Contrôleurs générés, faciles à remplacer dans les tests |
| Navigation | `go_router` | Routes déclaratives, redirections, liens profonds `quickseek://join/K7QF3X` |
| REST | `dio` | Intercepteurs pour le jeton, les délais et les erreurs |
| WebSocket | `web_socket_channel` | `IOWebSocketChannel.connect(url, headers:, pingInterval:)` |
| Modèles JSON | `freezed`, `json_serializable`, `build_runner` | Unions scellées pour les événements |
| Stockage local | `shared_preferences` | Session en cours, pour la reprise |
| Réseau et cycle de vie | `connectivity_plus` | Reconnexion dès que le réseau revient |
| Détection | `ultralytics_yolo` | Phase ultérieure. YOLO26n, vue caméra intégrée, LiteRT sur Android et Core ML sur iOS |
| QR code | `qr_flutter` maintenant ; `mobile_scanner` plus tard | Afficher le QR du camp de base sans caméra ; le scan pour rejoindre viendra avec la caméra |
| Partage | `share_plus` | Partager le code et les résultats |
| Polices | `google_fonts` en dev, puis polices livrées dans `assets/fonts` | Big Shoulders Display et Inter, sans téléchargement en démo |
| Animations | `flutter_animate` | Entrées d'éléments, confettis de feuilles, sommets qui montent |
| Retour haptique | `HapticFeedback` (Flutter) | Vibration à la détection et à la validation |
| Tests | `flutter_test`, `mocktail`, `integration_test` |  |
| Qualité | `flutter_lints` (ou `very_good_analysis`) | Bloquant dans la CI |

**Licence à noter** pour la phase ultérieure : `ultralytics_yolo` et les modèles YOLO sont sous AGPL-3.0. C'est acceptable pour un hackathon avec un dépôt public ; une version commerciale demanderait une licence Ultralytics.

## Structure du projet

Le code est rangé par fonctionnalité, avec un dossier `core` pour ce qui est partagé. Chaque fonctionnalité contient ses écrans, son contrôleur et ses widgets.

```text
app/
├── lib/
│   ├── main.dart                 # ProviderScope, config, lancement
│   ├── app.dart                  # MaterialApp.router, thème
│   ├── core/
│   │   ├── config.dart           # API_URL via --dart-define
│   │   ├── rules.dart            # pseudonyme 1–24, alphabet du code (docs/api.md)
│   │   ├── router.dart           # go_router + redirections
│   │   ├── theme/
│   │   │   ├── tokens.dart       # couleurs, rayons, espacements
│   │   │   ├── typography.dart   # Big Shoulders + Inter
│   │   │   └── qs_theme.dart     # ThemeData + ThemeExtension
│   │   ├── widgets/              # QsButton, QsTile, QsCodeInput, QsAvatar,
│   │   │                         # QsTimerRing, QsTopoBackground, QsLogo…
│   │   └── utils/                # clock_offset.dart, haptics.dart, backoff.dart
│   ├── data/
│   │   ├── api/
│   │   │   ├── api_client.dart   # dio + intercepteurs
│   │   │   └── api_error.dart    # ApiException(code, message, field, requestId)
│   │   ├── socket/
│   │   │   ├── game_socket.dart  # connexion, pings, reconnexion
│   │   │   └── close_codes.dart
│   │   ├── models/               # freezed : SessionSnapshot, Player, RoundView, Mission,
│   │   │                         # LocalizedText, ScoreEntry, Settings, GameStats, ServerEvent
│   │   ├── storage/session_store.dart
│   │   ├── completion_queue.dart
│   │   └── detection/
│   │       ├── object_detector.dart      # interface
│   │       └── simulated_detector.dart   # phase 1 (yolo_detector.dart plus tard)
│   └── features/
│       ├── home/                 # accueil, saisie du code (scan QR plus tard)
│       ├── lobby/                # camp de base, paramètres
│       ├── game/                 # GameController, bandeau de reconnexion
│       ├── mission/              # panneau de mission, MissionController (caméra plus tard)
│       ├── found/                # balise trouvée, résultats de manche
│       └── summit/               # sommet final
├── assets/
│   ├── fonts/                    # BigShouldersDisplay-*.ttf, Inter-*.ttf
│   └── brand/                    # logo SVG (assets/models/ arrivera avec YOLO)
└── test/ et integration_test/
```

**Règles** : `features` dépend de `data` et de `core`, jamais l'inverse. Une fonctionnalité n'importe pas le dossier d'une autre ; ce qui est partagé remonte dans `core`.

## Design system Exploration en Flutter

Tous les jetons du canvas Exploration deviennent des constantes Dart, exposées par un `ThemeExtension<QsColors>`. Un écran écrit `context.qs.forest`, jamais `Color(0xFF2E5E45)`.

**Couleurs**

| Jeton | Hex | Usage |
| --- | --- | --- |
| `sand` (Sable) | #F1E8D6 | Fond des écrans |
| `linen` (Lin) | #FBF6EC | Cartes, listes, panneau de mission |
| `kraft` | #D8C6A3 | Bordures, pointillés, courbes de niveau |
| `forest` (Forêt) | #2E5E45 | Seule couleur d'action : boutons principaux, onglet actif |
| `beacon` (Balise) | #E07A2E | La cible : balise, badges de points, chrono |
| `beaconText` | #B4561A | Orange foncé pour du petit texte sur fond clair |
| `bark` (Écorce) | #2A2419 | Texte principal |
| `muted` | #6B6250 | Texte secondaire |

Le texte sur `forest` est `linen` ; le texte sur `beacon` est `bark`. Ces paires respectent un contraste d'au moins 4,5:1.

**Typographie**

- **Big Shoulders Display** 800 et 900, en majuscules : titres, noms de balise, chronos, scores, code de partie.
- **Inter** 400 à 700 : tout le reste.
- `TextTheme` : `displayLarge` 50 (accueil), `headlineMedium` 40 (nom de la balise), `titleLarge` 24 (titres de section), `bodyLarge` 15, `labelSmall` 12 avec un espacement de 0,14 em (surtitres).

**Formes et espacements** : rayons de 14 (petits boutons), 18 (boutons), 22 à 26 (tuiles et cartes) ; une grille de 4 pt ; une marge d'écran de 20 ; des cibles tactiles d'au moins 44 × 44.

**Composants à créer dans `core/widgets`**

| Composant | Description |
| --- | --- |
| `QsLogo` | La Rose des vents, avec l'aiguille animée (provisoire jusqu'au choix final du logo) |
| `QsPrimaryButton` | Hauteur 60, fond forêt, texte lin, échelle 0,97 à l'appui avec retour haptique léger |
| `QsTile` | Grande tuile de l'accueil : icône, titre Big Shoulders, sous-titre, décor de montagne |
| `QsCodeInput` | 6 cases, curseur orange clignotant, collage d'un code entier, majuscules forcées |
| `QsPlayerRow` | Avatar à initiales, nom, badge GUIDE ou point de connexion |
| `QsTimerRing` | Anneau de progression et minutes:secondes, calculé à partir de `endsAt` |
| `QsTopoBackground` | Courbes de niveau dessinées avec `CustomPainter`, couleur kraft |
| `QsMarquee` | Bandeau d'objets qui défile en continu |
| `QsToast` | Notification « Léo a trouvé la balise ! » qui glisse depuis le haut |
| `QsReconnectBanner` | Bandeau « Reconnexion… », sans bloquer l'écran |

Les icônes viennent d'un seul jeu au trait (par exemple `lucide_icons` ou les SVG du canvas), jamais d'emojis.

## Navigation et écrans

La route affichée découle de l'état de la partie : un `redirect` de go\_router lit `GameController` et envoie le joueur sur le bon écran. Quand le serveur passe de `round_active` à `round_results`, tous les téléphones changent d'écran au même moment, sans qu'aucun bouton ne déclenche de navigation.

**Routes**

| Route | Écran | Quand |
| --- | --- | --- |
| `/` | Accueil | Aucune session active |
| `/join` | Saisie du code (feuille modale) ; scan QR plus tard | Tuile « Rejoindre une équipe » |
| `/s/:code/lobby` | Camp de base | État `lobby` |
| `/s/:code/start` | Compte à rebours plein écran | État `countdown` |
| `/s/:code/mission` | Balise (sans caméra en phase 1) | État `round_active` |
| `/s/:code/results` | Balise trouvée ou résultats de manche | État `round_results`, ou validation acceptée pendant `round_active` |
| `/s/:code/summit` | Sommet final | État `finished` |
| `quickseek://join/:code` | Lien profond, renvoie vers `/join?code=` | Depuis un QR code ou un message partagé |

**Règle de redirection** : si une session est active et que la route ne correspond pas à son état, aller à la route de l'état. Seule exception : `/results` reste affiché pendant `round_active` si le joueur a déjà validé la balise.

### 1. Accueil

C'est l'accueil B dans le thème Exploration.

- En-tête : `QsLogo` et le nom QuickSeek. Pas de profil ni de notifications, puisqu'il n'y a pas de comptes.
- Titre en trois lignes : « Où part-on explorer aujourd'hui ? ».
- `QsMarquee` d'objets, alimenté par `GET /v1/missions/catalog` (avec une liste de secours livrée dans l'app).
- Tuile « Lancer une expédition » : demande un pseudonyme choisi sur le moment (1 à 24 caractères après suppression des espaces autour, sans caractère de contrôle), puis `POST /v1/sessions` avec le preset `classic`.
- Tuile « Rejoindre une équipe » : ouvre une feuille avec `QsCodeInput`, et le champ du pseudonyme (le bouton « Scanner un QR code » viendra avec la caméra). Dès que les 6 caractères sont saisis, l'app appelle GET …/preview : la feuille affiche « Expédition de {hostNickname} · {playerCount}/{maxPlayers} ». Si joinable vaut false (pleine, terminée, ou partie lancée avec allowLateJoin à false), le message s'affiche avant même la saisie du pseudonyme.
- Encart « Comment jouer » à la place de l'historique : un bouton **replié par défaut** qui déplie quatre étapes (former l'équipe, découvrir l'objectif, le réussir, grimper au classement) et les fait défiler à l'écran.
- Pas de barre d'onglets : sans comptes, il n'y a ni classement général ni carnet à afficher.
- Au lancement, s'il reste une session enregistrée : `GET /v1/sessions/{code}`, puis carte « Reprendre l'expédition K7QF3X » si la réponse est 200.

### 2. Camp de base

- Carte du code (Big Shoulders 54, couleur forêt) ; bouton QR qui affiche un QR de `quickseek://join/K7QF3X` (qr\_flutter, sans caméra) ; bouton partager.
- Liste de l'équipe (`QsPlayerRow`) avec l'entrée animée des nouveaux, le badge GUIDE pour l'hôte et un point de connexion. Un joueur dont `connected` vaut false (téléphone verrouillé, réseau coupé) s'affiche en gris : « déconnecté ». Le serveur lui garde sa place 10 min et il revient seul en rouvrant l'app ; au-delà, `player_left` arrive avec `reason: timeout`.
- **Exclure un joueur** (hôte seulement) : un appui long sur sa ligne ouvre « Exclure Sam ? », puis `DELETE …/players/{id}`.
- Trois tuiles de résumé : balises, durée, terrain. Pour l'hôte, un appui ouvre une feuille de paramètres générée depuis `GET /v1/settings/schema` (int → curseur, bool → interrupteur, enum → boutons segmentés). En haut, trois modes seulement : Classique, Rapide et Démo, avec celui de la partie (`settings.preset`) sélectionné. « Mouvements » n'est qu'un type d'objectif. Les points, « finir quand tous ont réussi » et la difficulté sont fixes : l'app les masque même si un ancien serveur les décrit encore (`editableSchema`).
- Bouton « Partir en expédition » : actif pour l'hôte seulement, et désactivé avec la raison affichée s'il manque des joueurs (seuls les joueurs actifs comptent pour `minPlayers`). Les autres voient « En attente du guide… ». Si le guide reste déconnecté plus de 3 min, `host_changed` désigne le joueur connecté arrivé le plus tôt ; le badge et les contrôles suivent `hostId`.
- Retour : confirmation, puis `DELETE /players/me`.

### 3. Compte à rebours

Plein écran sable, chiffre géant 3, 2, 1, calculé à partir de `startsAt` et du décalage d'horloge. Une vibration à chaque seconde. Plus tard, la caméra et le modèle se chargeront pendant ce temps.

### 4. Balise

- **Phase 1, sans caméra** : fond sable avec QsTopoBackground, viseur aux coins couleur kraft et « Trouve-le autour de toi » au centre. Plus tard : vue caméra plein écran (YOLOView), viseur lin, ligne de balayage orange, zoom et lampe torche.
- Haut : pastille « Balise 3 / 5 » (roundNumber / totalRounds), QsTimerRing calculé à partir de endsAt, score.
- Toasts mission\_completed des autres joueurs, avec completionsCount (« 2 trouvailles »).
- Bouton « Plus » : « Quitter l'expédition » pour tous (DELETE …/players/me) ; « Passer la balise » (POST …/skip) et « Terminer l'expédition » (POST …/end) pour l'hôte. Chaque action demande une confirmation.
- Panneau du bas couleur lin : « PROCHAINE BALISE », label et hint dans la langue du téléphone, avatars de ceux qui l'ont trouvée, bouton « Valider la trouvaille ».
- Phase 1 : le bouton s'active une seconde après startedAt (le serveur refuse avant avec TOO\_FAST) et envoie une validation simulée (section Caméra et détection). Plus tard, il ne s'activera qu'après le verrouillage de l'objet. Dans les deux cas, c'est le joueur qui appuie, jamais l'app seule.

### 5. Balise trouvée et résultats

Deux variantes du même écran :

- **Trouvée** (validation acceptée) : haut orange avec les feuilles qui tombent, « Balise trouvée ! », « +75 pts », rang et temps. Le classement de la balise se met à jour en direct, avec la barre « Fin de la balise dans ».
- **Fin de balise** (`round_ended`, que le joueur ait trouvé ou non) : résultats complets, puis « Balise suivante dans 8 s » jusqu'à `nextRoundAt`.

### 6. Sommet final

Trois montagnes qui montent (flutter\_animate), un drapeau orange sur le premier, le 4e et les suivants en liste. Deux cartes viennent de `game_ended.stats` (ou de `summary.stats` dans l'instantané si le joueur revient après la fin) : la balise la plus rapide (`fastestFind`, masquée si null) et « Tes trouvailles / Meilleur rang », lue dans l'entrée de `stats.players` dont playerId vaut selfPlayerId (`missionsFound`, `bestRank`, « — » si null). Boutons « Nouvelle expédition » (hôte : POST /restart, les autres attendent) et partager. Rien n'est conservé après la partie.

## Couche données : REST, modèles, erreurs

Un seul `ApiClient` couvre tous les endpoints `/v1` du backend. Il ajoute le jeton, convertit chaque erreur en `ApiException` typée et ne renvoie que des modèles `freezed`.

**Configuration**

```bash
flutter run --dart-define=API_URL=https://quickseek.fly.dev
```

`API_URL` donne la base REST ; l'URL WebSocket est dérivée (`https` devient `wss`) ou reprise du champ `wsUrl` renvoyé à la création.

**Méthodes de l'`ApiClient`**

| Méthode | Endpoint | Réponse du serveur |
| --- | --- | --- |
| `settingsSchema()` | `GET /v1/settings/schema` | `{version, settings: [SettingDef], presets: [Preset]}` |
| `catalog()` | `GET /v1/missions/catalog` | `{"missions": [Mission]}` |
| `createSession(nickname, preset?, settings?)` | `POST /v1/sessions` (201) | `JoinResult {session, playerId, playerToken, wsUrl}` |
| `preview(code)` | `GET …/preview` | `{code, state, joinable, playerCount, maxPlayers, allowLateJoin, hostNickname, settings, createdAt}` |
| `join(code, nickname)` | `POST …/players` (201) | `JoinResult` |
| `getSession(code)` | `GET /v1/sessions/{code}` | `{"session": SessionSnapshot}` |
| `leave(code)` / `kick(code, playerId)` | `DELETE …/players/me` et `…/players/{playerId}` (204) | rien |
| `updateSettings(code, patch)` | `PATCH …/settings` (accepte `preset`) | `{"settings": Settings}` |
| `start(code)` | `POST …/start` (202) | `{"session": SessionSnapshot}` |
| `skip(code)` / `end(code)` / `restart(code)` | `POST …/skip`, `/end`, `/restart` | 200 ; l'effet arrive par le WebSocket |
| `complete(code, CompletionRequest)` | `POST …/completions` | `{alreadyCompleted, completion, totalScore, missionsFound}` |
| `scoreboard(code)` | `GET …/scoreboard` | `{"scoreboard": [ScoreEntry]}` |

Pas d'endpoint `/v1/meta` : les règles sont codées en dur dans `core/rules.dart`, d'après `docs/api.md`. Pseudonyme : 1 à 24 caractères après suppression des espaces autour, sans caractère de contrôle, unique dans la session sans tenir compte de la casse. Code : 6 caractères parmi `ABCDEFGHJKMNPQRSTUVWXYZ23456789`, saisis en majuscules. `label` et `hint` sont des objets `{fr, en}` : l'app choisit la langue du téléphone, avec le français par défaut.

**Intercepteurs dio**

1. **Authentification** : ajoute `Authorization: Bearer <token>` depuis `SessionStore` pour les routes `/v1/sessions/{code}/…`.
2. **Erreurs** : lit `{"error":{"code","message","field","requestId"}}` et lance `ApiException(code: ApiErrorCode.sessionFull, …)`. Les codes sont un `enum` aligné sur docs/api.md. Le champ field désigne le champ fautif, affiché sous la saisie ; requestId est journalisé pour le débogage.
3. **Délais** : 5 s pour se connecter et 8 s pour la réponse. Seuls les `GET` et `POST /completions` (idempotent) sont réessayés automatiquement.

**Ce que l'interface fait de chaque erreur**

| Code | Réaction dans l'app |
| --- | --- |
| `SESSION_NOT_FOUND`, `UNAUTHORIZED`, `PLAYER_NOT_ACTIVE` | Effacer la session locale, retour à l'accueil, message « Cette expédition n'existe plus » (ou « Tu ne fais plus partie de cette expédition ») |
| `VALIDATION_ERROR` | Message sous le champ désigné par `field` |
| `NICKNAME_TAKEN` | Erreur sous le champ, avec une suggestion « Maya 2 » |
| `SESSION_FULL`, `GAME_IN_PROGRESS`, `SESSION_FINISHED` | Message dans la feuille « Rejoindre » |
| `NOT_HOST`, `INVALID_STATE`, `PLAYER_NOT_FOUND` | Ne devrait pas arriver (boutons masqués) ; on journalise et on recharge l'instantané |
| `NOT_ENOUGH_PLAYERS` | Raison affichée sous « Partir en expédition » |
| `NOT_ENOUGH_MISSIONS` | « Pas assez d'objets pour ce nombre de balises », avec un raccourci vers les paramètres |
| `ROUND_NOT_ACTIVE`, `MISSION_MISMATCH` | Validation trop tardive : on recharge l'instantané, message court « Trop tard pour cette balise » |
| `TOO_FAST` | Bouton bloqué la première seconde ; sinon, nouvel envoi automatique après 1 s |
| `WRONG_CLASS`, `LOW_CONFIDENCE` | N'arrivent pas avec la validation simulée ; plus tard : « Pas tout à fait, vise mieux » |
| `RATE_LIMITED` | Attendre `Retry-After`, puis réessayer en silence |
| `SERVER_FULL` | « Serveur plein, réessaie dans un moment » |
| Réseau, `TIMEOUT`, `INTERNAL` | Validation : file d'attente ; autres actions : bouton « Réessayer » |

**Modèles** (freezed, en miroir de `docs/api.md`) :

- `SessionSnapshot` : code, state, hostId, **selfPlayerId**, settings, players, scoreboard, countdown, round, summary, seq, serverTime, nextTransitionAt.
- `Player` : id, nickname, status (`active` | `left` | `kicked`), connected, joinedAt, score, missionsFound.
- `RoundView` : number, totalRounds, mission, startedAt, endsAt, et en `round_results` endedAt, endReason, nextRoundAt, completions.
- `Mission` : id, targetId, pool, difficulty, label, hint, modelClass, acceptedClasses, minConfidence. `LocalizedText {fr, en}` pour label et hint.
- `Completion` : playerId, nickname, receivedAt, elapsedMs, rank, points, confidence.
- `ScoreEntry` : rank, playerId, nickname, score, missionsFound, connected, status.
- `GameSummary` (reason, finishedAt, podium, stats) et `GameStats` (totalRoundsPlayed, totalCompletions, averageFindMs, fastestFind, players : `PlayerGameStats` avec missionsFound, bestRank et averageFindMs, ces deux derniers pouvant être null).
- `Settings` (avec `preset`, le dernier preset appliqué, vide si le serveur est plus ancien), `SettingDef`, `Preset`, `CompletionRequest`, `CompletionResult`.

Les dates sont lues en DateTime UTC, et les clés inconnues sont ignorées pour suivre les évolutions de l'API.

## Temps réel : WebSocket et reconnexion

`GameSocket` garde une seule connexion par session et la rétablit seul après une coupure. Il expose un `Stream<ServerEvent>` et un `Stream<SocketStatus>` (`connecting`, `connected`, `reconnecting`, `closed(reason)`).

**Événements**, une union scellée `ServerEvent` décodée depuis `{type, seq, serverTime, data}` :

`SessionSnapshot`, `PlayerJoined`, `PlayerLeft`, `PlayerConnection`, `HostChanged`, `SettingsUpdated`, `GameStarting`, `RoundStarted`, `MissionCompleted`, `ScoreboardUpdated`, `RoundEnded`, `GameEnded`, `SessionClosed`, `ServerShutdown`, `Pong`, et `Unknown` pour un type que l'app ne connaît pas encore (ignoré sans erreur).

Champs à retenir : `round_started` porte roundNumber, totalRounds, mission, startedAt et endsAt (pas d'objet round) ; `mission_completed` porte totalScore et completionsCount ; `host_changed` porte newHostId et newHostNickname ; `player_left` porte une raison `left`, `kicked` ou `timeout`. Le `session_snapshot` donne `selfPlayerId`, qui devient `myId` dans GameState.

**Connexion**

1. `IOWebSocketChannel.connect(wsUrl, headers: {'Authorization': 'Bearer …'}, pingInterval: 15 s)`.
2. Le premier message doit être `session_snapshot` : il remplace tout l'état de `GameController`.
3. Chaque événement suivant dont le `seq` est inférieur ou égal au dernier `seq` appliqué est ignoré.
4. À chaque message, le décalage d'horloge est recalculé : `offset = serverTime − DateTime.now()`. On garde la moyenne des 5 dernières mesures pour lisser les sauts.

**Reconnexion**

| Situation | Réaction |
| --- | --- |
| Coupure sans code, `1001`, `1012`, erreur réseau | Reconnexion après 0 s, 0,5 s, 1 s, 2 s, 4 s, puis toutes les 5 s, avec ±20 % d'aléatoire |
| `4009` (file d'envoi pleine) | Reconnexion immédiate |
| `4008` (remplacée) | Ne rien faire : une autre connexion de ce téléphone est active |
| `4001`, `4004`, `4011` | Fin : effacer la session, retour à l'accueil avec la raison |
| `4010` | Fin : « Tu as été retiré de l'expédition » |
| Réseau revenu (`connectivity_plus`) | Annuler l'attente en cours et reconnecter tout de suite |
| App revenue au premier plan | Reconnecter tout de suite si la connexion n'est plus ouverte |
| App en arrière-plan plus de 30 s | Fermer proprement ; on reconnecte au retour |

Pendant une reconnexion, l'écran garde le dernier état connu, affiche `QsReconnectBanner` et laisse la caméra tourner. L'instantané reçu au retour corrige tout d'un coup : la balise en cours, le chrono et le score.

**File de validations** (`CompletionQueue`)

- Une validation obtient un `clientRequestId` (UUID) dès sa création, puis est enregistrée dans `shared_preferences` avant tout envoi.
- Elle est renvoyée avec le même identifiant jusqu'à recevoir une réponse HTTP (2xx ou 4xx), à chaque reconnexion et toutes les 3 s.
- Elle est abandonnée si la balise a changé entre-temps (`missionId` différent dans l'instantané).
- Le serveur compte l'heure d'arrivée, donc l'interface affiche « Envoi de ta trouvaille… » pour être honnête sur ce délai.

## Caméra et détection d'objets — phase ultérieure

**Rien de cette section n'est à implémenter en phase 1, sauf la validation simulée.** Elle permet de jouer de vraies parties de test : le serveur l'accepte comme une vraie détection. La caméra et YOLO se brancheront ensuite derrière la même interface.

**En attendant : validation simulée**

- `ObjectDetector` est une interface ; la phase 1 fournit `SimulatedDetector`, `YoloDetector` viendra ensuite.
- À l'appui sur « Valider la trouvaille », `MissionController` crée une CompletionRequest : missionId de la balise en cours, detectedClass = mission.modelClass, confidence = 1.0, roundNumber et un clientRequestId (UUID). Elle passe par la CompletionQueue.
- Le bouton reste désactivé pendant la première seconde après startedAt, calculée avec le décalage d'horloge, car le serveur répond TOO\_FAST avant.
- Une seule validation par balise : le bouton passe à « Envoi… » jusqu'à la réponse, puis l'écran Trouvée s'affiche.
- Quand la détection arrivera, la validation simulée sera réservée aux versions de débogage.

**Plus tard : YOLO26n**

La détection tourne sur le téléphone avec YOLO26n via `ultralytics_yolo`. On ne valide un objet qu'après l'avoir vu de façon stable pendant un court moment : on évite ainsi les faux positifs d'une seule image.

**Mise en place**

- Le modèle est livré dans `assets/models` (`.tflite` pour Android, Core ML pour iOS) plutôt que téléchargé au premier lancement. Cela fonctionne hors ligne, et la démo ne dépend pas du Wi-Fi.
- `YOLOView` affiche la caméra et renvoie les résultats via `onResult`. On masque ses boîtes par défaut et on dessine les nôtres (cadre lin, étiquette orange) pour coller au design.
- La détection n'est active que pendant `round_active`, à 5 ou 10 analyses par seconde au lieu de 30, pour la batterie et la chauffe.
- Le modèle est préchargé pendant le compte à rebours.

**Règle de verrouillage** (`ScanController`)

- On garde les détections dont la classe, sans espaces autour et sans tenir compte de la casse, vaut `mission.modelClass` ou l'une des `mission.acceptedClasses` (même règle que le serveur).
- Sur ces détections, on exige confidence ≥ `mission.minConfidence` et une boîte couvrant au moins 4 % de l'image (pas un objet minuscule au loin).
- L'objet est verrouillé s'il remplit ces conditions sur au moins 3 des 5 dernières analyses.
- Au verrouillage : vibration moyenne, le cadre devient plein, le bouton « Valider la trouvaille » s'active.
- À l'appui : on capture detectedClass et la meilleure confiance des 5 dernières analyses, on crée la CompletionRequest et on la donne à la CompletionQueue.
- Il ne peut y avoir qu'une validation par balise : le bouton passe à « Envoi… » jusqu'à la réponse.

**Correspondance avec le serveur** : les classes viennent du catalogue du serveur (`modelClass`, par exemple `stop sign`, `bicycle`, `cup`). Au démarrage, l'app vérifie que chaque `modelClass` du catalogue existe dans les étiquettes du modèle et journalise un avertissement sinon.

Ce que le serveur vérifie de son côté : la mission en cours, la classe (`modelClass` ou une des `acceptedClasses`), la confiance minimale et le délai minimum de 1 s. La règle des 3 analyses sur 5 et la taille de la boîte existent seulement dans l'app : elles servent l'expérience, pas la sécurité.

**Mode démo**, une fois la caméra en place : la validation simulée de la phase 1 reste accessible dans les versions de débogage, par un appui long sur le nom de la balise. Elle permet de tester tout le parcours à l'intérieur sans l'objet.

## Gestion d'état avec Riverpod

Toute la partie tient dans un seul objet immuable, `GameState`, que `GameController` reconstruit à chaque événement reçu. Une fonction pure `reduce(state, event)` contient toute la logique : elle se teste sans réseau ni widgets.

**Providers**

| Provider | Type | Rôle |
| --- | --- | --- |
| `configProvider` | `Provider` | `API_URL`, délais |
| `apiClientProvider` | `Provider` | Instance `ApiClient` |
| `sessionStoreProvider` | `Provider` | Lecture et écriture locales |
| `activeSessionProvider` | `NotifierProvider` | `{code, playerId, token, wsUrl}` ou `null` |
| `gameSocketProvider` | `Provider` (dépend de la session) | Ouvre et ferme le socket avec la session |
| `gameControllerProvider` | `NotifierProvider<GameState>` | Applique les événements, expose les actions (`start`, `end`, `restart`, `updateSettings`) |
| `clockOffsetProvider` | `NotifierProvider<Duration>` | Décalage avec l'horloge du serveur |
| `remainingTimeProvider` | `StreamProvider<Duration>` | Temps restant, mis à jour 4 fois par seconde |
| `missionControllerProvider` | `NotifierProvider<MissionState>` | Envoi de la validation et résultat (le verrouillage caméra s'ajoutera plus tard) |
| `completionQueueProvider` | `Provider` | Validations en attente |
| `connectivityProvider` | `StreamProvider` | En ligne ou non |

**`GameState`**

```dart
@freezed
class GameState with _$GameState {
  const factory GameState({
    required String code,
    required SessionPhase phase,     // lobby, countdown, roundActive, roundResults, finished
    required String hostId,
    required String myId,            // selfPlayerId de l'instantané
    required Settings settings,
    required List<Player> players,
    RoundView? round,                // balise en cours ou dernière terminée
    RoundEnded? lastResults,
    GameSummary? summary,            // podium et stats, en finished
    required List<ScoreEntry> scoreboard,
    DateTime? nextTransitionAt,
    required int seq,
    @Default(SocketStatus.connecting) SocketStatus socket,
    @Default([]) List<GameToast> toasts,
  }) = _GameState;

  bool get isHost => hostId == myId;
  bool get iFoundCurrent => round?.completions.any((c) => c.playerId == myId) ?? false;
}
```

**Exemple de réduction**

```dart
GameState reduce(GameState s, ServerEvent e) => switch (e) {
  SessionSnapshotEvent(:final data) => GameState.fromSnapshot(data), // myId = data.selfPlayerId
  RoundStartedEvent() => s.copyWith(
      phase: SessionPhase.roundActive,
      round: RoundView.started(e.roundNumber, e.totalRounds, e.mission, e.startedAt, e.endsAt),
      lastResults: null),
  MissionCompletedEvent() => s.withCompletion(e).withToast(e),
  ScoreboardUpdatedEvent(:final scoreboard) => s.copyWith(scoreboard: scoreboard),
  RoundEndedEvent() => s.copyWith(phase: SessionPhase.roundResults, lastResults: e, nextTransitionAt: e.nextRoundAt),
  GameEndedEvent() => s.copyWith(phase: SessionPhase.finished, scoreboard: e.scoreboard,
      summary: GameSummary(reason: e.reason, finishedAt: e.finishedAt, podium: e.podium, stats: e.stats)),
  HostChangedEvent(:final newHostId) => s.copyWith(hostId: newHostId),
  _ => s.applyMinor(e), // joueurs, paramètres, compte à rebours
};
```

Le routeur écoute `gameControllerProvider.select((s) => s.phase)` via un `refreshListenable` : seule la phase déclenche une navigation.

## Plateformes, permissions et configuration

L'app vise d'abord Android, plus simple à installer sur les téléphones du jury avec un APK. iOS demande un Mac et Xcode.

| Élément | Android | iOS |
| --- | --- | --- |
| Caméra | Plus tard : `<uses-permission android:name="android.permission.CAMERA"/>` | Plus tard : `NSCameraUsageDescription` : « QuickSeek utilise la caméra pour repérer les objets de la mission. Les images restent sur ton téléphone. » |
| Internet | `INTERNET` (présent par défaut en debug, à ajouter pour la release) | Rien |
| HTTP non chiffré en local | `android:usesCleartextTraffic="true"` dans le manifeste **debug** seulement | Exception ATS dans la configuration Debug seulement |
| Lien profond `quickseek://` | `intent-filter` avec `android:scheme="quickseek"` | `CFBundleURLTypes` |
| Orientation | Portrait seulement | Portrait seulement |
| Version minimale | `minSdk` par défaut de Flutter, à relever si `ultralytics_yolo` l'exige plus tard | iOS 15 et plus |
| Modèle | Plus tard : `yolo26n.tflite` dans les assets, sans compression (`noCompress 'tflite'`) | Plus tard : `yolo26n.mlpackage` ajouté au bundle |

**Environnements**, passent par `--dart-define` :

- `API_URL=http://10.0.2.2:8080` pour l'émulateur Android.
- `API_URL=http://<IP du Mac>:8080` pour un vrai téléphone sur le même Wi-Fi.
- `API_URL=https://quickseek.fly.dev` pour la démo et l'APK.

**Cycle de vie** : en arrière-plan, le socket se ferme après 30 s (plus tard, la caméra s'arrêtera aussi). Au retour, le socket se reconnecte, ce qui renvoie un instantané frais. L'écran reste allumé pendant une partie (`wakelock_plus`).

## Tests et qualité

L'essentiel de la logique est dans des fonctions pures (`reduce`, règle de verrouillage, délai entre tentatives, décalage d'horloge) : on la teste vite, sans appareil.

| Niveau | Ce qu'on teste | Outils |
| --- | --- | --- |
| Unitaires | Décodage JSON de chaque événement et de l'instantané ; `reduce` pour chaque événement ; ignorer un `seq` ancien ; requête de validation simulée (classe, confiance 1.0, blocage de la 1re seconde) ; suite des délais de reconnexion ; calcul du temps restant | `flutter_test` |
| Données | Conversion des erreurs `ApiException` ; idempotence de la file de validations ; codes de fermeture et décision « reconnecter ou arrêter » | `mocktail`, faux serveur |
| Widgets | `QsCodeInput` (saisie, collage, majuscules) ; bouton de validation désactivé pendant la première seconde ; bouton « Partir » visible pour l'hôte seulement | `WidgetTester` |
| Golden | Accueil, camp de base, balise trouvée, sommet, comparés aux captures de référence | `matchesGoldenFile` |
| Intégration | Parcours complet contre le vrai backend local avec 2 bots `fakeplayer` : créer, rejoindre, lancer, valider (validation simulée), sommet | `integration_test` |
| Manuel | Deux vrais téléphones sur données mobiles, Wi-Fi coupé en pleine balise, app tuée puis relancée, vrai panneau stop dehors (une fois la détection en place) | — |

**CI** : `flutter analyze`, `flutter test` et `flutter build apk --release` sur chaque pull request dans GitHub Actions. L'APK est joint en artefact pour l'installer directement sur les téléphones de test.

## Plan de travail par étapes

Le plan suit celui du backend : chaque étape se termine par un écran qui marche contre l'API réelle. Tant que l'étape 2 du backend n'est pas prête, l'app peut avancer avec un faux `GameSocket` qui rejoue des événements écrits à la main.

### Étape 0 — Socle (environ 2 h, avant l'événement si possible)

- [ ] `flutter create`, paquets, `flutter_lints`, `build_runner`.
- [ ] Thème : jetons, typographie, polices livrées, `ThemeExtension`.
- [ ] go\_router avec des écrans vides pour chaque route.
- [ ] `core/rules.dart` et premiers modèles freezed, testés sur les exemples JSON de `docs/api.md`.
- [ ] Workflow GitHub Actions qui produit un APK.

Terminé quand : l'APK s'installe sur un téléphone, montre l'accueil vide.

### Étape 1 — Accueil et camp de base (environ 4 h)

- [ ] Composants `QsTile`, `QsPrimaryButton`, `QsCodeInput`, `QsPlayerRow`, `QsMarquee`, `QsLogo`.
- [ ] `ApiClient`, modèles, conversion des erreurs, `SessionStore`.
- [ ] Accueil complet, feuille « Rejoindre » avec aperçu (sans scan QR).
- [ ] Camp de base statique depuis `GET /v1/sessions/{code}`.

Terminé quand : deux téléphones créent et rejoignent la même expédition, et chaque erreur prévue affiche le bon message.

### Étape 2 — Temps réel (environ 4 h)

- [ ] `GameSocket`, `ServerEvent`, `GameController` avec `reduce`.
- [ ] Camp de base en direct ; paramètres de l'hôte générés depuis le schéma.
- [ ] Reconnexion complète, bandeau, codes de fermeture, reprise au lancement.
- [ ] Redirections du routeur pilotées par la phase.

Terminé quand : couper le Wi-Fi d'un téléphone dans le camp de base puis le rallumer le remet à jour en moins de 2 s.

### Étape 3 — Boucle de jeu (environ 5 h)

- [ ] Compte à rebours, écran Balise sans caméra, `QsTimerRing`, toasts, menu « Plus » (quitter, passer, terminer).
- [ ] `MissionController` : validation simulée, `CompletionQueue`.
- [ ] Balise trouvée, résultats de manche, sommet final, rejouer.
- [ ] Interface ObjectDetector avec SimulatedDetector.

Terminé quand : une partie de 3 balises se joue de bout en bout à deux téléphones avec la validation simulée.

### Étape 4 — Finitions et démo (le temps restant)

- [ ] Animations (entrées, feuilles, sommets), vibrations, sons facultatifs.
- [ ] Messages d'erreur et bandeau de reconnexion peaufinés sur de vrais téléphones.
- [x] Preset `demo` (12 manches, 8 objets d'intérieur et 4 mouvements) accessible depuis les paramètres du camp de base.
- [x] Encart « Comment jouer » sur l'accueil, replié par défaut.
- [ ] Vidéo de secours d'une partie complète.

### Étape 5 — Caméra et détection (phase ultérieure)

- [ ] `ultralytics_yolo`, modèle YOLO26n livré dans les assets, permissions caméra Android et iOS.
- [ ] `YoloDetector` derrière `ObjectDetector`, ScanController et règle de verrouillage 3 sur 5 (avec acceptedClasses).
- [ ] Écran Balise en vue caméra, zoom et lampe torche ; scan QR (`mobile_scanner`) dans la feuille « Rejoindre ».
- [ ] Seuils `minConfidence` ajustés avec de vrais objets ; validation simulée limitée aux versions de débogage.

Terminé quand : une partie de 3 balises se joue de bout en bout à deux téléphones avec de vrais objets.

### Si le temps manque

À couper dans cet ordre : sons, encart « Comment jouer », écran de paramètres (le preset suffit). Le noyau à protéger : rejoindre, camp de base en direct, balise, validation, classement, reconnexion.

## Alignement avec le backend

Ce plan a été vérifié contre le README et `docs/api.md` du backend. La plupart des compléments demandés existaient déjà ; deux ont été ajoutés au serveur (délais du lobby, statistiques par joueur) et `/v1/meta` a été abandonné (détails dans [QuickSeek — Compléments du backend](https://claude.ai/artifact/NugoEguyHn2uD26DSqeNw6)). Voici ce qui compte pour l'app.

| Point du contrat | Ce que l'app fait | Étape |
| --- | --- | --- |
| Création et arrivée : `session`, `playerId`, `playerToken`, `wsUrl` au premier niveau | `JoinResult`, enregistré dans SessionStore | 1 |
| Aperçu : `joinable`, `allowLateJoin`, `hostNickname` | Feuille « Rejoindre » dès le 6e caractère | 1 |
| Pas de `/v1/meta` | Pseudonyme (1 à 24) et code codés en dur dans `core/rules.dart` | 1 |
| Catalogue `{"missions": [Mission]}`, label et hint en `{fr, en}` | Bandeau de l'accueil ; plus tard, vérification des classes du modèle | 1 |
| `selfPlayerId` dans l'instantané | `myId` de GameState | 2 |
| Lobby : place gardée 10 min, rôle d'hôte gardé 3 min (30 s en partie) | Joueur grisé si `connected` vaut false ; badge GUIDE qui suit `host_changed` | 2 |
| `POST …/skip` (hôte) | « Passer la balise » dans le menu « Plus » | 3 |
| Validation : `alreadyCompleted`, `completion`, `totalScore`, `missionsFound` ; délai minimum de 1 s | Écran Trouvée ; bouton bloqué la première seconde | 3 |
| `stats.players` et `fastestFind` | Les deux cartes du sommet | 3 |
| `acceptedClasses` | Règle de verrouillage | 5 |

## Risques et points ouverts

| Risque | Effet | Parade |
| --- | --- | --- |
| (Phase ultérieure) Détection peu fiable de loin, de biais ou de nuit | Joueurs frustrés, démo ratée | Tester tôt dehors ; ajuster `minConfidence` par objet ; garder le mode démo ; choisir des objets faciles pour le jury |
| (Phase ultérieure) Batterie et chauffe | Téléphone lent après 10 min | 5 à 10 analyses par seconde, détection coupée hors `round_active` |
| Wi-Fi du lieu qui isole les appareils | Rien ne se connecte | Backend sur Fly.io, test sur données mobiles |
| iOS sans compte développeur payant | Installation compliquée pour d'autres que l'équipe | Démo sur Android avec l'APK, iPhone branché à un Mac en bonus |
| (Phase ultérieure) Classes du modèle différentes du catalogue | Une balise impossible à trouver | Vérification au démarrage et liste partagée avec l'équipe backend |
| (Phase ultérieure) Licence AGPL de YOLO | Bloquant pour un usage commercial | Sans effet pour le hackathon ; à revoir ensuite |
| Validation simulée en phase 1 | N'importe qui valide sans chercher l'objet | Acceptable pour les tests ; réservée aux versions de débogage dès que la détection arrive |

**Points ouverts**

- [ ] Choix du logo final : la Rose des vents est provisoire.

**Décidé**

- Validation au toucher : simulée en phase 1, après le verrouillage de l'objet une fois la caméra en place.
- Caméra, détection d'objets et scan QR reportés à une phase ultérieure (étape 5).
- Aucun historique ni statistique entre parties : pas de comptes, pseudonyme choisi sur le moment.
- Pas d'endpoint dédié aux classes reconnues ni de `/v1/meta` : le catalogue et `docs/api.md` suffisent.
