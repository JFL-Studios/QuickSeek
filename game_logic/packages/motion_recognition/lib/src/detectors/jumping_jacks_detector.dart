import 'dart:math' as math;

import '../models/pose_frame.dart';
import 'motion_detector.dart';
import 'pose_geometry.dart';

enum _JumpingJackPhase { closed, open }

/// Détecteur de **jumping jacks** (bras levés + jambes écartées ↔ bras le long
/// du corps + jambes rapprochées).
///
/// Une répétition est comptée au retour en position fermée après une position
/// ouverte complète. Les écarts sont normalisés par la largeur des épaules pour
/// rester valables quelle que soit la distance à la caméra.
class JumpingJacksDetector implements MotionDetector {
  JumpingJacksDetector({
    this.targetReps = 5,
    this.openLegSpreadRatio = 1.25,
    this.closedLegSpreadRatio = 1.05,
    this.minVisibility = 0.4,
    this.minRepIntervalMs = 200,
  }) {
    if (targetReps < 1) {
      throw ArgumentError.value(targetReps, 'targetReps', 'Doit être au moins 1.');
    }
    if (closedLegSpreadRatio >= openLegSpreadRatio) {
      throw ArgumentError('closedLegSpreadRatio doit être inférieur à openLegSpreadRatio.');
    }
  }

  @override
  final int targetReps;

  /// Ratio `écart jambes / largeur épaules` à partir duquel les jambes sont
  /// considérées écartées.
  final double openLegSpreadRatio;

  /// Ratio sous lequel les jambes sont considérées rapprochées (hystérésis).
  final double closedLegSpreadRatio;

  final double minVisibility;
  final int minRepIntervalMs;

  _JumpingJackPhase _phase = _JumpingJackPhase.closed;
  int _completedReps = 0;
  int _lastRepTimestampMs = 0;

  @override
  void reset() {
    _phase = _JumpingJackPhase.closed;
    _completedReps = 0;
    _lastRepTimestampMs = 0;
  }

  @override
  MotionStep update(PoseFrame pose) {
    if (!pose.hasPose) return _step('aucune pose');

    final ls = pose.point(PoseLandmarkIndex.leftShoulder)!;
    final rs = pose.point(PoseLandmarkIndex.rightShoulder)!;
    final lw = pose.point(PoseLandmarkIndex.leftWrist)!;
    final rw = pose.point(PoseLandmarkIndex.rightWrist)!;

    if (!ls.isVisible(minVisibility: minVisibility) ||
        !rs.isVisible(minVisibility: minVisibility) ||
        !lw.isVisible(minVisibility: minVisibility) ||
        !rw.isVisible(minVisibility: minVisibility)) {
      return _step('bras ou épaules peu visibles');
    }

    final shoulderWidth = PoseGeometry.shoulderWidth(pose, minVisibility: minVisibility);
    final torsoHeight = PoseGeometry.referenceScale(pose, minVisibility: minVisibility);
    if (shoulderWidth == null || torsoHeight == null) {
      return _step('échelle corporelle indisponible');
    }

    final legSpread = _legSpreadRatio(pose, shoulderWidth);
    if (legSpread == null) {
      return _step('reculer : jambes hors cadre');
    }

    final midShoulderV = (ls.v + rs.v) / 2;
    final armsUp = lw.v < ls.v && rw.v < rs.v;
    final armsDown =
        lw.v > midShoulderV + 0.40 * torsoHeight && rw.v > midShoulderV + 0.40 * torsoHeight;
    final legsOpen = legSpread >= openLegSpreadRatio;
    final legsClosed = legSpread <= closedLegSpreadRatio;

    if (_phase == _JumpingJackPhase.closed && armsUp && legsOpen) {
      _phase = _JumpingJackPhase.open;
    } else if (_phase == _JumpingJackPhase.open && armsDown && legsClosed) {
      if (_canCountRep(pose.timestampMs)) {
        _completedReps++;
        _lastRepTimestampMs = pose.timestampMs;
      }
      _phase = _JumpingJackPhase.closed;
    }

    final phaseLabel = _phase == _JumpingJackPhase.open ? 'ouvert' : 'fermé';
    return _step('phase=$phaseLabel écart=${legSpread.toStringAsFixed(2)}');
  }

  double? _legSpreadRatio(PoseFrame pose, double shoulderWidth) {
    final la = pose.point(PoseLandmarkIndex.leftAnkle)!;
    final ra = pose.point(PoseLandmarkIndex.rightAnkle)!;
    final denom = math.max(shoulderWidth, 0.05);
    if (la.isVisible(minVisibility: minVisibility) && ra.isVisible(minVisibility: minVisibility)) {
      return (la.u - ra.u).abs() / denom;
    }
    // Repli sur les genoux si les chevilles sortent légèrement du bas du cadre.
    final lk = pose.point(PoseLandmarkIndex.leftKnee)!;
    final rk = pose.point(PoseLandmarkIndex.rightKnee)!;
    if (lk.isVisible(minVisibility: minVisibility) && rk.isVisible(minVisibility: minVisibility)) {
      return ((lk.u - rk.u).abs() / denom) * 1.15;
    }
    return null;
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
