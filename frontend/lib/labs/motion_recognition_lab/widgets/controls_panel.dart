import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../lab_controller.dart';

/// Réglages du labo : mouvement choisi, répétitions, caméra et calibration
/// d'orientation/miroir en direct.
class ControlsPanel extends StatelessWidget {
  const ControlsPanel({required this.controller, super.key});

  final LabController controller;

  @override
  Widget build(BuildContext context) {
    final config = controller.transformConfig;
    final drawLabel = config.quarterTurnsOverride == null
        ? 'Dessin : auto'
        : 'Dessin : ${config.quarterTurnsOverride! * 90}°';
    final mirrorLabel = switch (config.mirrorOverride) {
      null => 'Miroir : auto',
      true => 'Miroir : oui',
      false => 'Miroir : non',
    };
    final sentLabel = controller.sentRotationOverride == null
        ? 'Modèle : auto'
        : 'Modèle : ${controller.sentRotationOverride}°';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _MotionSelector(controller: controller)),
            IconButton(
              tooltip: 'Changer de caméra',
              onPressed: controller.switchLens,
              icon: const Icon(Icons.cameraswitch),
            ),
            IconButton(
              tooltip: 'Recommencer',
              onPressed: controller.isStarting ? null : controller.restart,
              icon: const Icon(Icons.replay),
            ),
          ],
        ),
        if (controller.selectedMotion.instruction case final instruction?)
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 6),
            child: Text(instruction, style: Theme.of(context).textTheme.bodySmall),
          ),
        if (!controller.isFreeMode)
          Row(
            children: [
              const Text('Répétitions cible'),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.setTargetReps(controller.targetReps - 1),
                icon: const Icon(Icons.remove),
              ),
              Text('${controller.targetReps}'),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.setTargetReps(controller.targetReps + 1),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            ActionChip(
              avatar: const Icon(Icons.rotate_right, size: 16),
              label: Text(drawLabel),
              onPressed: controller.cycleDrawRotation,
            ),
            ActionChip(
              avatar: const Icon(Icons.flip, size: 16),
              label: Text(mirrorLabel),
              onPressed: controller.cycleMirror,
            ),
            ActionChip(
              avatar: const Icon(Icons.tune, size: 16),
              label: Text(sentLabel),
              onPressed: controller.cycleSentRotation,
            ),
            ActionChip(
              avatar: const Icon(Icons.restart_alt, size: 16),
              label: const Text('Auto'),
              onPressed: controller.resetCalibration,
            ),
          ],
        ),
      ],
    );
  }
}

class _MotionSelector extends StatelessWidget {
  const _MotionSelector({required this.controller});

  final LabController controller;

  @override
  Widget build(BuildContext context) => DropdownButton<MotionDefinition>(
    isExpanded: true,
    value: controller.selectedMotion,
    onChanged: (motion) {
      if (motion != null) controller.selectMotion(motion);
    },
    items: [
      for (final motion in controller.motions)
        DropdownMenuItem(
          value: motion,
          child: Text(
            motion.basePoints > 0
                ? '${motion.displayName} · ${motion.basePoints} pts'
                : motion.displayName,
          ),
        ),
    ],
  );
}
