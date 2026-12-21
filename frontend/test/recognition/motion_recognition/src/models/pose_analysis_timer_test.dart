import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

void main() {
  test('mesure le temps écoulé entre envoi et réception', () {
    var now = Duration.zero;
    final timer = PoseAnalysisTimer(elapsed: () => now);

    timer.markSent(10);
    now = const Duration(milliseconds: 52);

    expect(timer.markReceived(10), const Duration(milliseconds: 52));
  });

  test('retourne Duration.zero pour un horodatage inconnu et purge les anciens', () {
    var now = Duration.zero;
    final timer = PoseAnalysisTimer(elapsed: () => now);

    timer.markSent(1);
    now = const Duration(milliseconds: 10);
    timer.markSent(2);
    now = const Duration(milliseconds: 60);

    expect(timer.markReceived(2), const Duration(milliseconds: 50));
    // L'image 1 abandonnée a été purgée à la réception de 2.
    expect(timer.markReceived(1), Duration.zero);
  });
}
