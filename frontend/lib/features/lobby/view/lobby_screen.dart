import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/models/session.dart';
import '../../../data/models/settings.dart';
import '../../../logic/game_state.dart';
import '../../../logic/providers.dart';
import 'qr_sheet.dart';
import 'settings_sheet.dart';
import 'team_list.dart';

/// System share sheet, replaced in tests.
final lobbyShareProvider = Provider<Future<void> Function(ShareParams)>(
  (ref) =>
      (params) async => SharePlus.instance.share(params),
);

String terrainLabel(List<String> pools) => switch (pools) {
  [] => '—',
  ['outdoor'] => S.current.terrainOutdoor,
  ['indoor'] => S.current.terrainIndoor,
  ['motion'] => S.current.terrainMotion,
  [final other] => other,
  _ => S.current.terrainMixed,
};

/// Puts only the expedition code in the clipboard, then confirms.
Future<void> copyCode(BuildContext context, String code) async {
  await Clipboard.setData(ClipboardData(text: code));
  QsHaptics.light();
  if (context.mounted) showQsMessage(context, context.l10n.codeCopied);
}

class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key});

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  bool _starting = false;
  bool _leaving = false;
  ApiException? _startError;

  /// Errors which end the session are handled by the logic layer (back home);
  /// those that should not happen mean that our state is out of date.
  Future<void> _refreshIfStale(ApiException e) async {
    if (!const {
      ApiErrorCode.notHost,
      ApiErrorCode.invalidState,
      ApiErrorCode.playerNotFound,
    }.contains(e.code)) {
      return;
    }
    debugPrint('Lobby: unexpected ${e.code.wire} (requestId: ${e.requestId})');
    try {
      await ref.read(gameControllerProvider.notifier).refresh();
    } catch (_) {
      // The socket will bring the next snapshot.
    }
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _startError = null;
    });
    ApiException? failure;
    try {
      await ref.read(gameControllerProvider.notifier).start();
    } on ApiException catch (e) {
      failure = e;
    } catch (_) {
      failure = const ApiException(ApiErrorCode.unknown);
    }
    if (!mounted) return;
    setState(() {
      _starting = false;
      _startError = failure;
    });
    if (failure != null) await _refreshIfStale(failure);
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    final controller = ref.read(sessionControllerProvider.notifier);
    try {
      final confirmed = await showQsConfirm(
        context,
        title: context.l10n.leaveTitle,
        message: context.l10n.leaveLobbyMessage,
        confirmLabel: context.l10n.quit,
      );
      if (confirmed && mounted) await controller.leave();
    } catch (_) {
      if (mounted) {
        showQsMessage(context, const ApiException(ApiErrorCode.network).userMessage);
      }
    } finally {
      _leaving = false;
    }
  }

  Future<void> _kick(Player player) async {
    final confirmed = await showQsConfirm(
      context,
      title: context.l10n.kickTitle(player.nickname),
      message: context.l10n.kickMessage,
      confirmLabel: context.l10n.kick,
    );
    if (!confirmed || !mounted) return;
    ApiException? failure;
    try {
      await ref.read(gameControllerProvider.notifier).kick(player.id);
    } on ApiException catch (e) {
      failure = e;
    } catch (_) {
      failure = const ApiException(ApiErrorCode.unknown);
    }
    if (failure == null || !mounted) return;
    await _refreshIfStale(failure);
    if (!mounted || failure.endsSession) return;
    if (failure.isTransient) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(failure.userMessage),
            action: SnackBarAction(
              label: context.l10n.retry,
              onPressed: () {
                if (mounted) _kick(player);
              },
            ),
          ),
        );
    } else {
      showQsMessage(context, failure.userMessage);
    }
  }

  Future<void> _share(BuildContext buttonContext, String code) async {
    final share = ref.read(lobbyShareProvider);
    final box = buttonContext.findRenderObject() as RenderBox?;
    try {
      await share(
        ShareParams(
          text: context.l10n.shareInvite(code, joinLink(code)),
          sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (mounted) showQsMessage(context, context.l10n.shareFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameControllerProvider);
    ref.listen(gameControllerProvider, (previous, next) {
      // A refused start is worth retrying once the team or settings changed.
      if (_startError != null &&
          (previous?.settings != next?.settings ||
              !listEquals(previous?.activePlayers, next?.activePlayers) ||
              previous?.hostId != next?.hostId)) {
        setState(() => _startError = null);
      }
    });
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: game == null
          ? const QsScreen(child: SizedBox.shrink())
          : QsScreen(
              bottom: game.isHost
                  ? _StartArea(
                      game: game,
                      loading: _starting,
                      error: _startError,
                      onStart: _start,
                      onOpenSettings: () => showSettingsSheet(context),
                    )
                  : const _WaitingForGuide(),
              child: _body(context, game),
            ),
    );
  }

  Widget _body(BuildContext context, GameState game) {
    final text = Theme.of(context).textTheme;
    final players = game.activePlayers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            QsIconButton(
              icon: LucideIcons.logOut,
              label: context.l10n.leaveExpedition,
              onPressed: _leave,
            ),
            const SizedBox(width: QsSpace.m),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(context.l10n.baseCamp, style: text.titleLarge),
              ),
            ),
          ],
        ),
        const SizedBox(height: QsSpace.l),
        _CodeCard(
          code: game.code,
          onQr: () => showQrSheet(context, game.code),
          onShare: (buttonContext) => _share(buttonContext, game.code),
        ),
        const SizedBox(height: QsSpace.l),
        _SummaryTiles(
          settings: game.settings,
          onTap: game.isHost ? () => showSettingsSheet(context) : null,
        ),
        const SizedBox(height: QsSpace.xl),
        Text(context.l10n.team(players.length, game.settings.maxPlayers), style: text.titleLarge),
        const SizedBox(height: QsSpace.s),
        TeamList(
          players: players,
          hostId: game.hostId,
          myId: game.myId,
          onKick: game.isHost ? _kick : null,
        ),
      ],
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code, required this.onQr, required this.onShare});

  final String code;
  final VoidCallback onQr;
  final ValueChanged<BuildContext> onShare;

  @override
  Widget build(BuildContext context) => QsCard(
    child: Row(
      children: [
        Expanded(
          // Tapping copies the bare code, nothing else (sharing keeps the full invite).
          child: Semantics(
            button: true,
            label: '${context.l10n.copyCode} ${code.split('').join(' ')}',
            excludeSemantics: true,
            child: InkWell(
              key: const ValueKey('copy-code'),
              borderRadius: BorderRadius.circular(QsRadii.small),
              onTap: () => copyCode(context, code),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.expeditionCode, style: Theme.of(context).textTheme.labelSmall),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      code,
                      style: QsType.display(54, weight: 900, color: context.qs.forest),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.copy, size: 14, color: context.qs.muted),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          context.l10n.tapToCopy,
                          style: QsType.body(12, weight: 600, color: context.qs.muted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: QsSpace.s),
        QsIconButton(icon: LucideIcons.qrCode, label: context.l10n.showQr, onPressed: onQr),
        const SizedBox(width: QsSpace.s),
        Builder(
          builder: (context) => QsIconButton(
            icon: LucideIcons.share2,
            label: context.l10n.shareCode,
            onPressed: () => onShare(context),
          ),
        ),
      ],
    ),
  );
}

