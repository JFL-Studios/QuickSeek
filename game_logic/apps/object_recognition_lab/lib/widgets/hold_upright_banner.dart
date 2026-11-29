import 'package:material_ui/material_ui.dart';

/// Affiché par-dessus la caméra quand le téléphone n'est pas tenu à la
/// verticale : la détection est alors suspendue.
class HoldUprightBanner extends StatelessWidget {
  const HoldUprightBanner({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black.withValues(alpha: 0.7),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.screen_rotation, size: 64, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            'Tenez le téléphone à la verticale',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text('Détection en pause', style: TextStyle(color: Colors.white70)),
        ],
      ),
    ),
  );
}
