# Third-party notices

QuickSeek is proprietary software (see [`LICENSE`](LICENSE)). It relies on the
third-party components listed below, which remain under their own licenses.
Only direct dependencies are listed; their transitive dependencies are recorded
in [`frontend/pubspec.lock`](frontend/pubspec.lock) and
[`backend/go.sum`](backend/go.sum).

## Fonts

Bundled in [`frontend/assets/fonts/`](frontend/assets/fonts/), each with its
license file next to it.

| Font | License | Source |
| --- | --- | --- |
| Big Shoulders Display | SIL Open Font License 1.1 ([`OFL-BigShouldersDisplay.txt`](frontend/assets/fonts/OFL-BigShouldersDisplay.txt)) | https://github.com/xotypeco/big_shoulders |
| Inter | SIL Open Font License 1.1 ([`OFL-Inter.txt`](frontend/assets/fonts/OFL-Inter.txt)) | https://github.com/rsms/inter |

## Machine learning models

Downloaded at build time by `dart run mediapipe_core:bundle_models` (not stored
in this repository).

| Model | License | Source |
| --- | --- | --- |
| EfficientDet-Lite0 (object detector) | Apache License 2.0 | https://ai.google.dev/edge/mediapipe/solutions/vision/object_detector |
| EfficientNet-Lite0 (image classifier) | Apache License 2.0 | https://ai.google.dev/edge/mediapipe/solutions/vision/image_classifier |
| Pose Landmarker | Apache License 2.0 | https://ai.google.dev/edge/mediapipe/solutions/vision/pose_landmarker |

## Mobile app (Flutter / Dart packages)

| Package | License |
| --- | --- |
| Flutter SDK, `flutter_localizations` | BSD-3-Clause |
| `camera` | BSD-3-Clause |
| `connectivity_plus` | BSD-3-Clause |
| `dio` | MIT |
| `flutter_animate` | BSD-3-Clause |
| `flutter_riverpod` | MIT |
| `flutter_svg` | MIT |
| `freezed_annotation` | MIT |
| `go_router` | BSD-3-Clause |
| `intl` | BSD-3-Clause |
| `json_annotation` | BSD-3-Clause |
| `lucide_icons_flutter` | MIT |
| `material_ui` | BSD-3-Clause |
| `mediapipe_vision`, `mediapipe_core` | Apache License 2.0 |
| `qr_flutter` | BSD-3-Clause |
| `sensors_plus` | BSD-3-Clause |
| `share_plus` | BSD-3-Clause |
| `shared_preferences` | BSD-3-Clause |
| `uuid` | MIT |
| `wakelock_plus` | BSD-3-Clause |
| `web_socket_channel` | BSD-3-Clause |

The full license text of each package is available on its page on
[pub.dev](https://pub.dev).

## Backend (Go modules)

| Module | License |
| --- | --- |
| Go standard library | BSD-3-Clause |
| `github.com/coder/websocket` | ISC |
| `golang.org/x/time` | BSD-3-Clause |
