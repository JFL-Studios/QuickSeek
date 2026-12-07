import 'package:quickseek/recognition/camera_frames/src/hold_orientation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_gravity.dart';

void main() {
  late HoldOrientationDetector detector;

  setUp(() => detector = HoldOrientationDetector());

  test('reste en portrait quand le téléphone est tenu droit', () {
    expect(detector.update(upright), HoldOrientation.portrait);
  });

  test('passe en paysage quand le téléphone est tourné, d’un côté ou de l’autre', () {
    expect(detector.update(sideways), HoldOrientation.landscape);
    expect(HoldOrientationDetector().update(sidewaysOtherSide), HoldOrientation.landscape);
  });

  test('ne change pas d’état autour de la diagonale (hystérésis)', () {
    expect(detector.update(tiltedAt(50)), HoldOrientation.portrait);

    detector.update(sideways);
    expect(detector.update(tiltedAt(40)), HoldOrientation.landscape);
  });

  test('revient en portrait quand le téléphone est redressé', () {
    detector.update(sideways);

    expect(detector.update(upright), HoldOrientation.portrait);
  });

  test('garde l’état précédent quand le téléphone est à plat', () {
    detector.update(sideways);

    expect(detector.update(flat), HoldOrientation.landscape);
  });
}
