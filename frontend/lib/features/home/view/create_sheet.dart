import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/models/mission.dart';
import '../../../data/models/settings.dart';
import '../../../logic/providers.dart';
import 'nickname_form.dart';

Future<void> showCreateSheet(BuildContext context) =>
    showQsSheet<void>(context, builder: (_) => const CreateSheet());

class CreateSheet extends ConsumerStatefulWidget {
  const CreateSheet({super.key});

  @override
  ConsumerState<CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends ConsumerState<CreateSheet> {
  static const _fallbackPresets = <Preset>[
    Preset(
      id: 'classic',
      label: LocalizedText(fr: 'Classique', en: 'Classic'),
      description: LocalizedText(
        fr: '5 manches en extérieur de 120 secondes.',
        en: '5 outdoor rounds of 120 seconds.',
      ),
      settings: Settings(),
    ),
    Preset(
      id: 'quick',
      label: LocalizedText(fr: 'Rapide', en: 'Quick'),
      description: LocalizedText(
        fr: '3 manches de 60 secondes avec entracte court.',
        en: '3 rounds of 60 seconds with a short intermission.',
      ),
      settings: Settings(roundCount: 3, roundDurationSec: 60, intermissionSec: 5),
    ),
    Preset(
      id: 'demo',
      label: LocalizedText(fr: 'Démo', en: 'Demo'),
      description: LocalizedText(
        fr: '3 manches en intérieur faciles de 45 secondes.',
        en: '3 easy indoor rounds of 45 seconds.',
      ),
      settings: Settings(
        missionPools: ['indoor'],
        roundCount: 3,
        roundDurationSec: 45,
        maxDifficulty: 1,
      ),
    ),
    Preset(
      id: 'motion',
      label: LocalizedText(fr: 'Mouvements', en: 'Motion'),
      description: LocalizedText(
        fr: '4 défis sportifs et gestuels (6-7, jumping jacks, sauts, push-ups) de 60 secondes.',
        en: '4 movement challenges (6-7, jumping jacks, jumps, push-ups) of 60 seconds.',
      ),
      settings: Settings(
        missionPools: ['motion'],
        roundCount: 4,
        roundDurationSec: 60,
        intermissionSec: 5,
      ),
    ),
  ];

  final _nickname = TextEditingController();
  String _presetId = 'classic';
  bool _busy = false;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final schema = ref.watch(settingsSchemaProvider);
    final language = ref.watch(languageProvider);
    final remotePresets = schema.valueOrNull?.presets;
    final presets = (remotePresets != null && remotePresets.isNotEmpty)
        ? remotePresets
        : _fallbackPresets;
    final selected = presets.firstWhere((p) => p.id == _presetId, orElse: () => presets.first);
    final description = selected.description.of(language);

    ref.listen(sessionControllerProvider, (_, session) {
      if (session != null) closeOwnSheet(context);
    });
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(QsSpace.screen, QsSpace.s, QsSpace.screen, QsSpace.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('LANCER UNE EXPÉDITION', style: text.titleLarge),
          const SizedBox(height: QsSpace.xs),
          Text(
            'Tu seras le guide : tu choisis les balises et tu donnes le départ.',
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
          const SizedBox(height: QsSpace.l),
          Text('MODE DE JEU', style: text.labelSmall),
          const SizedBox(height: QsSpace.s),
          Wrap(
            spacing: QsSpace.s,
            runSpacing: QsSpace.s,
            children: [
              for (final preset in presets)
                ChoiceChip(
                  label: Text(
                    preset.label.of(language).isEmpty ? preset.id : preset.label.of(language),
                  ),
                  selected: selected.id == preset.id,
                  showCheckmark: false,
                  selectedColor: c.forest,
                  backgroundColor: c.linen,
                  side: BorderSide(color: c.kraft, width: 1.5),
                  labelStyle: QsType.body(
                    14,
                    weight: 600,
                    color: selected.id == preset.id ? c.linen : c.bark,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  tooltip: preset.description.of(language),
                  onSelected: _busy ? null : (_) => setState(() => _presetId = preset.id),
                ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: QsSpace.s),
            Text(description, style: text.bodySmall?.copyWith(color: c.muted)),
          ],
          const SizedBox(height: QsSpace.l),
          NicknameForm(
            controller: _nickname,
            autofocus: true,
            submitLabel: 'Monter le camp',
            submitIcon: LucideIcons.tent,
            onBusyChanged: (busy) => setState(() => _busy = busy),
            onSubmit: (nickname) =>
                ref.read(sessionControllerProvider.notifier).create(nickname, preset: selected.id),
            onSuccess: () => closeOwnSheet(context),
          ),
        ],
      ),
    );
  }
}
