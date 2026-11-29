import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
import '../../../logic/providers.dart';
import 'nickname_form.dart';

Future<void> showCreateSheet(BuildContext context) =>
    showQsSheet<void>(context, builder: (_) => const CreateSheet());

/// Only asks for a nickname: the guide sets up the game in the base camp
/// (settings sheet), so the session starts with the server's defaults.
class CreateSheet extends ConsumerStatefulWidget {
  const CreateSheet({super.key});

  @override
  ConsumerState<CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends ConsumerState<CreateSheet> {
  final _nickname = TextEditingController();

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    ref.listen(sessionControllerProvider, (_, session) {
      if (session != null) closeOwnSheet(context);
    });
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(QsSpace.screen, QsSpace.s, QsSpace.screen, QsSpace.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.createTitle, style: text.titleLarge),
          const SizedBox(height: QsSpace.xs),
          Text(l10n.createHint, style: text.bodyMedium?.copyWith(color: c.muted)),
          const SizedBox(height: QsSpace.l),
          NicknameForm(
            controller: _nickname,
            autofocus: true,
            submitLabel: l10n.setUpCamp,
            submitIcon: LucideIcons.tent,
            onSubmit: (nickname) => ref.read(sessionControllerProvider.notifier).create(nickname),
            onSuccess: () => closeOwnSheet(context),
          ),
        ],
      ),
    );
  }
}
