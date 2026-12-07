import 'package:quickseek/recognition/camera_frames/camera_frames.dart';

import 'pose_frame.dart';

/// Interface d'un modèle d'extraction de pose en flux direct.
///
/// Permet d'injecter un faux modèle dans les tests sans caméra ni MediaPipe.
abstract interface class PoseModel {
  /// Flux des poses brutes extraites. Doit supporter plusieurs abonnés
  /// (broadcast) pour être réutilisé d'un défi à l'autre.
  Stream<RawPoseResult> get results;

  /// Optionnel : si non nul, force la rotation (en degrés, multiple de 90)
  /// envoyée au modèle au lieu de `frame.rotationDegrees` (calibration labo).
  int? get rotationDegreesOverride;
  set rotationDegreesOverride(int? degrees);

  /// Soumet une image pour analyse. Rend la main immédiatement.
  void analyze(CameraFrame frame);

  /// Libère les ressources natives du modèle.
  Future<void> dispose();
}

/// Fabrique asynchrone de [PoseModel].
typedef PoseModelFactory = Future<PoseModel> Function();
