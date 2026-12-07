import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';

import '../catalog/motion_definition.dart';
import '../detectors/motion_detector.dart';
import '../detectors/pose_quality.dart';
import '../models/pose_frame.dart';
import '../models/pose_model.dart';
import '../models/pose_transform.dart';
import 'motion_challenge_event.dart';

/// Un défi de mouvement en cours : recevoir les images, extraire la pose,
/// convertir ses coordonnées dans le repère de l'aperçu, vérifier que le
/// joueur est bien cadré (proportions réalistes et stabilité) puis compter les
/// répétitions via le [MotionDetector].
///
/// À inscrire auprès du `FrameHub` (`camera.hub.addConsumer(challenge)`) puis à
/// écouter via [events]. Créé par `MotionRecognizer.startChallenge`.
///
/// Le défi se termine de lui-même après [MotionCompleted] ou sur appel à
/// [stop] : [events] est alors fermé et les images suivantes sont ignorées.
class MotionChallenge implements FrameConsumer {
  /// Délai de préparation minimal avant de commencer à compter les répétitions.
  static const Duration defaultWarmupDuration = Duration(milliseconds: 600);

  MotionChallenge({
    required this.target,
    required PoseModel model,
    required MotionDetector detector,
    this.transformConfig = const PoseTransformConfig(),
    this.warmupDuration = defaultWarmupDuration,
    this.requireStablePose = true,
    PoseReadinessTracker? readinessTracker,
    Duration Function()? elapsed,
  }) : _model = model,
       _detector = detector,
       _readiness = readinessTracker ?? PoseReadinessTracker(framing: target.framing),
       _elapsed = elapsed ?? _stopwatchSource() {
    if (warmupDuration.isNegative) {
      throw ArgumentError.value(warmupDuration, 'warmupDuration', 'Doit être positif ou nul.');
    }
    _startedAt = _elapsed();
    _modelSubscription = model.results.listen(_onRawPose, onError: _events.addError);
  }

  /// Le mouvement recherché.
  final MotionDefinition target;

  /// Durée initiale minimale pendant laquelle aucune répétition n'est comptée.
  final Duration warmupDuration;

  /// Si `true` (défaut), attend aussi que le joueur soit détecté avec des
  /// proportions réalistes et stables avant de compter des répétitions.
  final bool requireStablePose;

  final PoseModel _model;
  final MotionDetector _detector;
  final PoseReadinessTracker _readiness;
  final Duration Function() _elapsed;
  late final Duration _startedAt;
  Duration? _activeStartedAt;
  late final StreamSubscription<RawPoseResult> _modelSubscription;

  // Un seul abonné ; les événements sont mis en tampon tant qu'il n'écoute pas
  // pour qu'un MotionCompleted ne puisse pas être perdu.
  final StreamController<MotionChallengeEvent> _events = StreamController();
  bool _isActive = true;

  /// Configuration de transformation courante (modifiable à chaud pour la
  /// calibration en direct dans le labo).
  PoseTransformConfig transformConfig;

  /// Les événements du défi. Un seul abonné.
  Stream<MotionChallengeEvent> get events => _events.stream;

  /// `false` une fois le défi réussi ou arrêté.
  bool get isActive => _isActive;

  @override
  void addFrame(CameraFrame frame) {
    if (_isActive) _model.analyze(frame);
  }

  /// Arrête le défi sans validation. Sans effet s'il est déjà terminé.
  Future<void> stop() => _finish();

  void _onRawPose(RawPoseResult raw) {
    if (!_isActive) return;

    final transform = transformConfig.resolve(
      frameRotationDegrees: raw.frameRotationDegrees,
      frameIsMirrored: raw.frameIsMirrored,
    );
    final pose = PoseFrame.fromRaw(raw, transform);
    final quality = _readiness.update(pose);
    final now = _elapsed();
    final sinceStart = now - _startedAt;
    final waitingWarmup = sinceStart < warmupDuration;
    final waitingPose = requireStablePose && !quality.isReady;

    if (waitingWarmup || waitingPose) {
      final hint = waitingPose
          ? quality.hint
          : 'préparation (${((warmupDuration - sinceStart).inMilliseconds / 1000).toStringAsFixed(1)}s)…';
      final warmupStep = MotionStep(
        completedReps: 0,
        targetReps: _detector.targetReps,
        isCompleted: false,
        isWarmingUp: true,
        debugState: hint,
      );
      _events.add(
        MotionChallengeProgress(target, step: warmupStep, pose: pose, poseQuality: quality),
      );
      return;
    }

    final activeStart = _activeStartedAt ??= requireStablePose ? now : _startedAt + warmupDuration;
    final step = _detector.update(pose);

    _events.add(MotionChallengeProgress(target, step: step, pose: pose, poseQuality: quality));

    if (step.isCompleted) {
      _events.add(
        MotionCompleted(target, completedReps: step.completedReps, elapsed: now - activeStart),
      );
      unawaited(_finish());
    }
  }

  Future<void> _finish() async {
    if (!_isActive) return;
    _isActive = false;
    await _modelSubscription.cancel();
    // Pas de await : la fermeture attend que le flux soit consommé.
    unawaited(_events.close());
  }

  static Duration Function() _stopwatchSource() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }
}
