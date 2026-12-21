import '../models/pose_frame.dart';
import 'motion_detector.dart';
import 'pose_geometry.dart';

enum _SixSevenPhase { neutral, leftUp, rightUp }

/// Détecteur du **geste « 6-7 »** : mouvement de balancier alterné des bras
/// gauche et droit vers le haut et le bas (poignet gauche haut / droit bas ↔
/// poignet droit haut / gauche bas).
///
/// Chaque alternance complète d'un côté vers l'autre compte pour une répétition.
/// L'écart vertical entre les poignets est normalisé par la taille du torse
/// (ou la largeur des épaules si les hanches sont hors cadre).
class SixSevenDetector implements MotionDetector {
  SixSevenDetector({
    this.targetReps = 6,
    this.heightDiffRatio = 0.18,
    this.minVisibility = 0.4,
    this.minRepIntervalMs = 120,
  }) {
    if (targetReps < 1) {
      throw ArgumentError.value(targetReps, 'targetReps', 'Doit être au moins 1.');
    }
    if (heightDiffRatio <= 0) {
      throw ArgumentError.value(heightDiffRatio, 'heightDiffRatio', 'Doit être positif.');
    }
  }

  @override
  final int targetReps;

  /// Écart vertical minimal entre les deux poignets (en fraction de l'échelle
  /// du torse) pour valider un côté haut.
  final double heightDiffRatio;

  final double minVisibility;
  final int minRepIntervalMs;

  _SixSevenPhase _phase = _SixSevenPhase.neutral;
  int _completedReps = 0;
  int _lastRepTimestampMs = 0;

  @override
  void reset() {
    _phase = _SixSevenPhase.neutral;
    _completedReps = 0;
    _lastRepTimestampMs = 0;
  }

  @override
  MotionStep update(PoseFrame pose) {
    if (!pose.hasPose) return _step('aucune pose');

    final lw = pose.point(PoseLandmarkIndex.leftWrist)!;
    final rw = pose.point(PoseLandmarkIndex.rightWrist)!;
    if (!lw.isVisible(minVisibility: minVisibility) ||
        !rw.isVisible(minVisibility: minVisibility)) {
      return _step('poignets peu visibles');
    }

    final scale = PoseGeometry.referenceScale(pose, minVisibility: minVisibility);
    if (scale == null) return _step('épaules peu visibles');

    // Positif quand le poignet gauche est plus haut que le droit (v plus petit).
    final delta = (rw.v - lw.v) / scale;

    if (delta >= heightDiffRatio) {
      if (_phase == _SixSevenPhase.rightUp && _canCountRep(pose.timestampMs)) {
        _completedReps++;
        _lastRepTimestampMs = pose.timestampMs;
      }
      _phase = _SixSevenPhase.leftUp;
    } else if (delta <= -heightDiffRatio) {
      if (_phase == _SixSevenPhase.leftUp && _canCountRep(pose.timestampMs)) {
        _completedReps++;
        _lastRepTimestampMs = pose.timestampMs;
      }
      _phase = _SixSevenPhase.rightUp;
    }

    final phaseLabel = switch (_phase) {
      _SixSevenPhase.neutral => 'neutre',
      _SixSevenPhase.leftUp => 'gauche haut',
      _SixSevenPhase.rightUp => 'droit haut',
    };
    final sign = delta >= 0 ? '+' : '';
    return _step('phase=$phaseLabel écart=$sign${delta.toStringAsFixed(2)}');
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
