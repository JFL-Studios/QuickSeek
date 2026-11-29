import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
  ['outdoor'] => 'Extérieur',
  ['indoor'] => 'Intérieur',
  [final other] => other,
  _ => 'Mixte',
};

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
        title: "Quitter l'expédition ?",
        message: "Tu quitteras le camp de base et ton équipe continuera sans toi.",
        confirmLabel: 'Quitter',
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
      title: 'Exclure ${player.nickname} ?',
      message: "Cette personne sera retirée de l'expédition.",
      confirmLabel: 'Exclure',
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
              label: 'Réessayer',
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
          text:
              'Rejoins mon expédition QuickSeek avec le code $code\n'
              '${joinLink(code)}',
          sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (mounted) showQsMessage(context, 'Partage impossible sur ce téléphone');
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
              label: "Quitter l'expédition",
              onPressed: _leave,
            ),
            const SizedBox(width: QsSpace.m),
            Expanded(
              child: Semantics(
                header: true,
                child: Text('CAMP DE BASE', style: text.titleLarge),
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
        Text("L'ÉQUIPE · ${players.length}/${game.settings.maxPlayers}", style: text.titleLarge),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "CODE DE L'EXPÉDITION",
                style: Theme.of(context).textTheme.labelSmall,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  code,
                  semanticsLabel: code.split('').join(' '),
                  style: QsType.display(54, weight: 900, color: context.qs.forest),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: QsSpace.s),
        QsIconButton(icon: LucideIcons.qrCode, label: 'Afficher le code QR', onPressed: onQr),
        const SizedBox(width: QsSpace.s),
        Builder(
          builder: (context) => QsIconButton(
            icon: LucideIcons.share2,
            label: 'Partager le code',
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
        for (final (index, (icon, label, value)) in [
          (LucideIcons.flag, 'Balises', '${settings.roundCount}'),
          (
            LucideIcons.clock,
            'Durée',
            formatDuration(Duration(seconds: settings.roundDurationSec)),
          ),
          (LucideIcons.map, 'Terrain', terrainLabel(settings.missionPools)),
        ].indexed) ...[
          if (index > 0) const SizedBox(width: QsSpace.s),
          Expanded(
            child: Semantics(
              button: onTap != null,
              label: onTap != null ? '$label : $value. Modifier' : '$label : $value',
              excludeSemantics: true,
              onTap: onTap,
              child: QsCard(
                key: ValueKey('summary-$label'),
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
        ? (missing == 1 ? 'Il manque 1 explorateur' : 'Il manque $missing explorateurs')
        : (failure == null || failure.endsSession ? null : failure.userMessage);
    final needsSettings = missing <= 0 && failure?.code == ApiErrorCode.notEnoughMissions;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QsPrimaryButton(
          label: missing <= 0 && (failure?.isTransient ?? false)
              ? 'Réessayer'
              : 'Partir en expédition',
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
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: context.qs.beaconText),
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
            child: const Text('Ouvrir les paramètres'),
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
      'En attente du guide…',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: context.qs.muted),
    ),
  );
}
