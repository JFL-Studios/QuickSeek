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
            Text('OPTIONS', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: QsSpace.l),
            if (game.isHost) ...[
              QsSecondaryButton(
                label: "Terminer l'expédition",
                icon: LucideIcons.flag,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  final ok = await showQsConfirm(
                    context,
                    title: "Terminer l'expédition ?",
                    message: 'La partie prendra fin immédiatement et affichera le sommet.',
                    confirmLabel: 'Terminer',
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
              label: "Quitter l'expédition",
              icon: LucideIcons.logOut,
              onPressed: () async {
                Navigator.of(ctx).pop();
                final ok = await showQsConfirm(
                  context,
                  title: "Quitter l'expédition ?",
                  message: "Tu quitteras la partie en cours.",
                  confirmLabel: 'Quitter',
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
                        ? 'Balise suivante dans $secs s'
                        : 'Fin de la balise dans ${formatDuration(remaining)}';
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
                              'BALISE ${round.number} / ${round.totalRounds}',
                              style: text.labelSmall?.copyWith(color: found ? c.bark : c.muted),
                            ),
                            QsIconButton(
                              icon: LucideIcons.ellipsisVertical,
                              label: 'Plus',
                              onPressed: () => _openMoreSheet(context, ref, game),
                            ),
                          ],
                        ),
                        const SizedBox(height: QsSpace.s),
                        if (found) ...[
                          Text(
                            'BALISE TROUVÉE !',
                            style: QsType.display(36, weight: 900, color: c.bark),
                          ),
                          const SizedBox(height: QsSpace.xs),
                          Text(
                            '+${myComp.points} PTS',
                            style: QsType.display(52, weight: 900, color: c.bark),
                          ),
                          Text(
                            '${ordinal(myComp.rank)} · ${formatElapsed(myComp.elapsedMs)} · $missionName',
                            style: text.bodyLarge?.copyWith(color: c.bark),
                          ),
                        ] else ...[
                          Text(
                            round.endReason == 'host_skipped' ? 'BALISE PASSÉE' : 'TEMPS ÉCOULÉ',
                            style: QsType.display(38, weight: 900, color: c.bark),
                          ),
                          const SizedBox(height: QsSpace.xs),
                          Text(
                            missionName,
                            style: text.titleMedium?.copyWith(color: c.muted),
                          ),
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
                  Text('CLASSEMENT DE LA BALISE', style: text.labelSmall),
                  const SizedBox(height: QsSpace.s),
                  if (sortedCompletions.isEmpty)
                    QsCard(
                      child: Text(
                        "Personne n'a trouvé cette balise.",
                        style: text.bodyMedium?.copyWith(color: c.muted),
                      ),
                    )
                  else
                    for (final comp in sortedCompletions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: QsSpace.s),
                        child: QsScoreRow(
                          rank: comp.rank,
                          name: comp.playerId == game.myId ? '${comp.nickname} (toi)' : comp.nickname,
                          detail: formatElapsed(comp.elapsedMs),
                          value: '+${comp.points} pts',
                          highlight: comp.playerId == game.myId,
                        ),
                      ),
                  if (isRoundEnded && missedPlayers.isNotEmpty)
                    for (final p in missedPlayers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: QsSpace.s),
                        child: QsScoreRow(
                          rank: sortedCompletions.length + 1,
                          name: p.id == game.myId ? '${p.nickname} (toi)' : p.nickname,
                          detail: 'Non trouvé',
                          value: '0 pts',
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
