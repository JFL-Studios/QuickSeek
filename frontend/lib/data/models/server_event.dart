import 'mission.dart';
import 'session.dart';
import 'settings.dart';

/// A decoded WebSocket message. Use [ServerEvent.fromJson] on the envelope.
sealed class ServerEvent {
  const ServerEvent(this.seq, this.serverTime);
  final int seq;
  final DateTime serverTime;

  static ServerEvent fromJson(Map<String, dynamic> json) {
    final seq = (json['seq'] as num?)?.toInt() ?? 0;
    final t =
        DateTime.tryParse(json['serverTime'] as String? ?? '')?.toUtc() ?? DateTime.now().toUtc();
    final d = (json['data'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    List<T> list<T>(String k, T Function(Map<String, dynamic>) f) => [
      for (final e in (d[k] as List? ?? const [])) f((e as Map).cast<String, dynamic>()),
    ];
    int i(String k) => (d[k] as num?)?.toInt() ?? 0;
    String s(String k) => d[k] as String? ?? '';
    DateTime time(String k) => DateTime.parse(d[k] as String).toUtc();
    DateTime? timeN(String k) => d[k] == null ? null : time(k);
    Map<String, dynamic> obj(String k) => (d[k] as Map).cast<String, dynamic>();
    return switch (json['type']) {
      'session_snapshot' => SessionSnapshotEvent(seq, t, SessionSnapshot.fromJson(d)),
      'player_joined' => PlayerJoined(seq, t, Player.fromJson(obj('player')), i('playerCount')),
      'player_left' => PlayerLeft(seq, t, s('playerId'), s('nickname'), s('reason')),
      'player_connection' => PlayerConnection(
        seq,
        t,
        s('playerId'),
        connected: d['connected'] == true,
      ),
      'host_changed' => HostChanged(seq, t, s('newHostId'), s('newHostNickname')),
      'settings_updated' => SettingsUpdated(seq, t, Settings.fromJson(obj('settings'))),
      'game_starting' => GameStarting(
        seq,
        t,
        Countdown(countdownSec: i('countdownSec'), startsAt: time('startsAt')),
      ),
      'round_started' => RoundStarted(
        seq,
        t,
        roundNumber: i('roundNumber'),
        totalRounds: i('totalRounds'),
        mission: Mission.fromJson(obj('mission')),
        startedAt: time('startedAt'),
        endsAt: time('endsAt'),
      ),
      'mission_completed' => MissionCompleted(
        seq,
        t,
        roundNumber: i('roundNumber'),
        completion: Completion(
          playerId: s('playerId'),
          nickname: s('nickname'),
          receivedAt: t,
          rank: i('rank'),
          points: i('points'),
          elapsedMs: i('elapsedMs'),
          confidence: (d['confidence'] as num?)?.toDouble() ?? 1,
        ),
        totalScore: i('totalScore'),
        completionsCount: i('completionsCount'),
      ),
      'scoreboard_updated' => ScoreboardUpdated(seq, t, list('scoreboard', ScoreEntry.fromJson)),
      'round_ended' => RoundEnded(
        seq,
        t,
        roundNumber: i('roundNumber'),
        mission: Mission.fromJson(obj('mission')),
        reason: s('reason'),
        endedAt: time('endedAt'),
        nextRoundAt: timeN('nextRoundAt'),
        completions: list('completions', Completion.fromJson),
        scoreboard: list('scoreboard', ScoreEntry.fromJson),
      ),
      'game_ended' => GameEnded(
        seq,
        t,
        scoreboard: list('scoreboard', ScoreEntry.fromJson),
        summary: GameSummary.fromJson(d),
      ),
      'session_closed' => SessionClosed(seq, t, s('reason')),
      'server_shutdown' => ServerShutdown(seq, t),
      'pong' => Pong(seq, t),
      _ => UnknownEvent(seq, t, '${json['type']}'),
    };
  }
}

final class SessionSnapshotEvent extends ServerEvent {
  const SessionSnapshotEvent(super.seq, super.serverTime, this.snapshot);
  final SessionSnapshot snapshot;
}

final class PlayerJoined extends ServerEvent {
  const PlayerJoined(super.seq, super.serverTime, this.player, this.playerCount);
  final Player player;
  final int playerCount;
}

final class PlayerLeft extends ServerEvent {
  const PlayerLeft(super.seq, super.serverTime, this.playerId, this.nickname, this.reason);
  final String playerId, nickname;

  /// `left`, `kicked` or `timeout`.
  final String reason;
}

final class PlayerConnection extends ServerEvent {
  const PlayerConnection(super.seq, super.serverTime, this.playerId, {required this.connected});
  final String playerId;
  final bool connected;
}

final class HostChanged extends ServerEvent {
  const HostChanged(super.seq, super.serverTime, this.newHostId, this.newHostNickname);
  final String newHostId, newHostNickname;
}

final class SettingsUpdated extends ServerEvent {
  const SettingsUpdated(super.seq, super.serverTime, this.settings);
  final Settings settings;
}

final class GameStarting extends ServerEvent {
  const GameStarting(super.seq, super.serverTime, this.countdown);
  final Countdown countdown;
}

final class RoundStarted extends ServerEvent {
  const RoundStarted(
    super.seq,
    super.serverTime, {
    required this.roundNumber,
    required this.totalRounds,
    required this.mission,
    required this.startedAt,
    required this.endsAt,
  });
  final int roundNumber, totalRounds;
  final Mission mission;
  final DateTime startedAt, endsAt;
}

final class MissionCompleted extends ServerEvent {
  const MissionCompleted(
    super.seq,
    super.serverTime, {
    required this.roundNumber,
    required this.completion,
    required this.totalScore,
    required this.completionsCount,
  });
  final int roundNumber, totalScore, completionsCount;
  final Completion completion;
}

final class ScoreboardUpdated extends ServerEvent {
  const ScoreboardUpdated(super.seq, super.serverTime, this.scoreboard);
  final List<ScoreEntry> scoreboard;
}

final class RoundEnded extends ServerEvent {
  const RoundEnded(
    super.seq,
    super.serverTime, {
    required this.roundNumber,
    required this.mission,
    required this.reason,
    required this.endedAt,
    required this.nextRoundAt,
    required this.completions,
    required this.scoreboard,
  });
  final int roundNumber;
  final Mission mission;
  final String reason;
  final DateTime endedAt;
  final DateTime? nextRoundAt;
  final List<Completion> completions;
  final List<ScoreEntry> scoreboard;
}

final class GameEnded extends ServerEvent {
  const GameEnded(super.seq, super.serverTime, {required this.scoreboard, required this.summary});
  final List<ScoreEntry> scoreboard;
  final GameSummary summary;
}

final class SessionClosed extends ServerEvent {
  const SessionClosed(super.seq, super.serverTime, this.reason);
  final String reason;
}

final class ServerShutdown extends ServerEvent {
  const ServerShutdown(super.seq, super.serverTime);
}

final class Pong extends ServerEvent {
  const Pong(super.seq, super.serverTime);
}

final class UnknownEvent extends ServerEvent {
  const UnknownEvent(super.seq, super.serverTime, this.type);
  final String type;
}
