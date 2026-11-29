import 'package:freezed_annotation/freezed_annotation.dart';

import '../data/models/mission.dart';
import '../data/models/session.dart';
import '../data/models/settings.dart';

part 'game_state.freezed.dart';

/// A short-lived notification ("Léo a réussi l’objectif !").
@freezed
abstract class GameToast with _$GameToast {
  const factory GameToast({required String id, required String message, String? detail}) =
      _GameToast;
}

@freezed
abstract class GameState with _$GameState {
  const GameState._();
  const factory GameState({
    required String code,
    required SessionPhase phase,
    required String hostId,
    required String myId,
    required Settings settings,
    required List<Player> players,
    Countdown? countdown,

    /// Current round, or the last ended one in `roundResults`
    /// (then endedAt/endReason/nextRoundAt/completions are filled).
    RoundView? round,
    GameSummary? summary,
    required List<ScoreEntry> scoreboard,
    DateTime? nextTransitionAt,
    required int seq,
    @Default(<GameToast>[]) List<GameToast> toasts,
  }) = _GameState;

  factory GameState.fromSnapshot(SessionSnapshot s, {String? selfId}) => GameState(
    code: s.code,
    phase: s.state,
    hostId: s.hostId,
    myId: s.selfPlayerId.isNotEmpty ? s.selfPlayerId : (selfId ?? ''),
    settings: s.settings,
    players: s.players,
    countdown: s.countdown,
    round: s.round,
    summary: s.summary,
    scoreboard: s.scoreboard,
    nextTransitionAt: s.nextTransitionAt,
    seq: s.seq,
  );

  bool get isHost => hostId == myId;
  List<Player> get activePlayers => [
    for (final p in players)
      if (p.status == PlayerStatus.active) p,
  ];
  Completion? get myCompletion {
    for (final c in round?.completions ?? const <Completion>[]) {
      if (c.playerId == myId) return c;
    }
    return null;
  }

  bool get iFoundCurrent => myCompletion != null;
  ScoreEntry? get myScore {
    for (final e in scoreboard) {
      if (e.playerId == myId) return e;
    }
    return null;
  }

  Mission? get mission => round?.mission;
}
