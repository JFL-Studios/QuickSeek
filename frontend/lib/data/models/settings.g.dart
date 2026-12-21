// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Settings _$SettingsFromJson(Map<String, dynamic> json) => _Settings(
  preset: json['preset'] as String? ?? '',
  roundCount: (json['roundCount'] as num?)?.toInt() ?? 5,
  roundDurationSec: (json['roundDurationSec'] as num?)?.toInt() ?? 120,
  intermissionSec: (json['intermissionSec'] as num?)?.toInt() ?? 5,
  countdownSec: (json['countdownSec'] as num?)?.toInt() ?? 3,
  minPlayers: (json['minPlayers'] as num?)?.toInt() ?? 1,
  maxPlayers: (json['maxPlayers'] as num?)?.toInt() ?? 12,
  allowLateJoin: json['allowLateJoin'] as bool? ?? true,
  scoringMode: json['scoringMode'] as String? ?? 'ranked',
  pointsByRank:
      (json['pointsByRank'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ??
      const <int>[100, 75, 50],
  findPoints: (json['findPoints'] as num?)?.toInt() ?? 25,
  maxPoints: (json['maxPoints'] as num?)?.toInt() ?? 100,
  endRoundWhenAllFound: json['endRoundWhenAllFound'] as bool? ?? true,
  missionPools:
      (json['missionPools'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>['outdoor'],
  maxDifficulty: (json['maxDifficulty'] as num?)?.toInt() ?? 3,
  allowRepeatMissions: json['allowRepeatMissions'] as bool? ?? false,
);

Map<String, dynamic> _$SettingsToJson(_Settings instance) => <String, dynamic>{
  'preset': instance.preset,
  'roundCount': instance.roundCount,
  'roundDurationSec': instance.roundDurationSec,
  'intermissionSec': instance.intermissionSec,
  'countdownSec': instance.countdownSec,
  'minPlayers': instance.minPlayers,
  'maxPlayers': instance.maxPlayers,
  'allowLateJoin': instance.allowLateJoin,
  'scoringMode': instance.scoringMode,
  'pointsByRank': instance.pointsByRank,
  'findPoints': instance.findPoints,
  'maxPoints': instance.maxPoints,
  'endRoundWhenAllFound': instance.endRoundWhenAllFound,
  'missionPools': instance.missionPools,
  'maxDifficulty': instance.maxDifficulty,
  'allowRepeatMissions': instance.allowRepeatMissions,
};

_SettingOption _$SettingOptionFromJson(Map<String, dynamic> json) => _SettingOption(
  value: json['value'] as String,
  label: json['label'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['label'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SettingOptionToJson(_SettingOption instance) => <String, dynamic>{
  'value': instance.value,
  'label': instance.label.toJson(),
};

_SettingDef _$SettingDefFromJson(Map<String, dynamic> json) => _SettingDef(
  key: json['key'] as String,
  type: json['type'] as String,
  label: json['label'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['label'] as Map<String, dynamic>),
  description: json['description'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['description'] as Map<String, dynamic>),
  defaultValue: json['default'],
  min: (json['min'] as num?)?.toInt(),
  max: (json['max'] as num?)?.toInt(),
  minItems: (json['minItems'] as num?)?.toInt(),
  maxItems: (json['maxItems'] as num?)?.toInt(),
  options:
      (json['options'] as List<dynamic>?)
          ?.map((e) => SettingOption.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SettingOption>[],
  visibleWhen:
      (json['visibleWhen'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ) ??
      const <String, List<String>>{},
);

Map<String, dynamic> _$SettingDefToJson(_SettingDef instance) => <String, dynamic>{
  'key': instance.key,
  'type': instance.type,
  'label': instance.label.toJson(),
  'description': instance.description.toJson(),
  'default': instance.defaultValue,
  'min': instance.min,
  'max': instance.max,
  'minItems': instance.minItems,
  'maxItems': instance.maxItems,
  'options': instance.options.map((e) => e.toJson()).toList(),
  'visibleWhen': instance.visibleWhen,
};

_Preset _$PresetFromJson(Map<String, dynamic> json) => _Preset(
  id: json['id'] as String,
  label: json['label'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['label'] as Map<String, dynamic>),
  description: json['description'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['description'] as Map<String, dynamic>),
  settings: json['settings'] == null
      ? const Settings()
      : Settings.fromJson(json['settings'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PresetToJson(_Preset instance) => <String, dynamic>{
  'id': instance.id,
  'label': instance.label.toJson(),
  'description': instance.description.toJson(),
  'settings': instance.settings.toJson(),
};

_SettingsSchema _$SettingsSchemaFromJson(Map<String, dynamic> json) => _SettingsSchema(
  version: (json['version'] as num?)?.toInt() ?? 1,
  settings:
      (json['settings'] as List<dynamic>?)
          ?.map((e) => SettingDef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SettingDef>[],
  presets:
      (json['presets'] as List<dynamic>?)
          ?.map((e) => Preset.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Preset>[],
);

Map<String, dynamic> _$SettingsSchemaToJson(_SettingsSchema instance) => <String, dynamic>{
  'version': instance.version,
  'settings': instance.settings.map((e) => e.toJson()).toList(),
  'presets': instance.presets.map((e) => e.toJson()).toList(),
};
