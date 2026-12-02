import 'package:flutter_test/flutter_test.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

void main() {
  test('PoseFrame.fromRaw convertit les points et conserve les bruts', () {
    const rawLandmarks = [
      NormalizedLandmark(x: 0.25, y: 0.80, z: -0.1, visibility: 0.9, presence: 0.95),
    ];
    final raw = RawPoseResult(
      landmarks: rawLandmarks,
      imageWidth: 720,
      imageHeight: 480,
      timestampMs: 123,
      frameRotationDegrees: 270,
      sentRotationDegrees: 270,
      frameIsMirrored: false,
      analysisTime: const Duration(milliseconds: 45),
    );
    const transform = PoseTransform(quarterTurns: 3, mirrorHorizontally: true);

    final frame = PoseFrame.fromRaw(raw, transform);

    expect(frame.landmarks, hasLength(1));
    expect(frame.landmarks.first.u, closeTo(0.20, 1e-9));
    expect(frame.landmarks.first.v, closeTo(0.75, 1e-9));
    expect(frame.rawLandmarks, rawLandmarks);
    expect(frame.hasPose, isFalse);
    expect(frame.analysisTime, const Duration(milliseconds: 45));
  });
}
