import '../data/models/server_event.dart';
import '../data/models/session.dart';
import 'game_state.dart';

/// Pure state transition function: applies a [ServerEvent] to [state].
GameState? reduce(GameState? state, ServerEvent event) {
  if (event is SessionSnapshotEvent) {
    final next = GameState.fromSnapshot(event.snapshot, selfId: state?.myId);
    final sameRound =
        state != null && state.round?.mission.id != null && state.round?.mission.id == next.round?.mission.id;
    return sameRound ? next.copyWith(toasts: state.toasts) : next;
  }

  if (state == null) return null;
  if (event.seq > 0 && event.seq <= state.seq) return state;
  final seq = event.seq > state.seq ? event.seq : state.seq;

  return switch (event) {
    SessionSnapshotEvent() => state,
    PlayerJoined(:final player) => state.copyWith(
      seq: seq,
      players: [
        for (final p in state.players)
          if (p.id != player.id) p,
        player,
      ],
    ),
    PlayerLeft(:final playerId, :final reason) => _applyPlayerLeft(state, seq, playerId, reason),
    PlayerConnection(:final playerId, :final connected) => state.copyWith(
      seq: seq,
      players: [
        for (final p in state.players) p.id == playerId ? p.copyWith(connected: connected) : p,
      ],
      scoreboard: [
        for (final s in state.scoreboard)
          s.playerId == playerId ? s.copyWith(connected: connected) : s,
      ],
    ),
    HostChanged(:final newHostId) => state.copyWith(seq: seq, hostId: newHostId),
    SettingsUpdated(:final settings) => state.copyWith(seq: seq, settings: settings),
    GameStarting(:final countdown) => state.copyWith(
      seq: seq,
      phase: SessionPhase.countdown,
      countdown: countdown,
      nextTransitionAt: countdown.startsAt,
      toasts: const [],
    ),
    RoundStarted() => state.copyWith(
      seq: seq,
      phase: SessionPhase.roundActive,
      countdown: null,
      round: RoundView(
        number: event.roundNumber,
        totalRounds: event.totalRounds,
        mission: event.mission,
        startedAt: event.startedAt,
        endsAt: event.endsAt,
      ),
      nextTransitionAt: event.endsAt,
      toasts: const [],
    ),
    MissionCompleted() => _applyMissionCompleted(state, seq, event),
    ScoreboardUpdated(:final scoreboard) => state.copyWith(seq: seq, scoreboard: scoreboard),
    RoundEnded() => _applyRoundEnded(state, seq, event),
    GameEnded(:final scoreboard, :final summary) => state.copyWith(
      seq: seq,
      phase: SessionPhase.finished,
      scoreboard: scoreboard,
      summary: summary,
      nextTransitionAt: null,
    ),
    SessionClosed() => state.copyWith(seq: seq, phase: SessionPhase.closed),
    ServerShutdown() || Pong() || UnknownEvent() => state.copyWith(seq: seq),
  };
}

GameState _applyPlayerLeft(GameState state, int seq, String playerId, String reason) {
  if (state.phase == SessionPhase.lobby) {
    return state.copyWith(
      seq: seq,
      players: [
        for (final p in state.players)
          if (p.id != playerId) p,
      ],
    );
  }
  final status = reason == 'kicked' ? PlayerStatus.kicked : PlayerStatus.left;
  return state.copyWith(
    seq: seq,
    players: [
      for (final p in state.players)
        p.id == playerId ? p.copyWith(status: status, connected: false) : p,
    ],
    scoreboard: [
      for (final s in state.scoreboard)
        s.playerId == playerId ? s.copyWith(status: status, connected: false) : s,
    ],
  );
}

GameState _applyMissionCompleted(GameState state, int seq, MissionCompleted e) {
  final round = state.round;
  final comp = e.completion;
  final updatedRound = round == null
      ? null
      : round.copyWith(
          completions: [
            for (final c in round.completions)
              if (c.playerId != comp.playerId) c,
            comp,
          ],
        );
  final updatedPlayers = [
    for (final p in state.players)
      p.id == comp.playerId
          ? p.copyWith(score: e.totalScore, missionsFound: p.missionsFound + 1)
          : p,
  ];
  final toasts = [
    ...state.toasts,
    if (comp.playerId != state.myId)
      GameToast(
        id: '$seq-${comp.playerId}',
        message: '${comp.nickname} a trouvé la balise !',
        detail: e.completionsCount == 1 ? '1 trouvaille' : '${e.completionsCount} trouvailles',
      ),
  ];
  return state.copyWith(
    seq: seq,
    round: updatedRound,
    players: updatedPlayers,
    toasts: toasts,
  );
}

GameState _applyRoundEnded(GameState state, int seq, RoundEnded e) {
  final current = state.round;
  final round = current != null && current.number == e.roundNumber
      ? current.copyWith(
          mission: e.mission,
          endedAt: e.endedAt,
          endReason: e.reason,
          nextRoundAt: e.nextRoundAt,
          completions: e.completions,
        )
      : RoundView(
          number: e.roundNumber,
          totalRounds: state.settings.roundCount,
          mission: e.mission,
          startedAt: e.endedAt,
          endsAt: e.endedAt,
          endedAt: e.endedAt,
          endReason: e.reason,
          nextRoundAt: e.nextRoundAt,
          completions: e.completions,
        );
  return state.copyWith(
    seq: seq,
    phase: SessionPhase.roundResults,
    round: round,
    scoreboard: e.scoreboard,
    nextTransitionAt: e.nextRoundAt,
  );
}
