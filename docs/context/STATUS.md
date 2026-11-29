# État du projet — QuickSeek

> À mettre à jour à la fin de chaque tâche : la section « État par partie » et une entrée datée dans le journal, la plus récente en haut.
> Dernière mise à jour : 2026-11-29.

## État par partie

| Partie | État | Prochaine action |
| --- | --- | --- |
| Backend Go | Implémenté : sessions, lobby, WebSocket, moteur de jeu, scores, reconnexion, limites de débit, catalogue unifié de 37 missions (`outdoor` 9, `indoor` 24, `motion` 4), 9 réglages et 3 modes (`classic`, `quick`, `demo` limité à 12 objectifs). `go vet` et `go test ./...` verts avec Go 1.27.4. | Redéployer sur `prod` pour activer les nouveaux réglages et le mode démo |
| Déploiement | `fly.toml`, `Dockerfile` et workflows en place. App Fly `quickseek` créée. Le premier déploiement par GitHub Actions a échoué : `FLY_API_TOKEN` contenait un retour à la ligne. | Recréer le secret (`fly tokens create deploy -x 999999h -a quickseek \| gh secret set FLY_API_TOKEN`), relancer le workflow, puis vérifier `/healthz` et qu'il n'y a qu'**une** machine |
| Reconnaissance (`game_logic/`) | `camera_frames` (correctif NV21 Android inclus), `object_recognition` (63 objets ImageNet/COCO) et `motion_recognition` (Pose Landmarker : jumping jacks, sauts, push-ups, geste 6-7, détection réaliste + pop-up « Tu es bien détecté ! ») validés sur Pixel 9 Pro. | Valider sur iPhone (miroir caméra avant) |
| App Flutter du jeu | **Phase 2 intégrée et vérifiée** (`frontend/` relié à `game_logic/` dans le workspace racine `QuickSeek/pubspec.yaml`) : caméra réelle dans `MissionScreen`, détection objets + mouvements, auto-validation, mode Extérieur corrigé (8 objets COCO fusionnés). Les 37 missions de `catalog.json` résolvent toutes (test automatique). Paramètres allégés (modes Classique, Rapide, Démo) et « Comment jouer » replié par défaut. `dart analyze` sans problème, 56 tests verts. | Reconstruire l'APK et tester le mode démo sur téléphone ; redéployer le backend |
| Design | Thème « Exploration » choisi ; jetons dans `DESIGN.md`. | Choisir le logo final (la Rose des vents est provisoire) |

## Changements en attente

Aucun. Les retours sur le design (`docs/changes/2026-11-29-retours-design.md`) sont implémentés et vérifiés.

## Questions ouvertes

Chaque question à trancher par l'équipe ; noter la réponse dans `DECISIONS.md`.

