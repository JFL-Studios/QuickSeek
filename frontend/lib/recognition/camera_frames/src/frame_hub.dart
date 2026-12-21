import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import 'camera_frame.dart';
import 'camera_image_adapter.dart';
import 'frame_consumer.dart';
import 'frame_orientation.dart';
import 'monotonic_clock.dart';

/// Point unique de diffusion des images caméra.
///
/// Le plugin `camera` n'accepte qu'un seul abonné à `startImageStream` : le
/// hub est cet abonné et redistribue chaque image, convertie en
/// [CameraFrame], aux [FrameConsumer] inscrits.
///
/// Les consommateurs restent inscrits quand le contrôleur change (changement
/// de caméra, retour au premier plan) : les modules n'ont rien à refaire.
///
/// En général, on n'utilise pas le hub directement mais via
/// `RecognitionCamera`, qui gère aussi le cycle de vie du contrôleur.
class FrameHub {
  /// Format d'image à passer au `CameraController` (`imageFormatGroup:`).
  ///
  /// NV21 sur Android (une seule plane, conversion simple) et BGRA ailleurs
  /// (accepté directement par MediaPipe).
  static ImageFormatGroup get recommendedImageFormatGroup =>
      defaultTargetPlatform == TargetPlatform.android
      ? ImageFormatGroup.nv21
      : ImageFormatGroup.bgra8888;

  final MonotonicClock _clock = MonotonicClock();
  final List<FrameConsumer> _consumers = [];
  CameraController? _controller;

  /// `true` tant qu'un contrôleur alimente le hub.
  bool get isStreaming => _controller != null;

  /// Quand `true`, les images de la caméra sont ignorées sans être converties :
  /// les modules ne reçoivent plus rien. `RecognitionCamera` s'en sert quand le
  /// téléphone est mal tenu. [publish] n'est pas concerné.
  bool isSuspended = false;

  bool get hasConsumers => _consumers.isNotEmpty;

  /// Inscrit un consommateur. Sans effet s'il est déjà inscrit.
  void addConsumer(FrameConsumer consumer) {
    if (!_consumers.contains(consumer)) _consumers.add(consumer);
  }

  void removeConsumer(FrameConsumer consumer) => _consumers.remove(consumer);

  /// Démarre le flux d'images d'un contrôleur initialisé avec
  /// [recommendedImageFormatGroup]. Arrête d'abord le flux précédent.
  Future<void> start(CameraController controller) async {
    if (!controller.value.isInitialized) {
      throw StateError('Initialisez le CameraController avant FrameHub.start.');
    }
    if (controller.imageFormatGroup != recommendedImageFormatGroup) {
      throw ArgumentError(
        'Le CameraController doit être créé avec '
        'imageFormatGroup: FrameHub.recommendedImageFormatGroup '
        '(reçu : ${controller.imageFormatGroup}).',
      );
    }
    await stop();
    await controller.startImageStream(_onCameraImage);
    // Assigné après le démarrage : si startImageStream échoue, le hub reste arrêté.
    _controller = controller;
  }

  /// Arrête le flux d'images. À appeler **avant** `controller.dispose()`.
  /// Le contrôleur reste la propriété de l'appelant.
  Future<void> stop() async {
    final controller = _controller;
    _controller = null;
    if (controller != null && controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
  }

  /// Diffuse une image à tous les consommateurs.
  ///
  /// Appelée pour chaque image de la caméra ; publique pour injecter des
  /// images sans caméra (photos, tests). L'erreur d'un consommateur est
  /// signalée via [FlutterError.reportError] sans priver les autres de l'image.
  void publish(CameraFrame frame) {
    // Copie : un consommateur peut se désinscrire pendant la diffusion.
    for (final consumer in List.of(_consumers)) {
      try {
        consumer.addFrame(frame);
      } catch (error, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'camera_frames',
            context: ErrorDescription('en transmettant une image à $consumer'),
          ),
        );
      }
    }
  }

  void _onCameraImage(CameraImage image) {
    final controller = _controller;
    // Sans consommateur, ou détection suspendue : l'image est ignorée avant
    // toute conversion.
    if (controller == null || isSuspended || _consumers.isEmpty) return;
    publish(_toFrame(image, controller));
  }

  CameraFrame _toFrame(CameraImage image, CameraController controller) {
    final camera = controller.description;
    final value = controller.value;
    final platform = defaultTargetPlatform;
    return cameraFrameFromCameraImage(
      image,
      rotationDegrees: frameRotationDegrees(
        platform: platform,
        sensorOrientation: camera.sensorOrientation,
        lensDirection: camera.lensDirection,
        deviceOrientation: value.lockedCaptureOrientation ?? value.deviceOrientation,
      ),
      isMirrored: frameIsMirrored(platform: platform, lensDirection: camera.lensDirection),
      timestampMs: _clock.next(),
    );
  }
}
