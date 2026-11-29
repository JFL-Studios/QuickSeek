import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/format.dart';
import '../../../data/models/settings.dart';

/// One editable setting, generated from its definition.
class SettingField extends StatelessWidget {
  const SettingField({
    super.key,
    required this.def,
    required this.value,
    required this.language,
    required this.onChanged,
    this.error,
  });

  final SettingDef def;
  final Object? value;
  final String language;
  final ValueChanged<Object> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = def.label.of(language).isEmpty ? def.key : def.label.of(language);
    final description = def.description.of(language);
    final current = value;
    final Widget? editor = switch (def.type) {
      'int' => _IntEditor(
        def: def,
        label: label,
        value: current is num ? current.toInt() : def.min ?? 0,
        onChanged: onChanged,
      ),
      'enum' => _EnumEditor(
        def: def,
        value: '$current',
        language: language,
        onChanged: onChanged,
      ),
      'enum_list' => _EnumListEditor(
        def: def,
        value: [if (current is List) ...current.map((v) => '$v')],
        language: language,
        onChanged: onChanged,
      ),
      'int_list' => _IntListEditor(
        def: def,
        label: label,
        value: [
          if (current is List)
            for (final v in current)
              if (v is num) v.toInt(),
        ],
        onChanged: onChanged,
      ),
      _ => null,
    };
    // A type this version does not know is not editable.
    if (editor == null && def.type != 'bool') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: QsSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (def.type == 'bool')
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: context.qs.forest,
              title: Text(label, style: text.titleMedium),
              subtitle: description.isEmpty ? null : Text(description, style: text.bodySmall),
              value: current == true,
              onChanged: onChanged,
            )
          else ...[
            Text(label, style: text.titleMedium),
            if (description.isNotEmpty) Text(description, style: text.bodySmall),
            const SizedBox(height: QsSpace.s),
            ?editor,
          ],
          if (error case final message?)
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: text.bodyMedium?.copyWith(color: context.qs.beaconText),
              ),
            ),
        ],
      ),
    );
  }
}

class _IntEditor extends StatelessWidget {
  const _IntEditor({
    required this.def,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final SettingDef def;
  final String label;
  final int value;
  final ValueChanged<Object> onChanged;

  String _format(int v) {
    if (!def.key.endsWith('Sec')) return '$v';
    return v < 60 ? '$v s' : formatDuration(Duration(seconds: v));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final min = def.min ?? 0;
    final rawMax = def.max ?? 100;
    final max = rawMax > min ? rawMax : min + 1;
    final step = max - min > 60 ? 5 : 1;
    final shown = value.clamp(min, max);
    void change(int next) {
      final clamped = next.clamp(min, max);
      if (clamped != value) onChanged(clamped);
    }

    return Row(
      children: [
        IconButton(
          tooltip: 'Diminuer : $label',
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          color: c.forest,
          icon: const Icon(LucideIcons.minus, size: 20),
          onPressed: shown > min ? () => change(shown - step) : null,
        ),
        Expanded(
          child: Slider(
            value: shown.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: ((max - min) / step).ceil(),
            activeColor: c.forest,
            inactiveColor: c.kraft,
            label: _format(shown),
            semanticFormatterCallback: (v) => '$label : ${_format(v.round())}',
            onChanged: (v) => change(min + ((v - min) / step).round() * step),
          ),
        ),
        IconButton(
          tooltip: 'Augmenter : $label',
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          color: c.forest,
          icon: const Icon(LucideIcons.plus, size: 20),
          onPressed: shown < max ? () => change(shown + step) : null,
        ),
        SizedBox(
          width: 56,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(_format(value), style: QsType.display(24, color: c.bark)),
          ),
        ),
      ],
    );
  }
}

class _EnumEditor extends StatelessWidget {
  const _EnumEditor({
    required this.def,
    required this.value,
    required this.language,
    required this.onChanged,
  });

