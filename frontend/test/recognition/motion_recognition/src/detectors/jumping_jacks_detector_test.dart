import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  test('compte chaque cycle fermé → ouvert → fermé jusqu’à la cible', () {
    final detector = JumpingJacksDetector(targetReps: 2);

    expect(detector.update(jumpingJackClosedPose(timestampMs: 100)).completedReps, 0);
    expect(detector.update(jumpingJackOpenPose(timestampMs: 300)).completedReps, 0);

    final afterFirst = detector.update(jumpingJackClosedPose(timestampMs: 600));
    expect(afterFirst.completedReps, 1);
    expect(afterFirst.isCompleted, isFalse);

    detector.update(jumpingJackOpenPose(timestampMs: 900));
    final afterSecond = detector.update(jumpingJackClosedPose(timestampMs: 1200));
    expect(afterSecond.completedReps, 2);
    expect(afterSecond.isCompleted, isTrue);
    expect(afterSecond.progress, 1.0);
  });

  test('ne compte pas si seuls les bras montent sans écarter les jambes', () {
    final detector = JumpingJacksDetector(targetReps: 1);
    final armsOnly = buildPose(
      timestampMs: 300,
      overrides: const {
        PoseLandmarkIndex.leftWrist: PosePoint(u: 0.32, v: 0.12, visibility: 0.95),
        PoseLandmarkIndex.rightWrist: PosePoint(u: 0.68, v: 0.12, visibility: 0.95),
      },
    );

    detector.update(jumpingJackClosedPose(timestampMs: 100));
    detector.update(armsOnly);
    final step = detector.update(jumpingJackClosedPose(timestampMs: 600));

    expect(step.completedReps, 0);
  });

  test('reset remet le compteur à zéro', () {
    final detector = JumpingJacksDetector(targetReps: 1);
    detector.update(jumpingJackOpenPose(timestampMs: 100));
    detector.update(jumpingJackClosedPose(timestampMs: 400));

    detector.reset();
    expect(detector.update(PoseFrame(landmarks: const [])).completedReps, 0);
  });
}
