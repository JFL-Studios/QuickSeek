# Passation — Missions Mouvements + correctif mode Extérieur

> Document de passation pour reprendre le travail (ex. avec Claude Code).
> Rien n'est commité. **Ne pas faire `git push` / commit sans demande explicite.**
> Lire `AGENTS.md` avant tout : code/identifiants en anglais, UI/docs en français,
> **zéro couleur codée en dur dans `frontend/`** (uniquement les tokens `context.qs`).

## 1. Objectif

1. Ajouter des **missions de mouvement** (pool `motion`) uniformes entre backend et frontend, avec un preset `Mouvements`.
2. Corriger le **mode Extérieur** qui n'ouvrait pas la caméra.
3. Vérifier (format/analyze/tests) puis construire l'APK release.

## 2. Environnement (PC Windows)

| Outil | Emplacement / remarque |
|---|---|
| Flutter 3.50.1 / Dart 3.14.0 | `C:\Users\loick\flutterTest\flutter\bin\flutter.bat` et `dart.bat` (**pas dans le PATH**) |
| adb | `C:\Users\loick\AppData\Local\Android\Sdk\platform-tools\adb.exe` |
| Téléphone de test | Pixel 9 Pro, id `47121FDAP003LR` (Android 17 / API 37) |
| Go | **Non installé** → vérification backend = relecture statique + validation JSON |

Pièges connus :
- `frontend/pubspec.yaml` **doit garder `sdk: ^3.10.8`** (les fichiers `*.freezed.dart` de freezed 3.2.5 ne compilent pas en langage 3.14).
- Workspace pub unifié à la racine : `QuickSeek/pubspec.yaml` (membres : `frontend`, `game_logic/packages/*`, `game_logic/apps/*`). Lancer `flutter pub get` depuis `QuickSeek/`.
- Android : Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, `minSdk = 28`.
- Les modèles MediaPipe sont dans `frontend/assets/mediapipe/` (36 Mo, gitignorés).

## 3. Cause du bug mode Extérieur

Le backend déployé (`https://quickseek.fly.dev`) sert 9 objets extérieurs COCO
(`bicycle`, `car`, `stop sign`, `traffic light`, `bench`, `bus`, `dog`, `fire hydrant`, `parking meter`).
Seul `stop_sign` existait dans `object_catalog.json` → `LiveRecognitionEngine` renvoyait
`RecognitionMode.unsupported` et n'ouvrait pas la caméra.
Correctif : fusionner les 8 objets COCO manquants dans l'`ObjectCatalog` du moteur
(tous présents dans `game_logic/packages/object_recognition/model_labels/coco.txt`,
modèle `cocoModelId`, `minConfidence: 0.5`). Fonctionne avec l'ancien ET le nouveau backend.

## 4. État d'avancement

### ✅ Fait — Backend (M1, validé en revue)
- `backend/internal/mission/catalog.go` : `PoolMotion = "motion"`, validation des pools `outdoor` / `indoor` / `motion`.
- `backend/internal/mission/catalog.json` : 29 missions
  - `outdoor` (9) — diff 1 : `bicycle`, `car` · diff 2 : `stop_sign`, `traffic_light`, `bench`, `bus`, `dog` · diff 3 : `fire_hydrant`, `parking_meter`
  - `indoor` (16) — diff 1 : `cup`, `bottle`, `phone`, `laptop`, `keyboard`, `computer_mouse`, `book`, `backpack`, `pen` · diff 2 : `wallet`, `banana`, `fork`, `spoon` · diff 3 : `scissors`, `clock`, `potted_plant`
  - `motion` (4) — diff 1 : `six_seven`, `jumping_jacks` · diff 2 : `jumps` · diff 3 : `push_ups`
- `backend/internal/game/settings.go` : `PresetMotion = "motion"` (4 manches, 60 s, entracte 5 s, pool `motion`, difficulté max 3), `missionPools` 1–3 éléments, schéma avec option/preset `Mouvements`.
- Tests mis à jour : `catalog_test.go`, `generator_test.go`, `settings_test.go` (4 presets, `missionPools.MaxItems == 3`).
- Docs : `backend/docs/api.md`, `docs/context/STATUS.md`, `docs/context/DECISIONS.md`.
- ⚠️ **Jamais exécuté avec `go test`** (Go absent). À lancer si Go est disponible :
  ```powershell
  cd backend; go vet ./...; go test ./...
  ```

