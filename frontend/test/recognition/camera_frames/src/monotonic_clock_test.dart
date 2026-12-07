import 'package:quickseek/recognition/camera_frames/src/monotonic_clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Horloge dont le temps « réel » suit la liste [ticks].
  MonotonicClock clockReading(List<int> ticks) {
    var index = 0;
    return MonotonicClock(elapsedMs: () => ticks[index++]);
  }

  test('suit le temps réel quand il avance', () {
    final clock = clockReading([3, 8, 20]);

    expect([clock.next(), clock.next(), clock.next()], [3, 8, 20]);
  });

  test('ajoute 1 ms quand deux images arrivent dans la même milliseconde', () {
    final clock = clockReading([5, 5, 5]);

    expect([clock.next(), clock.next(), clock.next()], [5, 6, 7]);
  });

  test('ne recule jamais', () {
    final clock = clockReading([9, 3]);

    expect([clock.next(), clock.next()], [9, 10]);
  });
}
