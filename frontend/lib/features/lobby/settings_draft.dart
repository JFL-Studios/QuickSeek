import 'package:flutter/foundation.dart';

import '../../data/models/settings.dart';

/// Edited copy of the settings. Pure logic behind the settings sheet.
class SettingsDraft {
  SettingsDraft(this.schema, Settings current) : _current = current.toJson() {
    _values = Map.of(_current);
  }

  final SettingsSchema schema;
  final Map<String, dynamic> _current;
  late Map<String, dynamic> _values;
  Preset? _preset;

  Preset? get preset => _preset;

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
        preset != null &&
        base.entries.any((e) => !_same(e.value, _current[e.key]));
    final reference = presetChanges ? base : _current;
    return {
      if (presetChanges) 'preset': preset.id,
      for (final def in schema.settings)
        if (isVisible(def) && !_same(value(def), _read(reference, def))) def.key: value(def),
    };
  }

  /// French message for a value the server would refuse, else null.
  String? error(SettingDef def) {
    final current = value(def);
    if (def.type == 'int_list' && current is List) {
      final min = def.min ?? 0, max = def.max ?? 1000;
      if (current.length < (def.minItems ?? 1) || current.length > (def.maxItems ?? 5)) {
        return 'De ${def.minItems ?? 1} à ${def.maxItems ?? 5} valeurs';
      }
      if (current.any((v) => v is! int || v < min || v > max)) {
        return 'Chaque valeur doit être entre $min et $max';
      }
      for (var i = 1; i < current.length; i++) {
        if ((current[i] as int) > (current[i - 1] as int)) {
          return 'Les points doivent aller en diminuant';
        }
      }
    }
    if (def.type == 'enum_list' && current is List && current.length < (def.minItems ?? 1)) {
      return 'Choisis au moins une option';
    }
    return null;
  }

  bool get isValid => schema.settings.every((def) => !isVisible(def) || error(def) == null);

  static Object? _read(Map<String, dynamic> values, SettingDef def) =>
      values[def.key] ?? def.defaultValue;

  static bool _same(Object? a, Object? b) =>
      a is List && b is List ? listEquals<Object?>(a, b) : a == b;
}

/// French message under the field refused by the server (whose own message is
/// in English).
String serverFieldMessage(SettingDef def) => switch (def.key) {
  'minPlayers' => 'Ne doit pas dépasser le maximum de joueurs',
  'maxPlayers' => "Trop bas pour l'équipe ou pour le minimum de joueurs",
  _ when def.type == 'int' && def.min != null && def.max != null =>
    'Choisis une valeur entre ${def.min} et ${def.max}',
  _ => 'Valeur non valide',
};
