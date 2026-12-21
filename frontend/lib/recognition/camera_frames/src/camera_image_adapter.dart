import 'dart:typed_data';

import 'package:camera/camera.dart';

import 'camera_frame.dart';

/// Convertit une [CameraImage] du plugin `camera` en [CameraFrame].
///
/// Formats acceptés : `bgra8888` (iOS) et `nv21` (Android). Créez le
/// `CameraController` avec `FrameHub.recommendedImageFormatGroup`.
CameraFrame cameraFrameFromCameraImage(
  CameraImage image, {
  required int rotationDegrees,
  required bool isMirrored,
  required int timestampMs,
}) {
  final format = switch (image.format.group) {
    ImageFormatGroup.bgra8888 => FramePixelFormat.bgra8888,
    ImageFormatGroup.nv21 => FramePixelFormat.nv21,
    final other => throw UnsupportedError(
      'Format caméra non supporté : $other. Créez le CameraController avec '
      'imageFormatGroup: FrameHub.recommendedImageFormatGroup.',
    ),
  };

  final plane = image.planes.first;
  return CameraFrame(
    bytes: _trimmed(plane.bytes, format, plane.bytesPerRow, image.height),
    width: image.width,
    height: image.height,
    bytesPerRow: plane.bytesPerRow,
    format: format,
    rotationDegrees: rotationDegrees,
    isMirrored: isMirrored,
    timestampMs: timestampMs,
  );
}

/// Certaines caméras livrent des octets superflus en fin de tampon :
/// - BGRA sur iOS (quelques octets en fin de tampon) ;
/// - NV21 sur Android via `camera_android_camerax` (`ImageProxyUtils.planesToNV21`
///   alloue selon la taille brute du plan Y avec padding, puis copie les pixels
///   sans padding et laisse des zéros en fin de tableau).
/// On tronque à la taille exacte attendue par `CameraFrame` et MediaPipe.
Uint8List _trimmed(Uint8List bytes, FramePixelFormat format, int bytesPerRow, int height) {
  final expected = switch (format) {
    FramePixelFormat.bgra8888 => bytesPerRow * height,
    FramePixelFormat.nv21 => bytesPerRow * height + bytesPerRow * (height ~/ 2),
  };
  return bytes.length > expected ? Uint8List.sublistView(bytes, 0, expected) : bytes;
}
