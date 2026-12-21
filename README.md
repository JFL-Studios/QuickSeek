<div align="center">

<img src="frontend/assets/brand/logo.svg" alt="QuickSeek logo" width="96" />

# QuickSeek

**A multiplayer scavenger hunt in the real world, checked by your phone's camera.**

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![Go](https://img.shields.io/badge/Go-1.27-00ADD8?logo=go&logoColor=white)
[![Latest release](https://img.shields.io/github/v/release/JFL-Studios/QuickSeek?label=APK&logo=android&logoColor=white)](https://github.com/JFL-Studios/QuickSeek/releases/latest)
[![License: All rights reserved](https://img.shields.io/badge/license-All%20rights%20reserved-lightgrey)](LICENSE)

Built during the **ASETIN** hackathon (November 2026).

</div>

---

## The game

Players join an **expedition** with a 6-character code or a QR code. Each round, the server gives everyone the same **objective**: an object to find ("find a mug", "find a stop sign") or a move to perform ("5 jumping jacks"). The first player to show it to their camera earns the most points.

1. **Base camp**: the guide (the host) creates the game, shares the code and picks a mode: Classic or Quick, with indoor objects, outdoor objects or moves.
2. **Objective**: after a countdown, everyone goes looking for the object. The camera opens and analyzes the scene live.
3. **Find**: as soon as the object is recognized, the phone submits it automatically. The server ranks players by arrival order (100, 75, 50 points, then 25).
4. **Summit**: podium, fastest find and per-player stats.

The app is available in French and English.

## Technical highlights

- **On-device recognition.** MediaPipe models run on the phone (about 17 ms per frame on iPhone). The server never receives an image, only `{missionId, detectedClass, confidence}`.
- **Two object models.** An ImageNet classifier (EfficientNet-Lite0) covers most everyday objects, and a COCO detector (EfficientDet-Lite0) handles the ones ImageNet doesn't know (fork, stop sign…). A stability rule (seen in 3 of the last 5 analyses) prevents false positives.
- **Motion detection.** MediaPipe Pose Landmarker (33 body points) feeds pure-Dart detectors that count reps: jumping jacks, jumps, push-ups and the "6-7" gesture.
- **Real-time server with no database.** A single Go binary: one goroutine per game (actor model) is the only code that changes its state. Actions go through REST (idempotent, retryable) and updates are broadcast over WebSocket.
- **Seamless reconnection.** On every reconnection, the server sends a full snapshot of the game. A find made while offline is queued and sent again once the network is back.
- **Server-driven UI.** The settings screen is generated from a schema (`GET /v1/settings/schema`), and every server text comes in French and English.

## Architecture

| Part | Technologies |
| --- | --- |
| Mobile app | Flutter, Riverpod, go_router, freezed, Dio, `web_socket_channel` |
| Recognition | `camera`, `mediapipe_vision` (Object Detector, Image Classifier, Pose Landmarker), `sensors_plus` |
| Backend | Go, `net/http`, `coder/websocket`, `log/slog`, per-player and per-IP rate limits |
| Infrastructure | Docker (distroless), Fly.io (single machine), GitHub Actions (tests, deployment, Android APK) |

## Repository layout

```
QuickSeek/
├── frontend/   Flutter game app and on-device recognition modules
└── backend/    Go server: sessions, rounds, scores, WebSocket
```

## Getting started

### Requirements

- Flutter 3.50 (Dart 3.14)
- Go 1.27 for the backend
- An Android 9+ phone or an iPhone: the camera doesn't work in a simulator

### Backend

```bash
cd backend
go run ./cmd/server                        # local server on :8080
go run ./cmd/fakeplayer -bots 4 -rounds 2  # full game played by bots
```

### Mobile app

```bash
cd frontend
flutter pub get
dart run mediapipe_core:bundle_models      # downloads the MediaPipe models (once)
flutter run --dart-define=API_URL=https://quickseek.fly.dev
```

To play against a local server, replace the URL with `http://<your-machine-ip>:8080`. To try a game on your own, bots can join your expedition:

```bash
cd backend
go run ./cmd/fakeplayer -url https://quickseek.fly.dev -code K7QF3X -bots 3
```

### Download the app

The latest Android APK is published under [Releases](https://github.com/JFL-Studios/QuickSeek/releases/latest): [download `quickseek.apk`](https://github.com/JFL-Studios/QuickSeek/releases/latest/download/quickseek.apk) on an Android 9+ phone and allow installs from unknown sources.

## Team

- Jayson Poirier
- Félix Paquet
- Loick Asselin

## Contributing

This repository is a public showcase of QuickSeek: development happens elsewhere, so issues and pull requests are not accepted here.

## License

Copyright © 2026 JFL Studios. All rights reserved.

The source code is published for viewing only: you may not use, copy, modify or redistribute it without written permission. See [`LICENSE`](LICENSE) for the full terms and [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) for the licenses of the third-party components QuickSeek uses.
