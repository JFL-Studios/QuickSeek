import 'dart:collection';

/// Keeps a 5-sample sliding window average of `serverTime - localTime`.
class ClockOffsetTracker {
  ClockOffsetTracker({this.maxSamples = 5, DateTime Function()? localNow})
    : _localNow = localNow ?? (() => DateTime.now().toUtc());

  final int maxSamples;
  final DateTime Function() _localNow;
  final _samples = Queue<int>();

  Duration get offset {
    if (_samples.isEmpty) return Duration.zero;
    final sum = _samples.fold<int>(0, (a, b) => a + b);
    return Duration(milliseconds: (sum / _samples.length).round());
  }

  Duration record(DateTime serverTime) {
    final deltaMs = serverTime.toUtc().difference(_localNow().toUtc()).inMilliseconds;
    _samples.addLast(deltaMs);
    while (_samples.length > maxSamples) {
      _samples.removeFirst();
    }
    return offset;
  }

  void reset() => _samples.clear();
}
