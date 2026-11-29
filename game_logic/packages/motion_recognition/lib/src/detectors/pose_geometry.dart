import 'dart:math' as math;

import '../models/pose_frame.dart';

/// Indices officiels des 33 points du modèle MediaPipe Pose Landmarker.
abstract final class PoseLandmarkIndex {
  static const int nose = 0;
  static const int leftShoulder = 11;
  static const int rightShoulder = 12;
  static const int leftElbow = 13;
  static const int rightElbow = 14;
  static const int leftWrist = 15;
  static const int rightWrist = 16;
  static const int leftHip = 23;
  static const int rightHip = 24;
  static const int leftKnee = 25;
  static const int rightKnee = 26;
  static const int leftAnkle = 27;
  static const int rightAnkle = 28;
}

/// Utilitaires géométriques 2D dans le repère de l'aperçu (tête en haut :
/// `v = 0` en haut, `v = 1` en bas).
abstract final class PoseGeometry {
  /// Distance euclidienne 2D entre deux points normalisés.
  static double distance(PosePoint a, PosePoint b) {
    final du = a.u - b.u;
    final dv = a.v - b.v;
    return math.sqrt(du * du + dv * dv);
  }

  /// Point milieu entre [a] et [b].
  static PosePoint midpoint(PosePoint a, PosePoint b) => PosePoint(
    u: (a.u + b.u) / 2,
    v: (a.v + b.v) / 2,
    z: (a.z + b.z) / 2,
    visibility: _minNullable(a.visibility, b.visibility),
    presence: _minNullable(a.presence, b.presence),
  );

  /// Angle en degrés (de `0` à `180`) formé au sommet [vertex] par les
  /// segments `[vertex, a]` et `[vertex, c]`, ou `null` si un segment est nul.
  static double? angleDegrees(PosePoint a, PosePoint vertex, PosePoint c) {
    final bax = a.u - vertex.u;
    final bay = a.v - vertex.v;
    final bcx = c.u - vertex.u;
    final bcy = c.v - vertex.v;
    final normBA = math.sqrt(bax * bax + bay * bay);
    final normBC = math.sqrt(bcx * bcx + bcy * bcy);
    if (normBA < 1e-6 || normBC < 1e-6) return null;
    final cosAngle = ((bax * bcx + bay * bcy) / (normBA * normBC)).clamp(-1.0, 1.0);
    return math.acos(cosAngle) * 180 / math.pi;
  }

  /// Largeur des épaules (distance 2D), ou `null` si non visibles.
  static double? shoulderWidth(PoseFrame pose, {double minVisibility = 0.4}) {
    final left = pose.point(PoseLandmarkIndex.leftShoulder);
    final right = pose.point(PoseLandmarkIndex.rightShoulder);
    if (left == null ||
        right == null ||
        !left.isVisible(minVisibility: minVisibility) ||
        !right.isVisible(minVisibility: minVisibility)) {
      return null;
    }
    final width = distance(left, right);
    return width < 1e-4 ? null : width;
  }

  /// Hauteur verticale du torse (du milieu des épaules au milieu des hanches),
  /// ou `null` si les épaules ou les hanches ne sont pas visibles.
  static double? torsoHeight(PoseFrame pose, {double minVisibility = 0.4}) {
    final ls = pose.point(PoseLandmarkIndex.leftShoulder);
    final rs = pose.point(PoseLandmarkIndex.rightShoulder);
    final lh = pose.point(PoseLandmarkIndex.leftHip);
    final rh = pose.point(PoseLandmarkIndex.rightHip);
    if (ls == null || rs == null || lh == null || rh == null) return null;
    if (!ls.isVisible(minVisibility: minVisibility) ||
        !rs.isVisible(minVisibility: minVisibility) ||
        !lh.isVisible(minVisibility: minVisibility) ||
        !rh.isVisible(minVisibility: minVisibility)) {
      return null;
    }
    final midShoulder = midpoint(ls, rs);
    final midHip = midpoint(lh, rh);
    final height = (midHip.v - midShoulder.v).abs();
    return height < 1e-4 ? null : height;
  }

  /// Échelle corporelle de référence pour rendre les seuils indépendants de la
  /// distance à la caméra : hauteur du torse si les hanches sont visibles,
  /// sinon largeur des épaules × 1,4.
  static double? referenceScale(PoseFrame pose, {double minVisibility = 0.4}) {
    final torso = torsoHeight(pose, minVisibility: minVisibility);
    if (torso != null) return torso;
    final shoulders = shoulderWidth(pose, minVisibility: minVisibility);
    return shoulders == null ? null : shoulders * 1.4;
  }

  static double? _minNullable(double? a, double? b) {
    if (a == null) return b;
    if (b == null) return a;
    return math.min(a, b);
  }
}
