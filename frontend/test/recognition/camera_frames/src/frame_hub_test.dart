import 'package:camera/camera.dart';
import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_camera_platform.dart';
import '../support/test_consumers.dart';
import '../support/test_images.dart';

void main() {
  late FrameHub hub;

  setUp(() => hub = FrameHub());

  test('diffuse la même image à tous les consommateurs', () {
    final first = RecordingConsumer();
    final second = RecordingConsumer();
    hub
      ..addConsumer(first)
      ..addConsumer(second);
    final frame = bgraFrame();

    hub.publish(frame);

    expect(first.frames, [frame]);
    expect(second.frames, [frame]);
  });

  test('ignore une double inscription du même consommateur', () {
    final consumer = RecordingConsumer();
    hub
      ..addConsumer(consumer)
      ..addConsumer(consumer);

    hub.publish(bgraFrame());

    expect(consumer.frames, hasLength(1));
  });

  test("n'envoie plus rien à un consommateur retiré", () {
    final consumer = RecordingConsumer();
    hub
      ..addConsumer(consumer)
      ..removeConsumer(consumer);

    hub.publish(bgraFrame());

    expect(consumer.frames, isEmpty);
    expect(hub.hasConsumers, isFalse);
  });

  test("l'erreur d'un consommateur est signalée sans priver les autres de l'image", () {
    final reported = <FlutterErrorDetails>[];
    final previousHandler = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = previousHandler);

    final healthy = RecordingConsumer();
    hub
      ..addConsumer(FailingConsumer())
      ..addConsumer(healthy);

    hub.publish(bgraFrame());

    expect(healthy.frames, hasLength(1));
    expect(reported, hasLength(1));
  });

  group('recommendedImageFormatGroup', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('NV21 sur Android', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(FrameHub.recommendedImageFormatGroup, ImageFormatGroup.nv21);
    });

    test('BGRA sur iOS', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(FrameHub.recommendedImageFormatGroup, ImageFormatGroup.bgra8888);
    });
  });

  group('start / stop', () {
    late FakeCameraPlatform platform;

    setUp(() => CameraPlatform.instance = platform = FakeCameraPlatform());

    Future<CameraController> initializedController(ImageFormatGroup format) async {
      final controller = CameraController(
        FakeCameraPlatform.back,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: format,
      );
      await controller.initialize();
      addTearDown(controller.dispose);
      return controller;
    }

    test('diffuse les images du contrôleur, puis plus rien après stop', () async {
      final consumer = RecordingConsumer();
      hub.addConsumer(consumer);
      await hub.start(await initializedController(FrameHub.recommendedImageFormatGroup));

      platform.emitFrame(0);
      await Future<void>.delayed(Duration.zero);
      await hub.stop();
      platform.emitFrame(0);
      await Future<void>.delayed(Duration.zero);

      expect(consumer.frames, hasLength(1));
      expect(hub.isStreaming, isFalse);
    });

    test('ignore les images de la caméra tant qu’il est suspendu', () async {
      final consumer = RecordingConsumer();
      hub.addConsumer(consumer);
      await hub.start(await initializedController(FrameHub.recommendedImageFormatGroup));

      hub.isSuspended = true;
      platform.emitFrame(0);
      await Future<void>.delayed(Duration.zero);
      expect(consumer.frames, isEmpty);

      hub.isSuspended = false;
      platform.emitFrame(0);
      await Future<void>.delayed(Duration.zero);
      expect(consumer.frames, hasLength(1));
    });

    test('refuse un contrôleur qui n’est pas au format recommandé', () async {
      final controller = await initializedController(ImageFormatGroup.yuv420);

      await expectLater(hub.start(controller), throwsArgumentError);
      expect(hub.isStreaming, isFalse);
    });

    test('refuse un contrôleur non initialisé', () async {
      final controller = CameraController(FakeCameraPlatform.back, ResolutionPreset.low);

      await expectLater(hub.start(controller), throwsStateError);
    });
  });
}
