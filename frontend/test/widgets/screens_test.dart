import 'dart:async';

import 'package:camera_frames/camera_frames.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/core/theme/qs_theme.dart';
import 'package:quickseek/core/widgets/widgets.dart';
import 'package:quickseek/data/detection/object_detector.dart';
import 'package:quickseek/data/detection/recognition_engine.dart';
import 'package:quickseek/data/models/mission.dart';
import 'package:quickseek/data/models/session.dart';
import 'package:quickseek/data/models/settings.dart';
import 'package:quickseek/features/home/view/create_sheet.dart';
import 'package:quickseek/features/lobby/view/lobby_screen.dart';
import 'package:quickseek/features/mission/view/mission_screen.dart';
import 'package:quickseek/features/summit/view/summit_screen.dart';
import 'package:quickseek/logic/contracts.dart';
import 'package:quickseek/logic/game_state.dart';
import 'package:quickseek/logic/providers.dart';

class _FakeSessionController extends SessionController {
  int createCalls = 0;
  String? createdNickname;
  String? createdPreset;

  @override
  ActiveSession? build() => null;

  @override
  Future<void> create(String nickname, {String preset = 'classic'}) async {
    createCalls++;
    createdNickname = nickname;
    createdPreset = preset;
  }

  @override
  Future<void> join(String code, String nickname) async {}

  @override
  Future<SessionPreview> preview(String code) => Future.error(UnimplementedError());

  @override
  Future<ActiveSession?> findResumable() async => null;

  @override
  Future<void> resume(ActiveSession session) async {}

  @override
  Future<void> discard(ActiveSession session) async {}

  @override
  Future<void> leave() async {}

  @override
  void endLocally(String? message) {}
}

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
  DetectionMatch? lastMatch;

  @override
  MissionState build() => const MissionState();

  @override
  Future<void> validate({DetectionMatch? match}) async {
    validateCalls++;
    lastMatch = match;
  }
}

class _FakeLiveEngine extends RecognitionEngine {
  final ValueNotifier<CameraController?> _controller = ValueNotifier(null);
  LiveRecognitionState _state = const LiveRecognitionState(mode: RecognitionMode.motion);
  Mission? startedMission;

  @override
  ValueListenable<CameraController?> get cameraController => _controller;

  @override
  LiveRecognitionState get state => _state;

  @override
  bool get isCameraAvailable => true;

  void emitState(LiveRecognitionState next) {
    _state = next;
    notifyListeners();
  }

