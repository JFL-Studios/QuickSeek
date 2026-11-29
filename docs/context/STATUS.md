# État du projet — QuickSeek

> À mettre à jour à la fin de chaque tâche : la section « État par partie » et une entrée datée dans le journal, la plus récente en haut.
> Dernière mise à jour : 2026-11-29.

## État par partie

| Partie | État | Prochaine action |
| --- | --- | --- |
| Backend Go | Implémenté : sessions, lobby, WebSocket, moteur de jeu, scores, reconnexion, limites de débit. Tests verts sur `game`, `config`, `mission`, `clock`, `auth`. | Lancer `go test ./...` complet avec Go 1.27.4 (seule une partie a été testée, avec Go 1.24) |
| Déploiement | `fly.toml`, `Dockerfile` et workflows en place. App Fly `quickseek` créée. Le premier déploiement par GitHub Actions a échoué : `FLY_API_TOKEN` contenait un retour à la ligne. | Recréer le secret (`fly tokens create deploy -x 999999h -a quickseek \| gh secret set FLY_API_TOKEN`), relancer le workflow, puis vérifier `/healthz` et qu'il n'y a qu'**une** machine |
| Reconnaissance d'objets (`game_logic/`) | `camera_frames` et `object_recognition` faits et testés (MediaPipe, catalogue de 63 objets). Fonctionne sur iPhone dans le labo. | Valider sur Android ; calibrer les seuils |
| App Flutter du jeu | **Phase 1 implémentée et testée** (`frontend/`) : 21 widgets Exploration, couche données (REST/WS/reconnexion/file de validations/détecteur simulé), contrôleurs Riverpod + `reduce`, et les 6 écrans complets (`Home`, `Lobby`, `Countdown`, `Mission`, `Results`, `Summit`). `flutter analyze` (0 problème) et `flutter test` (13/13) verts. | Tester sur téléphone/émulateur contre le backend déployé ; ensuite brancher la caméra (`game_logic/` ou YOLO) en phase 2 |
| Design | Thème « Exploration » choisi ; jetons dans `DESIGN.md`. | Choisir le logo final (la Rose des vents est provisoire) |

## Changements en attente

- [`docs/changes/2026-11-29-retours-design.md`](../changes/2026-11-29-retours-design.md) : retours sur le design, **à implémenter** (frontend + backend). Le canvas est déjà à jour. Contenu :
  - accueil sans titre ni bandeau d'objets ;
  - « balise » devient « objectif » ;
  - traduction de l'interface (fr/en) ;
  - copie du code au toucher ;
  - un seul mode de score ;
  - entracte de 5 s par défaut.

## Questions ouvertes

Chaque question à trancher par l'équipe ; noter la réponse dans `DECISIONS.md`.

1. **Deux catalogues d'objets incompatibles.**
   - Le backend (`backend/internal/mission/catalog.json`) a 22 missions avec des classes **COCO** (`stop sign`, `bicycle`, `car`, `bench`, `dog`…).
   - `game_logic` (`packages/object_recognition/assets/object_catalog.json`) a 63 objets, surtout des labels **ImageNet** (`coffee mug`, `cellular telephone`…), avec des identifiants différents (`stop_sign`, `cup`, `phone`…).
   - Pas bloquant pour la phase 1 (validation simulée), mais à aligner avant de brancher la caméra. Piste : générer le catalogue du backend à partir de celui de `game_logic` (`targetId` = `id`, `acceptedClasses` = `labels`, `minConfidence` repris), ou le charger par `CATALOG_PATH`.
   - Attention : plusieurs objets en extérieur du backend (voiture, vélo, bus, chien, banc, feu, borne fontaine, parcomètre) n'existent pas dans le catalogue de `game_logic`.
2. **YOLO ou MediaPipe pour la phase caméra ?** Le plan Flutter parle de `ultralytics_yolo` (YOLO26n), mais l'équipe a déjà construit et testé une solution **MediaPipe** dans `game_logic/`. Recommandation : réutiliser `game_logic`, ce qui évite aussi la licence AGPL de YOLO, et adapter la section « phase ultérieure » du plan.
3. **Où créer l'app Flutter ?**
   - `app/` à la racine, comme dans le plan.
   - Ou `game_logic/apps/quickseek`, dans le workspace pub, pour partager les versions de `camera`/`mediapipe_vision` le jour où on branche la caméra. Recommandé si la réponse à la question 2 est MediaPipe.
   - Note : MediaPipe impose `minSdk = 28` sur Android.
4. **Région Fly.io.** `backend/README.md` indique `yul` (Montréal), mais `backend/fly.toml` a `primary_region = 'iad'`. Choisir et aligner les deux (`yul` réduit la latence au Québec).
5. **Logo final** : à choisir sur le canvas de design.

