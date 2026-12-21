/// Un label reconnu par un modèle, avec son score de confiance.
final class Recognition {
  const Recognition(this.label, this.score);

  /// Le nom exact retourné par le modèle (ex. `cell phone`, `sunglasses`).
  final String label;

  /// Confiance entre 0 et 1.
  final double score;

  @override
  bool operator ==(Object other) =>
      other is Recognition && other.label == label && other.score == score;

  @override
  int get hashCode => Object.hash(label, score);

  @override
  String toString() => '$label (${(score * 100).toStringAsFixed(0)} %)';
}

/// Le résultat de l'analyse d'une image, quel que soit le modèle utilisé.
///
/// C'est le format uniforme qui isole le reste du module des particularités
/// de chaque modèle (détection COCO, classification ImageNet…).
final class RecognitionResult {
  RecognitionResult({
    required List<Recognition> recognitions,
    required this.analysisTime,
    this.scoresShareProbability = false,
  }) : recognitions = List.unmodifiable(recognitions);

  /// Les labels reconnus, triés du plus au moins confiant, un seul par label.
  final List<Recognition> recognitions;

  /// Durée entre l'envoi de l'image au modèle et la réception du résultat
  /// (conversion, attente et inférence comprises).
  final Duration analysisTime;

  /// `true` si les scores sont les probabilités de labels qui s'excluent pour
  /// toute l'image (classifieur) : la probabilité qu'un objet désigné par
  /// plusieurs labels soit présent est alors leur **somme**.
  ///
  /// `false` si chaque score décrit un objet détecté séparément (détecteur) :
  /// on garde alors le **meilleur** score.
  final bool scoresShareProbability;

  @override
  String toString() => 'RecognitionResult($recognitions, ${analysisTime.inMilliseconds} ms)';
}
