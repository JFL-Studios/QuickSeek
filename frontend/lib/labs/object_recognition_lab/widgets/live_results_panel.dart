import 'package:material_ui/material_ui.dart';

import '../lab_controller.dart';
import 'formatting.dart';

/// Ce que voit le modèle en temps réel : confiance pour l'objet recherché,
/// stabilité, performances et tous les labels de la dernière image.
class LiveResultsPanel extends StatelessWidget {
  const LiveResultsPanel({required this.controller, super.key});

  final LabController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.error case final error?) {
      return Text('Erreur : $error', style: TextStyle(color: Theme.of(context).colorScheme.error));
    }
    if (!controller.camera.isHeldCorrectly.value) {
      return const Text('Détection en pause : tenez le téléphone à la verticale.');
    }
    final progress = controller.lastProgress;
    if (controller.isStarting || progress == null) {
      return const Text('En attente des premiers résultats…');
    }

    final metrics = controller.metrics;
    final target = controller.target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Gauge(
          label: 'Confiance ${target.displayName}',
          value: progress.confidence,
          threshold: controller.minConfidence,
        ),
        const SizedBox(height: 8),
        Text('Maximum observé depuis le démarrage : ${percent(controller.peakConfidence)}'),
        const SizedBox(height: 8),
        _Gauge(label: 'Stabilité', value: progress.stability),
        const SizedBox(height: 8),
        Text(
          '${metrics.resultsPerSecond.toStringAsFixed(1)} analyses/s · '
          'temps moyen ${metrics.averageAnalysisTime == null ? '—' : milliseconds(metrics.averageAnalysisTime!)}',
        ),
        const SizedBox(height: 12),
        Text(
          'Labels vus (modèle ${target.modelId})',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final recognition in progress.result.recognitions)
          _LabelRow(
            label: recognition.label,
            score: recognition.score,
            isTargetLabel: target.labels.contains(recognition.label),
          ),
        if (progress.result.recognitions.isEmpty) const Text('Aucun label au-dessus de 10 %.'),
      ],
    );
  }
}

/// Une barre de progression, avec un repère facultatif pour le seuil.
class _Gauge extends StatelessWidget {
  const _Gauge({required this.label, required this.value, this.threshold});

  final String label;
  final double value;
  final double? threshold;

  @override
  Widget build(BuildContext context) {
    final reached = threshold == null || value >= threshold!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label : ${percent(value)}${threshold == null ? '' : ' (seuil ${percent(threshold!)})'}',
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              LinearProgressIndicator(
                value: value,
                minHeight: 10,
                color: reached ? Colors.green : Colors.orange,
              ),
              if (threshold != null)
                Positioned(
                  left: constraints.maxWidth * threshold! - 1,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 2, color: Colors.white),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LabelRow extends StatelessWidget {
  const _LabelRow({required this.label, required this.score, required this.isTargetLabel});

  final String label;
  final double score;
  final bool isTargetLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Icon(
          isTargetLabel ? Icons.check_circle : Icons.circle_outlined,
          size: 16,
          color: isTargetLabel ? Colors.green : null,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
        Text(percent(score)),
      ],
    ),
  );
}
