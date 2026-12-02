import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import '../lab_controller.dart';
import 'formatting.dart';

/// Réglages du test : objet recherché, seuil, règle de stabilité, caméra.
class ControlsPanel extends StatelessWidget {
  const ControlsPanel({required this.controller, super.key});

  final LabController controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: _TargetSelector(controller: controller)),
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
      if (controller.target.note case final note?)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(note, style: Theme.of(context).textTheme.bodySmall),
        ),
      const SizedBox(height: 8),
      _ThresholdSlider(controller: controller),
      _StabilityRuleEditor(controller: controller),
    ],
  );
}

class _TargetSelector extends StatelessWidget {
  const _TargetSelector({required this.controller});

  final LabController controller;

  @override
  Widget build(BuildContext context) => DropdownButton<CatalogObject>(
    isExpanded: true,
    value: controller.target,
    onChanged: (object) {
      if (object != null) controller.selectTarget(object);
    },
    items: [
      for (final object in controller.catalog)
        DropdownMenuItem(
          value: object,
          child: Text('${object.isEnabled ? '★ ' : ''}${object.displayName} · ${object.modelId}'),
        ),
    ],
  );
}

/// Le seuil n'est appliqué qu'au relâchement, pour ne pas redémarrer le défi
/// à chaque pixel de glissement.
class _ThresholdSlider extends StatefulWidget {
  const _ThresholdSlider({required this.controller});

  final LabController controller;

  @override
  State<_ThresholdSlider> createState() => _ThresholdSliderState();
}

class _ThresholdSliderState extends State<_ThresholdSlider> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final value = _dragValue ?? controller.minConfidence;
    final catalogValue = controller.target.minConfidence;
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            'Seuil ${percent(value)}'
            '${controller.isThresholdModified ? '\n(catalogue ${percent(catalogValue)})' : ''}',
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 0.05,
            max: 0.95,
            divisions: 18,
            onChanged: (newValue) => setState(() => _dragValue = newValue),
            onChangeEnd: (newValue) {
              setState(() => _dragValue = null);
              controller.setMinConfidence(newValue);
            },
          ),
        ),
      ],
    );
  }
}

class _StabilityRuleEditor extends StatelessWidget {
  const _StabilityRuleEditor({required this.controller});

  final LabController controller;

  @override
  Widget build(BuildContext context) {
    final rule = controller.rule;

    void update({int? requiredHits, int? windowSize}) {
      final hits = requiredHits ?? rule.requiredHits;
      final window = windowSize ?? rule.windowSize;
      if (hits < 1 || window < hits) return;
      controller.setRule(StabilityRule(requiredHits: hits, windowSize: window));
    }

    return Row(
      children: [
        const Text('Validation'),
        const Spacer(),
        _Stepper(
          value: rule.requiredHits,
          onChanged: (value) => update(requiredHits: value),
        ),
        const Text(' sur '),
        _Stepper(
          value: rule.windowSize,
          onChanged: (value) => update(windowSize: value),
        ),
        const Text(' résultats'),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: () => onChanged(value - 1),
        icon: const Icon(Icons.remove),
      ),
      Text('$value'),
      IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: () => onChanged(value + 1),
        icon: const Icon(Icons.add),
      ),
    ],
  );
}
