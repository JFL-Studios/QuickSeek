import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  test('valide une pose corps complet réaliste et stable après 4 images', () {
    final tracker = PoseReadinessTracker(framing: PoseFraming.fullBody, requiredStableFrames: 4);

    for (var i = 1; i <= 3; i++) {
      final status = tracker.update(buildPose());
      expect(status.isFrameValid, isTrue);
      expect(status.isReady, isFalse);
      expect(status.stability, closeTo(i / 4, 1e-6));
    }

    final ready = tracker.update(buildPose());
    expect(ready.isReady, isTrue);
    expect(ready.stability, 1.0);
    expect(ready.hint, 'Tu es bien détecté !');
  });

  test('rejette un cadrage incomplet en mode fullBody et guide le joueur', () {
    final tracker = PoseReadinessTracker(framing: PoseFraming.fullBody);
    final upperOnly = buildPose(
      overrides: const {
        PoseLandmarkIndex.leftKnee: PosePoint(u: 0.44, v: 0.90, visibility: 0.1),
        PoseLandmarkIndex.rightKnee: PosePoint(u: 0.56, v: 0.90, visibility: 0.1),
      },
    );

    final status = tracker.update(upperOnly);
    expect(status.isFrameValid, isFalse);
    expect(status.isReady, isFalse);
    expect(status.hint, contains('Reculez'));
  });

  test('rejette une pose anatomiquement inversée (tête sous les épaules)', () {
    final tracker = PoseReadinessTracker(framing: PoseFraming.upperBody);
    final upsideDown = buildPose(
      overrides: const {PoseLandmarkIndex.nose: PosePoint(u: 0.50, v: 0.45, visibility: 0.95)},
    );

    final status = tracker.update(upsideDown);
    expect(status.isFrameValid, isFalse);
    expect(status.isReady, isFalse);
  });

  test('réinitialise la stabilité si le squelette téléporte d’une image à l’autre', () {
    final tracker = PoseReadinessTracker(framing: PoseFraming.upperBody, requiredStableFrames: 3);

    tracker.update(buildPose());
    tracker.update(buildPose());
    // Téléportation des épaules de +0.30 en u.
    final jumped = tracker.update(
      buildPose(
        overrides: const {
          PoseLandmarkIndex.leftShoulder: PosePoint(u: 0.70, v: 0.30, visibility: 0.95),
          PoseLandmarkIndex.rightShoulder: PosePoint(u: 0.90, v: 0.30, visibility: 0.95),
        },
      ),
    );

    expect(jumped.isReady, isFalse);
    expect(jumped.stability, closeTo(1 / 3, 1e-6));
  });

  test('accepte une posture de profil (push-ups) en mode any', () {
    final tracker = PoseReadinessTracker(framing: PoseFraming.any, requiredStableFrames: 2);

    expect(tracker.update(pushUpPose(isDown: false)).isFrameValid, isTrue);
    final second = tracker.update(pushUpPose(isDown: false));
    expect(second.isReady, isTrue);
  });
}
