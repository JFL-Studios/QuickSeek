import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/object_recognition/src/models/analysis_region.dart';

void main() {
  test('centre un carré dont le côté est une fraction du plus petit côté', () {
    // 640x480, fraction 0,5 : carré de 240 px.
    final region = centeredSquareRegion(width: 640, height: 480, fraction: 0.5);

    expect(region.left, closeTo(200 / 640, 1e-9));
    expect(region.right, closeTo(440 / 640, 1e-9));
    expect(region.top, closeTo(120 / 480, 1e-9));
    expect(region.bottom, closeTo(360 / 480, 1e-9));
  });

  test('couvre le même carré de pixels une fois l’image tournée de 90°', () {
    final landscape = centeredSquareRegion(width: 640, height: 480, fraction: 0.7);
    final portrait = centeredSquareRegion(width: 480, height: 640, fraction: 0.7);

    double widthPx(double left, double right, int size) => (right - left) * size;
    expect(widthPx(landscape.left, landscape.right, 640), closeTo(336, 1e-9));
    expect(widthPx(landscape.top, landscape.bottom, 480), closeTo(336, 1e-9));
    expect(portrait.left, closeTo(landscape.top, 1e-9));
    expect(portrait.top, closeTo(landscape.left, 1e-9));
  });

  test('une fraction de 1 donne le plus grand carré centré', () {
    final region = centeredSquareRegion(width: 400, height: 400, fraction: 1);

    expect([region.left, region.top, region.right, region.bottom], [0, 0, 1, 1]);
  });

  test('refuse une fraction hors de ]0, 1]', () {
    expect(() => centeredSquareRegion(width: 4, height: 4, fraction: 0), throwsArgumentError);
    expect(() => centeredSquareRegion(width: 4, height: 4, fraction: 1.5), throwsArgumentError);
  });
}