## Journal

### 2026-11-29 — Retours sur le design (session claude.ai)

- Canvas « Exploration » mis à jour :
  - accueil : logo et nom en grand, sans titre ni bandeau d'objets ; « Comment jouer » en 4 étapes, avec les objectifs (objet ou mouvement) ;
  - « balise » devient « objectif » sur tous les écrans ;
  - code du camp de base copiable au toucher.
- Changements de code à faire décrits dans `docs/changes/2026-11-29-retours-design.md`.

### 2026-11-29 — Finition Phase 1 de l'app Flutter (`frontend/`)

- **Widgets Exploration (`lib/core/widgets/`)** : implémentation des 21 composants qui étaient en stubs (`QsTopoBackground`, `QsScreen`, `QsCard`, `QsLogo`, `QsPrimaryButton`, `QsSecondaryButton`, `QsIconButton`, `QsTile`, `QsAvatar`, `QsPlayerRow`, `QsScoreRow`, `QsCodeInput`, `QsMarquee`, `QsTimerRing`, `QsCountdownText`, `QsToast`, `QsReconnectBanner`, `QsSheet`, `QsConfirm`, `QsMessage`, `QsLeaves`, `QsMountains`).
- **Couche données (`lib/data/` & `lib/core/utils/`)** : `ApiClient` (Dio + auth/erreurs/retry), `GameSocket` (`web_socket_channel` + reconnexion `Backoff` + `connectivity_plus` + cycle de vie), `WsCloseCodes`/`decideClose`, `SessionStore`, `CompletionQueue` (persistance + retry + purge), `ClockOffsetTracker`, `ObjectDetector` + `SimulatedDetector`.
- **Couche logique (`lib/logic/`)** : fonction pure `reduce`, `SessionControllerImpl`, `GameControllerImpl`, `MissionControllerImpl`, raccordement complet de `providers.dart`.
- **Écrans de jeu manquants** : `CountdownScreen`, `MissionScreen` (phase 1 sans caméra, verrou 1 s `TOO_FAST`, menu « Plus »), `ResultsScreen` (variantes Trouvée & Fin de balise), `SummitScreen` (podium montagnes, cartes stats `fastestFind` et `stats.players`).
- **Qualité** : nettoyage des imports redondants, ajout des tests (`reduce_test.dart`, `data_layer_test.dart`, `screens_test.dart`). `flutter analyze` = 0 problème, `flutter test` = 13/13 verts.
- **CD Android** : ajout de `.github/workflows/app-release.yml` publiant automatiquement `quickseek.apk` sur GitHub Releases (push sur `prod`, tags `v*`, ou lancement manuel).

### 2026-11-29 — Session claude.ai (conception + backend)

**Architecture**
- Go + Fly.io avec une seule machine, état en mémoire.
- Flutter + Riverpod + go_router.
- Pas de Redis ni de Firebase pour le hackathon.

**Plans et design**
- Plans rédigés : backend (`docs/plans/backend-plan.md`, devenu historique) et app Flutter (`docs/plans/flutter-app-plan.md`).
- Canvas de design : thème « Exploration » retenu (beige, un seul vert), accueil inspiré de la variante B, sans historique ni barre d'onglets.

**Vérification du backend contre le README**
- La plupart des compléments demandés existaient déjà : catalogue, `label`/`hint` en `{fr,en}`, `ScoreEntry`, `GameStats`, `skip`, aperçu.
- `/v1/meta` abandonné.

**Changements implémentés dans le backend**
- `LOBBY_DISCONNECT_GRACE` passe de 2 min à **10 min**.
- Nouveau réglage `LOBBY_HOST_GRACE` à **3 min** : délai avant de transférer le rôle d'hôte en lobby. `HOST_GRACE` reste à 30 s pendant la partie.
- `GameStats.players[]` ajouté (`playerId`, `nickname`, `missionsFound`, `bestRank`, `averageFindMs`).
- Tests ajoutés ; `docs/api.md` et `README.md` mis à jour.

**Plan Flutter aligné sur le vrai contrat**
- Forme des réponses, `selfPlayerId`, route `skip`, pseudonyme de 1 à 24 caractères, délai de validation de 1 s, `acceptedClasses`.
- **Caméra, détection et scan QR reportés** à une phase ultérieure.

**Déploiement**
- Installation de `flyctl` sous Windows.
- Erreur `invalid header field value for "Authorization"` : le token collé dans le secret contenait un retour à la ligne. Le secret doit être recréé.

**Contexte partagé** : création de `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `docs/context/` et `docs/plans/`.
