import 'package:mediapipe_vision/mediapipe_vision.dart';

import 'analysis_region.dart';
import 'mediapipe_recognition_model.dart';
import 'recognition_model.dart';
import 'recognition_result.dart';

/// Identifiant, dans le catalogue, du détecteur EfficientDet-Lite0 (80
/// classes COCO). Il localise les objets : l'objet peut occuper une petite
/// partie de l'image.
const cocoModelId = 'coco';

/// Identifiant, dans le catalogue, du classifieur EfficientNet-Lite0 (1 000
/// classes ImageNet). Il décrit la zone qu'il analyse : un carré au centre de
/// l'image (voir [imageNetAnalysisRegionFraction]), que l'objet doit remplir.
const imageNetModelId = 'imagenet';

/// Les modèles disponibles par défaut, par identifiant de catalogue.
final Map<String, RecognitionModelFactory> defaultRecognitionModels = {
  cocoModelId: createCocoObjectDetectorModel,
  imageNetModelId: createImageNetClassifierModel,
};

/// Nombre de labels conservés par image : assez pour repérer les faux
/// positifs dans le labo, sans coût notable.
const _maxResults = 5;

/// Score sous lequel MediaPipe ne retourne pas un label. Volontairement bas :
/// le vrai seuil de validation est propre à chaque objet du catalogue.
const _minReportedScore = 0.1;

/// Crée le détecteur d'objets COCO, en mode live.
Future<RecognitionModel> createCocoObjectDetectorModel() async {
  final detector = await ObjectDetector.create(
    ObjectDetectorOptions(
      model: VisionModels.objectDetector,
      runningMode: RunningMode.liveStream,
      maxResults: _maxResults,
      scoreThreshold: _minReportedScore,
    ),
  );
  return MediaPipeRecognitionModel<ObjectDetectorResult>(
    submit: (image, frame) => detector.detectAsync(
      image,
      timestampMilliseconds: frame.timestampMs,
      rotationDegrees: frame.rotationDegrees,
    ),
    taskResults: detector.results,
    toRecognitions: recognitionsFromDetections,
    disposeTask: detector.dispose,
  );
}

/// Crée le classifieur d'images ImageNet, en mode live. Seul le carré central
/// de chaque image est analysé.
Future<RecognitionModel> createImageNetClassifierModel() async {
  final classifier = await ImageClassifier.create(
    ImageClassifierOptions(
      model: VisionModels.imageClassifier,
      runningMode: RunningMode.liveStream,
      maxResults: _maxResults,
      scoreThreshold: _minReportedScore,
    ),
  );
  return MediaPipeRecognitionModel<ImageClassifierResult>(
    submit: (image, frame) => classifier.classifyAsync(
      image,
      timestampMilliseconds: frame.timestampMs,
      rotationDegrees: frame.rotationDegrees,
      regionOfInterest: centeredSquareRegion(
        width: frame.width,
        height: frame.height,
        fraction: imageNetAnalysisRegionFraction,
      ),
    ),
    taskResults: classifier.results,
    toRecognitions: recognitionsFromClassification,
    disposeTask: classifier.dispose,
    // Un classifieur répartit une probabilité entre ses 1 000 classes.
    scoresShareProbability: true,
  );
}

/// Le label le plus probable de chaque objet détecté. Si le même label est
/// détecté plusieurs fois (deux fourchettes), seul le meilleur score compte.
List<Recognition> recognitionsFromDetections(ObjectDetectorResult result) => _bestPerLabel([
  for (final detection in result.detections)
    if (detection.categories.isNotEmpty) detection.categories.first,
]);

/// Les labels du premier (et unique) classifieur du modèle.
List<Recognition> recognitionsFromClassification(ImageClassifierResult result) =>
    _bestPerLabel(result.classifications.firstOrNull?.categories ?? const []);

List<Recognition> _bestPerLabel(Iterable<MediaPipeCategory> categories) {
  final bestScores = <String, double>{};
  for (final category in categories) {
    final label = category.categoryName ?? category.displayName;
    if (label == null || label.isEmpty) continue;
    final previous = bestScores[label];
    if (previous == null || category.score > previous) bestScores[label] = category.score;
  }
  return [for (final MapEntry(:key, :value) in bestScores.entries) Recognition(key, value)]
    ..sort((a, b) => b.score.compareTo(a.score));
}
