import '../catalog/catalog_object.dart';
import '../models/recognition_result.dart';

/// Ce que publie un défi « trouve l'objet » pendant qu'il est en cours.
sealed class ObjectChallengeEvent {
  const ObjectChallengeEvent(this.target);

  /// L'objet recherché.
  final CatalogObject target;
}

/// Une image a été analysée, sans que l'objet soit encore confirmé.
///
/// Permet d'afficher une jauge (`stability`) ou, dans le labo, tous les labels
/// vus (`result`).
final class ObjectChallengeProgress extends ObjectChallengeEvent {
  const ObjectChallengeProgress(
    super.target, {
    required this.confidence,
    required this.stability,
    required this.result,
  });

  /// Confiance accordée à l'objet recherché dans cette image (0 si absent).
  final double confidence;

  /// Avancement vers la confirmation, de 0 à 1.
  final double stability;

  /// Le résultat complet du modèle pour cette image.
  final RecognitionResult result;
}

/// L'objet est confirmé devant la caméra. C'est le dernier événement du défi.
final class ObjectRecognized extends ObjectChallengeEvent {
  const ObjectRecognized(super.target, {required this.confidence});

  /// Confiance de l'image qui a confirmé la présence.
  final double confidence;
}
