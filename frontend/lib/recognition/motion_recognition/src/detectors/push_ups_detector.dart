import '../models/pose_frame.dart';
import 'motion_detector.dart';
import 'pose_geometry.dart';

enum _PushUpPhase { waitingUp, up, down }

/// Détecteur de **push-ups (pompes)** basé sur l'angle des coudes.
///
/// Fonctionne de profil (un seul bras visible) comme de face/3-4 (moyenne des
/// deux bras). Exige d'abord une position bras tendus (`>= upAngleDegrees`),
/// puis une flexion (`<= downAngleDegrees`), puis le retour bras tendus pour
/// valider une répétition.
class PushUpsDetector implements MotionDetector {
  PushUpsDetector({
    this.targetReps = 5,
    this.downAngleDegrees = 100,
    this.upAngleDegrees = 145,
    this.minVisibility = 0.4,
    this.minRepIntervalMs = 300,
  }) {
    if (targetReps < 1) {
      throw ArgumentError.value(targetReps, 'targetReps', 'Doit être au moins 1.');
    }
    if (downAngleDegrees >= upAngleDegrees) {
      throw ArgumentError('downAngleDegrees doit être inférieur à upAngleDegrees.');
    }
  }

  @override
  final int targetReps;

  /// Angle du coude (en degrés) sous lequel la position basse est atteinte.
  final double downAngleDegrees;

  /// Angle du coude (en degrés) au-dessus duquel les bras sont tendus.
  final double upAngleDegrees;

  final double minVisibility;
  final int minRepIntervalMs;

  _PushUpPhase _phase = _PushUpPhase.waitingUp;
  int _completedReps = 0;
  int _lastRepTimestampMs = 0;

  @override
  void reset() {
    _phase = _PushUpPhase.waitingUp;
    _completedReps = 0;
    _lastRepTimestampMs = 0;
  }

  @override
  MotionStep update(PoseFrame pose) {
    if (!pose.hasPose) return _step('aucune pose');

    final leftAngle = _armAngle(
      pose,
      PoseLandmarkIndex.leftShoulder,
      PoseLandmarkIndex.leftElbow,
      PoseLandmarkIndex.leftWrist,
    );
    final rightAngle = _armAngle(
      pose,
      PoseLandmarkIndex.rightShoulder,
      PoseLandmarkIndex.rightElbow,
      PoseLandmarkIndex.rightWrist,
    );

    final double? elbowAngle = switch ((leftAngle, rightAngle)) {
      (final l?, final r?) => (l + r) / 2,
      (final l?, null) => l,
      (null, final r?) => r,
      (null, null) => null,
    };

    if (elbowAngle == null) {
      return _step('bras hors cadre ou mains trop hautes');
    }

    switch (_phase) {
      case _PushUpPhase.waitingUp:
        if (elbowAngle >= upAngleDegrees) {
          _phase = _PushUpPhase.up;
        }
      case _PushUpPhase.up:
        if (elbowAngle <= downAngleDegrees) {
          _phase = _PushUpPhase.down;
        }
      case _PushUpPhase.down:
        if (elbowAngle >= upAngleDegrees) {
          if (_canCountRep(pose.timestampMs)) {
            _completedReps++;
            _lastRepTimestampMs = pose.timestampMs;
          }
          _phase = _PushUpPhase.up;
        }
    }

    final phaseLabel = switch (_phase) {
      _PushUpPhase.waitingUp => 'attente bras tendus',
      _PushUpPhase.up => 'haut',
      _PushUpPhase.down => 'bas',
    };
    return _step('phase=$phaseLabel coude=${elbowAngle.round()}°');
  }

  double? _armAngle(PoseFrame pose, int shoulderIdx, int elbowIdx, int wristIdx) {
    final shoulder = pose.point(shoulderIdx)!;
    final elbow = pose.point(elbowIdx)!;
    final wrist = pose.point(wristIdx)!;
    if (!shoulder.isVisible(minVisibility: minVisibility) ||
        !elbow.isVisible(minVisibility: minVisibility) ||
        !wrist.isVisible(minVisibility: minVisibility)) {
      return null;
    }
    // En pompe, les mains sont au sol donc sous les épaules dans l'image :
    // évite les faux positifs en levant les bras au-dessus de la tête.
    if (wrist.v < shoulder.v - 0.08) return null;
    return PoseGeometry.angleDegrees(shoulder, elbow, wrist);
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
