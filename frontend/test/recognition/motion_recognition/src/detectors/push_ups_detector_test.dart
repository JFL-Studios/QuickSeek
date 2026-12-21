import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  test('compte chaque pompe bras tendus → fléchis → tendus', () {
    final detector = PushUpsDetector(targetReps: 2);

    // Attente de la position initiale bras tendus.
    expect(detector.update(pushUpPose(isDown: false, timestampMs: 100)).completedReps, 0);

    // Descente puis remontée : 1re pompe.
    expect(detector.update(pushUpPose(isDown: true, timestampMs: 500)).completedReps, 0);
    final first = detector.update(pushUpPose(isDown: false, timestampMs: 900));
    expect(first.completedReps, 1);
    expect(first.isCompleted, isFalse);

    // 2e pompe.
    detector.update(pushUpPose(isDown: true, timestampMs: 1300));
    final second = detector.update(pushUpPose(isDown: false, timestampMs: 1700));
    expect(second.completedReps, 2);
    expect(second.isCompleted, isTrue);
  });

  test('ignore les bras levés au-dessus des épaules', () {
    final detector = PushUpsDetector(targetReps: 1);
    final handsOverhead = buildPose(
      timestampMs: 100,
      overrides: const {
        PoseLandmarkIndex.leftShoulder: PosePoint(u: 0.40, v: 0.50, visibility: 0.95),
        PoseLandmarkIndex.leftElbow: PosePoint(u: 0.40, v: 0.35, visibility: 0.95),
        PoseLandmarkIndex.leftWrist: PosePoint(u: 0.40, v: 0.20, visibility: 0.95),
        PoseLandmarkIndex.rightShoulder: PosePoint(u: 0.60, v: 0.50, visibility: 0.95),
        PoseLandmarkIndex.rightElbow: PosePoint(u: 0.60, v: 0.35, visibility: 0.95),
        PoseLandmarkIndex.rightWrist: PosePoint(u: 0.60, v: 0.20, visibility: 0.95),
      },
    );

    final step = detector.update(handsOverhead);
    expect(step.completedReps, 0);
    expect(step.debugState, contains('mains trop hautes'));
  });
}
