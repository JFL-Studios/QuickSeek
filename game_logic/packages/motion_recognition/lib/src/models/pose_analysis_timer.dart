/// Mesure le temps d'analyse de chaque image soumise à un modèle de pose.
///
/// En mode live, le résultat d'une image arrive plus tard, identifié par son
/// horodatage : on note l'heure d'envoi de chaque horodatage, puis on calcule
/// l'écart à la réception. Les images abandonnées ne reçoivent jamais de
/// résultat ; leurs entrées sont oubliées dès qu'un résultat plus récent
/// arrive.
class PoseAnalysisTimer {
  /// [elapsed] permet d'injecter une source de temps dans les tests.
  PoseAnalysisTimer({Duration Function()? elapsed}) : _elapsed = elapsed ?? _stopwatchSource();

  final Duration Function() _elapsed;
  final Map<int, Duration> _sentAt = {};

  /// À appeler au moment où l'image [timestampMs] est soumise.
  void markSent(int timestampMs) => _sentAt[timestampMs] = _elapsed();

  /// Durée d'analyse de l'image [timestampMs], ou [Duration.zero] si son envoi
  /// n'a pas été noté.
  Duration markReceived(int timestampMs) {
    final sentAt = _sentAt[timestampMs];
    _sentAt.removeWhere((timestamp, _) => timestamp <= timestampMs);
    return sentAt == null ? Duration.zero : _elapsed() - sentAt;
  }

  static Duration Function() _stopwatchSource() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }
}
