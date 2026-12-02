import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../support/fake_pose_model.dart';
import '../support/test_poses.dart';

void main() {
  late FakePoseModelFactory factory;
  late MotionRecognizer recognizer;

  setUp(() async {
    factory = FakePoseModelFactory();
    recognizer = await MotionRecognizer.create(
      modelFactory: factory.call,
      transformConfig: const PoseTransformConfig(quarterTurnsOverride: 0, mirrorOverride: false),
      warmupDuration: Duration.zero,
      requireStablePose: false,
    );
  });

  tearDown(() => recognizer.dispose());

  test('charge le modèle une seule fois et le réutilise entre les défis', () async {
    final first = await recognizer.startChallenge(DefaultMotionIds.jumps);
    final second = await recognizer.startChallenge(DefaultMotionIds.pushUps);

    expect(factory.created, hasLength(1));
    expect(first.isActive, isFalse);
    expect(second.isActive, isTrue);
    expect(recognizer.currentChallenge, same(second));
  });

  test('prepare charge le modèle sans démarrer de défi', () async {
    await recognizer.prepare();
    expect(factory.created, hasLength(1));
    expect(recognizer.currentChallenge, isNull);

    await recognizer.startChallenge(DefaultMotionIds.jumpingJacks);
    expect(factory.created, hasLength(1));
  });

  test('targetReps remplace le nombre de répétitions pour ce défi seulement', () async {
    final challenge = await recognizer.startChallenge(DefaultMotionIds.sixSeven, targetReps: 1);
    final completed = challenge.events.firstWhere((e) => e is MotionCompleted);

    factory.last.emitFrame(sixSevenPose(leftUp: true, timestampMs: 100));
    factory.last.emitFrame(sixSevenPose(leftUp: false, timestampMs: 400));

    final event = await completed as MotionCompleted;
    expect(event.completedReps, 1);
    expect(recognizer.catalog.byId(DefaultMotionIds.sixSeven).defaultReps, 6);
  });

  test('les réglages de calibration s’appliquent à chaud au modèle et au défi', () async {
    recognizer.setRotationDegreesOverride(0);
    final challenge = await recognizer.startChallenge(DefaultMotionIds.sixSeven);

    expect(factory.last.rotationDegreesOverride, 0);

    const updated = PoseTransformConfig(quarterTurnsOverride: 3, mirrorOverride: true);
    recognizer.setTransformConfig(updated);
    expect(challenge.transformConfig, updated);
  });

  test('stopChallenge arrête le défi en gardant le modèle chargé', () async {
    final challenge = await recognizer.startChallenge(DefaultMotionIds.jumps);
    await recognizer.stopChallenge();

    expect(challenge.isActive, isFalse);
    expect(recognizer.currentChallenge, isNull);
    expect(factory.last.isDisposed, isFalse);
  });

  test('dispose arrête le défi, libère le modèle et refuse la suite', () async {
    final challenge = await recognizer.startChallenge(DefaultMotionIds.jumps);
    await recognizer.dispose();

    expect(challenge.isActive, isFalse);
    expect(factory.last.isDisposed, isTrue);
    expect(() => recognizer.startChallenge(DefaultMotionIds.jumps), throwsStateError);
  });

  test('les appels rapprochés sont sérialisés et ne créent qu’un modèle', () async {
    await Future.wait([
      recognizer.startChallenge(DefaultMotionIds.jumps),
      recognizer.startChallenge(DefaultMotionIds.sixSeven),
    ]);

    expect(factory.created, hasLength(1));
    expect(recognizer.currentChallenge?.target.id, DefaultMotionIds.sixSeven);
  });
}
