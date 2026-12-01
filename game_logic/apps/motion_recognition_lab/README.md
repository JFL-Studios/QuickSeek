# Motion recognition lab

This app is used to validate `packages/motion_recognition` on a real phone:

- camera preview (front by default, front/back toggle) with the skeleton drawn on top;
- pick a challenge from the catalog (jumping jacks, jumps, push-ups, "6-7" gesture) or **free skeleton** mode for calibration;
- adjustable rep count, live counter, internal detector state and a success banner (reps, base points, time taken);
- **live calibration**: drawing rotation (`auto`, 0°, 90°, 180°, 270°), mirroring (`auto`, on, off) and the rotation sent to MediaPipe, with the effective transform displayed.

## Running

```bash
flutter pub get                               # from the repository root
cd game_logic/apps/motion_recognition_lab
dart run mediapipe_core:bundle_models
flutter run --release -d <device>             # `flutter devices` lists devices
```

## Calibrating a new device

Start **free skeleton** mode, then adjust the calibration buttons at the bottom of the screen until the skeleton follows your body exactly: head up, left arm on the left of the preview. Write down the displayed values (`dessin`, `miroir`, `envoyée`) to carry them into the default rule of `PoseTransform`.
