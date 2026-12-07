import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';

import 'analysis_timer.dart';
import 'recognition_model.dart';
import 'recognition_result.dart';

/// Soumet [image] à une tâche MediaPipe en mode `RunningMode.liveStream`
/// (`detectAsync`, `classifyAsync`…). [frame] fournit l'horodatage, la
/// rotation et les dimensions de l'image.
typedef LiveStreamSubmit = void Function(VisionImage image, CameraFrame frame);

/// Adapte n'importe quelle tâche MediaPipe en mode live à [RecognitionModel].
///
/// Ce qui est commun à toutes les tâches est ici : envoi différé des images,
/// mesure du temps d'analyse, diffusion des résultats. Ce qui est propre à une
/// tâche (comment l'appeler, comment lire son résultat) est fourni à la
/// construction.
class MediaPipeRecognitionModel<R extends VisionResult> implements RecognitionModel {
  MediaPipeRecognitionModel({
    required LiveStreamSubmit submit,
    required Stream<R> taskResults,
    required List<Recognition> Function(R result) toRecognitions,
    required Future<void> Function() disposeTask,
    this.scoresShareProbability = false,
    AnalysisTimer? timer,
  }) : _submit = submit,
       _toRecognitions = toRecognitions,
       _disposeTask = disposeTask,
       _timer = timer ?? AnalysisTimer() {
    // MediaPipe exige un abonné aux résultats avant la première image, et
    // n'en accepte qu'un : on s'abonne une fois et on rediffuse.
    _taskSubscription = taskResults.listen(_onTaskResult, onError: _results.addError);
  }

  /// Recopié dans chaque [RecognitionResult] (voir
  /// [RecognitionResult.scoresShareProbability]).
  final bool scoresShareProbability;

  final LiveStreamSubmit _submit;
  final List<Recognition> Function(R result) _toRecognitions;
  final Future<void> Function() _disposeTask;
  final AnalysisTimer _timer;
  final StreamController<RecognitionResult> _results = StreamController.broadcast();
  late final StreamSubscription<R> _taskSubscription;
  bool _isDisposed = false;

  @override
  Stream<RecognitionResult> get results => _results.stream;

  @override
  void analyze(CameraFrame frame) {
    if (_isDisposed) return;
    _timer.markSent(frame.timestampMs);
    // La conversion n'a lieu que si MediaPipe traite l'image.
    _submit(VisionImage.deferred(frame.toVisionImage), frame);
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    // La tâche termine l'image en cours avant de fermer son flux de résultats.
    await _disposeTask();
    await _taskSubscription.cancel();
    await _results.close();
  }

  void _onTaskResult(R result) {
    final timestamp = result.timestampMilliseconds;
    _results.add(
      RecognitionResult(
        recognitions: _toRecognitions(result),
        analysisTime: timestamp == null ? Duration.zero : _timer.markReceived(timestamp),
        scoresShareProbability: scoresShareProbability,
      ),
    );
  }
}
