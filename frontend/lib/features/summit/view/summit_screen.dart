import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/models/session.dart';
import '../../../logic/providers.dart';

class SummitScreen extends ConsumerStatefulWidget {
  const SummitScreen({super.key});

  @override
  ConsumerState<SummitScreen> createState() => _SummitScreenState();
}

class _SummitScreenState extends ConsumerState<SummitScreen> {
  bool _restarting = false;

  Future<void> _restart() async {
    if (_restarting) return;
    setState(() => _restarting = true);
    try {
      await ref.read(gameControllerProvider.notifier).restart();
    } on ApiException catch (e) {
      if (mounted && !e.endsSession) showQsMessage(context, e.userMessage);
    } finally {
      if (mounted) setState(() => _restarting = false);
    }
  }

  Future<void> _share(List<ScoreEntry> scoreboard) async {
    final top = scoreboard
        .take(3)
        .map((e) => '${ordinal(e.rank)} ${e.nickname} (${S.current.pts(e.score)})')
        .join('\n');
    await SharePlus.instance.share(ShareParams(text: S.current.shareSummit(top)));
  }

  Future<void> _leave() async {
    final ok = await showQsConfirm(
      context,
      title: context.l10n.leaveTitle,
      message: context.l10n.leaveSummitMessage,
      confirmLabel: context.l10n.quit,
    );
    if (ok && mounted) {
      await ref.read(sessionControllerProvider.notifier).leave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final game = ref.watch(gameControllerProvider);
    final lang = ref.watch(languageProvider);

    if (game == null) {
      return const QsScreen(scroll: false, child: Center(child: QsLogo(size: 72)));
    }

    final summary = game.summary;
    final stats = summary?.stats ?? const GameStats();
    final podiumEntries = summary != null && summary.podium.isNotEmpty
        ? summary.podium
        : game.scoreboard.where((e) => e.status == PlayerStatus.active).take(3).toList();
    final podiumIds = {for (final e in podiumEntries) e.playerId};
    final rest = [
      for (final e in game.scoreboard)
        if (!podiumIds.contains(e.playerId)) e,
    ];

    PlayerGameStats? myStats;
    for (final p in stats.players) {
      if (p.playerId == game.myId) {
        myStats = p;
        break;
      }
    }

    return PopScope(
      canPop: false,
      child: QsScreen(
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (game.isHost)
              QsPrimaryButton(
                label: context.l10n.newExpedition,
                icon: LucideIcons.rotateCcw,
                loading: _restarting,
                onPressed: _restart,
              )
            else
              Text(
                context.l10n.waitingNewExpedition,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: c.muted),
              ),
            const SizedBox(height: QsSpace.s),
            Row(
              children: [
                Expanded(
                  child: QsSecondaryButton(
                    label: context.l10n.share,
                    icon: LucideIcons.share2,
                    onPressed: () => _share(game.scoreboard),
                  ),
                ),
                const SizedBox(width: QsSpace.s),
                Expanded(
                  child: QsSecondaryButton(
                    label: context.l10n.quit,
                    icon: LucideIcons.logOut,
                    onPressed: _leave,
                  ),
                ),
              ],
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.expeditionOver,
              textAlign: TextAlign.center,
              style: text.labelSmall?.copyWith(color: c.beaconText),
            ),
            const SizedBox(height: QsSpace.xs),
            Text(context.l10n.summitReached, textAlign: TextAlign.center, style: text.displayLarge),
            const SizedBox(height: QsSpace.l),
            QsMountains(
              podium: [
                for (final e in podiumEntries.take(3)) (e.nickname, context.l10n.pts(e.score)),
              ],
            ),
            if (rest.isNotEmpty) ...[
              const SizedBox(height: QsSpace.l),
              Text(context.l10n.ranking, style: text.labelSmall),
              const SizedBox(height: QsSpace.s),
              for (final e in rest)
                Padding(
                  padding: const EdgeInsets.only(bottom: QsSpace.s),
                  child: QsScoreRow(
                    rank: e.rank,
                    name: e.playerId == game.myId ? context.l10n.you(e.nickname) : e.nickname,
                    detail: e.status == PlayerStatus.active ? null : context.l10n.playerLeft,
                    value: context.l10n.pts(e.score),
                    highlight: e.playerId == game.myId,
                  ),
                ),
            ],
            if (stats.fastestFind case final fastest?) ...[
              const SizedBox(height: QsSpace.l),
              QsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.fastestObjective,
                      style: text.labelSmall?.copyWith(color: c.beaconText),
                    ),
                    const SizedBox(height: QsSpace.xs),
                    Text(
                      '${fastest.nickname} · ${formatElapsed(fastest.elapsedMs)}',
                      style: text.titleLarge,
                    ),
                    Text(
                      fastest.missionLabel.of(lang),
                      style: text.bodyMedium?.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: QsSpace.m),
            QsCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l10n.yourFinds, style: text.labelSmall),
                        const SizedBox(height: QsSpace.xs),
                        Text(
                          '${myStats?.missionsFound ?? game.myScore?.missionsFound ?? 0}',
                          style: QsType.display(36, weight: 900, color: c.forest),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l10n.bestRank, style: text.labelSmall),
                        const SizedBox(height: QsSpace.xs),
                        Text(
                          myStats?.bestRank != null ? ordinal(myStats!.bestRank!) : '—',
                          style: QsType.display(36, weight: 900, color: c.beaconText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
