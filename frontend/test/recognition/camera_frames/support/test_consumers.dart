import 'package:quickseek/recognition/camera_frames/camera_frames.dart';

/// Consommateur qui mémorise les images reçues.
class RecordingConsumer implements FrameConsumer {
  final List<CameraFrame> frames = [];

  @override
  void addFrame(CameraFrame frame) => frames.add(frame);
}

/// Consommateur qui lève une erreur à chaque image.
class FailingConsumer implements FrameConsumer {
  @override
  void addFrame(CameraFrame frame) => throw StateError('Échec simulé du consommateur');
}
