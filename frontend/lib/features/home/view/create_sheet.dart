import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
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
  final _nickname = TextEditingController();
  bool _demo = false;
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
    ref.listen(sessionControllerProvider, (_, session) {
      if (session != null) closeOwnSheet(context);
    });
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        QsSpace.screen,
        QsSpace.s,
        QsSpace.screen,
        QsSpace.screen,
      ),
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
          if (kDebugMode) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: c.forest,
              title: const Text('Mode démo'),
              subtitle: const Text("Débogage : 3 balises d'intérieur de 45 s"),
              value: _demo,
              onChanged: _busy ? null : (value) => setState(() => _demo = value),
            ),
            const SizedBox(height: QsSpace.s),
          ],
          NicknameForm(
            controller: _nickname,
            autofocus: true,
            submitLabel: 'Monter le camp',
            submitIcon: LucideIcons.tent,
            onBusyChanged: (busy) => setState(() => _busy = busy),
            onSubmit: (nickname) => ref
                .read(sessionControllerProvider.notifier)
                .create(nickname, preset: _demo ? 'demo' : 'classic'),
            onSuccess: () => closeOwnSheet(context),
          ),
        ],
      ),
    );
  }
}
