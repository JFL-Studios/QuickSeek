import 'package:flutter_test/flutter_test.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';
import 'package:quickseek/recognition/object_recognition/src/models/mediapipe_models.dart';

MediaPipeCategory category(String? name, double score, {String? displayName}) =>
    MediaPipeCategory(index: 0, score: score, categoryName: name, displayName: displayName);

Detection detection(List<MediaPipeCategory> categories) => Detection(
  boundingBox: const BoundingBox(left: 0, top: 0, right: 10, bottom: 10),
  categories: categories,
);

void main() {
  group('recognitionsFromDetections', () {
    ObjectDetectorResult result(List<Detection> detections) =>
        ObjectDetectorResult(imageWidth: 100, imageHeight: 100, detections: detections);

    test('garde le meilleur label de chaque détection, trié par score', () {
      final recognitions = recognitionsFromDetections(
        result([
          detection([category('cup', 0.6), category('bowl', 0.3)]),
          detection([category('fork', 0.8)]),
        ]),
      );

      expect(recognitions, const [Recognition('fork', 0.8), Recognition('cup', 0.6)]);
    });

    test('ne garde que le meilleur score d’un label détecté plusieurs fois', () {
      final recognitions = recognitionsFromDetections(
        result([
          detection([category('fork', 0.5)]),
          detection([category('fork', 0.9)]),
        ]),
      );

      expect(recognitions, const [Recognition('fork', 0.9)]);
    });

    test('ignore les détections sans catégorie', () {
      expect(recognitionsFromDetections(result([detection([])])), isEmpty);
    });
  });

  group('recognitionsFromClassification', () {
    ImageClassifierResult result(List<Classifications> classifications) =>
        ImageClassifierResult(imageWidth: 100, imageHeight: 100, classifications: classifications);

    test('lit les catégories du premier classifieur', () {
      final recognitions = recognitionsFromClassification(
        result([
          Classifications(
            headIndex: 0,
            categories: [category('sunglass', 0.2), category('sunglasses', 0.7)],
          ),
        ]),
      );

      expect(recognitions, const [Recognition('sunglasses', 0.7), Recognition('sunglass', 0.2)]);
    });

    test('se rabat sur displayName et ignore les catégories sans nom', () {
      final recognitions = recognitionsFromClassification(
        result([
          Classifications(
            headIndex: 0,
            categories: [
              category(null, 0.5, displayName: 'sock'),
              category(null, 0.4),
            ],
          ),
        ]),
      );

      expect(recognitions, const [Recognition('sock', 0.5)]);
    });

    test('retourne une liste vide sans classifieur', () {
      expect(recognitionsFromClassification(result([])), isEmpty);
    });
  });
}
