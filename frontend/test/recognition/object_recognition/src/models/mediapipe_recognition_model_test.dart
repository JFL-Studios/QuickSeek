import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';
import 'package:quickseek/recognition/object_recognition/src/models/analysis_timer.dart';
import 'package:quickseek/recognition/object_recognition/src/models/mediapipe_recognition_model.dart';

import '../../support/test_data.dart';

/// Tâche MediaPipe simulée : note les images soumises et publie les résultats
/// dictés par le test.
class FakeLiveTask {
  final submitted = <({int timestampMs, int rotationDegrees})>[];
  final results = StreamController<ObjectDetectorResult>();
  bool isDisposed = false;

  void submit(VisionImage image, CameraFrame frame) =>
      submitted.add((timestampMs: frame.timestampMs, rotationDegrees: frame.rotationDegrees));

  void emit(int timestampMs) => results.add(
    ObjectDetectorResult(
      imageWidth: 2,
      imageHeight: 2,
      detections: const [],
      timestampMilliseconds: timestampMs,
    ),
  );

  Future<void> dispose() async => isDisposed = true;
}

void main() {
  late FakeLiveTask task;
  late Duration now;
  late MediaPipeRecognitionModel<ObjectDetectorResult> model;

  setUp(() {
    task = FakeLiveTask();
    now = Duration.zero;
    model = MediaPipeRecognitionModel(
      submit: task.submit,
      taskResults: task.results.stream,
      toRecognitions: (_) => const [Recognition('fork', 0.9)],
      disposeTask: task.dispose,
      timer: AnalysisTimer(elapsed: () => now),
    );
  });

  test('soumet l’image avec son horodatage et sa rotation', () {
    model.analyze(testFrame(timestampMs: 12, rotationDegrees: 90));

    expect(task.submitted.single, (timestampMs: 12, rotationDegrees: 90));
  });

  test('publie le résultat converti et son temps d’analyse', () async {
    final received = model.results.first;
    model.analyze(testFrame(timestampMs: 12));
    now = const Duration(milliseconds: 40);

    task.emit(12);
    final result = await received;

    expect(result.recognitions, const [Recognition('fork', 0.9)]);
    expect(result.analysisTime, const Duration(milliseconds: 40));
    expect(result.scoresShareProbability, isFalse);
  });

  test('indique dans chaque résultat si les scores se partagent une probabilité', () async {
    final classifierTask = FakeLiveTask();
    final classifier = MediaPipeRecognitionModel<ObjectDetectorResult>(
      submit: classifierTask.submit,
      taskResults: classifierTask.results.stream,
      toRecognitions: (_) => const [],
      disposeTask: classifierTask.dispose,
      scoresShareProbability: true,
    );
    addTearDown(classifier.dispose);
    final received = classifier.results.first;

    classifierTask.emit(1);

    expect((await received).scoresShareProbability, isTrue);
  });

  test('transmet les erreurs de la tâche', () async {
    final error = model.results.first;

    task.results.addError(StateError('échec MediaPipe'));

    await expectLater(error, throwsStateError);
  });

  test('dispose libère la tâche, ferme les résultats et ignore les images suivantes', () async {
    await model.dispose();
    model.analyze(testFrame());

    expect(task.isDisposed, isTrue);
    expect(task.submitted, isEmpty);
    await expectLater(model.results, emitsDone);
  });
}
