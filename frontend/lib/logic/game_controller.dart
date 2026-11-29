import 'dart:async';

import '../core/utils/clock_offset.dart';
import '../data/api/api_error.dart';
import '../data/models/server_event.dart';
import '../data/socket/game_socket.dart';
import '../l10n/strings.dart';
import 'contracts.dart';
import 'game_state.dart';
import 'providers.dart';
import 'reduce.dart';

class GameControllerImpl extends GameController {
  GameSocket? _socket;
  StreamSubscription<ServerEvent>? _eventsSub;
  StreamSubscription<SocketPhase>? _statusSub;
  StreamSubscription<String>? _closeSub;
  final _clockTracker = ClockOffsetTracker();
  final _toastTimers = <String, Timer>{};

  @override
  GameState? build() {
    ref.onDispose(_cleanup);
    _cleanup();

    final session = ref.watch(sessionControllerProvider);
    if (session == null) {
      Future.microtask(() {
        ref.read(socketPhaseProvider.notifier).state = SocketPhase.idle;
      });
      return null;
    }

    final seeded = ref.read(seedSnapshotProvider);
    GameState? initial;
    if (seeded != null && seeded.$1.code == session.code) {
      initial = GameState.fromSnapshot(seeded.$1, selfId: seeded.$2);
    }

    final wsUri = ref.read(configProvider).wsUri(session.code);
    final socket = GameSocket(wsUri: wsUri, token: session.token);
    _socket = socket;

    _eventsSub = socket.events.listen(_onEvent);
    _statusSub = socket.status.listen((phase) {
      ref.read(socketPhaseProvider.notifier).state = phase;
      if (phase == SocketPhase.connected) {
        ref.read(completionQueueProvider).flush();
      }
    });
    _closeSub = socket.permanentCloseMessages.listen((msg) {
      ref.read(sessionControllerProvider.notifier).endLocally(msg);
    });
    socket.connect();

    return initial;
  }

  void _onEvent(ServerEvent event) {
    final offset = _clockTracker.record(event.serverTime);
    ref.read(clockOffsetProvider.notifier).state = offset;

    final prev = state;
    final next = reduce(prev, event);
    state = next;

    if (event is SessionClosed) {
      ref.read(sessionControllerProvider.notifier).endLocally(S.current.errSessionFinished);
      return;
    }

    final prevMission = prev?.mission?.id;
    final nextMission = next?.mission?.id;
    if (prevMission != nextMission) {
      ref.read(completionQueueProvider).pruneForMission(nextMission);
    }

    if (next != null) {
      final prevIds = {for (final t in prev?.toasts ?? const <GameToast>[]) t.id};
      for (final toast in next.toasts) {
        if (!prevIds.contains(toast.id) && !_toastTimers.containsKey(toast.id)) {
          _toastTimers[toast.id] = Timer(const Duration(seconds: 4), () {
            _toastTimers.remove(toast.id);
            dismissToast(toast.id);
          });
        }
      }
    }
  }

  Future<T> _guarded<T>(Future<T> Function(String code) action) async {
    final session = ref.read(sessionControllerProvider);
    if (session == null) throw const ApiException(ApiErrorCode.sessionNotFound);
    try {
      return await action(session.code);
    } on ApiException catch (e) {
      if (e.endsSession) {
        ref.read(sessionControllerProvider.notifier).endLocally(e.userMessage);
      }
      rethrow;
    }
  }

  @override
  Future<void> start() => _guarded((code) async {
    final snap = await ref.read(apiClientProvider).start(code);
    state = GameState.fromSnapshot(snap, selfId: state?.myId);
  });

  @override
  Future<void> skip() => _guarded((code) => ref.read(apiClientProvider).skip(code));

  @override
  Future<void> end() => _guarded((code) => ref.read(apiClientProvider).end(code));

  @override
  Future<void> restart() => _guarded((code) => ref.read(apiClientProvider).restart(code));

  @override
  Future<void> kick(String playerId) =>
      _guarded((code) => ref.read(apiClientProvider).kick(code, playerId));

  @override
  Future<void> updateSettings(Map<String, dynamic> patch) => _guarded((code) async {
    final updated = await ref.read(apiClientProvider).updateSettings(code, patch);
    final cur = state;
    if (cur != null) state = cur.copyWith(settings: updated);
  });

  @override
  Future<void> refresh() => _guarded((code) async {
    final snap = await ref.read(apiClientProvider).getSession(code);
    state = GameState.fromSnapshot(snap, selfId: state?.myId);
  });

  @override
  void dismissToast(String id) {
    _toastTimers.remove(id)?.cancel();
    final cur = state;
    if (cur == null) return;
    state = cur.copyWith(
      toasts: [
        for (final t in cur.toasts)
          if (t.id != id) t,
      ],
    );
  }

  void _cleanup() {
    for (final timer in _toastTimers.values) {
      timer.cancel();
    }
    _toastTimers.clear();
    _eventsSub?.cancel();
    _eventsSub = null;
    _statusSub?.cancel();
    _statusSub = null;
    _closeSub?.cancel();
    _closeSub = null;
    _socket?.dispose();
    _socket = null;
    _clockTracker.reset();
  }
}
