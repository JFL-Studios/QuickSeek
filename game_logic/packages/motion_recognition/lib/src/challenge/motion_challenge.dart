import 'dart:async';

import 'package:camera_frames/camera_frames.dart';

import '../catalog/motion_definition.dart';
import '../detectors/motion_detector.dart';
import '../models/pose_frame.dart';
import '../models/pose_model.dart';
import '../models/pose_transform.dart';
import 'motion_challenge_event.dart';

/// Un défi de mouvement en cours : recevoir les images, extraire la pose,
/// convertir ses coordonnées dans le repère de l'aperçu et compter les
/// répétitions via le [MotionDetector].
///
/// À inscrire auprès du `FrameHub` (`camera.hub.addConsumer(challenge)`) puis à
/// écouter via [events]. Créé par `MotionRecognizer.startChallenge`.
///
/// Le défi se termine de lui-même après [MotionCompleted] ou sur appel à
/// [stop] : [events] est alors fermé et les images suivantes sont ignorées.
class MotionChallenge implements FrameConsumer {
  /// Délai de préparation par défaut avant de commencer à compter les
  /// répétitions : laisse le temps au joueur de se placer et au squelette de
  /// se stabiliser, sans accorder de points gratuits.
  static const Duration defaultWarmupDuration = Duration(seconds: 1);

  MotionChallenge({
    required this.target,
    required PoseModel model,
    required this._detector,
    this.transformConfig = const PoseTransformConfig(),
    this.warmupDuration = defaultWarmupDuration,
    Duration Function()? elapsed,
  }) : _model = model,
       _elapsed = elapsed ?? _stopwatchSource() {
    if (warmupDuration.isNegative) {
      throw ArgumentError.value(warmupDuration, 'warmupDuration', 'Doit être positif ou nul.');
    }
    _startedAt = _elapsed();
    _modelSubscription = model.results.listen(_onRawPose, onError: _events.addError);
  }

  /// Le mouvement recherché.
  final MotionDefinition target;

  /// Durée initiale pendant laquelle le squelette est affiché mais aucune
  /// répétition n'est comptée.
  final Duration warmupDuration;

  final PoseModel _model;
  final MotionDetector _detector;
  final Duration Function() _elapsed;
  late final Duration _startedAt;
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
    final now = _elapsed();
    final sinceStart = now - _startedAt;
    if (sinceStart < warmupDuration) {
      final remaining = warmupDuration - sinceStart;
      final remainingSeconds = (remaining.inMilliseconds / 1000).toStringAsFixed(1);
      final warmupStep = MotionStep(
        completedReps: 0,
        targetReps: _detector.targetReps,
        isCompleted: false,
        isWarmingUp: true,
        debugState: 'préparation (${remainingSeconds}s)…',
      );
      _events.add(MotionChallengeProgress(target, step: warmupStep, pose: pose));
      return;
    }

    final step = _detector.update(pose);

    _events.add(MotionChallengeProgress(target, step: step, pose: pose));

    if (step.isCompleted) {
      _events.add(
        MotionCompleted(
          target,
          completedReps: step.completedReps,
          elapsed: now - (_startedAt + warmupDuration),
        ),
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
