import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

/// Faux [PoseModel] contrôlé par les tests, sans caméra ni MediaPipe.
class FakePoseModel implements PoseModel {
  final StreamController<RawPoseResult> _results = StreamController.broadcast();

  /// Images soumises à [analyze], dans l'ordre d'arrivée.
  final List<CameraFrame> analyzedFrames = [];

  @override
  int? rotationDegreesOverride;

  bool isDisposed = false;

  @override
  Stream<RawPoseResult> get results => _results.stream;

  @override
  void analyze(CameraFrame frame) {
    if (!isDisposed) analyzedFrames.add(frame);
  }

  /// Publie une pose brute à partir de 33 landmarks normalisés.
  void emitPose(
    List<NormalizedLandmark> landmarks, {
    int timestampMs = 0,
    int frameRotationDegrees = 0,
    int sentRotationDegrees = 0,
    bool frameIsMirrored = false,
    Duration analysisTime = const Duration(milliseconds: 50),
  }) {
    _results.add(
      RawPoseResult(
        landmarks: landmarks,
        imageWidth: 720,
        imageHeight: 480,
        timestampMs: timestampMs,
        frameRotationDegrees: frameRotationDegrees,
        sentRotationDegrees: sentRotationDegrees,
        frameIsMirrored: frameIsMirrored,
        analysisTime: analysisTime,
      ),
    );
  }

  /// Publie un [RawPoseResult] construit à partir d'une [PoseFrame] (utile pour
  /// injecter directement des poses orientées avec transformation identité).
  void emitFrame(PoseFrame pose) {
    emitPose(
      [
        for (final p in pose.landmarks)
          NormalizedLandmark(
            x: p.u,
            y: p.v,
            z: p.z,
            visibility: p.visibility,
            presence: p.presence,
          ),
      ],
      timestampMs: pose.timestampMs,
      frameRotationDegrees: pose.frameRotationDegrees,
      sentRotationDegrees: pose.sentRotationDegrees,
      frameIsMirrored: pose.frameIsMirrored,
      analysisTime: pose.analysisTime,
    );
  }

  void emitError(Object error) => _results.addError(error);

  @override
  Future<void> dispose() async {
    if (isDisposed) return;
    isDisposed = true;
    await _results.close();
  }
}

/// Fabrique de [FakePoseModel] qui mémorise toutes les instances créées.
class FakePoseModelFactory {
  final List<FakePoseModel> created = [];

  FakePoseModel get last => created.last;

  Future<PoseModel> call() async {
    final model = FakePoseModel();
    created.add(model);
    return model;
  }
}
