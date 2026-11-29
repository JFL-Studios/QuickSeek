import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/core/theme/qs_theme.dart';
import 'package:quickseek/data/models/mission.dart';
import 'package:quickseek/data/models/session.dart';
import 'package:quickseek/data/models/settings.dart';
import 'package:quickseek/features/lobby/view/settings_sheet.dart';
import 'package:quickseek/logic/contracts.dart';
import 'package:quickseek/logic/game_state.dart';
import 'package:quickseek/logic/providers.dart';

class _FakeGameController extends GameController {
  _FakeGameController(this._settings);

  final Settings _settings;
  final patches = <Map<String, dynamic>>[];

  @override
  GameState? build() => GameState(
    code: 'K7QF3X',
    phase: SessionPhase.lobby,
    hostId: 'p1',
    myId: 'p1',
    settings: _settings,
    players: const [Player(id: 'p1', nickname: 'Alice')],
    scoreboard: const [],
    seq: 1,
  );

  @override
  Future<void> updateSettings(Map<String, dynamic> patch) async => patches.add(patch);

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
  Future<void> refresh() async {}
  @override
  void dismissToast(String id) {}
}

LocalizedText _fr(String fr) => LocalizedText(fr: fr, en: fr);

const _demo = Settings(
  preset: 'demo',
  roundCount: 12,
  roundDurationSec: 45,
  missionPools: ['indoor', 'motion'],
);

/// Everything the server deployed before this version describes, plus the
/// `preset` marker of the current one.
final _schema = SettingsSchema(
  settings: [
    SettingDef(
      key: 'roundCount',
      type: 'int',
      label: _fr("Nombre d'objectifs"),
      defaultValue: 5,
      min: 1,
      max: 20,
    ),
    SettingDef(
      key: 'pointsByRank',
      type: 'int_list',
      label: _fr('Points par rang'),
      defaultValue: const [100, 75, 50],
      min: 0,
      max: 1000,
      minItems: 1,
      maxItems: 5,
    ),
    SettingDef(
      key: 'findPoints',
      type: 'int',
      label: _fr('Points de participation'),
      defaultValue: 25,
      min: 0,
      max: 1000,
    ),
    SettingDef(
      key: 'endRoundWhenAllFound',
      type: 'bool',
      label: _fr('Finir quand tous ont réussi'),
      defaultValue: true,
    ),
    SettingDef(
      key: 'missionPools',
      type: 'enum_list',
      label: _fr("Types d'objectifs"),
      defaultValue: const ['outdoor'],
      minItems: 1,
      maxItems: 3,
      options: [
        SettingOption(value: 'outdoor', label: _fr('Extérieur')),
        SettingOption(value: 'indoor', label: _fr('Intérieur')),
        SettingOption(value: 'motion', label: _fr('Mouvements')),
      ],
    ),
    SettingDef(
      key: 'maxDifficulty',
      type: 'int',
      label: _fr('Difficulté maximale'),
      defaultValue: 3,
      min: 1,
      max: 3,
    ),
  ],
  presets: [
    Preset(
      id: 'classic',
      label: _fr('Classique'),
      settings: const Settings(preset: 'classic'),
    ),
    Preset(
      id: 'quick',
      label: _fr('Rapide'),
      settings: const Settings(preset: 'quick', roundCount: 3, roundDurationSec: 60),
    ),
    Preset(id: 'demo', label: _fr('Démo'), settings: _demo),
    Preset(
      id: 'motion',
      label: _fr('Mouvements'),
      settings: const Settings(roundCount: 4, missionPools: ['motion']),
    ),
  ],
);

void main() {
  Future<_FakeGameController> open(WidgetTester tester, Settings settings) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final game = _FakeGameController(settings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameControllerProvider.overrideWith(() => game),
          settingsSchemaProvider.overrideWith((ref) async => _schema),
        ],
        child: MaterialApp(
          theme: buildQsTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showSettingsSheet(context),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    return game;
  }

  List<String> labels<T extends Widget>(WidgetTester tester) => [
    for (final e in find.byType(T).evaluate())
      tester
          .widget<Text>(find.descendant(of: find.byWidget(e.widget), matching: find.byType(Text)))
          .data!,
  ];

  String? selectedMode(WidgetTester tester) {
    for (final chip in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip))) {
      if (chip.selected) return (chip.label as Text).data;
    }
    return null;
  }

  testWidgets('offers three modes, movements being only an objective type', (tester) async {
    await open(tester, const Settings(preset: 'classic'));

    expect(labels<ChoiceChip>(tester), ['Classique', 'Rapide', 'Démo']);
    expect(labels<FilterChip>(tester), ['Extérieur', 'Intérieur', 'Mouvements']);
  });

  testWidgets('no longer offers scoring, end of round nor difficulty', (tester) async {
    await open(tester, const Settings(preset: 'classic'));

    expect(find.text("Nombre d'objectifs"), findsOneWidget);
    for (final removed in [
      'Points par rang',
      'Points de participation',
      'Finir quand tous ont réussi',
      'Difficulté maximale',
    ]) {
      expect(find.text(removed), findsNothing, reason: removed);
    }
  });

  testWidgets('shows the mode of the session and leaves it when another is saved', (tester) async {
    final game = await open(tester, _demo);
    expect(selectedMode(tester), 'Démo');

    await tester.tap(find.text('Classique'));
    await tester.pumpAndSettle();
    expect(selectedMode(tester), 'Classique');

    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(game.patches, [
      {'preset': 'classic'},
    ]);
    expect(find.byType(SettingsSheet), findsNothing);
  });

  testWidgets('switches to demo mode', (tester) async {
    final game = await open(tester, const Settings(preset: 'classic'));
    expect(selectedMode(tester), 'Classique');

    await tester.tap(find.text('Démo'));
    await tester.pumpAndSettle();
    // Both types of the demo get ticked.
    expect(
      [for (final chip in tester.widgetList<FilterChip>(find.byType(FilterChip))) chip.selected],
      [false, true, true],
    );

    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(game.patches, [
      {'preset': 'demo'},
    ]);
  });

  testWidgets('selects no mode when the server does not tell it', (tester) async {
    await open(tester, const Settings());
    expect(selectedMode(tester), isNull);
  });
}
