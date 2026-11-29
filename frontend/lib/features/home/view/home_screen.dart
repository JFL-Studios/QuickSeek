import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/models/session.dart';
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
      title: context.l10n.abandonTitle,
      message: context.l10n.abandonMessage(session.code),
      confirmLabel: context.l10n.abandon,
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
    final l10n = context.l10n;

    return QsScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Big centred logo and name, no title or object banner.
          const SizedBox(height: QsSpace.s),
          const Center(child: QsLogo(size: 112)),
          const SizedBox(height: QsSpace.m),
          Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'QUICK'),
                  TextSpan(
                    text: 'SEEK',
                    style: TextStyle(color: c.forest),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: QsType.display(68, weight: 900, color: c.bark, height: 0.9),
            ),
          ),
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
            title: l10n.startExpedition,
            subtitle: l10n.startExpeditionSubtitle,
            icon: LucideIcons.flag,
            onTap: () => showCreateSheet(context),
          ),
          const SizedBox(height: QsSpace.m),
          QsTile(
            title: l10n.joinTeam,
            subtitle: l10n.joinTeamSubtitle,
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
        Text(context.l10n.resumeTitle(code), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: QsSpace.m),
        QsSecondaryButton(
          label: context.l10n.resumeButton(code),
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
          child: Text(context.l10n.abandon),
        ),
      ],
    ),
  );
}

/// A button that unfolds the steps. Folded by default.
class _HowToPlay extends StatefulWidget {
  const _HowToPlay();

  @override
  State<_HowToPlay> createState() => _HowToPlayState();
}

class _HowToPlayState extends State<_HowToPlay> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..addStatusListener(_onStatus);
  late final _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  bool _expanded = false;

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    QsHaptics.light();
    setState(() => _expanded = !_expanded);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = _expanded ? 1 : 0;
    } else if (_expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _onStatus(AnimationStatus status) {
    // Once folded, the steps leave the tree (screen readers included).
    if (status.isDismissed) setState(() {});
    if (status.isCompleted) WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  /// The card is at the bottom of the screen: scrolls just enough to show the
  /// steps, or from the top of the card when they are taller than the screen.
  void _reveal() {
    if (!mounted || !_expanded) return;
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null) return;
    final fits = (context.size?.height ?? 0) <= position.viewportDimension;
    Scrollable.ensureVisible(
      context,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      alignmentPolicy: fits
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.explicit,
    );
  }

  @override
  Widget build(BuildContext context) => QsCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Its own node: otherwise the steps would be read as its label.
        Semantics(
          container: true,
          button: true,
          expanded: _expanded,
          child: InkWell(
            key: const ValueKey('how-to-play'),
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.all(QsSpace.l),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.howToPlay,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  RotationTransition(
                    turns: Tween<double>(begin: 0, end: 0.5).animate(_animation),
                    child: Icon(LucideIcons.chevronDown, size: 24, color: context.qs.forest),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded || !_controller.isDismissed)
          SizeTransition(sizeFactor: _animation, axisAlignment: -1, child: const _HowToPlaySteps()),
      ],
    ),
  );
}

class _HowToPlaySteps extends StatelessWidget {
  const _HowToPlaySteps();

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final steps = [
      (l10n.step1Title, l10n.step1Text, false),
      (l10n.step2Title, l10n.step2Text, true),
      (l10n.step3Title, l10n.step3Text, false),
      (l10n.step4Title, l10n.step4Text, false),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(QsSpace.l, 0, QsSpace.l, QsSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (title, detail, showKinds)) in steps.indexed) ...[
            if (index > 0) const SizedBox(height: QsSpace.m),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.beacon,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: QsType.display(18, weight: 900, color: c.bark),
                  ),
                ),
                const SizedBox(width: QsSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(detail, style: text.bodyMedium?.copyWith(color: c.muted)),
                      if (showKinds) ...[
                        const SizedBox(height: QsSpace.s),
                        Wrap(
                          spacing: QsSpace.s,
                          runSpacing: QsSpace.s,
                          children: [
                            _KindChip(icon: LucideIcons.search, label: l10n.objectiveKindObject),
                            _KindChip(
                              icon: LucideIcons.personStanding,
                              label: l10n.objectiveKindMovement,
                            ),
                          ],
                        ),
                      ],
                    ],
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

/// "Un objet à trouver" / "Un mouvement à faire" under step 2.
class _KindChip extends StatelessWidget {
  const _KindChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: c.sand, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c.beaconText),
          const SizedBox(width: 6),
          Text(label, style: QsType.body(12, weight: 600, color: c.bark)),
        ],
      ),
    );
  }
}
