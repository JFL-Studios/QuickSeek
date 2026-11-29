# AGENTS.md — Contexte commun pour les agents IA (QuickSeek)

Ce fichier est le **point d'entrée unique** pour toute IA qui travaille sur ce dépôt (Claude Code, Codex, Cursor, Copilot, Gemini…).
`CLAUDE.md`, `GEMINI.md` et `.github/copilot-instructions.md` ne font que renvoyer ici.

**Avant de coder, lis dans l'ordre :**

1. ce fichier ;
2. [`docs/context/STATUS.md`](docs/context/STATUS.md) : où on en est, ce qui reste à faire, questions ouvertes ;
3. [`docs/context/DECISIONS.md`](docs/context/DECISIONS.md) : décisions déjà prises (ne pas les rediscuter sans raison) ;
4. le document de la partie sur laquelle tu travailles (tableau « Sources de vérité » ci-dessous).

**Quand tu termines une tâche**, mets à jour `docs/context/STATUS.md` (état + entrée datée dans le journal) et, si tu as pris ou changé une décision, `docs/context/DECISIONS.md`. C'est ce qui permet à l'agent suivant de reprendre sans rien perdre.

---

## Le projet en bref

**QuickSeek** est un jeu mobile multijoueur créé pour un hackathon (ASETIN, novembre 2026).
Les joueurs rejoignent une partie avec un code à 6 caractères. À chaque manche, le serveur donne un objet à trouver dans le monde réel (« trouve un panneau stop », « trouve une tasse »). Le joueur le cherche, le valide sur son téléphone, et le serveur classe les joueurs selon leur rapidité.

- Pas de comptes ni d'historique : pseudonyme choisi sur le moment, rien n'est conservé après la partie.
- La reconnaissance d'objets se fait **sur le téléphone**. Le serveur ne reçoit que `{missionId, detectedClass, confidence}`, jamais d'image.
- Vocabulaire de l'interface (thème « Exploration ») : voir le glossaire plus bas.

## Organisation du dépôt

| Dossier | Contenu | État |
| --- | --- | --- |
| `backend/` | Serveur Go (REST + WebSocket), état en mémoire, déployé sur Fly.io | **Implémenté et testé** ; déploiement en cours de mise en place |
| `game_logic/` | Workspace Flutter/Dart : `packages/camera_frames` (caméra partagée), `packages/object_recognition` (défis « trouve l'objet » avec MediaPipe, catalogue de 63 objets), `apps/object_recognition_lab` (app de calibrage) | Implémenté par l'équipe, 100+ tests ; à valider sur Android |
| `frontend/` | L'app Flutter du jeu (thème Exploration, Riverpod, go_router) | **Phase 1 implémentée et testée** (sans caméra) ; suivre `docs/plans/flutter-app-plan.md` |
| `docs/context/` | Contexte partagé entre agents : état, décisions, design | À tenir à jour |
| `docs/plans/` | Plans d'implémentation exportés de claude.ai | Plan Flutter = actif ; plan backend = historique |
| `.github/workflows/` | `backend-ci.yml` (tests sur main/prod), `backend-deploy.yml` (déploiement Fly.io sur `prod`) | En place |

> L'emplacement exact de l'app (`app/` à la racine ou `game_logic/apps/quickseek` dans le workspace pub) est une **question ouverte**, voir `STATUS.md`.

## Sources de vérité

En cas de contradiction, la ligne la plus haute gagne.

| Sujet | Source de vérité |
| --- | --- |
| Contrat d'API (routes, JSON, événements WS, codes d'erreur et de fermeture) | [`backend/docs/api.md`](backend/docs/api.md) |
| Architecture, configuration et exploitation du backend | [`backend/README.md`](backend/README.md) puis le code |
| Reconnaissance d'objets (caméra, MediaPipe, catalogue) | [`game_logic/README.md`](game_logic/README.md) |
| Plan de l'app Flutter | [`docs/plans/flutter-app-plan.md`](docs/plans/flutter-app-plan.md) (copie de https://claude.ai/artifact/LGVhkjzQZYYGQmcd2463JB) |
| Design (couleurs, typo, écrans) | [`docs/context/DESIGN.md`](docs/context/DESIGN.md) + canvas https://claude.ai/artifact/L3eTZNYLJRvE1KSTkNfG5m (page « Exploration ») |
| Décisions et état | `docs/context/DECISIONS.md`, `docs/context/STATUS.md` |
| Plan initial du backend | `docs/plans/backend-plan.md`, **historique seulement** |

