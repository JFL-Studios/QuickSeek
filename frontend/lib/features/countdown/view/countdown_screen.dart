import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/widgets.dart';
import '../../../logic/providers.dart';

class CountdownScreen extends ConsumerStatefulWidget {
  const CountdownScreen({super.key});

  @override
  ConsumerState<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends ConsumerState<CountdownScreen> {
  int? _lastSecond;

  @override
  void initState() {
    super.initState();
    // Preloads MediaPipe recognizers during the countdown for instant start.
    unawaited(ref.read(recognitionEngineProvider).warmUp());
  }

  void _hapticOnTick(int seconds) {
    if (seconds > 0 && seconds != _lastSecond) {
      _lastSecond = seconds;
      QsHaptics.medium();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final game = ref.watch(gameControllerProvider);
    final serverNow = ref.watch(serverNowProvider);
    final target = game?.countdown?.startsAt ?? game?.nextTransitionAt ?? serverNow();

    return PopScope(
      canPop: false,
      child: QsScreen(
        scroll: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(context.l10n.startingSoon, style: text.labelSmall?.copyWith(color: c.beaconText)),
            const SizedBox(height: QsSpace.l),
            QsCountdownText(
              target: target,
              now: serverNow,
              builder: (context, remaining) {
                final secs = remaining <= Duration.zero
                    ? 0
                    : (remaining.inMilliseconds / 1000).ceil();
                _hapticOnTick(secs);
                final label = secs > 0 ? '$secs' : context.l10n.go;
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    style: QsType.display(144, weight: 900, color: secs <= 1 ? c.beacon : c.forest),
                  ),
                );
              },
            ),
            const SizedBox(height: QsSpace.l),
            Text(
              context.l10n.getReady,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: c.muted),
            ),
          ],
        ),
      ),
    );
  }
}
