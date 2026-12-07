import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import 'formatting.dart';

/// Affiché par-dessus la caméra quand le défi de mouvement est accompli.
class CompletedBanner extends StatelessWidget {
  const CompletedBanner({required this.completed, required this.onRestart, super.key});

  final MotionCompleted completed;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: Colors.green.withValues(alpha: 0.78),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 64, color: Colors.white),
            const SizedBox(height: 8),
            Text('${completed.target.displayName} réussi !', style: textTheme.headlineSmall),
            Text(
              '${completed.completedReps} rép. · +${completed.basePoints} pts · '
              'en ${seconds(completed.elapsed)}',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRestart, child: const Text('Recommencer')),
          ],
        ),
      ),
    );
  }
}
