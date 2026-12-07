import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:quickseek/recognition/camera_frames/src/orientation_guard.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_gravity.dart';

void main() {
  late StreamController<GravityReading> gravity;
  late OrientationGuard guard;

  setUp(() {
    gravity = StreamController.broadcast();
    guard = OrientationGuard(expected: HoldOrientation.portrait, gravity: () => gravity.stream);
  });

  tearDown(() => guard.dispose());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  test('considère le téléphone bien tenu avant la première mesure', () {
    expect(guard.isHeldCorrectly.value, isTrue);
  });

  test('signale un téléphone tenu dans la mauvaise orientation, puis redressé', () async {
    guard.start();

    gravity.add(sideways);
    await flush();
    expect(guard.isHeldCorrectly.value, isFalse);

    gravity.add(upright);
    await flush();
    expect(guard.isHeldCorrectly.value, isTrue);
  });

  test('ne lit plus le capteur une fois arrêté', () async {
    guard.start();
    await guard.stop();

    gravity.add(sideways);
    await flush();

    expect(guard.isHeldCorrectly.value, isTrue);
    expect(gravity.hasListener, isFalse);
  });

  test('start est sans effet s’il est déjà démarré', () {
    var subscriptions = 0;
    final counted = OrientationGuard(
      expected: HoldOrientation.portrait,
      gravity: () {
        subscriptions++;
        return gravity.stream;
      },
    );
    addTearDown(counted.dispose);

    counted
      ..start()
      ..start();

    expect(subscriptions, 1);
  });
}
