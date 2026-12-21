import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/core/utils/backoff.dart';
import 'package:quickseek/core/utils/clock_offset.dart';
import 'package:quickseek/data/models/mission.dart';
import 'package:quickseek/data/models/server_event.dart';
import 'package:quickseek/data/models/session.dart';
import 'package:quickseek/data/models/settings.dart';
import 'package:quickseek/logic/reduce.dart';

void main() {
  final t0 = DateTime.utc(2026, 11, 29, 15, 0, 0);
  const m1 = Mission(
    id: 'm_1',
    modelClass: 'cup',
    label: LocalizedText(fr: 'Tasse', en: 'Cup'),
  );

  SessionSnapshot baseSnapshot({SessionPhase state = SessionPhase.lobby, int seq = 1}) =>
      SessionSnapshot(
        code: 'K7QF3X',
        state: state,
        hostId: 'p1',
        selfPlayerId: 'p1',
        players: const [
          Player(id: 'p1', nickname: 'Alice'),
          Player(id: 'p2', nickname: 'Bob'),
        ],
        seq: seq,
        serverTime: t0,
      );

  test('reduce applies snapshot, ignores stale seq, and handles full game lifecycle', () {
    var g = reduce(null, SessionSnapshotEvent(1, t0, baseSnapshot()));
    expect(g, isNotNull);
    expect(g!.myId, 'p1');
    expect(g.isHost, isTrue);

    // Stale seq is ignored.
    final stale = reduce(g, HostChanged(1, t0, 'p2', 'Bob'));
    expect(stale!.hostId, 'p1');

    // PlayerJoined + PlayerLeft in lobby removes player.
    g = reduce(g, PlayerJoined(2, t0, const Player(id: 'p3', nickname: 'Carole'), 3));
    expect(g!.players.length, 3);
    g = reduce(g, PlayerLeft(3, t0, 'p3', 'Carole', 'left'));
    expect(g!.players.length, 2);

    // SettingsUpdated + HostChanged + GameStarting.
    g = reduce(g, SettingsUpdated(4, t0, const Settings(roundCount: 3)));
    expect(g!.settings.roundCount, 3);
    g = reduce(g, HostChanged(5, t0, 'p2', 'Bob'));
    expect(g!.hostId, 'p2');
    g = reduce(
      g,
      GameStarting(6, t0, Countdown(countdownSec: 3, startsAt: t0.add(const Duration(seconds: 3)))),
    );
    expect(g!.phase, SessionPhase.countdown);

    // RoundStarted + MissionCompleted (adds toast for other player).
    g = reduce(
      g,
      RoundStarted(
        7,
        t0,
        roundNumber: 1,
        totalRounds: 3,
        mission: m1,
        startedAt: t0,
        endsAt: t0.add(const Duration(minutes: 2)),
      ),
    );
    expect(g!.phase, SessionPhase.roundActive);
    g = reduce(
      g,
      MissionCompleted(
        8,
        t0,
        roundNumber: 1,
        completion: const Completion(
          playerId: 'p2',
          nickname: 'Bob',
          rank: 1,
          points: 100,
          elapsedMs: 5000,
        ),
        totalScore: 100,
        completionsCount: 1,
      ),
    );
    expect(g!.round!.completions.length, 1);
    expect(g.toasts.length, 1);
    expect(g.toasts.first.message, contains('Bob'));

    // PlayerLeft during game keeps player in list with status left.
    g = reduce(g, PlayerLeft(9, t0, 'p2', 'Bob', 'left'));
    expect(g!.players.firstWhere((p) => p.id == 'p2').status, PlayerStatus.left);

    // RoundEnded + GameEnded + SessionClosed.
    g = reduce(
      g,
      RoundEnded(
        10,
        t0,
        roundNumber: 1,
        mission: m1,
        reason: 'all_found',
        endedAt: t0,
        nextRoundAt: null,
        completions: g.round!.completions,
        scoreboard: const [ScoreEntry(rank: 1, playerId: 'p2', nickname: 'Bob', score: 100)],
      ),
    );
    expect(g!.phase, SessionPhase.roundResults);

    g = reduce(
      g,
      GameEnded(
        11,
        t0,
        scoreboard: const [ScoreEntry(rank: 1, playerId: 'p2', nickname: 'Bob', score: 100)],
        summary: const GameSummary(reason: 'completed'),
      ),
    );
    expect(g!.phase, SessionPhase.finished);
    expect(g.summary, isNotNull);

    g = reduce(g, SessionClosed(12, t0, 'finished_ttl'));
    expect(g!.phase, SessionPhase.closed);
  });

  test('ClockOffsetTracker averages last 5 samples', () {
    final local = t0;
    final tracker = ClockOffsetTracker(localNow: () => local);
    for (final ms in [100, 200, 300, 400, 500, 600]) {
      tracker.record(local.add(Duration(milliseconds: ms)));
    }
    // Last 5 samples: 200..600 -> mean 400 ms.
    expect(tracker.offset, const Duration(milliseconds: 400));
  });

  test('Backoff sequence caps at 5s ±20% and resets', () {
    final b = Backoff(random: Random(1));
    expect(b.next(), Duration.zero);
    final d1 = b.next().inMilliseconds;
    expect(d1, inInclusiveRange(400, 600));
    b.next();
    b.next();
    b.next();
    final cap = b.next().inMilliseconds;
    expect(cap, inInclusiveRange(4000, 6000));
    b.reset();
    expect(b.next(), Duration.zero);
  });
}
