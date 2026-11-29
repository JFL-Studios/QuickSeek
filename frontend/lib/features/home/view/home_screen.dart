import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/models/session.dart';
import '../../../logic/contracts.dart';
import '../../../logic/providers.dart';
import 'create_sheet.dart';
import 'join_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  ActiveSession? _resumable;
  bool _resuming = false;
  bool _discarding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _consumeMessage();
      _consumePendingCode();
      _findResumable();
    });
  }

  void _consumeMessage() {
    final message = ref.read(homeMessageProvider);
    if (message == null) return;
    ref.read(homeMessageProvider.notifier).state = null;
    showQsMessage(context, message);
  }

  void _consumePendingCode() {
    final code = ref.read(pendingJoinCodeProvider);
    if (code == null) return;
    ref.read(pendingJoinCodeProvider.notifier).state = null;
    // A new link replaces whatever sheet is open above this screen.
    final home = ModalRoute.of(context);
    if (home != null && home.isActive && !home.isCurrent) {
      Navigator.of(context).popUntil((route) => route == home);
    }
    showJoinSheet(context, initialCode: code);
  }

  /// Provider listeners may run during a build, so wait for its end.
  void _afterFrame(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) action();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _findResumable() async {
    ActiveSession? found;
    try {
      found = await ref.read(sessionControllerProvider.notifier).findResumable();
    } catch (_) {
      return;
    }
    if (mounted) setState(() => _resumable = found);
  }

  Future<void> _resume(ActiveSession session) async {
    if (_resuming || _discarding) return;
    setState(() => _resuming = true);
    ApiException? failure;
    try {
      await ref.read(sessionControllerProvider.notifier).resume(session);
    } on ApiException catch (e) {
      failure = e;
    } catch (_) {
      failure = const ApiException(ApiErrorCode.unknown);
    }
    if (!mounted) return;
    setState(() {
      _resuming = false;
      if (failure?.endsSession ?? false) _resumable = null;
    });
    if (failure != null) showQsMessage(context, failure.userMessage);
  }

  Future<void> _discard(ActiveSession session) async {
    if (_resuming || _discarding) return;
    final controller = ref.read(sessionControllerProvider.notifier);
    final confirmed = await showQsConfirm(
      context,
      title: "Abandonner l'expédition ?",
      message: "Tu quitteras l'équipe ${session.code} pour de bon.",
      confirmLabel: 'Abandonner',
    );
    if (!confirmed || !mounted) return;
    setState(() => _discarding = true);
    try {
      await controller.discard(session);
    } catch (_) {
      // Forgotten locally either way; the server frees the seat by itself.
    }
    if (!mounted) return;
    setState(() {
      _discarding = false;
      _resumable = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(homeMessageProvider, (_, next) {
      if (next != null) _afterFrame(_consumeMessage);
    });
    ref.listen(pendingJoinCodeProvider, (_, next) {
      if (next != null) _afterFrame(_consumePendingCode);
    });
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final language = ref.watch(languageProvider);
    final catalog = ref.watch(catalogProvider).valueOrNull ?? const [];
    final labels = {
      for (final m in catalog)
        if (m.label.of(language).isNotEmpty) m.label.of(language),
    }.toList();

    return QsScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const QsLogo(),
              const SizedBox(width: QsSpace.m),
              Expanded(
                child: Text('QUICKSEEK', style: QsType.display(28, weight: 900, color: c.bark)),
              ),
            ],
          ),
          const SizedBox(height: QsSpace.xl),
          Semantics(
            header: true,
            child: Text("OÙ PART-ON\nEXPLORER\nAUJOURD'HUI ?", style: text.displayLarge),
          ),
          const SizedBox(height: QsSpace.l),
          QsMarquee(items: labels.isEmpty ? fallbackObjects : labels),
          const SizedBox(height: QsSpace.xl),
          if (_resumable case final session?) ...[
            _ResumeCard(
              code: session.code,
              resuming: _resuming,
              discarding: _discarding,
              onResume: () => _resume(session),
              onDiscard: () => _discard(session),
            ),
            const SizedBox(height: QsSpace.l),
          ],
          QsTile(
            primary: true,
            title: 'Lancer une expédition',
            subtitle: 'Tu es le guide',
            icon: LucideIcons.flag,
            onTap: () => showCreateSheet(context),
          ),
          const SizedBox(height: QsSpace.m),
          QsTile(
            title: 'Rejoindre une équipe',
            subtitle: 'Avec un code à 6 caractères',
            icon: LucideIcons.users,
            onTap: () => showJoinSheet(context),
          ),
          const SizedBox(height: QsSpace.l),
          const _HowToPlay(),
        ],
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard({
    required this.code,
    required this.resuming,
    required this.discarding,
    required this.onResume,
    required this.onDiscard,
  });

  final String code;
  final bool resuming;
  final bool discarding;
  final VoidCallback onResume;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) => QsCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('EXPÉDITION $code EN COURS', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: QsSpace.m),
        QsSecondaryButton(
          label: "Reprendre l'expédition $code",
          icon: LucideIcons.play,
          loading: resuming,
          onPressed: discarding ? null : onResume,
        ),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(QsSpace.minTap, QsSpace.minTap),
            foregroundColor: context.qs.muted,
          ),
          onPressed: resuming || discarding ? null : onDiscard,
          child: const Text('Abandonner'),
        ),
      ],
    ),
  );
}

class _HowToPlay extends StatelessWidget {
  const _HowToPlay();

  static const _steps = [
    (LucideIcons.search, 'Repère', "Découvre l'objet à trouver."),
    (LucideIcons.binoculars, 'Scanne', 'Cherche-le, puis valide ta trouvaille.'),
    (LucideIcons.trophy, 'Gagne', 'Le plus rapide prend les points.'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    return QsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('COMMENT JOUER', style: text.titleLarge),
          for (final (icon, title, detail) in _steps) ...[
            const SizedBox(height: QsSpace.m),
            Row(
              children: [
                Icon(icon, size: 22, color: c.bark),
                const SizedBox(width: QsSpace.m),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$title. ', style: text.titleMedium),
                        TextSpan(text: detail),
                      ],
                    ),
                    style: text.bodyMedium,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
