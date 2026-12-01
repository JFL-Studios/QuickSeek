# QuickSeek — Object and motion recognition

This folder holds everything related to the camera and recognition in QuickSeek. Analysis runs **on the phone** with MediaPipe: no image ever leaves the device. The modules know nothing about points, rounds or the UI; they only tell the game that a challenge is complete.

| Folder | Role |
| --- | --- |
| [`packages/camera_frames`](#camera_frames) | Shared camera: opening, lifecycle, broadcasting frames to the modules |
| [`packages/object_recognition`](#object_recognition) | "Find the object" challenges: catalog, ImageNet and COCO models, validation |
| [`packages/motion_recognition`](#motion_recognition) | Motion challenges: 33-point skeleton, rep counting, overlay |
| [`apps/object_recognition_lab`](#calibration-apps) | App to test and calibrate objects (development tool) |
| [`apps/motion_recognition_lab`](#calibration-apps) | App to test and calibrate moves (development tool) |

```
              RecognitionCamera ─► FrameHub ─┬─► ObjectChallenge ─► ObjectRecognized
             (camera_frames)                 └─► MotionChallenge ─► MotionCompleted
                                                                         │
                                                             the app completes the round
```

## Setup

The repository is a [pub workspace](https://dart.dev/tools/pub/workspaces): the root `pubspec.yaml` lists `frontend/` and every package and app in this folder, with a single `pubspec.lock`. All modules therefore use exactly the same versions of `camera` and `mediapipe_vision`.

```bash
flutter pub get          # from the repository root
```

To add a member to the workspace, add its path under `workspace:` in the root `pubspec.yaml`, then `resolution: workspace` in its own.

### MediaPipe settings

They are split between two `pubspec.yaml` files, because the tooling requires it:

| Setting | File | Read by |
| --- | --- | --- |
| `hooks.user_defines.mediapipe_vision.tasks` | root `pubspec.yaml` | The native hook, at build time (in a workspace, Flutter only reads these settings at the root) |
| `hooks.user_defines.mediapipe_vision.models` and `flutter.assets: [assets/mediapipe/]` | the app's `pubspec.yaml` | `dart run mediapipe_core:bundle_models` |

From the app's folder, `dart run mediapipe_core:bundle_models` downloads the models once, checks their SHA-256 and writes them to `assets/mediapipe/`. This folder isn't versioned: run the command again after cloning.

### Platforms

- **Android**: `minSdk = 28`, required by `mediapipe_vision`. The camera permission is declared by the `camera` plugin.
- **iOS**: `NSCameraUsageDescription` and `NSMotionUsageDescription` in `Info.plist`. The second one is required with `lockedOrientation`, which reads the accelerometer.

## camera_frames

The part shared by the modules: opening the camera, managing its lifecycle and broadcasting each frame. No recognition or game logic.

| Class | Role |
| --- | --- |
| `RecognitionCamera` | Opens, switches and releases the camera. Exposes the `CameraController` for the preview, and `isHeldCorrectly`. |
| `FrameHub` | Registers or removes the current challenge's modules (`camera.hub`). |
| `FrameConsumer` | Module interface: a single method, `addFrame(CameraFrame)`. |
| `CameraFrame` | The frame with its rotation, mirroring, a strictly increasing timestamp and `toVisionImage()`. |

```dart
final camera = RecognitionCamera(lockedOrientation: DeviceOrientation.portraitUp);
await camera.open(CameraLensDirection.back);

// iOS and Android require releasing the camera in the background.
// didChangeAppLifecycleState: inactive → camera.pause(), resumed → camera.resume()

camera.hub.addConsumer(challenge);   // one module per challenge
camera.hub.removeConsumer(challenge);
await camera.dispose();
```

Behavior guaranteed by the tests:

- operations run in call order without overlapping, even when several lifecycle events arrive at once;
- registered modules stay registered after a camera switch, a pause or a resume;
- a frame is only converted if at least one module is registered, and only once even if several modules receive it;
- on failure, nothing is left open: `CameraException` (`CameraAccessDenied`) if permission is denied, `StateError` if there is no camera;
- an exception thrown by one module is reported without depriving the others of the frame.

A module must return right away from `addFrame`. In `liveStream` mode, MediaPipe processes one frame at a time and drops the others, so no queue builds up.

### Platform differences

| | iOS | Android |
| --- | --- | --- |
| Format | BGRA, passed through without conversion | NV21, converted to RGB in Dart |
| Rotation | 0: the video connection is already oriented | Computed from `sensorOrientation` and the UI orientation |
| Mirroring | Front camera mirrored | Never mirrored |

MediaPipe applies `rotationDegrees`, but returns coordinates in the input image's frame of reference. To draw on the preview, apply the rotation, then mirror if `isMirrored` is true.

**Locked orientation.** If the app is locked to portrait, pass the same orientation to `RecognitionCamera(lockedOrientation: …)`. Otherwise, on iOS, the camera follows the phone's physical position and the preview gets squashed when held sideways. With this setting, the camera also reads the accelerometer: when the phone is held wrong (beyond about 56°), `isHeldCorrectly` turns `false` and frames stop being forwarded, which avoids bad results. The UI then shows a message, and detection resumes below about 34°.

## object_recognition

The "find the object" challenge module. It loads the right model for the requested object, analyzes frames and publishes `ObjectRecognized` once the object is confirmed.

```dart
final recognizer = await ObjectRecognizer.create();
await recognizer.prepare('fork');                 // during the countdown (optional)

final challenge = await recognizer.startChallenge('fork');
camera.hub.addConsumer(challenge);
challenge.events.listen((event) {
  switch (event) {
    case ObjectChallengeProgress(:final stability): // gauge from 0 to 1
    case ObjectRecognized(:final target):          // challenge complete
  }
});

camera.hub.removeConsumer(challenge);             // end of round
await recognizer.stopChallenge();
```

Only one model stays in memory. Starting a challenge stops the previous one, without reloading the model if it is the same.

### Models

| Id | Model | Classes | Use |
| --- | --- | --- | --- |
| `imagenet` | EfficientNet-Lite0 (classifier) | 1,000 | Main model. Only analyzes a center square (70% of the shorter side), which the object must fill; the app shows this frame. |
| `coco` | EfficientDet-Lite0 (detector) | 80 | Objects missing from ImageNet: fork, knife, spoon, scissors, toothbrush, stop sign. The game app adds the outdoor objects (car, bicycle, bench…). |

**Why ImageNet first.** These models have a closed vocabulary: faced with an unknown object, they pick the closest class they know. On iPhone, COCO saw a `dining table` for a plate and a `cup` for a juice box. ImageNet knows many more everyday objects, and analyzing only the center of the image reduces the weight of the background.

**One object can map to several labels** (Phone: `cellular telephone` and `iPod`). With the classifier, scores are probabilities that share the total, so they are added up. With the detector, each score describes a separate object, so the best one is kept.

**Stability.** The object must be seen in 3 of the last 5 analyses (`StabilityRule`), so a single false positive can't complete the challenge.

### Catalog

`packages/object_recognition/assets/object_catalog.json` describes 73 objects (67 ImageNet, 6 COCO), of which **25 are enabled for the game** and were checked by hand on a device. The others are only for trying things out in the lab app. Display names are in French, the game's language.

```json
{
  "id": "sunglasses",
  "displayName": "Lunettes de soleil",
  "model": "imagenet",
  "labels": ["sunglasses", "sunglass"],
  "minConfidence": 0.35,
  "enabled": true
}
```

Adding an object takes no code:

1. find the exact label in `model_labels/imagenet.txt` or `model_labels/coco.txt` (extracted from the `.tflite` files);
2. add the entry to the catalog;
3. run `flutter test`: a test fails if a label doesn't exist in its model.

A label must never be used by two objects: otherwise, showing a handbag could complete "wallet". Unknown keys are rejected, so a typo can't go unnoticed. Default thresholds: 0.35 for ImageNet, 0.5 for COCO.

**Known limits.** Headphones exist in neither model. ImageNet has no game controller (we use `joystick`), only knows the green apple, and often sees a phone as an `iPod`.

## motion_recognition

The motion challenge module, built on **MediaPipe Pose Landmarker** (33 points). It maps the points into the preview's frame of reference, counts reps and publishes `MotionCompleted`.

```dart
final recognizer = await MotionRecognizer.create(
  transformConfig: const PoseTransformConfig(lensDirection: CameraLensDirection.front),
);
final challenge = await recognizer.startChallenge(DefaultMotionIds.jumpingJacks, targetReps: 5);
camera.hub.addConsumer(challenge);
challenge.events.listen((event) {
  switch (event) {
    case MotionChallengeProgress(:final completedReps, :final pose): // counter + PoseOverlay(pose: pose)
    case MotionCompleted(:final completedReps, :final elapsed):     // challenge complete
  }
});
```

| Id | Move | Reps | Criterion |
| --- | --- | --- | --- |
| `jumping_jacks` | Jumping jacks | 5 | Arms up and legs apart, then arms down and legs together |
| `jumps` | Jumps | 5 | The torso rises above a calibrated baseline |
| `push_ups` | Push-ups | 5 | Elbow angle: straight, bent, straight (side or three-quarter view) |
| `six_seven` | "6-7" gesture | 6 | Wrists move up and down alternately in front of the torso |

Detectors implement `MotionDetector`, a pure-Dart interface that can be tested without a camera or MediaPipe. To add a move, write one and add it to the catalog with `MotionCatalog.defaults().withAdded([...])`.

`PoseTransform` applies rotation and mirroring as a single transform. On Android, the front camera's image isn't mirrored while the preview is, so mirroring is `lensDirection == front` XOR `frame.isMirrored`. `PoseOverlay` draws the skeleton (35 bones, 33 points) over the preview. On Android, Pose Landmarker runs on the CPU.

## Calibration apps

Two small apps are used to test recognition on a real phone. They wire up the packages exactly like the game app does.

- **`object_recognition_lab`**: pick an object from the catalog (★ = game object), frame of the analyzed area, live confidence with the threshold on the gauge, highest value seen, labels seen by the model, analyses per second and average time. The threshold and the stability rule can be changed without touching the catalog.
- **`motion_recognition_lab`**: pick a move or "free skeleton" mode, rep counter, detector state, and live calibration of rotation and mirroring (see its [README](apps/motion_recognition_lab/README.md)).

```bash
flutter pub get                               # from the repository root
cd game_logic/apps/object_recognition_lab     # or motion_recognition_lab
dart run mediapipe_core:bundle_models
flutter run --profile -d <device>             # `flutter devices` lists devices
```

- **iOS**: pick your signing team in Xcode (`ios/Runner.xcworkspace` → Runner → *Signing & Capabilities*) and, if needed, change the app's bundle identifier, which must be unique per account.
- **Android**: a phone running Android 9 or later, with USB debugging enabled.
- **Measurements**: debug mode is slower; use `--profile` to measure analysis time.

## Validation status

| Item | Status |
| --- | --- |
| `camera_frames`: conversion, rotation, broadcasting, lifecycle, phone orientation | Unit tests with a fake camera and accelerometer |
| `object_recognition`: catalog, validation, challenges, analysis area | Unit tests with a fake model; labels checked against the models |
| `motion_recognition`: transform, detectors, challenges, overlay | Unit tests with generated poses |
| Objects on iPhone | Validated: 17 ms per frame in `--profile`; Keyboard/Laptop, Mug/juice box and Water bottle/Bottle confusions tested |
| Objects and moves on Android (Pixel 9 Pro) | Validated |
| Front camera mirroring on iPhone (moves) | To be validated |

## Checks

```bash
dart analyze                                         # from the repository root
(cd game_logic/packages/camera_frames && flutter test)
(cd game_logic/packages/object_recognition && flutter test)
(cd game_logic/packages/motion_recognition && flutter test)
```

Every package follows the same layout: `lib/<package>.dart` is the only public API, `lib/src/` holds the code, `test/src/` has one test file per file in `lib/src/`, and `test/support/` gathers test doubles and data.