  final SettingDef def;
  final String value;
  final String language;
  final ValueChanged<Object> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    if (def.options.isEmpty) return const SizedBox.shrink();
    final known = def.options.any((o) => o.value == value);
    return SegmentedButton<String>(
      direction: def.options.length > 2 ? Axis.vertical : Axis.horizontal,
      showSelectedIcon: false,
      emptySelectionAllowed: !known,
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(QsSpace.minTap, QsSpace.minTap),
        foregroundColor: c.bark,
        selectedForegroundColor: c.linen,
        selectedBackgroundColor: c.forest,
        side: BorderSide(color: c.kraft, width: 1.5),
      ),
      segments: [
        for (final option in def.options)
          ButtonSegment(
            value: option.value,
            label: Text(
              option.label.of(language).isEmpty ? option.value : option.label.of(language),
            ),
          ),
      ],
      selected: {if (known) value},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) onChanged(selection.first);
      },
    );
  }
}

class _EnumListEditor extends StatelessWidget {
  const _EnumListEditor({
    required this.def,
    required this.value,
    required this.language,
    required this.onChanged,
  });

  final SettingDef def;
  final List<String> value;
  final String language;
  final ValueChanged<Object> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return Wrap(
      spacing: QsSpace.s,
      runSpacing: QsSpace.s,
      children: [
        for (final option in def.options)
          FilterChip(
            label: Text(
              option.label.of(language).isEmpty ? option.value : option.label.of(language),
            ),
            selected: value.contains(option.value),
            showCheckmark: true,
            checkmarkColor: c.linen,
            selectedColor: c.forest,
            backgroundColor: c.linen,
            side: BorderSide(color: c.kraft, width: 1.5),
            labelStyle: QsType.body(
              14,
              weight: 600,
              color: value.contains(option.value) ? c.linen : c.bark,
            ),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onSelected: (selected) {
              // At least one option stays selected.
              if (!selected && value.length <= (def.minItems ?? 1)) return;
              onChanged([
                for (final o in def.options)
                  if (o.value == option.value ? selected : value.contains(o.value)) o.value,
              ]);
            },
          ),
      ],
    );
  }
}

class _IntListEditor extends StatefulWidget {
  const _IntListEditor({
    required this.def,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final SettingDef def;
  final String label;
  final List<int> value;
  final ValueChanged<Object> onChanged;

  @override
  State<_IntListEditor> createState() => _IntListEditorState();
}

class _IntListEditorState extends State<_IntListEditor> {
  late List<TextEditingController> _controllers = _build();

  List<TextEditingController> _build() => [
    for (final v in widget.value) TextEditingController(text: v < 0 ? '' : '$v'),
  ];

  /// An empty field reads as −1, which is refused by the draft validation.
  List<int> get _typed => [for (final c in _controllers) int.tryParse(c.text) ?? -1];

  @override
  void didUpdateWidget(_IntListEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (listEquals(_typed, widget.value)) return;
    final old = _controllers;
    _controllers = _build();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in old) {
        c.dispose();
      }
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final def = widget.def;
    final canAdd = widget.value.length < (def.maxItems ?? 5);
    final canRemove = widget.value.length > (def.minItems ?? 1);
    final style = TextButton.styleFrom(
      foregroundColor: c.forest,
      minimumSize: const Size(QsSpace.minTap, QsSpace.minTap),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, controller) in _controllers.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: QsSpace.s),
            child: TextField(
              key: ObjectKey(controller),
              controller: controller,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter('${def.max ?? 1000}'.length),
              ],
              decoration: InputDecoration(labelText: ordinal(i + 1), suffixText: 'pts'),
              onChanged: (_) => widget.onChanged(_typed),
            ),
          ),
        Wrap(
          children: [
            if (canAdd)
              TextButton.icon(
                style: style,
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('Ajouter un rang'),
                onPressed: () => widget.onChanged([
                  ...widget.value,
                  widget.value.isEmpty ? def.min ?? 0 : widget.value.last,
                ]),
              ),
            if (canRemove)
              TextButton.icon(
                style: style,
                icon: const Icon(LucideIcons.minus, size: 18),
                label: const Text('Retirer le dernier'),
                onPressed: () =>
                    widget.onChanged(widget.value.sublist(0, widget.value.length - 1)),
              ),
          ],
        ),
      ],
    );
  }
}
