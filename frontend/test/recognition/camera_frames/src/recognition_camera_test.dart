import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_camera_platform.dart';
import '../support/test_gravity.dart';
import '../support/test_consumers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCameraPlatform platform;
  late RecognitionCamera camera;
  late RecordingConsumer consumer;

  setUp(() {
    platform = FakeCameraPlatform();
    CameraPlatform.instance = platform;
    camera = RecognitionCamera();
    consumer = RecordingConsumer();
    camera.hub.addConsumer(consumer);
  });

  tearDown(() => camera.dispose());

  /// Laisse le temps aux images simulées de traverser les streams.
  Future<void> flush() => Future<void>.delayed(Duration.zero);

  test('ouvre la caméra demandée avec le format recommandé et diffuse ses images', () async {
    await camera.open(CameraLensDirection.back);

    expect(camera.controller.value?.value.isInitialized, isTrue);
    expect(platform.created.single, FakeCameraPlatform.back);
    expect(platform.formats[0], FrameHub.recommendedImageFormatGroup);

    platform.emitFrame(0);
    await flush();

    // Environnement de test = Android : capteur 90°, appareil en portrait.
    expect(consumer.frames.single.rotationDegrees, 90);
    expect(consumer.frames.single.format, FramePixelFormat.nv21);
  });

  test('sans orientation imposée, la caméra suit l’appareil', () async {
    await camera.open(CameraLensDirection.back);

    expect(platform.lockedOrientations, isEmpty);
    expect(camera.controller.value?.value.lockedCaptureOrientation, isNull);
  });

  test('verrouille l’orientation demandée à chaque ouverture de caméra', () async {
    final lockedCamera = RecognitionCamera(
      lockedOrientation: DeviceOrientation.portraitUp,
      gravitySource: () => const Stream.empty(),
    );
    addTearDown(lockedCamera.dispose);

    await lockedCamera.open(CameraLensDirection.back);
    await lockedCamera.open(CameraLensDirection.front);

    expect(platform.lockedOrientations, {
      0: DeviceOrientation.portraitUp,
      1: DeviceOrientation.portraitUp,
    });
    expect(
      lockedCamera.controller.value?.value.lockedCaptureOrientation,
      DeviceOrientation.portraitUp,
    );
  });

  group('tenue du téléphone (avec lockedOrientation)', () {
    late StreamController<GravityReading> gravity;
    late RecognitionCamera lockedCamera;
    late RecordingConsumer lockedConsumer;

    setUp(() {
      gravity = StreamController.broadcast();
      lockedCamera = RecognitionCamera(
        lockedOrientation: DeviceOrientation.portraitUp,
        gravitySource: () => gravity.stream,
      );
      lockedConsumer = RecordingConsumer();
      lockedCamera.hub.addConsumer(lockedConsumer);
    });

    tearDown(() => lockedCamera.dispose());

    test('suspend la détection en paysage et la reprend en portrait', () async {
      await lockedCamera.open(CameraLensDirection.back);

      gravity.add(sideways);
      await flush();
      platform.emitFrame(0);
      await flush();
      expect(lockedCamera.isHeldCorrectly.value, isFalse);
      expect(lockedConsumer.frames, isEmpty);

      gravity.add(upright);
      await flush();
      platform.emitFrame(0);
      await flush();
      expect(lockedCamera.isHeldCorrectly.value, isTrue);
      expect(lockedConsumer.frames, hasLength(1));
    });

    test('ne lit le capteur que lorsque la caméra est ouverte', () async {
      expect(gravity.hasListener, isFalse);

      await lockedCamera.open(CameraLensDirection.back);
      expect(gravity.hasListener, isTrue);

      await lockedCamera.pause();
      expect(gravity.hasListener, isFalse);
    });
  });

  test('sans lockedOrientation, le téléphone est toujours considéré bien tenu', () async {
    await camera.open(CameraLensDirection.back);

    expect(camera.isHeldCorrectly.value, isTrue);
  });

  test('changer de caméra libère la précédente et garde les consommateurs', () async {
    await camera.open(CameraLensDirection.back);
    await camera.open(CameraLensDirection.front);

    expect(platform.openCameraIds, [1]);
    expect(camera.controller.value?.description, FakeCameraPlatform.front);

    platform.emitFrame(1);
    await flush();
    expect(consumer.frames, hasLength(1));
  });

  test('pause libère la caméra, resume rouvre la même direction', () async {
    await camera.open(CameraLensDirection.front);

    await camera.pause();
    expect(camera.controller.value, isNull);
    expect(platform.openCameraIds, isEmpty);
    expect(camera.lensDirection, CameraLensDirection.front);

    await camera.resume();
    expect(platform.openCameraIds, [1]);
    expect(platform.created.last, FakeCameraPlatform.front);
  });

  test('resume sans caméra ouverte ne fait rien', () async {
    await camera.resume();
    expect(platform.created, isEmpty);
  });

  test("utilise la première caméra si la direction demandée n'existe pas", () async {
    platform = FakeCameraPlatform(cameras: [FakeCameraPlatform.front]);
    CameraPlatform.instance = platform;

    await camera.open(CameraLensDirection.back);

    expect(camera.controller.value?.description, FakeCameraPlatform.front);
  });

  test('signale un appareil sans caméra', () async {
    platform = FakeCameraPlatform(cameras: []);
    CameraPlatform.instance = platform;

    await expectLater(camera.open(CameraLensDirection.back), throwsStateError);
  });

  test('les appels rapprochés sont exécutés dans l’ordre sans se chevaucher', () async {
    final calls = [
      camera.open(CameraLensDirection.back),
      camera.pause(),
      camera.resume(),
      camera.open(CameraLensDirection.front),
    ];
    await Future.wait(calls);

    expect(platform.created, [
      FakeCameraPlatform.back,
      FakeCameraPlatform.back,
      FakeCameraPlatform.front,
    ]);
    expect(platform.openCameraIds, [2]);
  });

  test("un échec d'ouverture libère le contrôleur et n'empêche pas de réessayer", () async {
    platform.nextInitializationError = CameraException('CameraAccessDenied', 'refusé');

    await expectLater(
      camera.open(CameraLensDirection.back),
      throwsA(isA<CameraException>().having((e) => e.code, 'code', 'CameraAccessDenied')),
    );
    expect(camera.controller.value, isNull);
    expect(platform.openCameraIds, isEmpty);

    await camera.open(CameraLensDirection.back);
    expect(camera.controller.value?.value.isInitialized, isTrue);
  });

  test('dispose libère la caméra et refuse les appels suivants', () async {
    await camera.open(CameraLensDirection.back);

    await camera.dispose();

    expect(platform.openCameraIds, isEmpty);
    expect(() => camera.open(CameraLensDirection.back), throwsStateError);
    await camera.dispose(); // idempotent
  });
}
