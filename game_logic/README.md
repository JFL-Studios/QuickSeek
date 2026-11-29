# QuickSeek — modules de reconnaissance

| Package | Rôle |
|---|---|
| [`camera_frames`](#camera_frames) | Caméra partagée : ouverture, cycle de vie, diffusion des images aux modules |
| [`object_recognition`](#object_recognition) | Défis « trouve l'objet » : catalogue, modèles COCO et ImageNet, validation |
| [`motion_recognition`](#motion_recognition) | Défis de mouvements (Pose) : squelette 33 points, détecteurs sportifs/gestuels, overlay |
| [`apps/object_recognition_lab`](#laboratoire-de-reconnaissance-dobjets) | App de test objets sur téléphone (outil de développement, pas le jeu) |
| [`apps/motion_recognition_lab`](#laboratoire-de-reconnaissance-de-mouvements) | App de test et calibration mouvements sur téléphone (outil de développement) |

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
| `RecognitionCamera` | l'application | Ouvre, change et libère la caméra. Expose le `CameraController` pour l'aperçu et `isHeldCorrectly` pour savoir si le téléphone est bien tenu. |
| `FrameHub` | l'application, via `camera.hub` | Inscrit ou retire les modules du défi en cours. |
| `FrameConsumer` | chaque module | Interface : une méthode, `addFrame(CameraFrame)`. |
| `CameraFrame` | chaque module | L'image, avec sa rotation, son effet miroir, son horodatage et `toVisionImage()`. |

## Installation

### Workspace

Le dépôt `QuickSeek` est un [workspace pub](https://dart.dev/tools/pub/workspaces) unifié : le `pubspec.yaml` à la racine du dépôt (`QuickSeek/pubspec.yaml`) liste `frontend/` et tous les packages/apps de `game_logic/`, avec un seul `pubspec.lock` à la racine. Après un `git pull` :

```bash
flutter pub get   # depuis la racine QuickSeek/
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

Le package dépend de `camera: ^0.12.2`, `mediapipe_vision: ^0.5.0` et `sensors_plus: ^7.1.1`. Grâce au workspace, tous les modules utilisent **forcément les mêmes versions**. Les types utiles du plugin `camera` (`CameraPreview`, `CameraController`, `CameraLensDirection`, `ResolutionPreset`, `CameraException`) sont réexportés : `import 'package:camera_frames/camera_frames.dart';` suffit.

### Configuration des plateformes (dans l'application)

- **iOS** : ajouter à `ios/Runner/Info.plist` :
  ```xml
  <key>NSCameraUsageDescription</key>
  <string>La caméra sert à valider les défis.</string>
  <!-- Obligatoire avec lockedOrientation (accéléromètre via sensors_plus), sinon l'app plante. -->
  <key>NSMotionUsageDescription</key>
  <string>Les capteurs de mouvement servent à vérifier que le téléphone est tenu à la verticale.</string>
  ```
- **Android** : `minSdk = 28` dans `android/app/build.gradle(.kts)`, car `mediapipe_vision` l'exige. La permission `CAMERA` est déclarée par le plugin `camera` lui-même.
- **Modèles MediaPipe** : chaque module documente les modèles qu'il ajoute sous `hooks.user_defines.mediapipe_vision.models`.

## Utilisation côté application

```dart
class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  // Si l'app est verrouillée en portrait, verrouillez aussi la caméra (voir plus bas).
  final camera = RecognitionCamera(lockedOrientation: DeviceOrientation.portraitUp);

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
| Rotation | 0 : `camera_avfoundation` oriente déjà la connexion vidéo selon la position physique du téléphone | Calculée à partir de `sensorOrientation` et de l'orientation **de l'interface** (c'est ce que fournit `camera_android_camerax`) |
| Miroir | Caméra avant inversée | Jamais inversée |

Ces règles ont été déduites du code source de `camera_avfoundation` 0.11.1 et de `camera_android_camerax` 0.7.6+2.

**Si l'interface de l'app est verrouillée en orientation** (`SystemChrome.setPreferredOrientations`), passez la même orientation à `RecognitionCamera(lockedOrientation: …)`. Sinon, sur iOS, la caméra suit la position physique du téléphone alors que l'interface ne bouge pas : tenu à l'horizontale, l'aperçu est écrasé. Ce problème a été constaté sur iPhone. Avec le verrouillage, l'aperçu et les images analysées restent dans l'orientation de l'interface, sur iOS comme sur Android.

**Téléphone mal tenu.** Dans une app verrouillée en portrait, un téléphone tenu à l'horizontale enverrait au modèle des images couchées, et la reconnaissance se tromperait. Avec `lockedOrientation`, `RecognitionCamera` lit donc l'accéléromètre (`sensors_plus`) :
- quand le téléphone n'est pas tenu dans l'orientation verrouillée, **`camera.isHeldCorrectly` passe à `false` et les images ne sont plus transmises aux modules**. La détection est suspendue, sans faux résultat ;
- **l'interface doit alors afficher un message** au joueur, par exemple « Tenez le téléphone à la verticale ». Le labo le fait avec `HoldUprightBanner` ;
- **la détection reprend d'elle-même** quand le téléphone est redressé.

```dart
ValueListenableBuilder(
  valueListenable: camera.isHeldCorrectly,
  builder: (context, isHeldCorrectly, _) =>
      isHeldCorrectly ? const SizedBox.shrink() : const Text('Tenez le téléphone à la verticale'),
)
```

**Les seuils de bascule** : la détection est suspendue au-delà d'environ 56° d'inclinaison, et reprend en dessous d'environ 34°, pour ne pas clignoter autour de 45°. Téléphone posé à plat, l'état ne change pas. Le capteur n'est lu que lorsque la caméra est ouverte. Sans `lockedOrientation`, `isHeldCorrectly` vaut toujours `true`.

## État de validation

| Élément | État |
|---|---|
| Logique (conversion, rotation, diffusion, cycle de vie, tenue du téléphone) | 57 tests unitaires, avec une caméra et un accéléromètre simulés |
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
      orientation_guard.dart          lecture de l'accéléromètre (téléphone bien tenu ?)
      hold_orientation.dart           portrait ou paysage, d'après la gravité (logique pure)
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
dart analyze                                          # tout le repo, depuis la racine
(cd packages/camera_frames && flutter test)           # tests de chaque package
(cd packages/object_recognition && flutter test)
(cd packages/motion_recognition && flutter test)
```

# object_recognition

Le module des défis « trouve l'objet ». Il reçoit les images de `camera_frames`, les fait analyser par le modèle adapté à l'objet demandé, et signale **une seule chose** au jeu : l'objet a été reconnu. Il ne gère ni les points, ni les manches, ni l'interface.

```
ObjectRecognizer ── startChallenge('fork') ──► ObjectChallenge (FrameConsumer)
   │ charge le modèle du catalogue                 │ images ──► RecognitionModel (COCO ou ImageNet)
   │                                               │ résultats ──► PresenceValidator (stabilité)
   └ ObjectCatalog (assets/object_catalog.json)    └ events : ObjectChallengeProgress…, puis ObjectRecognized
```

| Classe | Rôle |
|---|---|
| `ObjectRecognizer` | Point d'entrée. Charge le catalogue, démarre un défi à la fois et ne garde qu'un modèle en mémoire. |
| `ObjectChallenge` | Un défi en cours. Il s'inscrit auprès du `FrameHub` et publie des `events`. |
| `ObjectCatalog`, `CatalogObject` | Les objets proposés : identifiant, nom affiché, modèle, labels, seuil. |
| `StabilityRule` | Règle anti-faux-positifs. Par défaut, l'objet doit être vu dans 3 des 5 derniers résultats. |
| `RecognitionModel` | Interface commune aux modèles, pour en ajouter ou les remplacer. |

## Utilisation côté application

```dart
final recognizer = await ObjectRecognizer.create(); // catalogue et modèles par défaut

// Pendant le décompte de la manche (facultatif : évite le délai de chargement).
await recognizer.prepare('fork');

final challenge = await recognizer.startChallenge('fork');
camera.hub.addConsumer(challenge);

challenge.events.listen((event) {
  switch (event) {
    case ObjectChallengeProgress(:final stability):
      // jauge facultative, de 0 à 1
    case ObjectRecognized(:final target):
      // défi réussi : le jeu attribue les points
  }
});

// Fin de manche (temps écoulé, autre joueur plus rapide…)
camera.hub.removeConsumer(challenge);
await recognizer.stopChallenge();

// Fin de partie
await recognizer.dispose();
```

- **`recognizer.catalog.enabledObjects`** donne la banque d'objets du jeu, avec `id` et `displayName`. C'est là que le jeu tire les défis au hasard. N'utilisez pas `catalog.objects` pour le jeu : cette liste contient aussi les objets désactivés, qui ne servent qu'à faire des essais dans le labo.
- **Un défi se termine de lui-même** après `ObjectRecognized`. Il ignore ensuite les images, mais il faut quand même le retirer du hub.
- **Démarrer un défi arrête le précédent.** Si les deux défis utilisent le même modèle, il n'est pas rechargé.

## Configuration dans l'application

Les réglages MediaPipe sont répartis entre **deux** `pubspec.yaml`. C'est imposé par les outils, et vérifié dans le code de Flutter 3.50 et de `mediapipe_core` 0.5.0 :

| Réglage | Fichier | Lu par |
|---|---|---|
| `hooks.user_defines.mediapipe_vision.tasks` | `pubspec.yaml` **racine du workspace** | Le hook natif, à la compilation. Dans un workspace, Flutter ne lit les `user_defines` qu'à la racine. |
| `hooks.user_defines.mediapipe_vision.models` et `flutter.assets: [assets/mediapipe/]` | `pubspec.yaml` **de l'application** | `dart run mediapipe_core:bundle_models`, lancé depuis le dossier de l'app |

Racine (déjà en place) :

```yaml
hooks:
  user_defines:
    mediapipe_vision:
      tasks: [object_detector, image_classifier]   # + les tâches du module de mouvements
```

Application (voir `apps/object_recognition_lab/pubspec.yaml`) :

```yaml
flutter:
  assets:
    - assets/mediapipe/

hooks:
  user_defines:
    mediapipe_vision:
      models: [object_detector, image_classifier]
```

Ensuite, depuis le dossier de l'application, lancez `dart run mediapipe_core:bundle_models`. Les modèles (31 Mo) sont téléchargés une fois, leur SHA-256 est vérifié, et ils sont écrits dans `assets/mediapipe/`. Ce dossier n'est pas versionné : chaque développeur relance la commande après un clone.

## Les modèles

**ImageNet est le modèle principal.** COCO ne sert que pour les objets qu'ImageNet ne connaît pas.

| Id dans le catalogue | Modèle | Classes | Objets du catalogue | Ce qu'il faut savoir |
|---|---|---|---|---|
| `imagenet` | EfficientNet-Lite0 (classifieur) | 1 000 | 67 | N'analyse qu'un **carré au centre de l'image**, de côté 70 % du plus petit côté (`imageNetAnalysisRegionFraction`). **L'objet doit remplir ce carré**, que l'interface doit montrer au joueur. |
| `coco` | EfficientDet-Lite0 (détecteur) | 80 | 6 | Localise les objets dans toute l'image. Il sert pour la fourchette, le couteau, la cuillère, les ciseaux, la brosse à dents et le panneau STOP, qui sont absents d'ImageNet (ImageNet n'a qu'une cuillère en bois). |

**Un objet peut correspondre à plusieurs labels** (Téléphone : `cellular telephone` et `iPod`). Sa confiance se calcule différemment selon le modèle :
- **ImageNet (classifieur)** : les scores sont des probabilités qui se partagent entre les labels. Ils sont donc **additionnés**, avec un plafond de 100 %. Par exemple, 30 % `iPod` + 25 % `cellular telephone` = 55 % Téléphone. Sans cette addition, un objet que le modèle hésite à nommer serait pénalisé.
- **COCO (détecteur)** : chaque score décrit un objet détecté séparément. On garde donc le **meilleur**.

C'est le modèle qui l'indique, avec `RecognitionResult.scoresShareProbability`. Le catalogue n'a rien à configurer.

**Pourquoi ce choix.** Ces modèles ont un vocabulaire fermé : face à un objet qu'ils ne connaissent pas, ils choisissent la classe connue la plus proche. Sur iPhone, COCO a ainsi répondu `dining table` pour une assiette, `person` pour un soulier et `cup` pour une boîte de jus. ImageNet connaît beaucoup plus d'objets du quotidien, ce qui réduit ces confusions. Analyser seulement le centre de l'image donne aussi moins de poids au décor (bureau, mur).

Ce sont les modèles officiels épinglés par `mediapipe_vision` 0.5.0. Leur SHA-256 a été vérifié. Leurs listes de labels exactes sont versionnées dans `packages/object_recognition/model_labels/` : elles ont été extraites des fichiers `.tflite`, où elles sont intégrées.

**Limites connues :**
- **Le casque d'écoute n'existe dans aucun des deux modèles.** Il est donc absent du catalogue.
- **ImageNet n'a pas de manette de console.** L'objet `game_controller` utilise `joystick`, la classe la plus proche. Il a été validé à la main avec une manette.
- **ImageNet ne connaît que la pomme verte** (`Granny Smith`). Son `plate` désigne souvent une assiette garnie. Ces deux objets sont à valider sur appareil.
- **ImageNet date d'avant les téléphones intelligents** : il voit souvent un téléphone comme un `iPod`. Les deux labels sont donc dans l'objet Téléphone.
- **Les deux modèles ont leurs propres noms** : `cellular telephone`, `book jacket`, `teddy`, `pot` (pot de fleurs), `notebook` (ordinateur portable)…

## Le catalogue

Le fichier `packages/object_recognition/assets/object_catalog.json` contient 73 objets : 67 ImageNet et 6 COCO. Un même label n'est jamais utilisé par deux objets ; sinon, montrer un sac à main pourrait valider « portefeuille ».

```json
{
  "id": "sunglasses",
  "displayName": "Lunettes de soleil",
  "model": "imagenet",
  "labels": ["sunglasses", "sunglass"],
  "minConfidence": 0.35,
  "enabled": true,
  "note": "facultatif : limites connues, calibrage…"
}
```

`enabled` est facultatif et vaut `false` par défaut. **Seuls les objets `"enabled": true` sont proposés au jeu** (`catalog.enabledObjects`).

**Ajouter un objet ne demande aucun code :**
1. Cherchez le label exact dans `model_labels/coco.txt` ou `model_labels/imagenet.txt`. Si le même objet correspond à plusieurs labels, mettez-les tous.
2. Ajoutez l'entrée dans le JSON.
3. Lancez `flutter test`. Un test échoue si un label n'existe pas dans son modèle : sans ce test, l'objet ne serait jamais reconnu, sans aucune erreur.

Les clés inconnues sont refusées, pour qu'une faute de frappe comme `minConfidance` ne passe pas inaperçue.

**Les seuils non calibrés sont provisoires** : 0,5 pour COCO, 0,35 pour ImageNet.

## La banque d'objets du jeu

Pour la démo, **25 objets sont activés**. Ce sont les seuls que le jeu propose. Ils ont été vérifiés à la main sur appareil : chacun est reconnu quand on le montre.

| Groupe | Objets |
|---|---|
| Électronique | Téléphone, Ordinateur portable, Clavier, Télécommande, Télévision, Manette de jeu |
| Accessoires | Portefeuille, Montre, Lunettes de soleil, Chaussure, Chaussette, Stylo, Sac à dos, Parapluie |
| Maison | Livre, Horloge, Chaise, Marteau, Papier de toilette, Tasse, Gourde |
| COCO | Fourchette, Cuillère, Ciseaux, Panneau STOP |

Les seuils restent ceux par défaut : 0,35 pour ImageNet, 0,5 pour COCO. Avec la règle de stabilité (3 sur 5), un faux positif isolé ne suffit pas à valider un défi.

Les autres objets du catalogue sont désactivés. Ils restent disponibles dans le labo pour des essais, par exemple Bouteille, Bol, Cadenas, Rouge à lèvres, ou les objets ajoutés récemment : Chaîne, Bureau, Lave-vaisselle, Jeans, Jeep, Boîte aux lettres, Micro-ondes, Parfum, Débouchoir, Radio.

L'horloge numérique (`digital clock`) n'est pas un objet séparé : le label fait déjà partie de l'objet Horloge.

- **Ajouter ou retirer un objet du jeu** : passez son `enabled` à `true` ou `false` dans le catalogue.
- **Vérifier un objet avant de l'activer** : sélectionnez-le dans le labo (les objets activés ont un ★), montrez-le et vérifiez qu'il est reconnu. Montrez aussi un objet qui lui ressemble et vérifiez qu'il ne l'est pas.
- **Si un objet est mal reconnu** : le *maximum observé* du labo aide à choisir un autre `minConfidence`. Par exemple, montez le seuil si un objet voisin valide le défi à tort.
- **Confusions testées sur iPhone** : Clavier et Ordinateur portable (un portable ouvert contient un clavier), Tasse et boîte de jus, Gourde et Bouteille. À refaire si on change un seuil.

## Ajouter un modèle

1. Implémenter `RecognitionModel`. Pour une tâche MediaPipe, il suffit d'instancier `MediaPipeRecognitionModel` avec la fonction d'envoi et la conversion du résultat (voir `mediapipe_models.dart`).
2. Le passer à `ObjectRecognizer.create(models: {...defaultRecognitionModels, 'mon_modele': createMonModele})`.
3. Utiliser `"model": "mon_modele"` dans le catalogue.

Le service, la validation et le défi ne changent pas.

## État de validation

| Élément | État |
|---|---|
| Catalogue, validation, défi, service, conversion des résultats, zone d'analyse | 68 tests unitaires, avec un modèle simulé |
| Labels du catalogue | Vérifiés automatiquement contre les listes des modèles |
| Exécution réelle de MediaPipe sur iPhone | Fonctionne (premier essai dans le labo) |
| Exécution réelle de MediaPipe sur Android | **À valider** |
| Seuils de confiance, règle de stabilité | Valeurs par défaut, essais concluants sur iPhone |
| Confusions Clavier/Portable, Tasse/boîte de jus, Gourde/Bouteille | Testées sur iPhone |
| Temps d'analyse (iPhone, `--profile`) | 17 ms par image |

## Organisation du code

```
packages/object_recognition/
  assets/object_catalog.json          le catalogue (données)
  model_labels/                       labels exacts des modèles (coco.txt, imagenet.txt)
  lib/
    object_recognition.dart           API publique (seuls exports)
    src/
      object_recognizer.dart          service principal
      challenge/                      défi en cours et ses événements
      catalog/                        objets du catalogue et lecture du JSON
      validation/                     règle de stabilité (logique pure)
      models/
        recognition_model.dart        interface commune des modèles
        recognition_result.dart       format de résultat uniforme
        mediapipe_recognition_model.dart  adaptateur commun aux tâches MediaPipe
        mediapipe_models.dart         COCO et ImageNet : création et conversion
        analysis_region.dart          carré central analysé par ImageNet
        analysis_timer.dart           mesure du temps d'analyse
  test/
    src/                              un fichier de test par fichier de lib/src
    support/                          modèle simulé et données de test
```

# Laboratoire de reconnaissance d'objets

`apps/object_recognition_lab` est une petite app qui sert à **tester la reconnaissance sur un vrai téléphone et à calibrer le catalogue**. Ce n'est pas l'app du jeu. Elle branche `camera_frames` et `object_recognition` exactement comme le fera l'app du jeu : `lib/lab_controller.dart` sert donc aussi d'exemple d'intégration.

L'écran affiche :
- l'aperçu de la caméra, avec un bouton pour basculer entre avant et arrière ;
- le **maximum observé** pour l'objet cherché depuis le dernier *Recommencer*, utile pour ajuster un seuil ;
- un sélecteur parmi les 73 objets du catalogue, avec le modèle utilisé (★ = objet de la banque du jeu) ;
- pour un objet ImageNet, le cadre de la zone analysée, que l'objet doit remplir ;
- le seuil de confiance, modifiable sans toucher au catalogue, et le seuil du catalogue pour comparer ;
- la règle de validation (« 3 sur 5 »), modifiable ;
- la confiance pour l'objet recherché, avec le seuil indiqué sur la jauge, et la stabilité ;
- le nombre d'analyses par seconde et le temps d'analyse moyen ;
- les labels que voit le modèle sur la dernière image. Un label vu à tort avec un score élevé est un faux positif.

Quand l'objet est confirmé, l'app affiche « reconnu », avec la confiance et le temps mis.

## Lancer sur un iPhone

Prérequis :
- un câble, ou le même Wi-Fi ;
- le mode développeur activé sur l'iPhone (Réglages → Confidentialité et sécurité) ;
- un compte Apple dans Xcode.

```bash
cd game_logic && flutter pub get
cd apps/object_recognition_lab && dart run mediapipe_core:bundle_models
flutter run -d <iphone>        # `flutter devices` liste les appareils
```

- **Signature** : le projet utilise l'équipe personnelle `R3G6S694RX`. Un autre membre de l'équipe doit choisir la sienne dans Xcode (`ios/Runner.xcworkspace` → Runner → *Signing & Capabilities*), et éventuellement changer l'identifiant `ca.quickseek.objectRecognitionLab`, qui doit être unique par compte.
- **Équipe gratuite** : la première installation doit être autorisée sur l'iPhone, dans Réglages → Général → VPN et gestion de l'appareil. L'app expire au bout de 7 jours.
- **Mesures de performance** : en mode debug, le Dart est plus lent qu'en vrai. Pour mesurer, utilisez `flutter run --profile`.

## Lancer sur Android

Il faut un téléphone sous **Android 9 ou plus** : `minSdk` est fixé à 28, car `mediapipe_vision` l'exige. L'APK compile et contient les bibliothèques MediaPipe (arm64, armv7, x86_64), les modèles et le catalogue.

1. Sur le téléphone, activez les **options pour les développeurs** : Paramètres → À propos du téléphone → touchez 7 fois *Numéro de build*.
2. Dans Paramètres → Options pour les développeurs, activez le **débogage USB**.
3. Branchez le téléphone en USB et acceptez la demande d'autorisation du Mac.
4. Vérifiez qu'il apparaît avec `flutter devices`, puis lancez `flutter run -d <id>` depuis `apps/object_recognition_lab`, ou `flutter run --profile -d <id>` pour mesurer la vitesse.

**À vérifier en priorité sur Android :**

| Vérification | Comment | Si ça ne va pas |
|---|---|---|
| Orientation des images | Montrez un objet bien reconnu sur iPhone (Tasse, Bouteille) : les scores doivent être comparables. | Des scores très bas ou des labels incohérents indiquent probablement une rotation fausse (`frame_orientation.dart`). |
| Coût de la conversion NV21 → RGB | Temps d'analyse moyen en `--profile`. Sur iPhone, il est de 17 ms, sans conversion. | Au-delà d'environ 60 ms, passez à `RecognitionCamera(resolution: ResolutionPreset.low)`. |
| Caméra avant | Bouton *Changer de caméra*, puis un objet. | — |
| Cycle de vie | Mettre l'app en arrière-plan, puis revenir : l'aperçu et les résultats doivent reprendre. | — |
| Objets COCO | Fourchette ou Cuillère, n'importe où dans l'image. | — |

# motion_recognition

Le module des défis de mouvements (sportifs et gestuels), basé sur **MediaPipe Pose Landmarker** (33 points). Il reçoit les images de `camera_frames`, transforme les landmarks dans le repère de l'aperçu, compte les répétitions via un détecteur de mouvement et signale au jeu quand le défi est accompli (avec `completedReps`, `basePoints` et `elapsed`).

```
MotionRecognizer ── startChallenge('jumping_jacks') ──► MotionChallenge (FrameConsumer)
   │ charge PoseLandmarker une fois                        │ images ──► PoseModel (MediaPipePoseModel)
   │                                                       │ landmarks ──► PoseTransform (repère aperçu)
   └ MotionCatalog (4 mouvements + extensible)             │ poses ──► MotionDetector (répétitions)
                                                           └ events : MotionChallengeProgress…, puis MotionCompleted
```

| Classe | Rôle |
|---|---|
| `MotionRecognizer` | Point d'entrée. Expose `catalog`, démarre un défi à la fois et réutilise la tâche `PoseLandmarker`. |
| `MotionChallenge` | Un défi en cours (`FrameConsumer`). S'inscrit sur `camera.hub` et publie des `events`. |
| `MotionCatalog`, `MotionDefinition` | Catalogue des mouvements : `id`, `displayName`, `defaultReps`, `basePoints`, fabrique de détecteur. |
| `MotionDetector`, `MotionStep` | Interface pure Dart pour détecter un mouvement (sans caméra ni MediaPipe). |
| `PoseTransform`, `PoseTransformConfig` | Transformation unique des coordonnées (quarts de tour + miroir), calibrable à chaud. |
| `PoseOverlay` | Widget / `CustomPainter` qui superpose les 35 os et 33 points dans le `Stack` de l'aperçu. |

## Utilisation côté application

```dart
final recognizer = await MotionRecognizer.create(
  transformConfig: const PoseTransformConfig(lensDirection: CameraLensDirection.front),
);

// Pendant le décompte de la manche (facultatif : évite le délai ~0,4 s de chargement).
await recognizer.prepare();

final challenge = await recognizer.startChallenge(
  DefaultMotionIds.jumpingJacks,
  targetReps: 5, // facultatif : remplace defaultReps
);
camera.hub.addConsumer(challenge);

challenge.events.listen((event) {
  switch (event) {
    case MotionChallengeProgress(:final completedReps, :final targetReps, :final pose):
      // compteur, jauge (event.progress) et squelette (PoseOverlay(pose: pose))
    case MotionCompleted(:final target, :final completedReps, :final basePoints, :final elapsed):
      // défi réussi : le jeu attribue les points (basePoints + bonus de rapidité selon elapsed)
  }
});

// Fin de manche
camera.hub.removeConsumer(challenge);
await recognizer.stopChallenge();

// Fin de partie
await recognizer.dispose();
```

## Mouvements inclus et ajout d'un nouveau mouvement

Catalogue par défaut (`MotionCatalog.defaults()`) :

| Id | Mouvement | Répétitions par défaut | Points de base | Critère principal |
|---|---|---|---|---|
| `jumping_jacks` | Jumping jacks | 5 | 100 | Bras levés + jambes écartées ↔ bras bas + jambes rapprochées |
| `jumps` | Sauts | 5 | 100 | Élévation verticale du torse au-dessus d'une ligne de base calibrée |
| `push_ups` | Push-ups | 5 | 150 | Angle des coudes (bras tendus → fléchis → tendus), profil ou 3/4 |
| `six_seven` | Mouvement 6-7 | 6 | 80 | Alternance haut/bas des poignets gauche et droit devant le torse |

**Ajouter un nouveau mouvement** ne demande aucune modification du service ni de MediaPipe :

1. Implémenter `MotionDetector` (logique pure sur les 33 points orientés « tête en haut » de `PoseFrame.landmarks`).
2. Ajouter une `MotionDefinition` via `MotionCatalog.defaults().withAdded([...])` et passer ce catalogue à `MotionRecognizer.create(catalog: ...)`.

## Configuration dans l'application

- **Racine du workspace** (`pubspec.yaml`) : `pose_landmarker` dans `hooks.user_defines.mediapipe_vision.tasks` (déjà ajouté).
- **Application** (`pubspec.yaml`) : `models: [pose_landmarker]` et `flutter.assets: [assets/mediapipe/]`, puis `dart run mediapipe_core:bundle_models` depuis le dossier de l'app.
- **Délégué Android** : CPU uniquement (Pose Landmarker n'a pas de support GPU sur Android avec MediaPipe 1.2.3).

> **Note sur le miroir (`camera_frames`, règle 4)** : sur Android caméra avant, `frame.isMirrored` vaut `false` (le flux capteur n'est pas inversé) alors que `CameraPreview` est affiché en miroir. `PoseTransform.forFrame` applique donc `mirror = (lensDirection == front) XOR frame.isMirrored` (vrai sur Android avant, faux sur iOS avant). À confirmer sur iPhone, et le repère exact quand `rotationDegrees != 0` est envoyé à MediaPipe reste à trancher sur appareil via le labo.

## État de validation

| Élément | État |
|---|---|
| Transformation 4 rotations × miroir, détecteurs, catalogue, défi, service, overlay | 46 tests unitaires sans caméra (`flutter test`) |
| Pose Landmarker sur Pixel 9 Pro (`apps/motion_recognition_lab`, mode `auto`, NV21) | Validé (correctif de troncature NV21 dans `camera_frames` inclus) |
| Exécution réelle et miroir sur iPhone | **À valider** |

## Organisation du code

```
packages/motion_recognition/
  lib/
    motion_recognition.dart             API publique (seuls exports)
    src/
      motion_recognizer.dart            service principal (opérations sérialisées)
      catalog/
        motion_definition.dart          métadonnées et fabrique d'un mouvement
        motion_catalog.dart             registre extensible (4 mouvements par défaut)
      challenge/
        motion_challenge.dart           défi en cours (FrameConsumer)
        motion_challenge_event.dart     MotionChallengeProgress, MotionCompleted
      detectors/
        motion_detector.dart            interface pure MotionDetector et MotionStep
        pose_geometry.dart              indices MediaPipe, angles, échelle du torse
        jumping_jacks_detector.dart     détecteur jumping jacks
        jumps_detector.dart             détecteur sauts
        push_ups_detector.dart          détecteur push-ups
        six_seven_detector.dart         détecteur geste 6-7
      models/
        pose_model.dart                 interface commune des modèles de pose
        pose_frame.dart                 points aperçu + bruts + métadonnées
        pose_transform.dart             rotation par quarts de tour + miroir
        pose_analysis_timer.dart        mesure du temps d'analyse
        mediapipe_pose_model.dart       adaptateur PoseLandmarker liveStream
      widgets/
        pose_overlay.dart               superposition du squelette (35 os, 33 points)
  test/
    src/                                tests unitaires miroir de lib/src
    support/                            faux modèle et générateurs de poses de test
```

# Laboratoire de reconnaissance de mouvements

`apps/motion_recognition_lab` permet de tester les défis de mouvements et de **calibrer en direct** l'orientation et le miroir sur chaque téléphone.

```bash
cd game_logic && flutter pub get
cd apps/motion_recognition_lab && dart run mediapipe_core:bundle_models
flutter run --release -d <android>
```

