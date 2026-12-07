import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/object_recognition/src/validation/presence_validator.dart';

void main() {
  /// Enregistre une suite de présences (true) et d'absences (false) et
  /// retourne l'état de confirmation après chacune.
  List<bool> feed(PresenceValidator validator, List<bool> observations) => [
    for (final isPresent in observations) validator.record(isPresent: isPresent),
  ];

  test('confirme après le nombre requis de présences consécutives', () {
    final validator = PresenceValidator(const StabilityRule(requiredHits: 3, windowSize: 5));

    expect(feed(validator, [true, true, true]), [false, false, true]);
  });

  test('tolère des absences ponctuelles dans la fenêtre', () {
    final validator = PresenceValidator(const StabilityRule(requiredHits: 3, windowSize: 5));

    expect(feed(validator, [true, false, true, false, true]), [false, false, false, false, true]);
  });

  test('ne confirme pas des présences trop espacées', () {
    final validator = PresenceValidator(const StabilityRule(requiredHits: 3, windowSize: 5));

    // Au plus 2 présences dans n'importe quelles 5 observations consécutives.
    feed(validator, [true, false, false, false, true, false, false, false, true]);

    expect(validator.isConfirmed, isFalse);
  });

  test('un faux positif isolé ne suffit pas', () {
    final validator = PresenceValidator(const StabilityRule());

    feed(validator, [false, false, true, false, false]);

    expect(validator.isConfirmed, isFalse);
  });

  test('stability progresse de 0 à 1', () {
    final validator = PresenceValidator(const StabilityRule(requiredHits: 4, windowSize: 4));

    expect(validator.stability, 0);
    feed(validator, [true, true]);
    expect(validator.stability, 0.5);
    feed(validator, [true, true]);
    expect(validator.stability, 1);
  });

  test('reset oublie les observations', () {
    final validator = PresenceValidator(const StabilityRule(requiredHits: 2, windowSize: 2));
    feed(validator, [true, true]);

    validator.reset();

    expect(validator.isConfirmed, isFalse);
    expect(validator.stability, 0);
  });
}
