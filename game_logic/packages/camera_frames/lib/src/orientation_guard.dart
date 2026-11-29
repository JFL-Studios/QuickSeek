import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'hold_orientation.dart';

/// Surveille comment le téléphone est tenu et indique s'il l'est dans
/// l'orientation [expected].
///
/// Sert quand l'interface est verrouillée : si le joueur tourne le téléphone,
/// les images arrivent couchées aux modèles, qui se trompent. Le garde permet
/// de suspendre la détection et d'afficher un message.
class OrientationGuard {
  /// [gravity] permet d'injecter des mesures dans les tests ; par défaut,
  /// l'accéléromètre de l'appareil.
  OrientationGuard({required this.expected, Stream<GravityReading> Function()? gravity})
    : _gravity = gravity ?? deviceGravity,
      _detector = HoldOrientationDetector(initial: expected);

  final HoldOrientation expected;
  final Stream<GravityReading> Function() _gravity;
  final HoldOrientationDetector _detector;
  final ValueNotifier<bool> _isHeldCorrectly = ValueNotifier(true);
  StreamSubscription<GravityReading>? _subscription;

  /// `true` tant que le téléphone est tenu dans l'orientation attendue.
  ValueListenable<bool> get isHeldCorrectly => _isHeldCorrectly;

  /// Commence à lire le capteur. Sans effet si c'est déjà le cas.
  void start() => _subscription ??= _gravity().listen(_onReading);

  /// Arrête de lire le capteur (par exemple quand la caméra est en pause).
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> dispose() async {
    await stop();
    _isHeldCorrectly.dispose();
  }

  void _onReading(GravityReading reading) =>
      _isHeldCorrectly.value = _detector.update(reading) == expected;
}

/// La gravité mesurée par l'accéléromètre de l'appareil, environ 15 fois par
/// seconde : assez pour réagir vite, sans coût notable.
Stream<GravityReading> deviceGravity() =>
    accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
        .map((event) => (x: event.x, y: event.y, z: event.z));
