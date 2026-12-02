import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import 'formatting.dart';

/// Affiché par-dessus la caméra quand l'objet est confirmé.
class RecognizedBanner extends StatelessWidget {
  const RecognizedBanner({
    required this.recognized,
    required this.timeToRecognize,
    required this.onRestart,
    super.key,
  });

  final ObjectRecognized recognized;
  final Duration? timeToRecognize;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: Colors.green.withValues(alpha: 0.75),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 64, color: Colors.white),
            const SizedBox(height: 8),
            Text('${recognized.target.displayName} reconnu', style: textTheme.headlineSmall),
            Text(
              'Confiance ${percent(recognized.confidence)}'
              '${timeToRecognize == null ? '' : ' · en ${seconds(timeToRecognize!)}'}',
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
