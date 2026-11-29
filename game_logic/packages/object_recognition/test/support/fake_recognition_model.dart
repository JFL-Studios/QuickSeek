import 'dart:async';

import 'package:camera_frames/camera_frames.dart';
import 'package:object_recognition/object_recognition.dart';

/// Modèle simulé : enregistre les images reçues et publie les résultats que le
/// test lui dicte.
class FakeRecognitionModel implements RecognitionModel {
  final List<CameraFrame> analyzedFrames = [];
  final StreamController<RecognitionResult> _results = StreamController.broadcast();
  bool isDisposed = false;

  @override
  Stream<RecognitionResult> get results => _results.stream;

  @override
  void analyze(CameraFrame frame) => analyzedFrames.add(frame);

  @override
  Future<void> dispose() async {
    isDisposed = true;
    await _results.close();
  }

  /// Publie un résultat contenant les [scores] donnés (label → score).
  void emit(Map<String, double> scores) => _results.add(resultOf(scores));

  void emitError(Object error) => _results.addError(error);
}

/// Un [RecognitionResult] contenant les [scores] donnés (label → score).
RecognitionResult resultOf(Map<String, double> scores) => RecognitionResult(
  recognitions: [for (final MapEntry(:key, :value) in scores.entries) Recognition(key, value)],
  analysisTime: const Duration(milliseconds: 20),
);

/// Fabrique de modèles simulés qui garde une trace de chaque modèle créé.
class FakeModelFactory {
  final List<FakeRecognitionModel> created = [];

  FakeRecognitionModel get last => created.last;

  Future<RecognitionModel> call() async {
    final model = FakeRecognitionModel();
    created.add(model);
    return model;
  }
}
