import 'dart:collection';

/// Règle anti-faux-positifs : l'objet est confirmé lorsqu'il est présent dans
/// au moins [requiredHits] des [windowSize] derniers résultats d'analyse.
///
/// Exemple avec la règle par défaut (3 sur 5) : un faux positif isolé ne
/// suffit pas, mais un objet tenu devant la caméra est confirmé même si le
/// modèle le « rate » sur une image de temps en temps.
final class StabilityRule {
  const StabilityRule({this.requiredHits = 3, this.windowSize = 5})
    : assert(requiredHits > 0, 'requiredHits doit être positif'),
      assert(windowSize >= requiredHits, 'windowSize doit être ≥ requiredHits');

  final int requiredHits;
  final int windowSize;

  @override
  String toString() => '$requiredHits sur $windowSize';
}

/// Suit la présence d'un objet au fil des résultats et décide quand elle est
/// confirmée, selon une [StabilityRule]. Logique pure, sans dépendance.
class PresenceValidator {
  PresenceValidator(this.rule);

  final StabilityRule rule;
  final Queue<bool> _window = Queue();
  int _hits = 0;

  /// `true` dès que la règle est satisfaite.
  bool get isConfirmed => _hits >= rule.requiredHits;

  /// Avancement vers la confirmation, de 0 à 1 (utile pour une jauge).
  double get stability => (_hits / rule.requiredHits).clamp(0, 1).toDouble();

  /// Enregistre si l'objet est présent dans le dernier résultat et retourne
  /// [isConfirmed].
  bool record({required bool isPresent}) {
    _window.addLast(isPresent);
    if (isPresent) _hits++;
    if (_window.length > rule.windowSize && _window.removeFirst()) _hits--;
    return isConfirmed;
  }

  /// Oublie tous les résultats enregistrés.
  void reset() {
    _window.clear();
    _hits = 0;
  }
}
