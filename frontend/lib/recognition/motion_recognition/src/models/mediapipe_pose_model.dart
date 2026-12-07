import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';

import 'pose_analysis_timer.dart';
import 'pose_frame.dart';
import 'pose_model.dart';

/// Soumet [image] à une tâche `PoseLandmarker` en mode `RunningMode.liveStream`.
typedef PoseLiveStreamSubmit = void Function(
  VisionImage image, {
  required int timestampMs,
  required int rotationDegrees,
});

/// Adapte `PoseLandmarker` (MediaPipe en mode `RunningMode.liveStream`) à
/// [PoseModel].
///
/// - S'abonne une seule fois à `taskResults` avant la première image (exigence
///   de `mediapipe_vision` 0.5.0) et rediffuse en broadcast.
/// - Utilise `VisionImage.deferred(frame.toVisionImage)` pour ne convertir
///   l'image que si elle est réellement analysée.
/// - Avec [dropWhileBusy] à `true` (défaut), n'envoie pas d'image tant qu'une
///   analyse est en cours, évitant la latence d'une image en file (~50 ms sur
///   Pixel 9 Pro).
/// - Transmet toute erreur du flux MediaPipe sans l'avaler.
class MediaPipePoseModel implements PoseModel {
  MediaPipePoseModel({
    required PoseLiveStreamSubmit submit,
    required Stream<PoseLandmarkerResult> taskResults,
    required Future<void> Function() disposeTask,
    this.dropWhileBusy = true,
    PoseAnalysisTimer? timer,
  }) : _submit = submit,
       _disposeTask = disposeTask,
       _timer = timer ?? PoseAnalysisTimer() {
    _taskSubscription = taskResults.listen(_onTaskResult, onError: _onTaskError);
  }

  /// Crée le modèle `PoseLandmarker` officiel (CPU sur Android : le GPU n'est
  /// pas disponible pour Pose avec MediaPipe 1.2.3).
  ///
  /// Les seuils `minPosePresenceConfidence` et `minTrackingConfidence` à `0.65`
  /// permettent au modèle d'abandonner vite un mauvais verrouillage initial
  /// (pendant que l'exposition auto de la caméra se règle) et de recoller sur
  /// le vrai corps.
  static Future<PoseModel> createDefault({
    double minPoseDetectionConfidence = 0.5,
    double minPosePresenceConfidence = 0.65,
    double minTrackingConfidence = 0.65,
    bool dropWhileBusy = true,
  }) async {
    final landmarker = await PoseLandmarker.create(
      PoseLandmarkerOptions(
        model: VisionModels.poseLandmarker,
        runningMode: RunningMode.liveStream,
        numPoses: 1,
        minPoseDetectionConfidence: minPoseDetectionConfidence,
        minPosePresenceConfidence: minPosePresenceConfidence,
        minTrackingConfidence: minTrackingConfidence,
      ),
    );
    return MediaPipePoseModel(
      submit: (image, {required timestampMs, required rotationDegrees}) => landmarker.detectAsync(
        image,
        timestampMilliseconds: timestampMs,
        rotationDegrees: rotationDegrees,
      ),
      taskResults: landmarker.results,
      disposeTask: landmarker.dispose,
      dropWhileBusy: dropWhileBusy,
    );
  }

  final PoseLiveStreamSubmit _submit;
  final Future<void> Function() _disposeTask;
  final PoseAnalysisTimer _timer;

  /// Si vrai, abandonne les nouvelles images tant que la tâche traite déjà une
  /// image (réduit la latence bout-en-bout).
  final bool dropWhileBusy;

  final StreamController<RawPoseResult> _results = StreamController.broadcast();
  final Map<int, _FrameMetadata> _pendingMetadata = {};
  late final StreamSubscription<PoseLandmarkerResult> _taskSubscription;

  int? _rotationDegreesOverride;
  bool _isBusy = false;
  bool _isDisposed = false;

  @override
  Stream<RawPoseResult> get results => _results.stream;

  @override
  int? get rotationDegreesOverride => _rotationDegreesOverride;

  @override
  set rotationDegreesOverride(int? degrees) {
    if (degrees != null && (degrees % 90 != 0 || degrees < 0 || degrees >= 360)) {
      throw ArgumentError.value(
        degrees,
        'rotationDegreesOverride',
        'Doit valoir null, 0, 90, 180 ou 270.',
      );
    }
    _rotationDegreesOverride = degrees;
  }

  @override
  void analyze(CameraFrame frame) {
    if (_isDisposed) return;
    if (dropWhileBusy && _isBusy) return;

    final sentRotation = _rotationDegreesOverride ?? frame.rotationDegrees;
    _isBusy = true;
    _timer.markSent(frame.timestampMs);
    _pendingMetadata[frame.timestampMs] = _FrameMetadata(
      frameRotationDegrees: frame.rotationDegrees,
      sentRotationDegrees: sentRotation,
      frameIsMirrored: frame.isMirrored,
    );

    try {
      _submit(
        VisionImage.deferred(frame.toVisionImage),
        timestampMs: frame.timestampMs,
        rotationDegrees: sentRotation,
      );
    } catch (error, stackTrace) {
      _isBusy = false;
      _pendingMetadata.remove(frame.timestampMs);
      _results.addError(error, stackTrace);
    }
  }

  @override
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await _disposeTask();
    await _taskSubscription.cancel();
    _pendingMetadata.clear();
    await _results.close();
  }

  void _onTaskResult(PoseLandmarkerResult result) {
    _isBusy = false;
    if (_isDisposed) return;

    final timestamp = result.timestampMilliseconds ?? 0;
    final metadata = _pendingMetadata[timestamp];
    _pendingMetadata.removeWhere((ts, _) => ts <= timestamp);

    final landmarks = result.poseLandmarks.isEmpty
        ? const <NormalizedLandmark>[]
        : result.poseLandmarks.first;
    final worldLandmarks = result.poseWorldLandmarks.isEmpty
        ? const <Landmark>[]
        : result.poseWorldLandmarks.first;

    _results.add(
      RawPoseResult(
        landmarks: landmarks,
        worldLandmarks: worldLandmarks,
        imageWidth: result.imageWidth,
        imageHeight: result.imageHeight,
        timestampMs: timestamp,
        frameRotationDegrees: metadata?.frameRotationDegrees ?? 0,
        sentRotationDegrees: metadata?.sentRotationDegrees ?? 0,
        frameIsMirrored: metadata?.frameIsMirrored ?? false,
        analysisTime: result.timestampMilliseconds == null
            ? Duration.zero
            : _timer.markReceived(timestamp),
      ),
    );
  }

  void _onTaskError(Object error, StackTrace stackTrace) {
    _isBusy = false;
    if (_isDisposed) return;
    _results.addError(error, stackTrace);
  }
}

final class _FrameMetadata {
  const _FrameMetadata({
    required this.frameRotationDegrees,
    required this.sentRotationDegrees,
    required this.frameIsMirrored,
  });

  final int frameRotationDegrees;
  final int sentRotationDegrees;
  final bool frameIsMirrored;
}
