import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  test('calibre la ligne de base puis compte les sauts complets', () {
    final detector = JumpsDetector(targetReps: 2, calibrationFrames: 3);

    // 3 poses au sol pour la calibration.
    for (var i = 1; i <= 3; i++) {
      final step = detector.update(shiftedBodyPose(verticalShift: 0, timestampMs: i * 50));
      expect(step.completedReps, 0);
    }

    // Saut 1 : montée de 0.08 (> 0.20 * 0.25 = 0.05) puis retour au sol.
    expect(
      detector.update(shiftedBodyPose(verticalShift: -0.08, timestampMs: 300)).completedReps,
      0,
    );
    final jump1 = detector.update(shiftedBodyPose(verticalShift: 0.0, timestampMs: 600));
    expect(jump1.completedReps, 1);
    expect(jump1.isCompleted, isFalse);

    // Saut 2.
    detector.update(shiftedBodyPose(verticalShift: -0.09, timestampMs: 900));
    final jump2 = detector.update(shiftedBodyPose(verticalShift: 0.0, timestampMs: 1200));
    expect(jump2.completedReps, 2);
    expect(jump2.isCompleted, isTrue);
  });

  test('ignore les micro-mouvements sous le seuil de saut', () {
    final detector = JumpsDetector(targetReps: 1, calibrationFrames: 2);
    detector.update(shiftedBodyPose(verticalShift: 0, timestampMs: 50));
    detector.update(shiftedBodyPose(verticalShift: 0, timestampMs: 100));

    detector.update(shiftedBodyPose(verticalShift: -0.02, timestampMs: 300));
    final step = detector.update(shiftedBodyPose(verticalShift: 0, timestampMs: 600));

    expect(step.completedReps, 0);
  });

  test('la calibration par médiane ignore une pose aberrante au démarrage', () {
    final detector = JumpsDetector(targetReps: 1, calibrationFrames: 3);

    // 1 pose aberrante au milieu de 2 poses normales : la médiane reste 0.
    detector.update(shiftedBodyPose(verticalShift: 0, timestampMs: 50));
    detector.update(shiftedBodyPose(verticalShift: -0.35, timestampMs: 100));
    detector.update(shiftedBodyPose(verticalShift: 0, timestampMs: 150));

    detector.update(shiftedBodyPose(verticalShift: -0.08, timestampMs: 400));
    final landed = detector.update(shiftedBodyPose(verticalShift: 0, timestampMs: 700));

    expect(landed.completedReps, 1);
    expect(landed.isCompleted, isTrue);
  });
}
