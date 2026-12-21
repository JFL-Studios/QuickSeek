import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';

/// Constructeurs d'images de test, pour que les tests ne décrivent que ce
/// qu'ils vérifient.

/// Valeurs YUV (BT.601 video range) de couleurs de référence.
typedef Yuv = ({int y, int u, int v});

const Yuv yuvWhite = (y: 235, u: 128, v: 128);
const Yuv yuvBlack = (y: 16, u: 128, v: 128);
const Yuv yuvRed = (y: 81, u: 90, v: 240);

/// Tampon NV21 d'une seule couleur, sans padding.
Uint8List solidNv21({required int width, required int height, required Yuv color}) {
  final ySize = width * height;
  final bytes = Uint8List(ySize + ySize ~/ 2)..fillRange(0, ySize, color.y);
  for (var i = ySize; i < bytes.length; i += 2) {
    bytes[i] = color.v; // NV21 : V puis U
    bytes[i + 1] = color.u;
  }
  return bytes;
}

/// Le pixel numéro [index] (ordre de lecture) d'un tampon RGB.
List<int> rgbPixel(Uint8List rgb, int index) => rgb.sublist(index * 3, index * 3 + 3);

/// Une image BGRA 2x2 valide, pour les tests qui ne regardent pas les pixels.
CameraFrame bgraFrame({int timestampMs = 0, int rotationDegrees = 0}) => CameraFrame(
  bytes: Uint8List(16),
  width: 2,
  height: 2,
  bytesPerRow: 8,
  format: FramePixelFormat.bgra8888,
  rotationDegrees: rotationDegrees,
  isMirrored: false,
  timestampMs: timestampMs,
);

/// Une image NV21 2x2 d'une seule couleur.
CameraFrame nv21Frame({Yuv color = yuvWhite}) => CameraFrame(
  bytes: solidNv21(width: 2, height: 2, color: color),
  width: 2,
  height: 2,
  bytesPerRow: 2,
  format: FramePixelFormat.nv21,
  rotationDegrees: 0,
  isMirrored: false,
  timestampMs: 0,
);

/// Une [CameraImage] à une seule plane, comme celles livrées par le plugin.
CameraImage singlePlaneCameraImage(
  ImageFormatGroup group, {
  required int width,
  required int height,
  required int bytesPerRow,
  required int length,
}) => CameraImage.fromPlatformInterface(
  CameraImageData(
    format: CameraImageFormat(group, raw: 0),
    width: width,
    height: height,
    planes: [CameraImagePlane(bytes: Uint8List(length), bytesPerRow: bytesPerRow)],
  ),
);