1. ~~**Deux catalogues d'objets incompatibles.**~~ *(Résolue — voir `DECISIONS.md` #17 et #18 : catalogue backend uniformisé à 29 missions [9 `outdoor` COCO, 16 `indoor` ImageNet/COCO, 4 `motion`] et alignement client `ObjectCatalog` pour les classes COCO en extérieur.)*
2. ~~**YOLO ou MediaPipe pour la phase caméra ?**~~ *(Résolue — voir `DECISIONS.md` #16 et #17 : MediaPipe via `game_logic/` retenu.)*
3. ~~**Où créer l'app Flutter ?**~~ *(Résolue — voir `DECISIONS.md` #17 : `frontend/` intégré au workspace pub racine `QuickSeek/pubspec.yaml`, `minSdk = 28` sur Android.)*
4. **Région Fly.io.** `backend/README.md` indique `yul` (Montréal), mais `backend/fly.toml` a `primary_region = 'iad'`. Choisir et aligner les deux (`yul` réduit la latence au Québec).
5. **Logo final** : à choisir sur le canvas de design.

## Journal

### 2026-11-29 — Réglages allégés, mode démo à 12 objectifs, « Comment jouer » repliable (Claude Code)

- **Réglages** : points par rang, points de participation, « finir quand tous ont réussi » et difficulté retirés du schéma et refusés par `PATCH` ; valeurs inchangées. Preset `motion` retiré : restent Classique, Rapide et Démo, et « Mouvements » parmi les types d'objectifs.
- **Mode démo** : 12 manches de 45 s, intérieur + mouvements, limité par le serveur à 12 objectifs (`demoTargets` dans `settings.go`). Nouveau champ `settings.preset`, en lecture, qui permet à l'app de montrer le mode actif. Le squat demandé n'a pas de détecteur : jumping jacks le remplace.
- **App** : `editableSchema` masque aussi ces réglages et le preset `motion` face à un ancien serveur. « Comment jouer » replié par défaut (annoncé comme bouton déplié ou replié aux lecteurs d'écran, défile pour montrer les étapes).
- **Vérification** : `go vet`, `go test ./...` ; `dart analyze` sans problème ; tests Flutter 56/56 (25 nouveaux), `camera_frames` 58, `object_recognition` 68, `motion_recognition` 53. Partie démo complète jouée avec la vraie logique de l'app et un vrai WebSocket contre le serveur local : 12 manches, les 12 objectifs une fois chacun. Nouvelle app testée aussi contre le serveur de `prod`. **Pas testé sur téléphone.**
- **Constaté, non corrigé** : la version Web de l'app reste en « Reconnexion… », parce que `game_socket.dart` n'utilise que `IOWebSocketChannel` (il faudrait `?token=` dans un navigateur). Android et iOS ne sont pas concernés.
- `.claude/launch.json` : chemin de l'app corrigé (`frontend`).

### 2026-11-29 — Retours sur le design implémentés (session claude.ai)

- Backend : un seul mode de score (`ranked`), `maxPoints` et `first_found` retirés, entracte 5 s par défaut, libellés du schéma en « objectif ». Tests Go verts (`game`, `mission`, `config`).
- Frontend : accueil avec grand logo, sans titre ni bandeau ; « Comment jouer » en 4 étapes (objets et mouvements) ; « balise » → « objectif » ; traduction fr/en (`lib/l10n/strings.dart`) ; toucher le code le copie ; création sans réglages ; entracte 5 s. **À vérifier avec `flutter analyze && flutter test`.**

### 2026-11-29 — Retours sur le design (session claude.ai)

- Canvas « Exploration » mis à jour :
  - accueil : logo et nom en grand, sans titre ni bandeau d'objets ; « Comment jouer » en 4 étapes, avec les objectifs (objet ou mouvement) ;
  - « balise » devient « objectif » sur tous les écrans ;
  - code du camp de base copiable au toucher.
- Changements de code à faire décrits dans `docs/changes/2026-11-29-retours-design.md`.

### 2026-11-29 — Relecture frontend/backend, vérification Flutter et APK release (M2/M3)

- **Relecture frontend** : les 9 missions `outdoor`, les 16 `indoor` et les 4 `motion` de `backend/internal/mission/catalog.json` résolvent toutes dans `recognition_engine.dart` (aucune en `unsupported`). Aucune couleur codée en dur hors de `core/theme/` (définition des jetons).
- **Ajout** : `LiveRecognitionEngine.resolveMotionIdForMission` (exposé pour les tests) et 4 tests dans `frontend/test/data/recognition_engine_test.dart` qui lisent directement `catalog.json` du backend : un ajout de mission non détectable côté téléphone fait désormais échouer `flutter test`.
- **Relecture statique du backend** (Go absent) : `catalog.go`, `settings.go` et les tests sont cohérents (29 missions, 4 presets, 3 pools, `missionPools` 1 à 3). JSON validé : 29 `id` et 29 `targetId` uniques, répartition par pool et difficulté conforme aux tests, aucune clé inconnue.
- **Vérification** : `dart format` sans changement ; `dart analyze` 0 erreur et 0 warning (frontend : 45 infos déjà présentes ; packages : aucun problème). `flutter test` : frontend 30/30, `camera_frames` 58/58, `object_recognition` 65/65, `motion_recognition` 53/53.
- **APK release** : `frontend/build/app/outputs/flutter-apk/app-release.apk` (138,6 Mo, `API_URL=https://quickseek.fly.dev`). Avertissement de build : une dépendance référence `CupertinoIcons` sans la police ; aucun code du projet ne l'utilise.
- **Reste à faire** : `go vet ./... && go test ./...` (Go 1.27.4 ou CI), redéploiement du backend (sur demande), test manuel de l'APK sur le Pixel 9 Pro.

### 2026-11-29 — Uniformisation `motion` (pool/preset), tests backend et contrat d'API (M1)

- **Catalogue & paramètres backend (`backend/internal/mission/catalog.json`, `catalog.go`, `backend/internal/game/settings.go`)** : 29 missions réparties en 3 pools — `outdoor` (9 : diff 1 [2], diff 2 [5], diff 3 [2]), `indoor` (16 : diff 1 [9], diff 2 [4], diff 3 [3]) et `motion` (4 : `six_seven`, `jumping_jacks`, `jumps`, `push_ups`, diff 1 [2], diff 2 [1], diff 3 [1]) — et 4 presets (`classic`, `quick`, `demo`, `motion` : 4 manches de 60 s, entracte 5 s, `maxDifficulty` 3, `missionPools: ["motion"]`).
- **Tests Go (`catalog_test.go`, `generator_test.go`, `settings_test.go`)** : assertions alignées sur les 29 missions, les 4 presets, `missionPools` (`1..3` valeurs incluant `motion`) et la génération sur `PoolMotion`. Vérification statique et validation JSON effectuées (`go` non installé localement ; exécution `go vet ./... && go test ./...` à lancer sur Go 1.27.4 / CI).
- **Documentation** : mise à jour en français de `backend/docs/api.md`, `docs/context/DECISIONS.md` (#18) et `docs/context/STATUS.md`. *(La vérification Flutter et le build APK release seront ajoutés à l'étape M3.)*

### 2026-11-29 — Intégration caméra + objets + mouvements dans `frontend/` et alignement du catalogue

- **Workspace unifié (`QuickSeek/pubspec.yaml`)** : regroupe `frontend/`, `game_logic/packages/*` et `game_logic/apps/*` avec un seul `pubspec.lock` et `tasks: [object_detector, image_classifier, pose_landmarker]`. `frontend/` embarque les 3 modèles via `dart run mediapipe_core:bundle_models`, `minSdk = 28` sur Android et `NSCameraUsageDescription` sur iOS.
- **Moteur de reconnaissance unifié (`frontend/lib/data/detection/recognition_engine.dart`)** : `LiveRecognitionEngine` branche `RecognitionCamera`, `ObjectRecognizer` et `MotionRecognizer` selon `round.mission.targetId` (avec préchargement dans `CountdownScreen`, bascule caméra avant/arrière, verrouillage portrait et repli propre en tests via `NoopRecognitionEngine`).
- **Auto-validation dans `MissionScreen` & `MissionCameraView`** : aperçu caméra thème Exploration, carré central ImageNet, `PoseOverlay` + pop-up « Tu es bien détecté ! » et compteur de répétitions pour les mouvements, soumission automatique dès `ObjectRecognized` / `MotionCompleted` (en respectant `Rules.minCompletionDelay`).
- **Catalogue backend aligné (`backend/internal/mission/catalog.json`)** : 29 missions au total — 9 extérieur (`outdoor`, cibles COCO), 16 intérieur (`indoor`, cibles ImageNet/COCO) et 4 défis mouvements (`pool: "motion"` : `six_seven`, `jumping_jacks`, `jumps`, `push_ups`).
- **CI/CD** : `.github/workflows/app-ci.yml` et `app-release.yml` mis à jour pour Flutter `3.50.1`, le workspace racine et `bundle_models`.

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
