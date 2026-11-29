import 'dart:async';

import '../data/api/api_error.dart';
import '../data/models/session.dart';
import 'contracts.dart';
import 'providers.dart';

class SessionControllerImpl extends SessionController {
  @override
  ActiveSession? build() => null;

  @override
  Future<void> create(String nickname, {String preset = 'classic'}) async {
    final result = await ref.read(apiClientProvider).createSession(nickname, preset: preset);
    final active = ActiveSession(
      code: result.session.code,
      playerId: result.playerId,
      token: result.playerToken,
    );
    await ref.read(sessionStoreProvider).save(active);
    ref.read(seedSnapshotProvider.notifier).state = (result.session, result.playerId);
    state = active;
  }

  @override
  Future<void> join(String code, String nickname) async {
    final result = await ref.read(apiClientProvider).join(code, nickname);
    final active = ActiveSession(
      code: result.session.code,
      playerId: result.playerId,
      token: result.playerToken,
    );
    await ref.read(sessionStoreProvider).save(active);
    ref.read(seedSnapshotProvider.notifier).state = (result.session, result.playerId);
    state = active;
  }

  @override
  Future<SessionPreview> preview(String code) => ref.read(apiClientProvider).preview(code);

  @override
  Future<ActiveSession?> findResumable() async {
    final saved = ref.read(sessionStoreProvider).load();
    if (saved == null) return null;
    try {
      await ref.read(apiClientProvider).getSession(saved.code, token: saved.token);
      return saved;
    } on ApiException catch (e) {
      if (e.endsSession) {
        await ref.read(sessionStoreProvider).clear();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> resume(ActiveSession session) async {
    try {
      final snap = await ref.read(apiClientProvider).getSession(session.code, token: session.token);
      ref.read(seedSnapshotProvider.notifier).state = (snap, session.playerId);
      state = session;
    } on ApiException catch (e) {
      if (e.endsSession) {
        await ref.read(sessionStoreProvider).clear();
      }
      rethrow;
    }
  }

  @override
  Future<void> discard(ActiveSession session) async {
    await ref.read(sessionStoreProvider).clear();
    await ref.read(completionQueueProvider).clear();
    try {
      await ref.read(apiClientProvider).leave(session.code, token: session.token);
    } catch (_) {
      // Best-effort; local session is already cleared.
    }
  }

  @override
  Future<void> leave() async {
    final active = state;
    state = null;
    ref.read(seedSnapshotProvider.notifier).state = null;
    await ref.read(sessionStoreProvider).clear();
    await ref.read(completionQueueProvider).clear();
    if (active != null) {
      try {
        await ref.read(apiClientProvider).leave(active.code, token: active.token);
      } catch (_) {
        // Back to home even if the network fails.
      }
    }
  }

  @override
  void endLocally(String? message) {
    state = null;
    ref.read(seedSnapshotProvider.notifier).state = null;
    unawaited(ref.read(sessionStoreProvider).clear());
    unawaited(ref.read(completionQueueProvider).clear());
    if (message != null && message.isNotEmpty) {
      ref.read(homeMessageProvider.notifier).state = message;
    }
  }
}
