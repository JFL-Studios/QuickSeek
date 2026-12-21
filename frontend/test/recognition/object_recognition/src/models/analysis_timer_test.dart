import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/object_recognition/src/models/analysis_timer.dart';

void main() {
  late Duration now;
  late AnalysisTimer timer;

  setUp(() {
    now = Duration.zero;
    timer = AnalysisTimer(elapsed: () => now);
  });

  test('mesure le temps entre l’envoi et la réception d’une image', () {
    timer.markSent(1);
    now = const Duration(milliseconds: 35);

    expect(timer.markReceived(1), const Duration(milliseconds: 35));
  });

  test('retourne zéro pour une image dont l’envoi n’a pas été noté', () {
    expect(timer.markReceived(42), Duration.zero);
  });

  test('oublie les images abandonnées dès qu’un résultat plus récent arrive', () {
    timer
      ..markSent(1) // abandonnée par le modèle
      ..markSent(2);
    now = const Duration(milliseconds: 10);
    timer.markReceived(2);

    expect(timer.markReceived(1), Duration.zero);
  });
}
