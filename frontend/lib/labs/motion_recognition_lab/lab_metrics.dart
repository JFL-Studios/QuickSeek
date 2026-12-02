import 'dart:collection';

/// Statistiques de performance des derniers résultats d'analyse de pose.
class LabMetrics {
  /// Durée sur laquelle on calcule les moyennes.
  static const window = Duration(seconds: 2);

  final Queue<({Duration at, Duration analysisTime})> _samples = Queue();
  final Stopwatch _clock = Stopwatch()..start();

  /// Nombre de résultats reçus par seconde (FPS effectifs du modèle).
  double get resultsPerSecond => _samples.length / (window.inMilliseconds / 1000);

  /// Temps d'analyse moyen sur la fenêtre, ou `null` sans résultat récent.
  Duration? get averageAnalysisTime {
    if (_samples.isEmpty) return null;
    final total = _samples.fold(Duration.zero, (sum, sample) => sum + sample.analysisTime);
    return total ~/ _samples.length;
  }

  void addResult(Duration analysisTime) {
    final now = _clock.elapsed;
    _samples.addLast((at: now, analysisTime: analysisTime));
    while (_samples.isNotEmpty && now - _samples.first.at > window) {
      _samples.removeFirst();
    }
  }

  void reset() => _samples.clear();
}