class _SummaryTiles extends StatelessWidget {
  const _SummaryTiles({required this.settings, required this.onTap});

  final Settings settings;

  /// Null for everyone but the guide: read-only.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, (id, icon, label, value)) in [
          (
            'objectives',
            LucideIcons.flag,
            context.l10n.summaryObjectives,
            '${settings.roundCount}',
          ),
          (
            'duration',
            LucideIcons.clock,
            context.l10n.summaryDuration,
            formatDuration(Duration(seconds: settings.roundDurationSec)),
          ),
          (
            'terrain',
            LucideIcons.map,
            context.l10n.summaryTerrain,
            terrainLabel(settings.missionPools),
          ),
        ].indexed) ...[
          if (index > 0) const SizedBox(width: QsSpace.s),
          Expanded(
            child: Semantics(
              button: onTap != null,
              label: context.l10n.summarySemantics(label, value, editable: onTap != null),
              excludeSemantics: true,
              onTap: onTap,
              child: QsCard(
                key: ValueKey('summary-$id'),
                padding: const EdgeInsets.all(QsSpace.m),
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: context.qs.muted),
                    const SizedBox(height: QsSpace.s),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value.toUpperCase(),
                        style: QsType.display(24, color: context.qs.bark),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(label, style: Theme.of(context).textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _StartArea extends StatelessWidget {
  const _StartArea({
    required this.game,
    required this.loading,
    required this.error,
    required this.onStart,
    required this.onOpenSettings,
  });

  final GameState game;
  final bool loading;
  final ApiException? error;
  final VoidCallback onStart;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final missing = game.settings.minPlayers - game.activePlayers.length;
    final failure = error;
    final reason = missing > 0
        ? context.l10n.missingExplorers(missing)
        : (failure == null || failure.endsSession ? null : failure.userMessage);
    final needsSettings = missing <= 0 && failure?.code == ApiErrorCode.notEnoughMissions;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QsPrimaryButton(
          label: missing <= 0 && (failure?.isTransient ?? false)
              ? context.l10n.retry
              : context.l10n.setOff,
          icon: LucideIcons.compass,
          loading: loading,
          onPressed: missing > 0 ? null : onStart,
        ),
        if (reason != null) ...[
          const SizedBox(height: QsSpace.s),
          Semantics(
            liveRegion: true,
            child: Text(
              reason,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.qs.beaconText),
            ),
          ),
        ],
        if (needsSettings)
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(QsSpace.minTap, QsSpace.minTap),
              foregroundColor: context.qs.forest,
            ),
            onPressed: onOpenSettings,
            child: Text(context.l10n.openSettings),
          ),
      ],
    );
  }
}

class _WaitingForGuide extends StatelessWidget {
  const _WaitingForGuide();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: QsSpace.l),
    child: Text(
      context.l10n.waitingForGuide,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: context.qs.muted),
    ),
  );
}