Les liens claude.ai ne sont lisibles que par le propriétaire du compte. Les copies Markdown du dépôt sont celles que les agents doivent utiliser et modifier.

## Commandes utiles

### Backend (Go, `go.mod` demande Go 1.27.4)

```sh
cd backend
go run ./cmd/server                            # serveur local sur :8080
go run ./cmd/fakeplayer -bots 4 -rounds 2      # partie complète simulée (exit 0 si OK)
go run ./cmd/fakeplayer -code K7QF3X -bots 3   # bots qui rejoignent une session existante
go vet ./... && go test ./...                  # go test -race demande gcc (ou: make race-docker)
```

### Déploiement (Fly.io, app `quickseek`, une seule machine)

- Automatique : push sur la branche `prod` (ou Actions → « Deploy backend » → Run workflow). Le secret GitHub `FLY_API_TOKEN` doit exister.
- Manuel : `cd backend && fly deploy --remote-only --ha=false`.
- Vérifier : `fly machines list -a quickseek` (exactement **1** machine) et `curl https://quickseek.fly.dev/healthz`.

### game_logic (Flutter workspace)

```sh
cd game_logic && flutter pub get                      # une seule fois, depuis la racine du workspace
dart analyze
(cd packages/camera_frames && flutter test)
(cd packages/object_recognition && flutter test)
cd apps/object_recognition_lab && dart run mediapipe_core:bundle_models && flutter run
```

## Règles pour les agents

**Contrat et architecture**

- Ne change pas le contrat d'API sans mettre à jour `backend/docs/api.md`, les tests Go **et** `docs/plans/flutter-app-plan.md` dans le même changement.
- Le backend garde **tout l'état en mémoire, sur une seule machine**. N'ajoute ni base de données, ni Redis, ni deuxième machine sans décision explicite de l'équipe.
- Dans `backend/internal/game`, une goroutine acteur par session est la seule à modifier l'état. Les fonctions `…Locked` supposent qu'on est déjà dans l'acteur. Les tests utilisent `clock.Fake`, jamais `time.Sleep`.
- `internal/api` et `internal/ws` dépendent de `internal/game`, jamais l'inverse.

**App Flutter**

- Phase 1 **sans caméra ni détection** : validation simulée au toucher, derrière l'interface `ObjectDetector`.
- Pour la caméra (phase ultérieure), réutiliser d'abord les packages de `game_logic/` plutôt que d'en ajouter d'autres (voir la question ouverte YOLO / MediaPipe).
- Les écrans n'utilisent jamais une couleur en dur : jetons de `DESIGN.md` via un `ThemeExtension`.

**Git et sécurité**

- Ne commite jamais de secrets (`FLY_API_TOKEN`, `ADMIN_TOKEN`, `.env`). Les jetons joueurs ne doivent jamais apparaître dans les logs.
- `main` = développement. `prod` = ce qui est déployé : un push sur `prod` déploie.
- Ne pousse et ne fusionne que si un humain le demande.

**Langue**

- Docs et messages destinés à l'équipe : en **français**.
- Code, identifiants et messages de commit : en anglais.
- JSON en camelCase ; textes traduisibles sous la forme `{ "fr": "...", "en": "..." }`.

## Glossaire (interface « Exploration » ↔ code)

| Interface | Code / API |
| --- | --- |
| Expédition | session (`code` à 6 caractères) |
| Camp de base | lobby (`state: lobby`) |
| Guide | hôte (`hostId`) |
| Objectif (anciennement « balise ») | mission / manche (`round`, `mission`) : un objet à trouver ou un mouvement à faire |
| Trouvaille | validation (`completion`) |
| Sommet | fin de partie (`finished`, `game_ended`) |
