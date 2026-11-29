import '../models/pose_frame.dart';
import 'motion_detector.dart';
import 'pose_geometry.dart';

enum _JumpPhase { calibrating, grounded, airborne }

/// Détecteur de **sauts verticaux**.
///
/// Calibre automatiquement la hauteur au repos (médiane du milieu
/// épaules–hanches sur [calibrationFrames] poses pour ignorer une pose
/// aberrante), puis compte chaque saut dont l'élévation dépasse [liftThreshold]
/// fois la hauteur du torse avant le retour au sol sous [landThreshold].
class JumpsDetector implements MotionDetector {
  JumpsDetector({
    this.targetReps = 5,
    this.liftThreshold = 0.20,
    this.landThreshold = 0.08,
    this.calibrationFrames = 3,
    this.minVisibility = 0.4,
    this.minRepIntervalMs = 200,
  }) {
    if (targetReps < 1) {
      throw ArgumentError.value(targetReps, 'targetReps', 'Doit être au moins 1.');
    }
    if (calibrationFrames < 1) {
      throw ArgumentError.value(calibrationFrames, 'calibrationFrames', 'Doit être au moins 1.');
    }
    if (landThreshold >= liftThreshold) {
      throw ArgumentError('landThreshold doit être inférieur à liftThreshold.');
    }
  }

  @override
  final int targetReps;

  /// Élévation verticale minimale (en fraction de la hauteur du torse) pour
  /// déclencher la phase en l'air.
  final double liftThreshold;

  /// Élévation sous laquelle l'atterrissage est validé (hystérésis).
  final double landThreshold;

  /// Nombre de poses initiales utilisées pour établir la ligne de base au sol.
  final int calibrationFrames;

  final double minVisibility;
  final int minRepIntervalMs;

  _JumpPhase _phase = _JumpPhase.calibrating;
  final List<double> _calibrationSamples = [];
  double _baselineV = 0;
  int _completedReps = 0;
  int _lastRepTimestampMs = 0;

  @override
  void reset() {
    _phase = _JumpPhase.calibrating;
    _calibrationSamples.clear();
    _baselineV = 0;
    _completedReps = 0;
    _lastRepTimestampMs = 0;
  }

  @override
  MotionStep update(PoseFrame pose) {
    if (!pose.hasPose) return _step('aucune pose');

    final ls = pose.point(PoseLandmarkIndex.leftShoulder)!;
    final rs = pose.point(PoseLandmarkIndex.rightShoulder)!;
    final lh = pose.point(PoseLandmarkIndex.leftHip)!;
    final rh = pose.point(PoseLandmarkIndex.rightHip)!;

    if (!ls.isVisible(minVisibility: minVisibility) ||
        !rs.isVisible(minVisibility: minVisibility) ||
        !lh.isVisible(minVisibility: minVisibility) ||
        !rh.isVisible(minVisibility: minVisibility)) {
      return _step('torse peu visible');
    }

    final torsoHeight = PoseGeometry.torsoHeight(pose, minVisibility: minVisibility);
    if (torsoHeight == null) return _step('torse trop petit');

    final bodyV = (ls.v + rs.v + lh.v + rh.v) / 4;

    if (_phase == _JumpPhase.calibrating) {
      _calibrationSamples.add(bodyV);
      if (_calibrationSamples.length >= calibrationFrames) {
        final sorted = List.of(_calibrationSamples)..sort();
        _baselineV = sorted[sorted.length ~/ 2];
        _phase = _JumpPhase.grounded;
      }
      return _step('calibration ${_calibrationSamples.length}/$calibrationFrames');
    }

    // Plus la personne saute haut, plus v diminue → élévation positive.
    final lift = (_baselineV - bodyV) / torsoHeight;

    if (_phase == _JumpPhase.grounded) {
      if (lift >= liftThreshold) {
        _phase = _JumpPhase.airborne;
      } else if (lift.abs() < 0.12) {
        // Suivi lent de la ligne de base si le téléphone ou le joueur bouge un peu.
        _baselineV = _baselineV * 0.92 + bodyV * 0.08;
      }
    } else if (_phase == _JumpPhase.airborne && lift <= landThreshold) {
      if (_canCountRep(pose.timestampMs)) {
        _completedReps++;
        _lastRepTimestampMs = pose.timestampMs;
      }
      _phase = _JumpPhase.grounded;
    }

    final phaseLabel = _phase == _JumpPhase.airborne ? 'en l’air' : 'au sol';
    return _step('phase=$phaseLabel élévation=${lift.toStringAsFixed(2)}');
  }

  bool _canCountRep(int timestampMs) =>
      timestampMs <= 0 ||
      _lastRepTimestampMs <= 0 ||
      timestampMs - _lastRepTimestampMs >= minRepIntervalMs;

  MotionStep _step(String debugState) => MotionStep(
    completedReps: _completedReps,
    targetReps: targetReps,
    isCompleted: _completedReps >= targetReps,
    debugState: debugState,
  );
}
