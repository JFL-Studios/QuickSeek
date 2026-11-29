import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/core/theme/qs_theme.dart';
import 'package:quickseek/core/widgets/widgets.dart';
import 'package:quickseek/data/models/mission.dart';
import 'package:quickseek/data/models/session.dart';
import 'package:quickseek/data/models/settings.dart';
import 'package:quickseek/features/mission/view/mission_screen.dart';
import 'package:quickseek/features/summit/view/summit_screen.dart';
import 'package:quickseek/logic/contracts.dart';
import 'package:quickseek/logic/game_state.dart';
import 'package:quickseek/logic/providers.dart';

class _FakeGameController extends GameController {
  _FakeGameController(this._initial);
  final GameState _initial;

  @override
  GameState? build() => _initial;

  @override
  Future<void> start() async {}
  @override
  Future<void> skip() async {}
  @override
  Future<void> end() async {}
  @override
  Future<void> restart() async {}
  @override
  Future<void> kick(String playerId) async {}
  @override
  Future<void> updateSettings(Map<String, dynamic> patch) async {}
  @override
  Future<void> refresh() async {}
  @override
  void dismissToast(String id) {}
}

class _FakeMissionController extends MissionController {
  int validateCalls = 0;

  @override
  MissionState build() => const MissionState();

  @override
  Future<void> validate() async {
    validateCalls++;
  }
}

void main() {
  testWidgets('QsCodeInput normalizes lowercase and calls onCompleted at 6 chars', (tester) async {
    String? completed;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildQsTheme(),
        home: Scaffold(
          body: QsCodeInput(onChanged: (_) {}, onCompleted: (v) => completed = v),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'k7qf3x');
    await tester.pump();
    expect(completed, 'K7QF3X');
  });

  testWidgets('MissionScreen disables validate during first second, then enables it', (tester) async {
    final startedAt = DateTime.utc(2026, 11, 29, 15, 0, 0);
    var now = startedAt.add(const Duration(milliseconds: 200));
    final missionCtrl = _FakeMissionController();
    final state = GameState(
      code: 'K7QF3X',
      phase: SessionPhase.roundActive,
      hostId: 'p1',
      myId: 'p1',
      settings: const Settings(roundCount: 3, roundDurationSec: 60),
      players: const [Player(id: 'p1', nickname: 'Alice')],
      scoreboard: const [ScoreEntry(rank: 1, playerId: 'p1', nickname: 'Alice', score: 0)],
      seq: 2,
      round: RoundView(
        number: 1,
        totalRounds: 3,
        mission: const Mission(
          id: 'm1',
          modelClass: 'cup',
          label: LocalizedText(fr: 'Tasse', en: 'Cup'),
        ),
        startedAt: startedAt,
        endsAt: startedAt.add(const Duration(seconds: 60)),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameControllerProvider.overrideWith(() => _FakeGameController(state)),
          missionControllerProvider.overrideWith(() => missionCtrl),
          serverNowProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(theme: buildQsTheme(), home: const MissionScreen()),
      ),
    );

    // At +200ms, button tap does not trigger validate.
    await tester.tap(find.text('Valider la trouvaille'));
    await tester.pump();
    expect(missionCtrl.validateCalls, 0);

    // Advance past 1s and let unlock timer fire.
    now = startedAt.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Valider la trouvaille'));
    await tester.pump();
    expect(missionCtrl.validateCalls, 1);
  });

  testWidgets('SummitScreen shows host action and stats cards', (tester) async {
    final state = GameState(
      code: 'K7QF3X',
      phase: SessionPhase.finished,
      hostId: 'p1',
      myId: 'p1',
      settings: const Settings(),
      players: const [Player(id: 'p1', nickname: 'Alice')],
      scoreboard: const [
        ScoreEntry(rank: 1, playerId: 'p1', nickname: 'Alice', score: 175, missionsFound: 2),
      ],
      summary: const GameSummary(
        podium: [ScoreEntry(rank: 1, playerId: 'p1', nickname: 'Alice', score: 175, missionsFound: 2)],
        stats: GameStats(
          totalRoundsPlayed: 2,
          totalCompletions: 2,
          fastestFind: FastestFind(
            playerId: 'p1',
            nickname: 'Alice',
            roundNumber: 1,
            missionLabel: LocalizedText(fr: 'Tasse', en: 'Cup'),
            elapsedMs: 4200,
          ),
          players: [PlayerGameStats(playerId: 'p1', nickname: 'Alice', missionsFound: 2, bestRank: 1)],
        ),
      ),
      seq: 10,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [gameControllerProvider.overrideWith(() => _FakeGameController(state))],
        child: MaterialApp(theme: buildQsTheme(), home: const SummitScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('SOMMET ATTEINT'), findsOneWidget);
    expect(find.text('BALISE LA PLUS RAPIDE'), findsOneWidget);
    expect(find.text('Nouvelle expédition'), findsOneWidget);
    expect(find.text('1er'), findsOneWidget);
  });
}
