/// Reconnaissance d'objets pour les défis « trouve l'objet ».
///
/// ```dart
/// final recognizer = await ObjectRecognizer.create();
/// final challenge = await recognizer.startChallenge('fork');
/// camera.hub.addConsumer(challenge);
/// challenge.events.listen((event) {
///   if (event is ObjectRecognized) { /* défi réussi */ }
/// });
/// ```
///
/// Voir le README du dépôt pour l'intégration complète.
library;

export 'src/catalog/catalog_object.dart';
export 'src/catalog/object_catalog.dart';
export 'src/challenge/object_challenge.dart';
export 'src/challenge/object_challenge_event.dart';
export 'src/models/analysis_region.dart' show imageNetAnalysisRegionFraction;
export 'src/models/mediapipe_models.dart'
    show cocoModelId, defaultRecognitionModels, imageNetModelId;
export 'src/models/recognition_model.dart';
export 'src/models/recognition_result.dart';
export 'src/object_recognizer.dart';
export 'src/validation/presence_validator.dart' show StabilityRule;
