import 'dart:typed_data';

/// Convertit une image NV21 en RGB 8 bits (3 octets par pixel, sans padding).
///
/// Utilise la conversion BT.601 « video range » en arithmétique entière, qui
/// correspond à ce que produisent les caméras Android.
///
/// [bytesPerRow] est la longueur d'une ligne de la plane Y comme de la plane
/// VU (la plane VU contient width/2 paires VU par ligne, plus le padding).
Uint8List nv21ToRgb(Uint8List nv21, {required int width, required int height, int? bytesPerRow}) {
  final stride = bytesPerRow ?? width;
  if (width <= 0 || height <= 0 || width.isOdd || height.isOdd) {
    throw ArgumentError('NV21 exige des dimensions paires et positives : ${width}x$height.');
  }
  if (stride < width) {
    throw ArgumentError.value(bytesPerRow, 'bytesPerRow', 'Inférieur à la largeur.');
  }
  final uvOffset = stride * height;
  final expectedLength = uvOffset + stride * (height ~/ 2);
  if (nv21.length < expectedLength) {
    throw ArgumentError(
      'Tampon NV21 trop court : ${nv21.length} octets, $expectedLength attendus.',
    );
  }

  final rgb = Uint8List(width * height * 3);
  var out = 0;
  for (var y = 0; y < height; y++) {
    final yRow = y * stride;
    final uvRow = uvOffset + (y >> 1) * stride;
    for (var x = 0; x < width; x++) {
      final c = 298 * (nv21[yRow + x] - 16);
      final uvIndex = uvRow + (x & ~1);
      final e = nv21[uvIndex] - 128; // V (Cr)
      final d = nv21[uvIndex + 1] - 128; // U (Cb)

      rgb[out++] = _clamp((c + 409 * e + 128) >> 8);
      rgb[out++] = _clamp((c - 100 * d - 208 * e + 128) >> 8);
      rgb[out++] = _clamp((c + 516 * d + 128) >> 8);
    }
  }
  return rgb;
}

int _clamp(int value) => value < 0 ? 0 : (value > 255 ? 255 : value);
