import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/data/models/mission.dart';
import 'package:quickseek/data/models/session.dart';
import 'package:quickseek/data/models/settings.dart';
import 'package:quickseek/logic/game_state.dart';
import 'package:quickseek/router.dart';

void main() {
  const session = ActiveSession(code: 'K7QF3X', playerId: 'p1', token: 't');
  GameState game(SessionPhase phase, {List<Completion> found = const []}) => GameState(
    code: 'K7QF3X',
    phase: phase,
    hostId: 'p1',
    myId: 'p1',
    settings: const Settings(),
    players: const [],
    scoreboard: const [],
    seq: 1,
    round: RoundView(
      number: 1,
      totalRounds: 3,
      mission: const Mission(id: 'm', modelClass: 'cup'),
      startedAt: DateTime.utc(2026),
      endsAt: DateTime.utc(2026, 1, 1, 0, 2),
      completions: found,
    ),
  );

  test('location follows the state', () {
    expect(locationFor(null, game(SessionPhase.lobby)), '/');
    expect(locationFor(session, null), '/s/K7QF3X');
    expect(locationFor(session, game(SessionPhase.lobby)), '/s/K7QF3X/lobby');
    expect(locationFor(session, game(SessionPhase.countdown)), '/s/K7QF3X/start');
    expect(locationFor(session, game(SessionPhase.roundActive)), '/s/K7QF3X/mission');
    expect(locationFor(session, game(SessionPhase.roundResults)), '/s/K7QF3X/results');
    expect(locationFor(session, game(SessionPhase.finished)), '/s/K7QF3X/summit');
  });

  test('results only when I found the current beacon', () {
    const mine = Completion(playerId: 'p1', nickname: 'A');
    const other = Completion(playerId: 'p2', nickname: 'B');
    expect(
      locationFor(session, game(SessionPhase.roundActive, found: [mine])),
      '/s/K7QF3X/results',
    );
    expect(
      locationFor(session, game(SessionPhase.roundActive, found: [other])),
      '/s/K7QF3X/mission',
    );
  });

  test('join links', () {
    expect(joinCodeFrom(Uri.parse('quickseek://join/k7qf3x')), 'K7QF3X');
    expect(joinCodeFrom(Uri.parse('/join/K7QF3X')), 'K7QF3X');
    expect(joinCodeFrom(Uri.parse('/join?code=K7QF3X')), 'K7QF3X');
    expect(joinCodeFrom(Uri.parse('quickseek://join/K7QF30')), isNull);
    expect(joinCodeFrom(Uri.parse('quickseek://other/K7QF3X')), isNull);
    expect(joinCodeFrom(Uri.parse('/')), isNull);
  });
}
