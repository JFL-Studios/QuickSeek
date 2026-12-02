import 'package:quickseek/recognition/camera_frames/camera_frames.dart';

/// Transformation 2D unique entre les coordonnées normalisées renvoyées par
/// MediaPipe et le repère de l'aperçu (tête en haut, pieds en bas, dans [0, 1]).
///
/// Applique d'abord [quarterTurns] quarts de tour horaires (0, 1, 2 ou 3), puis
/// un miroir horizontal si [mirrorHorizontally] est vrai.
///
/// Cas validé sur Pixel 9 Pro (caméra avant, `rotationDegrees = 0` envoyé au
/// modèle) : `quarterTurns = 3` (270°) + `mirrorHorizontally = true`, ce qui
/// donne `(1 - y, 1 - x)`.
final class PoseTransform {
  const PoseTransform({int quarterTurns = 0, this.mirrorHorizontally = false})
    : quarterTurns = ((quarterTurns % 4) + 4) % 4;

  /// Crée une transformation à partir d'une rotation horaire en degrés
  /// (multiple de 90).
  factory PoseTransform.fromDegrees({
    required int rotationDegrees,
    bool mirrorHorizontally = false,
  }) {
    if (rotationDegrees % 90 != 0) {
      throw ArgumentError.value(rotationDegrees, 'rotationDegrees', 'Doit être un multiple de 90.');
    }
    return PoseTransform(
      quarterTurns: rotationDegrees ~/ 90,
      mirrorHorizontally: mirrorHorizontally,
    );
  }

  /// Nombre de quarts de tour horaires (0, 1, 2 ou 3).
  final int quarterTurns;

  /// Si vrai, inverse gauche et droite après la rotation.
  final bool mirrorHorizontally;

  /// Rotation équivalente en degrés horaires (0, 90, 180 ou 270).
  int get rotationDegrees => quarterTurns * 90;

  /// Transforme un point normalisé `(x, y)` vers le repère aperçu `(u, v)`.
  (double u, double v) apply(double x, double y) {
    final (u, v) = switch (quarterTurns) {
      1 => (1 - y, x),
      2 => (1 - x, 1 - y),
      3 => (y, 1 - x),
      _ => (x, y),
    };
    return (mirrorHorizontally ? 1 - u : u, v);
  }

  /// Calcule la transformation à appliquer pour une image issue de
  /// `camera_frames` selon la caméra utilisée ([lensDirection]).
  ///
  /// Règle de miroir proposée : `(lensDirection == front) XOR frameIsMirrored`.
  /// Sur Android caméra avant, l'aperçu `CameraPreview` est inversé mais le
  /// flux ne l'est pas (`frameIsMirrored == false`) → miroir requis (`true`).
  /// Sur iOS caméra avant, les deux sont inversés (`frameIsMirrored == true`)
  /// → aucun miroir supplémentaire (`false`, à valider sur iPhone).
  ///
  /// Si [applyFrameRotation] est `true`, applique [frameRotationDegrees] ; si
  /// MediaPipe renvoie déjà des coordonnées tournées sur l'appareil, passez
  /// `false` (ou utilisez [PoseTransformConfig] pour la calibration en direct).
  static PoseTransform forFrame({
    required int frameRotationDegrees,
    required bool frameIsMirrored,
    required CameraLensDirection lensDirection,
    bool applyFrameRotation = true,
  }) {
    final isFront = lensDirection == CameraLensDirection.front;
    return PoseTransform.fromDegrees(
      rotationDegrees: applyFrameRotation ? frameRotationDegrees : 0,
      mirrorHorizontally: isFront != frameIsMirrored,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PoseTransform &&
      other.quarterTurns == quarterTurns &&
      other.mirrorHorizontally == mirrorHorizontally;

  @override
  int get hashCode => Object.hash(quarterTurns, mirrorHorizontally);

  @override
  String toString() => 'PoseTransform(rotation=$rotationDegrees°, mirror=$mirrorHorizontally)';
}

/// Configuration permettant de résoudre [PoseTransform] automatiquement depuis
/// les métadonnées d'image ou de forcer une calibration manuelle en direct.
final class PoseTransformConfig {
  const PoseTransformConfig({
    this.lensDirection = CameraLensDirection.front,
    this.applyFrameRotation = true,
    this.quarterTurnsOverride,
    this.mirrorOverride,
  });

  /// Direction de la caméra ouverte, utilisée pour calculer le miroir auto.
  final CameraLensDirection lensDirection;

  /// Si `true` (et sans [quarterTurnsOverride]), applique la rotation de
  /// l'image (`frame.rotationDegrees`) aux landmarks renvoyés par MediaPipe.
  final bool applyFrameRotation;

  /// Si non nul, remplace la rotation calculée automatiquement (0, 1, 2 ou 3).
  final int? quarterTurnsOverride;

  /// Si non nul, remplace le miroir calculé automatiquement.
  final bool? mirrorOverride;

  /// Résout la transformation effective pour une image donnée.
  PoseTransform resolve({required int frameRotationDegrees, required bool frameIsMirrored}) {
    final base = PoseTransform.forFrame(
      frameRotationDegrees: frameRotationDegrees,
      frameIsMirrored: frameIsMirrored,
      lensDirection: lensDirection,
      applyFrameRotation: applyFrameRotation,
    );
    return PoseTransform(
      quarterTurns: quarterTurnsOverride ?? base.quarterTurns,
      mirrorHorizontally: mirrorOverride ?? base.mirrorHorizontally,
    );
  }

  PoseTransformConfig copyWith({
    CameraLensDirection? lensDirection,
    bool? applyFrameRotation,
    int? Function()? quarterTurnsOverride,
    bool? Function()? mirrorOverride,
  }) => PoseTransformConfig(
    lensDirection: lensDirection ?? this.lensDirection,
    applyFrameRotation: applyFrameRotation ?? this.applyFrameRotation,
    quarterTurnsOverride: quarterTurnsOverride != null
        ? quarterTurnsOverride()
        : this.quarterTurnsOverride,
    mirrorOverride: mirrorOverride != null ? mirrorOverride() : this.mirrorOverride,
  );

  @override
  bool operator ==(Object other) =>
      other is PoseTransformConfig &&
      other.lensDirection == lensDirection &&
      other.applyFrameRotation == applyFrameRotation &&
      other.quarterTurnsOverride == quarterTurnsOverride &&
      other.mirrorOverride == mirrorOverride;

  @override
  int get hashCode =>
      Object.hash(lensDirection, applyFrameRotation, quarterTurnsOverride, mirrorOverride);
}
