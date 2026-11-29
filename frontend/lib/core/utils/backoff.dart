import 'dart:math';

/// Reconnection backoff: 0 s, 0.5 s, 1 s, 2 s, 4 s, then 5 s with ±20% jitter.
class Backoff {
  Backoff({Random? random}) : _random = random ?? Random();

  static const _stepsMs = <int>[0, 500, 1000, 2000, 4000, 5000];

  final Random _random;
  int _attempt = 0;

  Duration next() {
    final idx = _attempt < _stepsMs.length ? _attempt : _stepsMs.length - 1;
    _attempt++;
    final baseMs = _stepsMs[idx];
    if (baseMs == 0) return Duration.zero;
    final factor = 0.8 + _random.nextDouble() * 0.4;
    return Duration(milliseconds: (baseMs * factor).round());
  }

  void reset() => _attempt = 0;
}
