import 'dart:typed_data';

import 'package:mediapipe_vision/mediapipe_vision.dart';

import 'nv21_to_rgb.dart';

/// Formats de pixels produits par la caméra et acceptés par [CameraFrame].
enum FramePixelFormat {
  /// 4 octets par pixel, une seule plane. Format natif iOS.
  bgra8888,

  /// Plane Y (width * height) suivie d'une plane VU entrelacée sous-échantillonnée
  /// 2x2. Format demandé sur Android.
  nv21,
}

/// Une image de la caméra, indépendante du plugin `camera`.
///
/// C'est l'unité échangée entre le [FrameHub] et les modules de
/// reconnaissance. Une même instance est partagée entre tous les consommateurs :
/// elle ne doit pas être modifiée.
final class CameraFrame {
  CameraFrame({
    required this.bytes,
    required this.width,
    required this.height,
    required this.bytesPerRow,
    required this.format,
    required this.rotationDegrees,
    required this.isMirrored,
    required this.timestampMs,
  }) {
    if (width <= 0 || height <= 0) {
      throw ArgumentError('Dimensions invalides : ${width}x$height.');
    }
    if (rotationDegrees % 90 != 0 || rotationDegrees < 0 || rotationDegrees >= 360) {
      throw ArgumentError.value(
        rotationDegrees,
        'rotationDegrees',
        'Doit valoir 0, 90, 180 ou 270.',
      );
    }
    if (timestampMs < 0) {
      throw ArgumentError.value(timestampMs, 'timestampMs', 'Doit être positif.');
    }
    _checkBuffer();
  }

  /// Vérifie dès la création que le tampon correspond aux dimensions, pour
  /// qu'une image mal formée échoue ici plutôt que dans MediaPipe.
  void _checkBuffer() {
    final (minRowLength, expectedLength) = switch (format) {
      FramePixelFormat.bgra8888 => (width * 4, bytesPerRow * height),
      // Plane Y (height lignes) puis plane VU (height / 2 lignes).
      FramePixelFormat.nv21 => (width, bytesPerRow * height + bytesPerRow * (height ~/ 2)),
    };
    if (bytesPerRow < minRowLength) {
      throw ArgumentError.value(bytesPerRow, 'bytesPerRow', 'Minimum $minRowLength.');
    }
    if (bytes.length != expectedLength) {
      throw ArgumentError(
        'Tampon ${format.name} de ${bytes.length} octets, $expectedLength attendus '
        'pour ${width}x$height (bytesPerRow: $bytesPerRow).',
      );
    }
  }

  /// Pixels bruts, dans le format [format].
  final Uint8List bytes;

  /// Dimensions de l'image telle que livrée par le capteur (avant rotation).
  final int width;
  final int height;

  /// Longueur d'une ligne en octets (peut inclure du padding).
  final int bytesPerRow;

  final FramePixelFormat format;

  /// Rotation horaire à appliquer pour obtenir une image « à l'endroit ».
  /// À passer tel quel au paramètre `rotationDegrees` des tâches MediaPipe.
  ///
  /// Attention : MediaPipe retourne ses coordonnées dans le repère de l'image
  /// d'entrée, donc *avant* cette rotation.
  final int rotationDegrees;

  /// `true` si l'image est déjà inversée gauche-droite (caméra avant sur iOS).
  final bool isMirrored;

  /// Horodatage en millisecondes, strictement croissant d'une image à l'autre.
  /// Utilisable directement comme `timestampMilliseconds` MediaPipe.
  final int timestampMs;

  /// L'image au format MediaPipe.
  ///
  /// La conversion (coûteuse sur Android) est faite au premier appel puis
  /// mémorisée : plusieurs modules qui reçoivent la même image ne la
  /// convertissent qu'une fois. Idéalement, appelez-la dans
  /// `VisionImage.deferred(frame.toVisionImage)` pour ne jamais convertir une
  /// image que MediaPipe abandonne.
  VisionImage toVisionImage() => _visionImage ??= _convert();

  VisionImage? _visionImage;

  VisionImage _convert() => switch (format) {
    FramePixelFormat.bgra8888 => VisionImage.fromPixels(
      pixels: bytes,
      width: width,
      height: height,
      format: VisionPixelFormat.bgra,
      bytesPerRow: bytesPerRow,
    ),
    FramePixelFormat.nv21 => VisionImage.fromPixels(
      pixels: nv21ToRgb(bytes, width: width, height: height, bytesPerRow: bytesPerRow),
      width: width,
      height: height,
      format: VisionPixelFormat.rgb,
    ),
  };

  @override
  String toString() =>
      'CameraFrame(${width}x$height ${format.name}, rot=$rotationDegrees, '
      'mirrored=$isMirrored, t=${timestampMs}ms)';
}
