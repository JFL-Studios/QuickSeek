import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/detection/object_detector.dart';
import '../data/models/session.dart';
import 'game_state.dart';

/// Contracts between screens and the logic layer. Screens depend on these
/// abstract notifiers only, so widget tests can override them with fakes.

enum SocketPhase { idle, connecting, connected, reconnecting, closed }

/// The session in which this phone plays; null on the home screen.
abstract class SessionController extends Notifier<ActiveSession?> {
  /// Creates, saves and activates. Throws ApiException.
  Future<void> create(String nickname, {String preset = 'classic'});

  /// Joins, saves and activates. Throws ApiException.
  Future<void> join(String code, String nickname);
  Future<SessionPreview> preview(String code);

  /// The saved session if the server still knows it (GET → 200), else null
  /// (and erased if it is definitely dead).
  Future<ActiveSession?> findResumable();

  /// Activates the saved session.
  Future<void> resume(ActiveSession session);

  /// Forgets the saved resumable session, and tells the server we left.
  Future<void> discard(ActiveSession session);

  /// DELETE players/me, then back to home even if the network fails.
  Future<void> leave();

  /// Local end (kicked, closed…). [message] is shown on home.
  void endLocally(String? message);
}

/// Null until the session is known. Built by the pure `reduce` function.
abstract class GameController extends Notifier<GameState?> {
  // All throw ApiException, but errors that end the session also go home.
  Future<void> start();
  Future<void> skip();
  Future<void> end();
  Future<void> restart();
  Future<void> kick(String playerId);
  Future<void> updateSettings(Map<String, dynamic> patch);

  /// Reloads the snapshot through GET.
  Future<void> refresh();
  void dismissToast(String id);
}

enum MissionSubmitStatus { idle, sending, accepted, rejected }

class MissionState {
  const MissionState({this.status = MissionSubmitStatus.idle, this.result, this.message});
  final MissionSubmitStatus status;
  final CompletionResult? result;

  /// Player-facing message when rejected.
  final String? message;
}

/// Submission of the current beacon. Resets when the round changes.
abstract class MissionController extends Notifier<MissionState> {
  Future<void> validate({DetectionMatch? match});
}

/// Now on the server's clock (UTC).
typedef ServerNow = DateTime Function();

/// Bundled fallback for the home marquee, French labels.
const fallbackObjects = <String>[
  'Vélo',
  'Panneau stop',
  'Banc',
  'Tasse',
  'Livre',
  'Parapluie',
  'Horloge',
  'Plante',
  'Feu de circulation',
];
