import 'package:camera/camera.dart';
import 'package:quickseek/recognition/camera_frames/src/frame_orientation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

int rotation(
  TargetPlatform platform,
  CameraLensDirection lens,
  DeviceOrientation device, {
  int sensor = 90,
}) => frameRotationDegrees(
  platform: platform,
  sensorOrientation: sensor,
  lensDirection: lens,
  deviceOrientation: device,
);

void main() {
  group('Android', () {
    const android = TargetPlatform.android;

    test('caméra arrière (capteur 90°)', () {
      expect(rotation(android, CameraLensDirection.back, DeviceOrientation.portraitUp), 90);
      expect(rotation(android, CameraLensDirection.back, DeviceOrientation.landscapeLeft), 0);
      expect(rotation(android, CameraLensDirection.back, DeviceOrientation.portraitDown), 270);
      expect(rotation(android, CameraLensDirection.back, DeviceOrientation.landscapeRight), 180);
    });

    test('caméra avant (capteur 270°)', () {
      expect(
        rotation(android, CameraLensDirection.front, DeviceOrientation.portraitUp, sensor: 270),
        270,
      );
      expect(
        rotation(android, CameraLensDirection.front, DeviceOrientation.landscapeLeft, sensor: 270),
        0,
      );
    });

    test("les images ne sont pas inversées", () {
      expect(frameIsMirrored(platform: android, lensDirection: CameraLensDirection.front), isFalse);
    });
  });

  group('iOS', () {
    const ios = TargetPlatform.iOS;

    test('les images arrivent déjà droites', () {
      for (final device in DeviceOrientation.values) {
        expect(rotation(ios, CameraLensDirection.back, device), 0);
        expect(rotation(ios, CameraLensDirection.front, device), 0);
      }
    });

    test('la caméra avant est inversée', () {
      expect(frameIsMirrored(platform: ios, lensDirection: CameraLensDirection.front), isTrue);
      expect(frameIsMirrored(platform: ios, lensDirection: CameraLensDirection.back), isFalse);
    });
  });
}
