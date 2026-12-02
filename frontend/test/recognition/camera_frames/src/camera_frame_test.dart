import 'dart:typed_data';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';

import '../support/test_images.dart';

void main() {
  group('validation à la construction', () {
    CameraFrame build({int rotationDegrees = 0, int bytesPerRow = 8, int length = 16}) =>
        CameraFrame(
          bytes: Uint8List(length),
          width: 2,
          height: 2,
          bytesPerRow: bytesPerRow,
          format: FramePixelFormat.bgra8888,
          rotationDegrees: rotationDegrees,
          isMirrored: false,
          timestampMs: 0,
        );

    test('accepte une image cohérente', () {
      expect(build, returnsNormally);
    });

    test('refuse une rotation qui n’est pas un multiple de 90', () {
      expect(() => build(rotationDegrees: 45), throwsArgumentError);
    });

    test('refuse une ligne plus courte que la largeur', () {
      expect(() => build(bytesPerRow: 4, length: 8), throwsArgumentError);
    });

    test('refuse un tampon dont la taille ne correspond pas aux dimensions', () {
      expect(() => build(length: 15), throwsArgumentError);
    });
  });

  group('toVisionImage', () {
    test('transmet le BGRA sans conversion', () {
      final image = bgraFrame().toVisionImage();

      expect(image.format, VisionPixelFormat.bgra);
      expect(image.bytesPerRow, 8);
    });

    test('convertit le NV21 en RGB', () {
      final image = nv21Frame(color: yuvWhite).toVisionImage();

      expect(image.format, VisionPixelFormat.rgb);
      expect(image.pixels, everyElement(255));
    });

    test('ne convertit qu’une fois la même image', () {
      final frame = nv21Frame();

      expect(identical(frame.toVisionImage(), frame.toVisionImage()), isTrue);
    });
  });
}