### 🟡 Implémenté, revue finale interrompue — Frontend (M2)
Le worker a rapporté : `dart format` propre, `dart analyze` 0 problème, **26/26 `flutter test` OK**.
La revue indépendante a été coupée (quota). **À re-vérifier** :
- `frontend/lib/data/detection/recognition_engine.dart` : catalogue fusionné `ObjectCatalog.loadBundled()` + 8 objets COCO extérieurs (`traffic_light` → `"traffic light"`, `fire_hydrant` → `"fire hydrant"`, `parking_meter` → `"parking meter"`).
- `frontend/lib/features/lobby/view/lobby_screen.dart` : `terrainLabel` gère `['motion'] => 'Mouvements'`.
- `frontend/lib/features/home/view/create_sheet.dart` : sélecteur de preset de départ (`Classique`, `Rapide`, `Démo`, `Mouvements`) lu depuis `settingsSchemaProvider` avec repli propre ; uniquement `context.qs`.
- Tests : `frontend/test/data/recognition_engine_test.dart`, `frontend/test/widgets/screens_test.dart` (`terrainLabel(['motion'])`, résolution des 9 IDs extérieurs).

Points de contrôle de la revue :
- [ ] Les 9 IDs `outdoor` du backend résolvent tous vers un objet détectable (mode caméra, pas `unsupported`).
- [ ] Les 4 IDs `motion` résolvent vers les détecteurs `motion_recognition` (`six_seven`, `jumping_jacks`, `jumps`, `push_ups`).
- [ ] Les IDs `indoor` (ex. `phone`, `computer_mouse`, `pen`, `wallet`) résolvent bien ; sinon les ajouter au catalogue fusionné.
- [ ] Aucune couleur codée en dur (`Color(0x…)`, `Colors.…`) dans les fichiers modifiés.

### ⬜ À faire — Vérification + APK (M3)
```powershell
cd C:\Users\loick\Desktop\HackathonAsetin\QuickSeek
C:\Users\loick\flutterTest\flutter\bin\flutter.bat pub get

# frontend
cd frontend
C:\Users\loick\flutterTest\flutter\bin\dart.bat format lib test
C:\Users\loick\flutterTest\flutter\bin\dart.bat analyze      # 0 erreur, 0 warning (≈45 infos deprecated préexistantes OK)
C:\Users\loick\flutterTest\flutter\bin\flutter.bat test

# packages (répéter pour camera_frames, object_recognition, motion_recognition)
cd ..\game_logic\packages\motion_recognition
C:\Users\loick\flutterTest\flutter\bin\dart.bat analyze
C:\Users\loick\flutterTest\flutter\bin\flutter.bat test
```
Références de tests attendus : `camera_frames` 58, `object_recognition` 65, `motion_recognition` 53, `frontend` 26.

Build release (fichier seulement) :
```powershell
cd frontend
C:\Users\loick\flutterTest\flutter\bin\flutter.bat build apk --release --dart-define=API_URL=https://quickseek.fly.dev
# → build\app\outputs\flutter-apk\app-release.apk
```
Installation optionnelle sur le téléphone :
```powershell
C:\Users\loick\AppData\Local\Android\Sdk\platform-tools\adb.exe -s 47121FDAP003LR install -r build\app\outputs\flutter-apk\app-release.apk
```

### ⬜ À faire — Déploiement backend
Le serveur Fly.io tourne encore l'**ancien** catalogue (pas de pool `motion`). Pour que le preset
`Mouvements` fonctionne en production, redéployer le backend (`fly deploy` dans `backend/`)
**uniquement sur demande explicite**. Le correctif Extérieur fonctionne déjà sans redéploiement.

## 5. Test manuel sur téléphone
1. Créer une partie avec le preset **Extérieur/Classique** → la caméra s'ouvre, un objet (ex. voiture, vélo) est validé automatiquement.
2. Preset **Mouvements** (après redéploiement backend) → popup « Tu es bien détecté ! », puis validation auto du mouvement.
3. Mode **Intérieur/Démo** → doit toujours fonctionner comme avant.

## 6. Nettoyage
- Ne pas commiter : `.dart_tool/`, `frontend/android/build/`, `frontend/assets/mediapipe/`.
- `pubspec.yaml` et `pubspec.lock` à la racine sont **nouveaux et voulus** (workspace unifié) ; les anciens `frontend/pubspec.lock`, `game_logic/pubspec.yaml|lock` sont supprimés volontairement.
- Supprimer ce fichier `HANDOFF_README.md` une fois le travail terminé.
