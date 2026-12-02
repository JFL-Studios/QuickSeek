import 'dart:typed_data';

import 'package:quickseek/recognition/camera_frames/src/nv21_to_rgb.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_images.dart';

void main() {
  Uint8List convertSolid(Yuv color) =>
      nv21ToRgb(solidNv21(width: 2, height: 2, color: color), width: 2, height: 2);

  test('convertit les couleurs de référence BT.601', () {
    expect(rgbPixel(convertSolid(yuvWhite), 0), [255, 255, 255]);
    expect(rgbPixel(convertSolid(yuvBlack), 0), [0, 0, 0]);
    expect(rgbPixel(convertSolid(yuvRed), 3), [255, 0, 0]);
  });

  test('chaque paire VU colore un bloc de 2x2 pixels', () {
    // Image 4x2 : bloc de gauche rouge, bloc de droite gris neutre.
    final nv21 = Uint8List.fromList([
      81, 81, 126, 126, // ligne Y 0
      81, 81, 126, 126, // ligne Y 1
      240, 90, 128, 128, // V0 U0 | V1 U1
    ]);

    final rgb = nv21ToRgb(nv21, width: 4, height: 2);

    expect(rgb.length, 4 * 2 * 3);
    expect(rgbPixel(rgb, 0), [255, 0, 0]);
    expect(rgbPixel(rgb, 5), [255, 0, 0]);
    final grey = rgbPixel(rgb, 2);
    expect(grey[0] == grey[1] && grey[1] == grey[2], isTrue);
  });

  test('ignore le padding de fin de ligne', () {
    final nv21 = Uint8List.fromList([
      235, 235, 0, 0, // ligne Y 0 + 2 octets de padding
      235, 235, 0, 0, // ligne Y 1 + padding
      128, 128, 0, 0, // ligne VU + padding
    ]);

    final rgb = nv21ToRgb(nv21, width: 2, height: 2, bytesPerRow: 4);

    expect(rgb.length, 12);
    expect(rgb, everyElement(255));
  });

  test('refuse un tampon trop court', () {
    expect(() => nv21ToRgb(Uint8List(5), width: 2, height: 2), throwsArgumentError);
  });

  test('refuse des dimensions impaires', () {
    expect(() => nv21ToRgb(Uint8List(100), width: 3, height: 2), throwsArgumentError);
  });
}
