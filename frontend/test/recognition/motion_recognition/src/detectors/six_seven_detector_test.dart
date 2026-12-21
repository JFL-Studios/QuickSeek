import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  test('compte chaque alternance gauche haut ↔ droit haut du geste 6-7', () {
    final detector = SixSevenDetector(targetReps: 3);

    // 1re position fixe le côté initial sans encore compter.
    expect(detector.update(sixSevenPose(leftUp: true, timestampMs: 100)).completedReps, 0);

    // Alternance 1 : droit haut.
    expect(detector.update(sixSevenPose(leftUp: false, timestampMs: 300)).completedReps, 1);

    // Rester du même côté ne recompte pas.
    expect(detector.update(sixSevenPose(leftUp: false, timestampMs: 500)).completedReps, 1);

    // Alternance 2 : gauche haut.
    expect(detector.update(sixSevenPose(leftUp: true, timestampMs: 700)).completedReps, 2);

    // Alternance 3 : droit haut → validé.
    final done = detector.update(sixSevenPose(leftUp: false, timestampMs: 900));
    expect(done.completedReps, 3);
    expect(done.isCompleted, isTrue);
    expect(done.progress, 1.0);
  });

  test('fonctionne aussi en cadrage buste seul (hanches hors cadre)', () {
    final detector = SixSevenDetector(targetReps: 1);
    PoseFrame upperBody(bool leftUp, int ts) => buildPose(
      timestampMs: ts,
      overrides: {
        PoseLandmarkIndex.leftHip: const PosePoint(u: 0.44, v: 0.95, visibility: 0.1),
        PoseLandmarkIndex.rightHip: const PosePoint(u: 0.56, v: 0.95, visibility: 0.1),
        PoseLandmarkIndex.leftWrist: PosePoint(u: 0.38, v: leftUp ? 0.35 : 0.55, visibility: 0.95),
        PoseLandmarkIndex.rightWrist: PosePoint(u: 0.62, v: leftUp ? 0.55 : 0.35, visibility: 0.95),
      },
    );

    detector.update(upperBody(true, 100));
    final step = detector.update(upperBody(false, 350));

    expect(step.completedReps, 1);
    expect(step.isCompleted, isTrue);
  });
}
