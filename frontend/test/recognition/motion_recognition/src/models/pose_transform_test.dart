import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

void main() {
  const x = 0.2;
  const y = 0.7;

  void expectPoint((double, double) actual, double expectedU, double expectedV) {
    expect(actual.$1, closeTo(expectedU, 1e-9));
    expect(actual.$2, closeTo(expectedV, 1e-9));
  }

  group('PoseTransform.apply (4 rotations × miroir)', () {
    test('0° sans et avec miroir', () {
      const normal = PoseTransform(quarterTurns: 0, mirrorHorizontally: false);
      const mirrored = PoseTransform(quarterTurns: 0, mirrorHorizontally: true);

      expectPoint(normal.apply(x, y), 0.2, 0.7);
      expectPoint(mirrored.apply(x, y), 0.8, 0.7);
    });

    test('90° sans et avec miroir', () {
      final normal = PoseTransform.fromDegrees(rotationDegrees: 90, mirrorHorizontally: false);
      final mirrored = PoseTransform.fromDegrees(rotationDegrees: 90, mirrorHorizontally: true);

      expectPoint(normal.apply(x, y), 1 - y, x);
      expectPoint(mirrored.apply(x, y), y, x);
    });

    test('180° sans et avec miroir', () {
      final normal = PoseTransform.fromDegrees(rotationDegrees: 180, mirrorHorizontally: false);
      final mirrored = PoseTransform.fromDegrees(rotationDegrees: 180, mirrorHorizontally: true);

      expectPoint(normal.apply(x, y), 1 - x, 1 - y);
      expectPoint(mirrored.apply(x, y), x, 1 - y);
    });

    test('270° sans miroir et cas validé Pixel 9 Pro (270° + miroir => (1-y, 1-x))', () {
      final normal = PoseTransform.fromDegrees(rotationDegrees: 270, mirrorHorizontally: false);
      final pixelFront = PoseTransform.fromDegrees(rotationDegrees: 270, mirrorHorizontally: true);

      expectPoint(normal.apply(x, y), y, 1 - x);
      expectPoint(pixelFront.apply(x, y), 1 - y, 1 - x);
    });

    test('refuse une rotation qui n’est pas un multiple de 90', () {
      expect(() => PoseTransform.fromDegrees(rotationDegrees: 45), throwsArgumentError);
    });
  });

  group('PoseTransform.forFrame et PoseTransformConfig', () {
    test('Android caméra avant : miroir activé car le flux n’est pas inversé', () {
      final transform = PoseTransform.forFrame(
        frameRotationDegrees: 270,
        frameIsMirrored: false,
        lensDirection: CameraLensDirection.front,
      );

      expect(transform, const PoseTransform(quarterTurns: 3, mirrorHorizontally: true));
    });

    test('iOS caméra avant : pas de miroir supplémentaire car le flux est déjà inversé', () {
      final transform = PoseTransform.forFrame(
        frameRotationDegrees: 0,
        frameIsMirrored: true,
        lensDirection: CameraLensDirection.front,
      );

      expect(transform, const PoseTransform(quarterTurns: 0, mirrorHorizontally: false));
    });

    test('caméra arrière : jamais de miroir', () {
      final transform = PoseTransform.forFrame(
        frameRotationDegrees: 90,
        frameIsMirrored: false,
        lensDirection: CameraLensDirection.back,
      );

      expect(transform, const PoseTransform(quarterTurns: 1, mirrorHorizontally: false));
    });

    test('les surcharges manuelles de PoseTransformConfig priment sur le calcul auto', () {
      const config = PoseTransformConfig(
        lensDirection: CameraLensDirection.front,
        quarterTurnsOverride: 2,
        mirrorOverride: false,
      );

      final resolved = config.resolve(frameRotationDegrees: 270, frameIsMirrored: false);
      expect(resolved, const PoseTransform(quarterTurns: 2, mirrorHorizontally: false));
    });
  });
}
