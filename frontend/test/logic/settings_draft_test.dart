import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/data/models/settings.dart';
import 'package:quickseek/features/lobby/settings_draft.dart';

const _classic = Settings(preset: 'classic');
const _demo = Settings(
  preset: 'demo',
  roundCount: 12,
  roundDurationSec: 45,
  missionPools: ['indoor', 'motion'],
);

const _schema = SettingsSchema(
  settings: [
    SettingDef(key: 'roundCount', type: 'int', defaultValue: 5, min: 1, max: 20),
    SettingDef(key: 'roundDurationSec', type: 'int', defaultValue: 120, min: 15, max: 900),
    SettingDef(key: 'missionPools', type: 'enum_list', minItems: 1, maxItems: 3),
  ],
  presets: [
    Preset(id: 'classic', settings: _classic),
    Preset(id: 'demo', settings: _demo),
  ],
);

Preset _preset(SettingsSchema schema, String id) => schema.presets.firstWhere((p) => p.id == id);

SettingDef _def(String key) => _schema.settings.firstWhere((d) => d.key == key);

void main() {
  group('editableSchema', () {
    test('hides what an older server still describes and keeps the rest in order', () {
      final edited = editableSchema(
        const SettingsSchema(
          settings: [
            SettingDef(key: 'roundCount', type: 'int'),
            SettingDef(key: 'scoringMode', type: 'enum'),
            SettingDef(key: 'pointsByRank', type: 'int_list'),
            SettingDef(key: 'findPoints', type: 'int'),
            SettingDef(key: 'maxPoints', type: 'int'),
            SettingDef(key: 'endRoundWhenAllFound', type: 'bool'),
            SettingDef(key: 'missionPools', type: 'enum_list'),
            SettingDef(key: 'maxDifficulty', type: 'int'),
            SettingDef(key: 'allowRepeatMissions', type: 'bool'),
          ],
          presets: [
            Preset(id: 'classic'),
            Preset(id: 'quick'),
            Preset(id: 'demo'),
            Preset(id: 'motion'),
          ],
        ),
      );

      expect(
        [for (final d in edited.settings) d.key],
        ['roundCount', 'missionPools', 'allowRepeatMissions'],
      );
      expect([for (final p in edited.presets) p.id], ['classic', 'quick', 'demo']);
    });

    test('leaves the current schema untouched', () {
      expect(editableSchema(_schema), _schema);
    });

    test('a hidden setting is never sent, even when the preset changes it', () {
      // Demo preset of the older server: easy indoor objectives only.
      const oldDemo = Settings(roundCount: 3, missionPools: ['indoor'], maxDifficulty: 1);
      final schema = editableSchema(
        _schema.copyWith(
          settings: [
            ..._schema.settings,
            const SettingDef(key: 'maxDifficulty', type: 'int', defaultValue: 3, min: 1, max: 3),
          ],
          presets: const [Preset(id: 'demo', settings: oldDemo)],
        ),
      );
      final draft = SettingsDraft(schema, const Settings())..applyPreset(_preset(schema, 'demo'));

      expect(draft.patch(), {'preset': 'demo'});
    });
  });

  group('preset', () {
    test('is the one of the session, then the one picked', () {
      final draft = SettingsDraft(_schema, _demo);
      expect(draft.presetId, 'demo');

      draft.applyPreset(_preset(_schema, 'classic'));
      expect(draft.presetId, 'classic');
      expect(draft.value(_def('roundCount')), 5);
    });

    test('is unknown with an older server', () {
      final settings = Settings.fromJson(const {'roundCount': 5});
      expect(SettingsDraft(_schema, settings).presetId, '');
    });

    test('is sent alone', () {
      final draft = SettingsDraft(_schema, _classic)..applyPreset(_preset(_schema, 'demo'));
      expect(draft.patch(), {'preset': 'demo'});
    });

    test('is sent before what was changed on top of it', () {
      final draft = SettingsDraft(_schema, _classic)
        ..applyPreset(_preset(_schema, 'demo'))
        ..set('roundCount', 8);
      final patch = draft.patch();
      expect(patch, {'preset': 'demo', 'roundCount': 8});
      expect(patch.keys.first, 'preset');
    });

    test('is sent even if every value already matches: the mode itself changes', () {
      final handmade = _demo.copyWith(preset: 'classic');
      final draft = SettingsDraft(_schema, handmade)..applyPreset(_preset(_schema, 'demo'));
      expect(draft.patch(), {'preset': 'demo'});
    });

    test('is not sent when nothing changes', () {
      final draft = SettingsDraft(_schema, _demo)..applyPreset(_preset(_schema, 'demo'));
      expect(draft.patch(), isEmpty);
    });

    test('is not sent when only a value changes: the mode stays', () {
      final draft = SettingsDraft(_schema, _demo)..set('roundCount', 6);
      expect(draft.patch(), {'roundCount': 6});
      expect(draft.presetId, 'demo');
    });
  });

  test('Settings decodes the preset sent by the server', () {
    expect(Settings.fromJson(const {'preset': 'demo', 'roundCount': 12}).preset, 'demo');
  });
}
