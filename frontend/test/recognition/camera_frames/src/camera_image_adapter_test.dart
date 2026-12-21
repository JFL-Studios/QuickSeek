import 'package:camera/camera.dart';
import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:quickseek/recognition/camera_frames/src/camera_image_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_images.dart';

void main() {
  CameraFrame adapt(CameraImage image) =>
      cameraFrameFromCameraImage(image, rotationDegrees: 90, isMirrored: true, timestampMs: 7);

  test('BGRA : garde le padding de ligne et retire les octets en trop en fin de tampon', () {
    final image = singlePlaneCameraImage(
      ImageFormatGroup.bgra8888,
      width: 2,
      height: 2,
      bytesPerRow: 12, // 8 octets de pixels + 4 de padding
      length: 12 * 2 + 16, // 16 octets superflus en fin de tampon
    );

    final frame = adapt(image);

    expect(frame.format, FramePixelFormat.bgra8888);
    expect(frame.bytesPerRow, 12);
    expect(frame.bytes.length, 24);
  });

  test('NV21 : lit l’unique plane', () {
    final image = singlePlaneCameraImage(
      ImageFormatGroup.nv21,
      width: 2,
      height: 2,
      bytesPerRow: 2,
      length: 6,
    );

    expect(adapt(image).format, FramePixelFormat.nv21);
  });

  test('NV21 : retire les octets superflus en fin de tampon (camera_android_camerax)', () {
    final image = singlePlaneCameraImage(
      ImageFormatGroup.nv21,
      width: 720,
      height: 480,
      bytesPerRow: 720,
      length: 541392, // taille livrée par Pixel 9 Pro (ySize avec padding + VU)
    );

    final frame = adapt(image);

    expect(frame.format, FramePixelFormat.nv21);
    expect(frame.bytes.length, 518400);
  });

  test('transmet rotation, miroir et horodatage', () {
    final image = singlePlaneCameraImage(
      ImageFormatGroup.nv21,
      width: 2,
      height: 2,
      bytesPerRow: 2,
      length: 6,
    );

    final frame = adapt(image);

    expect(frame.rotationDegrees, 90);
    expect(frame.isMirrored, isTrue);
    expect(frame.timestampMs, 7);
  });

  test('refuse le YUV420 multi-plane en indiquant la solution', () {
    final image = singlePlaneCameraImage(
      ImageFormatGroup.yuv420,
      width: 2,
      height: 2,
      bytesPerRow: 2,
      length: 6,
    );

    expect(
      () => adapt(image),
      throwsA(
        isA<UnsupportedError>().having(
          (error) => error.message,
          'message',
          contains('recommendedImageFormatGroup'),
        ),
      ),
    );
  });
}
