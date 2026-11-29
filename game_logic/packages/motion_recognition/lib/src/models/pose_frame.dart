import 'package:mediapipe_vision/mediapipe_vision.dart';

import 'pose_transform.dart';

/// Un point du squelette dans le repère de l'aperçu (tête en haut, pieds en bas).
///
/// [u] (horizontal) et [v] (vertical) sont normalisés autour de `[0, 1]` :
/// `(0, 0)` est en haut à gauche et `(1, 1)` en bas à droite.
final class PosePoint {
  const PosePoint({required this.u, required this.v, this.z = 0, this.visibility, this.presence});

  /// Coordonnée horizontale normalisée dans l'aperçu (`0` à gauche, `1` à droite).
  final double u;

  /// Coordonnée verticale normalisée dans l'aperçu (`0` en haut, `1` en bas).
  final double v;

  /// Profondeur relative issue de MediaPipe.
  final double z;

  /// Confiance de visibilité du point (0 à 1), ou `null` si absente.
  final double? visibility;

  /// Confiance de présence du point (0 à 1), ou `null` si absente.
  final double? presence;

  /// Indique si le point est suffisamment fiable pour être exploité.
  ///
  /// Si MediaPipe ne renseigne pas [visibility], le point est supposé visible.
  bool isVisible({double minVisibility = 0.5}) => (visibility ?? 1.0) >= minVisibility;

  @override
  bool operator ==(Object other) =>
      other is PosePoint &&
      other.u == u &&
      other.v == v &&
      other.z == z &&
      other.visibility == visibility &&
      other.presence == presence;

  @override
  int get hashCode => Object.hash(u, v, z, visibility, presence);

  @override
  String toString() =>
      'PosePoint(u: ${u.toStringAsFixed(3)}, v: ${v.toStringAsFixed(3)}, vis: $visibility)';
}

/// Résultat brut produit par un modèle de pose pour une image, avant
/// transformation dans le repère de l'aperçu.
final class RawPoseResult {
  RawPoseResult({
    required List<NormalizedLandmark> landmarks,
    List<Landmark> worldLandmarks = const [],
    required this.imageWidth,
    required this.imageHeight,
    required this.timestampMs,
    required this.frameRotationDegrees,
    required this.sentRotationDegrees,
    required this.frameIsMirrored,
    required this.analysisTime,
  }) : landmarks = List.unmodifiable(landmarks),
       worldLandmarks = List.unmodifiable(worldLandmarks);

  /// Les 33 points normalisés bruts de la première personne, ou vide si aucune
  /// personne n'est détectée.
  final List<NormalizedLandmark> landmarks;

  /// Les 33 points en mètres dans l'espace monde, ou vide si absents.
  final List<Landmark> worldLandmarks;

  final int imageWidth;
  final int imageHeight;
  final int timestampMs;

  /// `CameraFrame.rotationDegrees` de l'image d'origine.
  final int frameRotationDegrees;

  /// Rotation réellement transmise à MediaPipe pour cette image.
  final int sentRotationDegrees;

  /// `CameraFrame.isMirrored` de l'image d'origine.
  final bool frameIsMirrored;

  /// Temps écoulé entre l'envoi de l'image et la réception du résultat.
  final Duration analysisTime;
}

/// Une pose prête à l'emploi : points déjà convertis dans le repère de l'aperçu
/// (pour le dessin et les détecteurs), plus les données brutes pour le debug.
final class PoseFrame {
  PoseFrame({
    required List<PosePoint> landmarks,
    List<NormalizedLandmark> rawLandmarks = const [],
    List<Landmark> worldLandmarks = const [],
    this.transform = const PoseTransform(),
    this.imageWidth = 0,
    this.imageHeight = 0,
    this.timestampMs = 0,
    this.frameRotationDegrees = 0,
    this.sentRotationDegrees = 0,
    this.frameIsMirrored = false,
    this.analysisTime = Duration.zero,
  }) : landmarks = List.unmodifiable(landmarks),
       rawLandmarks = List.unmodifiable(rawLandmarks),
       worldLandmarks = List.unmodifiable(worldLandmarks);

  /// Convertit un [RawPoseResult] vers le repère de l'aperçu via [transform].
  factory PoseFrame.fromRaw(RawPoseResult raw, PoseTransform transform) {
    final points = [
      for (final landmark in raw.landmarks)
        () {
          final (u, v) = transform.apply(landmark.x, landmark.y);
          return PosePoint(
            u: u,
            v: v,
            z: landmark.z,
            visibility: landmark.visibility,
            presence: landmark.presence,
          );
        }(),
    ];
    return PoseFrame(
      landmarks: points,
      rawLandmarks: raw.landmarks,
      worldLandmarks: raw.worldLandmarks,
      transform: transform,
      imageWidth: raw.imageWidth,
      imageHeight: raw.imageHeight,
      timestampMs: raw.timestampMs,
      frameRotationDegrees: raw.frameRotationDegrees,
      sentRotationDegrees: raw.sentRotationDegrees,
      frameIsMirrored: raw.frameIsMirrored,
      analysisTime: raw.analysisTime,
    );
  }

  /// Les 33 points dans le repère de l'aperçu (tête en haut), ou vide si aucune
  /// personne n'est détectée.
  final List<PosePoint> landmarks;

  /// Les 33 points normalisés bruts renvoyés par MediaPipe (pour le debug).
  final List<NormalizedLandmark> rawLandmarks;

  /// Les 33 points en mètres renvoyés par MediaPipe.
  final List<Landmark> worldLandmarks;

  /// Transformation qui a produit [landmarks] depuis [rawLandmarks].
  final PoseTransform transform;

  final int imageWidth;
  final int imageHeight;
  final int timestampMs;
  final int frameRotationDegrees;
  final int sentRotationDegrees;
  final bool frameIsMirrored;
  final Duration analysisTime;

  /// `true` si une pose complète (33 points) a été détectée.
  bool get hasPose => landmarks.length >= 33;

  /// Accès direct au point d'indice [index], ou `null` si absent.
  PosePoint? point(int index) => index >= 0 && index < landmarks.length ? landmarks[index] : null;
}
