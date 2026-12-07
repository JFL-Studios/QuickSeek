import '../models/recognition_result.dart';

/// Un objet que le jeu peut demander de trouver.
///
/// Fait le lien entre le monde du jeu (un identifiant, un nom affiché) et le
/// monde des modèles (quel modèle utiliser, quels labels l'indiquent, à partir
/// de quel score).
final class CatalogObject {
  CatalogObject({
    required this.id,
    required this.displayName,
    required this.modelId,
    required Iterable<String> labels,
    required this.minConfidence,
    this.isEnabled = false,
    this.note,
  }) : labels = Set.unmodifiable(labels) {
    if (id.trim().isEmpty) throw ArgumentError('Un objet du catalogue doit avoir un id.');
    if (displayName.trim().isEmpty) throw ArgumentError('« $id » doit avoir un displayName.');
    if (modelId.trim().isEmpty) throw ArgumentError('« $id » doit indiquer son modèle.');
    if (this.labels.isEmpty) throw ArgumentError('« $id » doit avoir au moins un label.');
    if (minConfidence <= 0 || minConfidence > 1) {
      throw ArgumentError('« $id » : minConfidence doit être dans ]0, 1] (reçu : $minConfidence).');
    }
  }

  /// Lit un objet du fichier de catalogue (voir `assets/object_catalog.json`).
  ///
  /// Les clés inconnues sont refusées pour qu'une faute de frappe
  /// (`minConfidance`) ne passe pas inaperçue.
  factory CatalogObject.fromJson(Map<String, Object?> json) {
    final unknownKeys = json.keys.toSet().difference(_jsonKeys);
    if (unknownKeys.isNotEmpty) {
      throw FormatException('Clés inconnues ${unknownKeys.toList()} dans ${json['id'] ?? json}.');
    }
    T read<T>(String key) => switch (json[key]) {
      final T value => value,
      final other => throw FormatException(
        '« ${json['id']} » : « $key » doit être de type $T (reçu : $other).',
      ),
    };
    final labels = read<List<Object?>>('labels');
    if (labels.any((label) => label is! String)) {
      throw FormatException('« ${json['id']} » : « labels » ne doit contenir que des textes.');
    }
    return CatalogObject(
      id: read<String>('id'),
      displayName: read<String>('displayName'),
      modelId: read<String>('model'),
      labels: labels.cast<String>(),
      minConfidence: read<num>('minConfidence').toDouble(),
      isEnabled: json['enabled'] == null ? false : read<bool>('enabled'),
      note: json['note'] == null ? null : read<String>('note'),
    );
  }

  static const _jsonKeys = {
    'id',
    'displayName',
    'model',
    'labels',
    'minConfidence',
    'enabled',
    'note',
  };

  /// Identifiant stable utilisé par le jeu (ex. `fork`).
  final String id;

  /// Nom montré au joueur (ex. « Fourchette »).
  final String displayName;

  /// Identifiant du modèle qui reconnaît cet objet (ex. `coco`).
  final String modelId;

  /// Labels exacts du modèle qui désignent cet objet. Plusieurs labels
  /// peuvent désigner le même objet (`sunglass`, `sunglasses`).
  final Set<String> labels;

  /// Score minimal pour considérer l'objet présent dans une image.
  final double minConfidence;

  /// `true` si l'objet fait partie de la banque d'objets proposés dans les
  /// défis du jeu (clé `enabled` du catalogue, `false` par défaut). Les autres
  /// objets restent disponibles dans le labo pour être essayés.
  final bool isEnabled;

  /// Remarque libre (limites connues, calibrage…), sans effet sur la logique.
  final String? note;

  /// La confiance que [result] accorde à cet objet, entre 0 (absent) et 1.
  ///
  /// Si plusieurs labels de l'objet sont présents, leurs scores sont
  /// additionnés quand ils se partagent une probabilité (classifieur : 30 %
  /// `iPod` + 25 % `cellular telephone` = 55 % Téléphone), sinon le meilleur
  /// est gardé (détecteur). Voir [RecognitionResult.scoresShareProbability].
  double confidenceIn(RecognitionResult result) {
    final scores = [
      for (final recognition in result.recognitions)
        if (labels.contains(recognition.label)) recognition.score,
    ];
    if (scores.isEmpty) return 0;
    return result.scoresShareProbability
        ? scores.fold(0.0, (sum, score) => sum + score).clamp(0.0, 1.0)
        : scores.reduce((best, score) => score > best ? score : best);
  }

  /// Copie avec un autre seuil, pour l'ajuster pendant les essais.
  CatalogObject withMinConfidence(double value) => CatalogObject(
    id: id,
    displayName: displayName,
    modelId: modelId,
    labels: labels,
    minConfidence: value,
    isEnabled: isEnabled,
    note: note,
  );

  @override
  String toString() =>
      'CatalogObject($id, $modelId: $labels ≥ $minConfidence${isEnabled ? ', activé' : ''})';
}
