import 'dart:async';

import 'package:camera_frames/camera_frames.dart';
import 'package:flutter/foundation.dart';
import 'package:motion_recognition/motion_recognition.dart';

import 'lab_metrics.dart';

/// Détecteur neutre utilisé uniquement dans le labo pour observer le squelette
/// et calibrer l'orientation sans déclencher la fin du défi.
class _FreePoseDetector implements MotionDetector {
  @override
  int get targetReps => 0;

  @override
  MotionStep update(PoseFrame pose) => MotionStep(
    completedReps: 0,
    targetReps: 0,
    isCompleted: false,
    debugState: pose.hasPose ? 'squelette suivi (calibration)' : 'aucune personne détectée',
  );

  @override
  void reset() {}
}

/// Définition factice du mode libre (calibration) dans le sélecteur du labo.
final MotionDefinition freeCalibrationMotion = MotionDefinition(
  id: '_free_calibration',
  displayName: 'Squelette libre (calibration)',
  defaultReps: 1,
  basePoints: 0,
  instruction: 'Ajustez rotation et miroir jusqu’à ce que le squelette suive votre corps.',
  detectorFactory: (_) => _FreePoseDetector(),
);

/// L'état du labo mouvements et toutes les actions possibles.
///
/// Branche `camera_frames` sur `motion_recognition` comme le fera le jeu, en
/// ajoutant des contrôles de calibration en direct (rotation dessin, miroir,
/// rotation envoyée au modèle).
class LabController extends ChangeNotifier {
  LabController._(this.camera, this.recognizer, this._selectedMotion);

  /// Ouvre la caméra avant par défaut, crée `MotionRecognizer` et démarre le
  /// premier mouvement.
  static Future<LabController> create() async {
    final camera = RecognitionCamera();
    final recognizer = await MotionRecognizer.create(
      transformConfig: const PoseTransformConfig(lensDirection: CameraLensDirection.front),
    );
    final controller = LabController._(camera, recognizer, recognizer.catalog.motions.first);
    await camera.open(CameraLensDirection.front);
    await controller.restart();
    return controller;
  }

  final RecognitionCamera camera;
  final MotionRecognizer recognizer;
  final LabMetrics metrics = LabMetrics();

  MotionDefinition _selectedMotion;
  int? _targetRepsOverride;
  MotionChallenge? _challenge;
  StreamSubscription<MotionChallengeEvent>? _eventsSubscription;

  MotionChallengeProgress? _lastProgress;
  MotionCompleted? _completed;
  Object? _error;
  bool _isStarting = false;

  // --- État lu par l'interface ---

  /// Tous les mouvements du catalogue, plus le mode libre de calibration.
  List<MotionDefinition> get motions => [...recognizer.catalog.motions, freeCalibrationMotion];

  MotionDefinition get selectedMotion => _selectedMotion;
  bool get isFreeMode => _selectedMotion.id == freeCalibrationMotion.id;
  int get targetReps => _targetRepsOverride ?? _selectedMotion.defaultReps;
  PoseTransformConfig get transformConfig => recognizer.transformConfig;
  int? get sentRotationOverride => recognizer.rotationDegreesOverride;

  MotionChallengeProgress? get lastProgress => _lastProgress;
  PoseFrame? get lastPose => _lastProgress?.pose;
  MotionCompleted? get completed => _completed;
  Object? get error => _error;
  bool get isStarting => _isStarting;

  // --- Actions ---

  Future<void> selectMotion(MotionDefinition motion) {
    _selectedMotion = motion;
    _targetRepsOverride = null;
    return restart();
  }

  Future<void> setTargetReps(int reps) {
    if (reps < 1 || reps > 50) return Future.value();
    _targetRepsOverride = reps;
    return restart();
  }

  Future<void> switchLens() async {
    final next = camera.lensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    recognizer.setTransformConfig(transformConfig.copyWith(lensDirection: next));
    await _guard(() => camera.open(next));
  }

  /// Fait défiler la surcharge de rotation dessin : Auto → 0° → 90° → 180° → 270°.
  void cycleDrawRotation() {
    final next = switch (transformConfig.quarterTurnsOverride) {
      null => 0,
      0 => 1,
      1 => 2,
      2 => 3,
      _ => null,
    };
    recognizer.setTransformConfig(transformConfig.copyWith(quarterTurnsOverride: () => next));
    notifyListeners();
  }

  /// Fait défiler la surcharge de miroir dessin : Auto → Activé → Désactivé.
  void cycleMirror() {
    final next = switch (transformConfig.mirrorOverride) {
      null => true,
      true => false,
      false => null,
    };
    recognizer.setTransformConfig(transformConfig.copyWith(mirrorOverride: () => next));
    notifyListeners();
  }

  /// Fait défiler la rotation envoyée au modèle : Auto → 0° → 90° → 180° → 270°.
  void cycleSentRotation() {
    final next = switch (recognizer.rotationDegreesOverride) {
      null => 0,
      0 => 90,
      90 => 180,
      180 => 270,
      _ => null,
    };
    recognizer.setRotationDegreesOverride(next);
    notifyListeners();
  }

  /// Réinitialise toute la calibration manuelle sur « Auto ».
  void resetCalibration() {
    recognizer.setRotationDegreesOverride(null);
    recognizer.setTransformConfig(
      PoseTransformConfig(lensDirection: camera.lensDirection ?? CameraLensDirection.front),
    );
    notifyListeners();
  }

  /// (Re)démarre le défi courant avec les réglages courants.
  Future<void> restart() => _guard(() async {
    _isStarting = true;
    _resetResults();
    notifyListeners();

    await _detachChallenge();
    final challenge = isFreeMode
        ? await recognizer.startCustomChallenge(
            target: freeCalibrationMotion,
            detector: _FreePoseDetector(),
          )
        : await recognizer.startChallenge(_selectedMotion.id, targetReps: targetReps);

    _challenge = challenge;
    _eventsSubscription = challenge.events.listen(_onEvent, onError: _onError);
    camera.hub.addConsumer(challenge);
    _isStarting = false;
  });

  Future<void> pause() => camera.pause();
  Future<void> resume() => camera.resume();

  @override
  Future<void> dispose() async {
    await _detachChallenge();
    await recognizer.dispose();
    await camera.dispose();
    super.dispose();
  }

  // --- Interne ---

  void _onEvent(MotionChallengeEvent event) {
    switch (event) {
      case MotionChallengeProgress():
        _lastProgress = event;
        metrics.addResult(event.pose.analysisTime);
      case MotionCompleted():
        _completed = event;
    }
    notifyListeners();
  }

  void _onError(Object error) {
    _error = error;
    notifyListeners();
  }

  Future<void> _detachChallenge() async {
    final challenge = _challenge;
    _challenge = null;
    if (challenge != null) camera.hub.removeConsumer(challenge);
    await _eventsSubscription?.cancel();
    _eventsSubscription = null;
    await challenge?.stop();
  }

  void _resetResults() {
    _lastProgress = null;
    _completed = null;
    _error = null;
    metrics.reset();
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      _isStarting = false;
      _onError(error);
    }
    notifyListeners();
  }
}
