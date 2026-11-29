import 'package:material_ui/material_ui.dart';

import '../lab_controller.dart';
import 'formatting.dart';

/// Mesures en direct : avancement du défi, état interne du détecteur, FPS,
/// latence, nombre de points et paramètres effectifs de transformation.
class LiveResultsPanel extends StatelessWidget {
  const LiveResultsPanel({required this.controller, super.key});

  final LabController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.error case final error?) {
      return Text('Erreur : $error', style: TextStyle(color: Theme.of(context).colorScheme.error));
    }
    final progress = controller.lastProgress;
    if (controller.isStarting || progress == null) {
      return const Text('En attente des premières poses…');
    }

    final pose = progress.pose;
    final metrics = controller.metrics;
    final avg = metrics.averageAnalysisTime;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!controller.isFreeMode) ...[
          Text(
            progress.isWarmingUp
                ? '${controller.selectedMotion.displayName} : Préparation…'
                : '${controller.selectedMotion.displayName} : '
                      '${progress.completedReps} / ${progress.targetReps}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress.isWarmingUp ? null : progress.progress,
            minHeight: 12,
            color: progress.isWarmingUp
                ? Colors.amber
                : (progress.step.isCompleted ? Colors.green : Colors.tealAccent),
          ),
          const SizedBox(height: 8),
        ],
        Text('Détecteur : ${progress.debugState}'),
        const SizedBox(height: 6),
        Text(
          '${metrics.resultsPerSecond.toStringAsFixed(1)} FPS · '
          'latence ${avg == null ? '—' : milliseconds(avg)} · '
          'points ${pose.landmarks.length}/33',
        ),
        const SizedBox(height: 4),
        Text(
          'frame.rot=${pose.frameRotationDegrees}° · '
          'modèle=${pose.sentRotationDegrees}° · '
          'dessin=${pose.transform.rotationDegrees}° · '
          'miroir=${pose.transform.mirrorHorizontally} '
          '(flux=${pose.frameIsMirrored})',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
