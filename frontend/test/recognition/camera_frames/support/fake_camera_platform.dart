import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Caméra simulée : remplace l'implémentation native du plugin `camera` pour
/// tester l'ouverture, le changement et la libération des caméras sans
/// appareil.
class FakeCameraPlatform extends CameraPlatform with MockPlatformInterfaceMixin {
  FakeCameraPlatform({List<CameraDescription>? cameras}) : cameras = cameras ?? defaultCameras;

  static const back = CameraDescription(
    name: 'back',
    lensDirection: CameraLensDirection.back,
    sensorOrientation: 90,
  );
  static const front = CameraDescription(
    name: 'front',
    lensDirection: CameraLensDirection.front,
    sensorOrientation: 270,
  );
  static const defaultCameras = [back, front];

  final List<CameraDescription> cameras;

  /// Caméras créées, dans l'ordre (l'index est l'identifiant).
  final List<CameraDescription> created = [];
  final Map<int, ImageFormatGroup> formats = {};
  final Set<int> disposed = {};

  /// Orientation verrouillée de chaque caméra, par identifiant.
  final Map<int, DeviceOrientation> lockedOrientations = {};

  /// Si non nul, la prochaine initialisation échoue avec cette erreur.
  CameraException? nextInitializationError;

  final Map<int, StreamController<CameraImageData>> _frames = {};

  /// Identifiants des caméras créées et pas encore libérées.
  List<int> get openCameraIds => [
    for (var id = 0; id < created.length; id++)
      if (!disposed.contains(id)) id,
  ];

  /// Simule l'arrivée d'une image NV21 2x2 sur la caméra [cameraId].
  void emitFrame(int cameraId) {
    _frames[cameraId]?.add(
      CameraImageData(
        format: const CameraImageFormat(ImageFormatGroup.nv21, raw: 17),
        width: 2,
        height: 2,
        planes: [CameraImagePlane(bytes: Uint8List(6), bytesPerRow: 2)],
      ),
    );
  }

  @override
  Future<List<CameraDescription>> availableCameras() async => cameras;

  @override
  Future<int> createCameraWithSettings(CameraDescription camera, MediaSettings settings) async {
    created.add(camera);
    return created.length - 1;
  }

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {
    final error = nextInitializationError;
    if (error != null) {
      nextInitializationError = null;
      throw error;
    }
    formats[cameraId] = imageFormatGroup;
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) => Stream.value(
    CameraInitializedEvent(cameraId, 640, 480, ExposureMode.auto, true, FocusMode.auto, true),
  );

  /// Ne se termine jamais : le contrôleur attend la première erreur.
  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) =>
      StreamController<CameraErrorEvent>().stream;

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() => const Stream.empty();

  @override
  Future<void> lockCaptureOrientation(int cameraId, DeviceOrientation orientation) async =>
      lockedOrientations[cameraId] = orientation;

  @override
  bool supportsImageStreaming() => true;

  @override
  Stream<CameraImageData> onStreamedFrameAvailable(
    int cameraId, {
    CameraImageStreamOptions? options,
  }) => (_frames[cameraId] = StreamController<CameraImageData>()).stream;

  @override
  Future<void> dispose(int cameraId) async {
    disposed.add(cameraId);
    await _frames.remove(cameraId)?.close();
  }
}
