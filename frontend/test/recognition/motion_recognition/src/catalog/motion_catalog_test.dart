import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

void main() {
  test('le catalogue par défaut contient les 4 mouvements attendus', () {
    final catalog = MotionCatalog.defaults();

    expect(catalog.motions.map((m) => m.id), [
      DefaultMotionIds.jumpingJacks,
      DefaultMotionIds.jumps,
      DefaultMotionIds.pushUps,
      DefaultMotionIds.sixSeven,
    ]);
    for (final motion in catalog.motions) {
      expect(motion.basePoints, greaterThan(0));
      expect(motion.createDetector().targetReps, motion.defaultReps);
    }
  });

  test('withAdded permet d’ajouter facilement un nouveau mouvement', () {
    final extended = MotionCatalog.defaults().withAdded([
      MotionDefinition(
        id: 'custom_squats',
        displayName: 'Squats',
        defaultReps: 5,
        basePoints: 120,
        detectorFactory: (reps) => JumpsDetector(targetReps: reps),
      ),
    ]);

    expect(extended.motions, hasLength(5));
    expect(extended.byId('custom_squats').basePoints, 120);
  });

  test('refuse les identifiants en double et les identifiants inconnus', () {
    final first = MotionCatalog.defaults().byId(DefaultMotionIds.jumps);

    expect(() => MotionCatalog([first, first]), throwsArgumentError);
    expect(() => MotionCatalog.defaults().byId('inconnu'), throwsArgumentError);
  });
}
