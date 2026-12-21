/// Horloge en millisecondes garantissant des valeurs strictement croissantes.
///
/// MediaPipe refuse deux images avec le même horodatage ; deux images arrivées
/// dans la même milliseconde reçoivent donc `t` puis `t + 1`.
class MonotonicClock {
  /// [elapsedMs] permet d'injecter une source de temps dans les tests.
  MonotonicClock({int Function()? elapsedMs}) : _elapsedMs = elapsedMs ?? _stopwatchSource();

  final int Function() _elapsedMs;
  int _last = -1;

  int next() {
    final now = _elapsedMs();
    _last = now > _last ? now : _last + 1;
    return _last;
  }

  static int Function() _stopwatchSource() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsedMilliseconds;
  }
}
