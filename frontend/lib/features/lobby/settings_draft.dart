import 'package:flutter/foundation.dart';

import '../../data/models/settings.dart';
import '../../l10n/strings.dart';

/// Settings an older server may still describe but that players can no longer
/// change: the server keeps their default values.
const hiddenSettingKeys = {
  'scoringMode',
  'maxPoints',
  'pointsByRank',
  'findPoints',
  'endRoundWhenAllFound',
  'maxDifficulty',
};

/// Presets an older server may still offer: movements are only one of the
/// objective types now.
const hiddenPresetIds = {'motion'};

/// The part of [schema] the guide can edit.
SettingsSchema editableSchema(SettingsSchema schema) => schema.copyWith(
  settings: [
    for (final def in schema.settings)
      if (!hiddenSettingKeys.contains(def.key)) def,
  ],
  presets: [
    for (final preset in schema.presets)
      if (!hiddenPresetIds.contains(preset.id)) preset,
  ],
);

/// Edited copy of the settings. Pure logic behind the settings sheet.
class SettingsDraft {
  SettingsDraft(this.schema, Settings current) : _current = current.toJson() {
    _values = Map.of(_current);
  }

  final SettingsSchema schema;
  final Map<String, dynamic> _current;
  late Map<String, dynamic> _values;
  Preset? _preset;

  /// The preset picked here, else the one the session already plays with.
  /// Empty when unknown (older server).
  String get presetId => _preset?.id ?? '${_current['preset']}';

  Object? value(SettingDef def) => _read(_values, def);

  void set(String key, Object value) => _values = {..._values, key: value};

  void applyPreset(Preset preset) {
    _preset = preset;
    _values = {..._values, ...preset.settings.toJson()};
  }

  bool isVisible(SettingDef def) {
    for (final MapEntry(:key, value: allowed) in def.visibleWhen.entries) {
      Object? actual = _values[key];
      for (final other in schema.settings) {
        if (other.key == key) actual = value(other);
      }
      final matches = actual is List
          ? actual.any((v) => allowed.contains('$v'))
          : allowed.contains('$actual');
      if (!matches) return false;
    }
    return true;
  }

  /// Only what changed; `preset` first, then the differences with it.
  Map<String, dynamic> patch() {
    final preset = _preset;
    final base = preset == null ? _current : {..._current, ...preset.settings.toJson()};
    final presetChanges =
        preset != null && base.entries.any((e) => !_same(e.value, _current[e.key]));
    final reference = presetChanges ? base : _current;
    return {
      if (presetChanges) 'preset': preset.id,
      for (final def in schema.settings)
        if (isVisible(def) && !_same(value(def), _read(reference, def))) def.key: value(def),
    };
  }

  /// Message (app language) for a value the server would refuse, else null.
  String? error(SettingDef def) {
    final current = value(def);
    if (def.type == 'int_list' && current is List) {
      final min = def.min ?? 0, max = def.max ?? 1000;
      if (current.length < (def.minItems ?? 1) || current.length > (def.maxItems ?? 5)) {
        return S.current.valueCount(def.minItems ?? 1, def.maxItems ?? 5);
      }
      if (current.any((v) => v is! int || v < min || v > max)) {
        return S.current.valueRange(min, max);
      }
      for (var i = 1; i < current.length; i++) {
        if ((current[i] as int) > (current[i - 1] as int)) {
          return S.current.pointsMustDecrease;
        }
      }
    }
    if (def.type == 'enum_list' && current is List && current.length < (def.minItems ?? 1)) {
      return S.current.chooseAtLeastOne;
    }
    return null;
  }

  bool get isValid => schema.settings.every((def) => !isVisible(def) || error(def) == null);

  static Object? _read(Map<String, dynamic> values, SettingDef def) =>
      values[def.key] ?? def.defaultValue;

  static bool _same(Object? a, Object? b) =>
      a is List && b is List ? listEquals<Object?>(a, b) : a == b;
}

/// Message under the field refused by the server (whose own message is
/// always in English).
String serverFieldMessage(SettingDef def) => switch (def.key) {
  'minPlayers' => S.current.minPlayersTooHigh,
  'maxPlayers' => S.current.maxPlayersTooLow,
  _ when def.type == 'int' && def.min != null && def.max != null => S.current.chooseBetween(
    def.min!,
    def.max!,
  ),
  _ => S.current.invalidValue,
};
