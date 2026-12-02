import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

void main() {
  test('valide les paramètres obligatoires à la construction', () {
    expect(
      () => MotionDefinition(
        id: '',
        displayName: 'Test',
        defaultReps: 1,
        basePoints: 10,
        detectorFactory: (reps) => SixSevenDetector(targetReps: reps),
      ),
      throwsArgumentError,
    );
    expect(
      () => MotionDefinition(
        id: 'test',
        displayName: 'Test',
        defaultReps: 0,
        basePoints: 10,
        detectorFactory: (reps) => SixSevenDetector(targetReps: reps),
      ),
      throwsArgumentError,
    );
    expect(
      () => MotionDefinition(
        id: 'test',
        displayName: 'Test',
        defaultReps: 1,
        basePoints: -5,
        detectorFactory: (reps) => SixSevenDetector(targetReps: reps),
      ),
      throwsArgumentError,
    );
  });

  test('createDetector applique targetReps ou defaultReps', () {
    final def = MotionDefinition(
      id: 'demo',
      displayName: 'Démo',
      defaultReps: 4,
      basePoints: 50,
      detectorFactory: (reps) => SixSevenDetector(targetReps: reps),
    );

    expect(def.createDetector().targetReps, 4);
    expect(def.createDetector(targetReps: 8).targetReps, 8);
    expect(() => def.createDetector(targetReps: 0), throwsArgumentError);
  });
}
