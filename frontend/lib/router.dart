import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/rules.dart';
import 'core/widgets/widgets.dart';
import 'data/models/session.dart';
import 'features/countdown/view/countdown_screen.dart';
import 'features/found/view/results_screen.dart';
import 'features/home/view/home_screen.dart';
import 'features/lobby/view/lobby_screen.dart';
import 'features/mission/view/mission_screen.dart';
import 'features/summit/view/summit_screen.dart';
import 'logic/game_state.dart';
import 'logic/providers.dart';

/// The only route allowed for the current state: the displayed screen always
/// follows the server.
String locationFor(ActiveSession? session, GameState? game) {
  if (session == null) return '/';
  final base = '/s/${session.code}';
  if (game == null) return base;
  return switch (game.phase) {
    SessionPhase.lobby => '$base/lobby',
    SessionPhase.countdown => '$base/start',
    SessionPhase.roundActive => game.iFoundCurrent ? '$base/results' : '$base/mission',
    SessionPhase.roundResults => '$base/results',
    SessionPhase.finished => '$base/summit',
    SessionPhase.closed => base,
  };
}

/// Code of `quickseek://join/K7QF3X`, `/join/K7QF3X` or `/join?code=K7QF3X`.
String? joinCodeFrom(Uri uri) {
  String? raw;
  if (uri.scheme == 'quickseek') {
    if (uri.host == 'join' && uri.pathSegments.isNotEmpty) raw = uri.pathSegments.first;
  } else if (uri.pathSegments.firstOrNull == 'join') {
    raw = uri.pathSegments.length > 1 ? uri.pathSegments[1] : uri.queryParameters['code'];
  }
  final code = raw?.toUpperCase();
  return code != null && Rules.isValidCode(code) ? code : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);
  // Only the phase and "did I find it" drive navigation.
  ref.listen(
    gameControllerProvider.select((g) => g == null ? null : (g.phase, g.iFoundCurrent)),
    (_, _) => refresh.value++,
  );

  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionControllerProvider);
      final code = joinCodeFrom(state.uri);
      if (code != null && session == null) {
        Future.microtask(() => ref.read(pendingJoinCodeProvider.notifier).state = code);
      }
      final target = locationFor(session, ref.read(gameControllerProvider));
      return state.uri.toString() == target ? null : target;
    },
    routes: [
      _route('/', const HomeScreen()),
      _route('/s/:code', const _LoadingScreen()),
      _route('/s/:code/lobby', const LobbyScreen()),
      _route('/s/:code/start', const CountdownScreen()),
      _route('/s/:code/mission', const MissionScreen()),
      _route('/s/:code/results', const ResultsScreen()),
      _route('/s/:code/summit', const SummitScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

GoRoute _route(String path, Widget screen) => GoRoute(
  path: path,
  pageBuilder: (context, state) => CustomTransitionPage<void>(
    key: ValueKey(path),
    child: screen,
    transitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  ),
);

class _LoadingScreen extends ConsumerWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) => QsScreen(
    scroll: false,
    bottom: QsSecondaryButton(
      label: context.l10n.backHome,
      onPressed: () => ref.read(sessionControllerProvider.notifier).endLocally(null),
    ),
    child: const Center(child: QsLogo(size: 96)),
  );
}
