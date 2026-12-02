import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/fake_pose_model.dart';
import '../../support/test_poses.dart';

void main() {
  test('reçoit les images via FrameHub.publish et émet progrès puis MotionCompleted', () async {
    var now = Duration.zero;
    final model = FakePoseModel();
    final target = MotionCatalog.defaults().byId(DefaultMotionIds.sixSeven);
    final challenge = MotionChallenge(
      target: target,
      model: model,
      detector: SixSevenDetector(targetReps: 2),
      transformConfig: const PoseTransformConfig(quarterTurnsOverride: 0, mirrorOverride: false),
      warmupDuration: Duration.zero,
      requireStablePose: false,
      elapsed: () => now,
    );

    final hub = FrameHub()..addConsumer(challenge);
    hub.publish(testCameraFrame(timestampMs: 10));
    expect(model.analyzedFrames, hasLength(1));

    final events = <MotionChallengeEvent>[];
    final done = challenge.events.listen(events.add).asFuture<void>();

    model.emitFrame(sixSevenPose(leftUp: true, timestampMs: 100));
    now = const Duration(seconds: 1);
    model.emitFrame(sixSevenPose(leftUp: false, timestampMs: 400));
    now = const Duration(milliseconds: 2400);
    model.emitFrame(sixSevenPose(leftUp: true, timestampMs: 800));

    await done;

    expect(challenge.isActive, isFalse);
    expect(events.whereType<MotionChallengeProgress>(), hasLength(3));
    final completed = events.last as MotionCompleted;
    expect(completed.target.id, DefaultMotionIds.sixSeven);
    expect(completed.completedReps, 2);
    expect(completed.basePoints, target.basePoints);
    expect(completed.elapsed, const Duration(milliseconds: 2400));

    // Une fois terminé, les nouvelles images sont ignorées.
    hub.publish(testCameraFrame(timestampMs: 20));
    expect(model.analyzedFrames, hasLength(1));

    await model.dispose();
  });

  test('propage les erreurs du modèle sur events sans les avaler', () async {
    final model = FakePoseModel();
    final challenge = MotionChallenge(
      target: MotionCatalog.defaults().byId(DefaultMotionIds.jumps),
      model: model,
      detector: JumpsDetector(targetReps: 1),
    );

    final errorFuture = expectLater(challenge.events, emitsError(isA<StateError>()));
    model.emitError(StateError('panne MediaPipe'));
    await errorFuture;

    await challenge.stop();
    await model.dispose();
  });

  test('stop ferme le flux et ignore les images suivantes', () async {
    final model = FakePoseModel();
    final challenge = MotionChallenge(
      target: MotionCatalog.defaults().byId(DefaultMotionIds.jumps),
      model: model,
      detector: JumpsDetector(targetReps: 1),
    );

    await challenge.stop();
    expect(challenge.isActive, isFalse);

    challenge.addFrame(testCameraFrame(timestampMs: 1));
    expect(model.analyzedFrames, isEmpty);

    await model.dispose();
  });

  test('ne compte aucune répétition pendant warmupDuration puis valide après', () async {
    var now = Duration.zero;
    final model = FakePoseModel();
    final target = MotionCatalog.defaults().byId(DefaultMotionIds.sixSeven);
    final challenge = MotionChallenge(
      target: target,
      model: model,
      detector: SixSevenDetector(targetReps: 1),
      transformConfig: const PoseTransformConfig(quarterTurnsOverride: 0, mirrorOverride: false),
      warmupDuration: const Duration(seconds: 1),
      requireStablePose: false,
      elapsed: () => now,
    );

    final events = <MotionChallengeEvent>[];
    final done = challenge.events.listen(events.add).asFuture<void>();

    // Pendant la préparation (0..900 ms), même un geste complet ne compte pas.
    now = const Duration(milliseconds: 200);
    model.emitFrame(sixSevenPose(leftUp: true, timestampMs: 200));
    now = const Duration(milliseconds: 600);
    model.emitFrame(sixSevenPose(leftUp: false, timestampMs: 600));
    await Future<void>.delayed(Duration.zero);

    expect(challenge.isActive, isTrue);
    expect(events.whereType<MotionCompleted>(), isEmpty);
    expect((events.last as MotionChallengeProgress).isWarmingUp, isTrue);
    expect((events.last as MotionChallengeProgress).completedReps, 0);

    // Une fois la préparation terminée (>= 1000 ms), le mouvement compte.
    now = const Duration(milliseconds: 1100);
    model.emitFrame(sixSevenPose(leftUp: true, timestampMs: 1100));
    now = const Duration(milliseconds: 1500);
    model.emitFrame(sixSevenPose(leftUp: false, timestampMs: 1500));

    await done;

    final completed = events.last as MotionCompleted;
    expect(completed.completedReps, 1);
    expect(completed.elapsed, const Duration(milliseconds: 500));

    await model.dispose();
  });

  test(
    'attend une pose réaliste et stable avant de compter quand requireStablePose=true',
    () async {
      final model = FakePoseModel();
      final target = MotionCatalog.defaults().byId(DefaultMotionIds.sixSeven);
      final challenge = MotionChallenge(
        target: target,
        model: model,
        detector: SixSevenDetector(targetReps: 1),
        transformConfig: const PoseTransformConfig(quarterTurnsOverride: 0, mirrorOverride: false),
        warmupDuration: Duration.zero,
        requireStablePose: true,
        readinessTracker: PoseReadinessTracker(
          framing: PoseFraming.upperBody,
          requiredStableFrames: 2,
        ),
      );

      final events = <MotionChallengeEvent>[];
      final done = challenge.events.listen(events.add).asFuture<void>();

      // 1re image valide : pas encore stable (1/2) → ne compte pas encore.
      model.emitFrame(sixSevenPose(leftUp: true, timestampMs: 100));
      await Future<void>.delayed(Duration.zero);
      expect((events.last as MotionChallengeProgress).isPoseReady, isFalse);

      // 2e image valide : stable (2/2) → « Tu es bien détecté ! » et le détecteur démarre.
      model.emitFrame(sixSevenPose(leftUp: true, timestampMs: 250));
      await Future<void>.delayed(Duration.zero);
      final readyProgress = events.last as MotionChallengeProgress;
      expect(readyProgress.isPoseReady, isTrue);
      expect(readyProgress.poseQuality?.hint, 'Tu es bien détecté !');

      // Alternance suivante → valide le défi.
      model.emitFrame(sixSevenPose(leftUp: false, timestampMs: 500));
      await done;

      expect(events.last, isA<MotionCompleted>());
      await model.dispose();
    },
  );
}
