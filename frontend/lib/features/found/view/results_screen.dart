import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/models/session.dart';
import '../../../logic/game_state.dart';
import '../../../logic/providers.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({super.key});

  Future<void> _openMoreSheet(BuildContext context, WidgetRef ref, GameState game) async {
    await showQsSheet<void>(
      context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(QsSpace.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.options, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: QsSpace.l),
            if (game.isHost) ...[
              QsSecondaryButton(
                label: context.l10n.endExpedition,
                icon: LucideIcons.flag,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  final ok = await showQsConfirm(
                    context,
                    title: context.l10n.endTitle,
                    message: context.l10n.endMessage,
                    confirmLabel: context.l10n.end,
                  );
                  if (!ok || !context.mounted) return;
                  try {
                    await ref.read(gameControllerProvider.notifier).end();
                  } on ApiException catch (e) {
                    if (context.mounted && !e.endsSession) showQsMessage(context, e.userMessage);
                  }
                },
              ),
              const SizedBox(height: QsSpace.s),
            ],
            QsSecondaryButton(
              label: context.l10n.leaveExpedition,
              icon: LucideIcons.logOut,
              onPressed: () async {
                Navigator.of(ctx).pop();
                final ok = await showQsConfirm(
                  context,
                  title: context.l10n.leaveTitle,
                  message: context.l10n.leaveGameMessage,
                  confirmLabel: context.l10n.quit,
                );
                if (ok && context.mounted) {
                  await ref.read(sessionControllerProvider.notifier).leave();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final game = ref.watch(gameControllerProvider);
    final serverNow = ref.watch(serverNowProvider);
    final lang = ref.watch(languageProvider);
    final round = game?.round;

    if (game == null || round == null) {
      return const QsScreen(scroll: false, child: Center(child: QsLogo(size: 72)));
    }

    final myComp = game.myCompletion;
    final found = myComp != null;
    final isRoundEnded = game.phase == SessionPhase.roundResults;
    final missionName = round.mission.label.of(lang);

    final sortedCompletions = [...round.completions]..sort((a, b) => a.rank.compareTo(b.rank));
    final foundIds = {for (final comp in sortedCompletions) comp.playerId};
    final missedPlayers = [
      for (final p in game.activePlayers)
        if (!foundIds.contains(p.id)) p,
    ];

    final countdownTarget = isRoundEnded
        ? (round.nextRoundAt ?? game.nextTransitionAt)
        : round.endsAt;

    return PopScope(
      canPop: false,
      child: QsScreen(
        scroll: false,
        padding: EdgeInsets.zero,
        bottom: countdownTarget != null
            ? QsCard(
                padding: const EdgeInsets.symmetric(horizontal: QsSpace.l, vertical: QsSpace.m),
                child: QsCountdownText(
                  target: countdownTarget,
                  now: serverNow,
                  builder: (_, remaining) {
                    final secs = remaining <= Duration.zero
                        ? 0
                        : (remaining.inMilliseconds / 1000).ceil();
                    final label = isRoundEnded
                        ? context.l10n.nextObjectiveIn(secs)
                        : context.l10n.objectiveEndsIn(formatDuration(remaining));
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.clock, size: 18, color: c.beaconText),
                        const SizedBox(width: QsSpace.s),
                        Text(label, style: text.labelLarge),
                      ],
                    );
                  },
                ),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top banner: orange with leaves if found, kraft/linen otherwise.
            Container(
              color: found ? c.beacon : c.linen,
              child: Stack(
                children: [
                  if (found) const Positioned.fill(child: QsLeaves()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      QsSpace.screen,
                      QsSpace.m,
                      QsSpace.screen,
                      QsSpace.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              context.l10n.objectiveProgress(round.number, round.totalRounds),
                              style: text.labelSmall?.copyWith(color: found ? c.bark : c.muted),
                            ),
                            QsIconButton(
                              icon: LucideIcons.ellipsisVertical,
                              label: context.l10n.more,
                              onPressed: () => _openMoreSheet(context, ref, game),
                            ),
                          ],
                        ),
                        const SizedBox(height: QsSpace.s),
                        if (found) ...[
                          Text(
                            context.l10n.objectiveDone,
                            style: QsType.display(36, weight: 900, color: c.bark),
                          ),
                          const SizedBox(height: QsSpace.xs),
                          Text(
                            context.l10n.plusPtsUpper(myComp.points),
                            style: QsType.display(52, weight: 900, color: c.bark),
                          ),
                          Text(
                            '${ordinal(myComp.rank)} · ${formatElapsed(myComp.elapsedMs)} · $missionName',
                            style: text.bodyLarge?.copyWith(color: c.bark),
                          ),
                        ] else ...[
                          Text(
                            round.endReason == 'host_skipped'
                                ? context.l10n.objectiveSkipped
                                : context.l10n.timeUp,
                            style: QsType.display(38, weight: 900, color: c.bark),
                          ),
                          const SizedBox(height: QsSpace.xs),
                          Text(missionName, style: text.titleMedium?.copyWith(color: c.muted)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Round results list.
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(QsSpace.screen),
                children: [
                  Text(context.l10n.objectiveRanking, style: text.labelSmall),
                  const SizedBox(height: QsSpace.s),
                  if (sortedCompletions.isEmpty)
                    QsCard(
                      child: Text(
                        context.l10n.nobodyCompleted,
                        style: text.bodyMedium?.copyWith(color: c.muted),
                      ),
                    )
                  else
                    for (final comp in sortedCompletions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: QsSpace.s),
                        child: QsScoreRow(
                          rank: comp.rank,
                          name: comp.playerId == game.myId
                              ? context.l10n.you(comp.nickname)
                              : comp.nickname,
                          detail: formatElapsed(comp.elapsedMs),
                          value: context.l10n.plusPts(comp.points),
                          highlight: comp.playerId == game.myId,
                        ),
                      ),
                  if (isRoundEnded && missedPlayers.isNotEmpty)
                    for (final p in missedPlayers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: QsSpace.s),
                        child: QsScoreRow(
                          rank: sortedCompletions.length + 1,
                          name: p.id == game.myId ? context.l10n.you(p.nickname) : p.nickname,
                          detail: context.l10n.notCompleted,
                          value: context.l10n.pts(0),
                          highlight: p.id == game.myId,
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
