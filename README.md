# camera_frames

La partie **commune** aux modules de reconnaissance (objets, mouvements) : ouvrir la caméra, gérer son cycle de vie et diffuser chaque image aux modules. Ce package ne contient aucune logique de reconnaissance ni de jeu.

```
                 RecognitionCamera
   (choix avant/arrière, pause/reprise, libération)
                         │ CameraController
                         ▼
                      FrameHub ──► FrameConsumer (module objets)
                (rotation, miroir,  └─► FrameConsumer (module mouvements)
                 horodatage)
```

| Classe | Utilisée par | Rôle |
|---|---|---|
| `RecognitionCamera` | l'application | Ouvre, change et libère la caméra. Expose le `CameraController` pour l'aperçu. |
| `FrameHub` | l'application, via `camera.hub` | Inscrit ou retire les modules du défi en cours. |
| `FrameConsumer` | chaque module | Interface : une méthode, `addFrame(CameraFrame)`. |
| `CameraFrame` | chaque module | L'image, avec sa rotation, son effet miroir, son horodatage et `toVisionImage()`. |

## Installation

### Workspace

Le repo est un [workspace pub](https://dart.dev/tools/pub/workspaces) : le `pubspec.yaml` racine liste tous les packages, et un seul `pubspec.lock` (à la racine, versionné) fixe les versions pour tout le monde. Après un `git pull` :

```bash
flutter pub get   # depuis la racine
```

Pour ajouter un package ou l'application au workspace :

1. ajouter son chemin sous `workspace:` dans le `pubspec.yaml` racine ;
2. ajouter `resolution: workspace` dans son propre `pubspec.yaml` ;
3. y déclarer la dépendance :

```yaml
dependencies:
  camera_frames:
    path: ../packages/camera_frames   # chemin relatif à ce pubspec
```

Le package dépend de `camera: ^0.12.2` et `mediapipe_vision: ^0.5.0`. Grâce au workspace, tous les modules utilisent **forcément les mêmes versions**. Les types utiles du plugin `camera` (`CameraPreview`, `CameraController`, `CameraLensDirection`, `ResolutionPreset`, `CameraException`) sont réexportés : `import 'package:camera_frames/camera_frames.dart';` suffit.

### Configuration des plateformes (dans l'application)

- **iOS** : ajouter à `ios/Runner/Info.plist` :
  ```xml
  <key>NSCameraUsageDescription</key>
  <string>La caméra sert à valider les défis.</string>
  ```
- **Android** : `minSdk = 28` dans `android/app/build.gradle(.kts)`, car `mediapipe_vision` l'exige. La permission `CAMERA` est déclarée par le plugin `camera` lui-même.
- **Modèles MediaPipe** : chaque module documente les modèles qu'il ajoute sous `hooks.user_defines.mediapipe_vision.models`.

## Utilisation côté application

```dart
class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  final camera = RecognitionCamera(); // ResolutionPreset.medium par défaut

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    camera.open(CameraLensDirection.back);
  }

  // iOS et Android exigent de libérer la caméra en arrière-plan.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) camera.pause();
    if (state == AppLifecycleState.resumed) camera.resume();
  }

  void startObjectChallenge() {
    camera.hub.removeConsumer(motionRecognizer);
    camera.hub.addConsumer(objectRecognizer);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: camera.controller, // change à chaque ouverture ou reprise
    builder: (context, controller, _) =>
        controller == null ? const SizedBox.shrink() : CameraPreview(controller),
  );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    camera.dispose();
    super.dispose();
  }
}
```

Comportements garantis (couverts par les tests) :

- **`open(lens)`** remplace la caméra courante. Si la direction demandée n'existe pas, la première caméra disponible est utilisée.
- **Les opérations sont exécutées dans l'ordre d'appel**, sans se chevaucher, même si plusieurs événements de cycle de vie arrivent coup sur coup.
- **Les modules inscrits sur `camera.hub` restent inscrits** après un changement de caméra, une pause ou une reprise.
- **Une image n'est convertie que si au moins un module est inscrit.** Sans module, elle ne coûte rien.
- **En cas d'échec, rien n'est laissé ouvert.** Le contrôleur est libéré et l'erreur est transmise à l'appelant : `CameraException` avec le code `CameraAccessDenied` si la permission est refusée, `StateError` si l'appareil n'a pas de caméra. Un nouvel appel à `open` reste possible.

## Utilisation côté module : le contrat `FrameConsumer`

```dart
class MyRecognizer implements FrameConsumer {
  MyRecognizer(this._detector); // tâche MediaPipe créée avec runningMode: RunningMode.liveStream

  final ObjectDetector _detector;

  @override
  void addFrame(CameraFrame frame) {
    _detector.detectAsync(
      VisionImage.deferred(frame.toVisionImage), // conversion seulement si l'image est traitée
      rotationDegrees: frame.rotationDegrees,
      timestampMilliseconds: frame.timestampMs,
    );
  }
}
```

Règles :

1. **`addFrame` rend la main immédiatement.** En mode `liveStream`, MediaPipe ne traite qu'une image à la fois et abandonne les autres, donc aucune file d'attente ne se forme.
2. **`CameraFrame` est partagée entre les modules et ne doit pas être modifiée.**
3. **`toVisionImage()` est mémorisé.** Sur Android, la conversion NV21 → RGB n'est faite qu'une fois, même si deux modules reçoivent la même image.
4. **Repère des coordonnées.** MediaPipe applique `rotationDegrees`, mais retourne ses coordonnées (boîtes, landmarks) **dans le repère de l'image d'entrée**, avant rotation. Pour dessiner sur l'aperçu, appliquez la rotation puis, si `isMirrored` est vrai, l'effet miroir.
5. **Erreurs isolées.** Une exception levée dans `addFrame` est signalée via `FlutterError.reportError` sans priver les autres modules de l'image.
6. **Tests sans caméra.** `FrameHub().publish(frame)` injecte des images construites à la main, par exemple à partir de photos.

## `CameraFrame`

| Champ | Description |
|---|---|
| `bytes`, `width`, `height`, `bytesPerRow` | Pixels bruts du capteur, vérifiés à la construction |
| `format` | `bgra8888` (iOS) ou `nv21` (Android) |
| `rotationDegrees` | Rotation horaire (0, 90, 180 ou 270) à passer à MediaPipe |
| `isMirrored` | Image déjà inversée gauche-droite (caméra avant sur iOS) |
| `timestampMs` | Strictement croissant, utilisable tel quel comme `timestampMilliseconds` |
| `toVisionImage()` | Conversion vers `VisionImage`, mémorisée |

## Différences entre plateformes

| | iOS | Android |
|---|---|---|
| Format | BGRA, transmis sans conversion | NV21, converti en RGB en Dart (sur l'isolate principal) |
| Rotation | 0 : `camera_avfoundation` oriente déjà la connexion vidéo | Calculée à partir de `sensorOrientation` et de l'orientation de l'appareil |
| Miroir | Caméra avant inversée | Jamais inversée |

Ces règles ont été déduites du code source de `camera_avfoundation` 0.11.1 et de `camera_android_camerax` 0.7.6+2.

## État de validation

| Élément | État |
|---|---|
| Logique (conversion, rotation, diffusion, cycle de vie) | 42 tests unitaires, avec une caméra simulée |
| Analyse statique | Aucun avertissement |
| iPhone physique | **À valider** : orientation, miroir, fréquence d'images |
| Android physique | **À valider** : orientation, miroir, coût de la conversion NV21 |

Si la conversion Android s'avère trop lente, la première solution est de passer à `RecognitionCamera(resolution: ResolutionPreset.low)`.

## Organisation du code

```
pubspec.yaml                          racine du workspace (liste des packages)
pubspec.lock                          versions communes à tout le repo
analysis_options.yaml                 règles de lint et de formatage communes
packages/camera_frames/
  lib/
    camera_frames.dart                API publique (seuls exports)
    src/
      recognition_camera.dart         cycle de vie du CameraController
      frame_hub.dart                  diffusion des images aux consommateurs
      frame_consumer.dart             interface des modules
      camera_frame.dart               image neutre + conversion VisionImage
      camera_image_adapter.dart       CameraImage (plugin) → CameraFrame     (interne)
      frame_orientation.dart          rotation et miroir par plateforme      (interne)
      nv21_to_rgb.dart                conversion NV21 → RGB                  (interne)
      monotonic_clock.dart            horodatages strictement croissants      (interne)
  test/
    src/                              un fichier de test par fichier de lib/src
    support/                          outils de test, sans aucun test
      fake_camera_platform.dart       caméra simulée (remplace le plugin natif)
      test_consumers.dart             consommateurs qui enregistrent ou échouent
      test_images.dart                constructeurs d'images et couleurs de référence
```

- **`test/src/` ne contient que des tests.** Chaque fichier vérifie le fichier de même nom dans `lib/src/`.
- **`test/support/` ne contient que des outils** partagés entre les tests. Si un test a besoin d'une nouvelle image ou d'un nouveau double, on l'ajoute ici plutôt que dans le fichier de test.
- **`analysis_options.yaml` s'applique à tout le repo.** L'analyseur et `dart format` le cherchent dans les dossiers parents. `flutter_lints` est déclaré dans le `pubspec.yaml` racine pour que l'include soit résolu partout, y compris quand VS Code analyse la racine.

## Vérification

```bash
dart analyze                                     # tout le repo, depuis la racine
cd packages/camera_frames && flutter test        # tests du package
```
