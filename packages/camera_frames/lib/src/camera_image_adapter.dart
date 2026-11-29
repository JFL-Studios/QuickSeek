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

/// MediaPipe exige un tampon BGRA d'exactement `height * bytesPerRow` octets ;
/// certaines caméras livrent quelques octets de plus en fin de tampon.
Uint8List _trimmed(Uint8List bytes, FramePixelFormat format, int bytesPerRow, int height) {
  if (format != FramePixelFormat.bgra8888) return bytes;
  final expected = bytesPerRow * height;
  return bytes.length > expected ? Uint8List.sublistView(bytes, 0, expected) : bytes;
}