  @override
  Future<void> warmUp() async {}
  @override
  Future<void> startMission(Mission mission) async => startedMission = mission;
  @override
  Future<void> stopMission() async {}
  @override
  Future<void> switchLens() async {}
  @override
  Future<void> pauseCamera() async {}
  @override
  Future<void> resumeCamera() async {}
  @override
  Future<void> disposeEngine() async {
    _controller.dispose();
    super.dispose();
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

  testWidgets('MissionScreen disables validate during first second, then enables it', (
    tester,
  ) async {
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
        podium: [
          ScoreEntry(rank: 1, playerId: 'p1', nickname: 'Alice', score: 175, missionsFound: 2),
        ],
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
          players: [
            PlayerGameStats(playerId: 'p1', nickname: 'Alice', missionsFound: 2, bestRank: 1),
          ],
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

  testWidgets('MissionScreen auto-validates when live recognition emits a match', (tester) async {
    final startedAt = DateTime.utc(2026, 11, 29, 15, 0, 0);
    final now = startedAt.add(const Duration(seconds: 3));
    final missionCtrl = _FakeMissionController();
    final engine = _FakeLiveEngine();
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
          id: 'm_M67A1B2C',
          targetId: 'six_seven',
          modelClass: 'six_seven',
          label: LocalizedText(fr: 'Mouvement 6-7', en: '6-7 Gesture'),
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
          recognitionEngineProvider.overrideWithValue(engine),
          serverNowProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(theme: buildQsTheme(), home: const MissionScreen()),
      ),
    );
    await tester.pump();

    expect(engine.startedMission?.targetId, 'six_seven');
    expect(find.text('DÉFI MOUVEMENT'), findsOneWidget);

    engine.emitState(
      const LiveRecognitionState(
        mode: RecognitionMode.motion,
        completedReps: 6,
        targetReps: 6,
        stability: 1.0,
        match: DetectionMatch(detectedClass: 'six_seven', confidence: 1.0),
      ),
    );
    await tester.pump();

    expect(missionCtrl.validateCalls, 1);
    expect(missionCtrl.lastMatch?.detectedClass, 'six_seven');
    expect(missionCtrl.lastMatch?.confidence, 1.0);
  });

  test('terrainLabel maps motion and standard mission pools', () {
    expect(terrainLabel(const ['motion']), 'Mouvements');
    expect(terrainLabel(const ['outdoor']), 'Extérieur');
    expect(terrainLabel(const ['indoor']), 'Intérieur');
    expect(terrainLabel(const ['outdoor', 'motion']), 'Mixte');
    expect(terrainLabel(const []), '—');
  });

  testWidgets('LobbyScreen renders MOUVEMENTS for motion mission pool', (tester) async {
    final state = GameState(
      code: 'K7QF3X',
      phase: SessionPhase.lobby,
      hostId: 'p1',
      myId: 'p1',
      settings: const Settings(missionPools: ['motion'], roundCount: 4, roundDurationSec: 60),
      players: const [Player(id: 'p1', nickname: 'Alice')],
      scoreboard: const [ScoreEntry(rank: 1, playerId: 'p1', nickname: 'Alice', score: 0)],
      seq: 1,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [gameControllerProvider.overrideWith(() => _FakeGameController(state))],
        child: MaterialApp(theme: buildQsTheme(), home: const LobbyScreen()),
      ),
    );
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('summary-Terrain')),
        matching: find.text('MOUVEMENTS'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('CreateSheet renders dynamic schema presets and submits chosen preset', (
    tester,
  ) async {
    final fakeSession = _FakeSessionController();
    const schema = SettingsSchema(
      presets: [
        Preset(
          id: 'classic',
          label: LocalizedText(fr: 'Classique', en: 'Classic'),
          description: LocalizedText(fr: '5 manches en extérieur.', en: '5 outdoor rounds.'),
        ),
        Preset(
          id: 'quick',
          label: LocalizedText(fr: 'Rapide', en: 'Quick'),
          description: LocalizedText(fr: '3 manches rapides.', en: '3 quick rounds.'),
        ),
        Preset(
          id: 'demo',
          label: LocalizedText(fr: 'Démo', en: 'Demo'),
          description: LocalizedText(fr: '3 manches faciles.', en: '3 easy rounds.'),
        ),
        Preset(
          id: 'motion',
          label: LocalizedText(fr: 'Mouvements', en: 'Motion'),
          description: LocalizedText(fr: '4 défis gestuels.', en: '4 motion challenges.'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(() => fakeSession),
          settingsSchemaProvider.overrideWith((ref) async => schema),
        ],
        child: MaterialApp(
          theme: buildQsTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showCreateSheet(context),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'Classique'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Rapide'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Démo'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Mouvements'), findsOneWidget);
    expect(find.text('5 manches en extérieur.'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Mouvements'));
    await tester.pump();
    expect(find.text('4 défis gestuels.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Alice');
    await tester.tap(find.text('Monter le camp'));
    await tester.pumpAndSettle();

    expect(fakeSession.createCalls, 1);
    expect(fakeSession.createdNickname, 'Alice');
    expect(fakeSession.createdPreset, 'motion');
  });

  testWidgets('CreateSheet falls back to 4 built-in presets on schema error', (tester) async {
    final fakeSessionError = _FakeSessionController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(() => fakeSessionError),
          settingsSchemaProvider.overrideWith(
            (ref) => Future<SettingsSchema>.error(Exception('offline')),
          ),
        ],
        child: MaterialApp(
          theme: buildQsTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showCreateSheet(context),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'Classique'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Rapide'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Démo'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Mouvements'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Rapide'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Bob');
    await tester.tap(find.text('Monter le camp'));
    await tester.pumpAndSettle();

    expect(fakeSessionError.createCalls, 1);
    expect(fakeSessionError.createdNickname, 'Bob');
    expect(fakeSessionError.createdPreset, 'quick');
  });

  testWidgets('CreateSheet falls back while loading and reconciles removed presets', (
    tester,
  ) async {
    final fakeSessionLoading = _FakeSessionController();
    final completer = Completer<SettingsSchema>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(() => fakeSessionLoading),
          settingsSchemaProvider.overrideWith((ref) => completer.future),
        ],
        child: MaterialApp(
          theme: buildQsTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showCreateSheet(context),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.widgetWithText(ChoiceChip, 'Mouvements'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Mouvements'));
    await tester.pump();

    // Simulate an older backend returning only 3 presets; selection reconciles to first preset.
    completer.complete(
      const SettingsSchema(
        presets: [
          Preset(
            id: 'classic',
            label: LocalizedText(fr: 'Classique', en: 'Classic'),
          ),
          Preset(
            id: 'quick',
            label: LocalizedText(fr: 'Rapide', en: 'Quick'),
          ),
          Preset(
            id: 'demo',
            label: LocalizedText(fr: 'Démo', en: 'Demo'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Clara');
    await tester.tap(find.text('Monter le camp'));
    await tester.pumpAndSettle();

    expect(fakeSessionLoading.createCalls, 1);
    expect(fakeSessionLoading.createdNickname, 'Clara');
    expect(fakeSessionLoading.createdPreset, 'classic');
  });
}
