import 'package:freezed_annotation/freezed_annotation.dart';

import 'mission.dart';

part 'settings.freezed.dart';
part 'settings.g.dart';

@freezed
abstract class Settings with _$Settings {
  const factory Settings({
    // Last preset applied (`classic`, `quick`, `demo`); empty from an older server.
    @Default('') String preset,
    @Default(5) int roundCount,
    @Default(120) int roundDurationSec,
    @Default(5) int intermissionSec,
    @Default(3) int countdownSec,
    @Default(1) int minPlayers,
    @Default(12) int maxPlayers,
    @Default(true) bool allowLateJoin,
    // Always 'ranked' now; kept so the server's JSON still decodes.
    @Default('ranked') String scoringMode,
    @Default(<int>[100, 75, 50]) List<int> pointsByRank,
    @Default(25) int findPoints,
    // No longer sent by the server (only for the removed scoring modes).
    @Default(100) int maxPoints,
    @Default(true) bool endRoundWhenAllFound,
    @Default(<String>['outdoor']) List<String> missionPools,
    @Default(3) int maxDifficulty,
    @Default(false) bool allowRepeatMissions,
  }) = _Settings;
  factory Settings.fromJson(Map<String, dynamic> json) => _$SettingsFromJson(json);
}

@freezed
abstract class SettingOption with _$SettingOption {
  const factory SettingOption({
    required String value,
    @Default(LocalizedText()) LocalizedText label,
  }) = _SettingOption;
  factory SettingOption.fromJson(Map<String, dynamic> json) => _$SettingOptionFromJson(json);
}

/// [type]: `int`, `bool`, `enum`, `int_list` or `enum_list`.
@freezed
abstract class SettingDef with _$SettingDef {
  const factory SettingDef({
    required String key,
    required String type,
    @Default(LocalizedText()) LocalizedText label,
    @Default(LocalizedText()) LocalizedText description,
    @JsonKey(name: 'default') Object? defaultValue,
    int? min,
    int? max,
    int? minItems,
    int? maxItems,
    @Default(<SettingOption>[]) List<SettingOption> options,
    @Default(<String, List<String>>{}) Map<String, List<String>> visibleWhen,
  }) = _SettingDef;
  factory SettingDef.fromJson(Map<String, dynamic> json) => _$SettingDefFromJson(json);
}

@freezed
abstract class Preset with _$Preset {
  const factory Preset({
    required String id,
    @Default(LocalizedText()) LocalizedText label,
    @Default(LocalizedText()) LocalizedText description,
    @Default(Settings()) Settings settings,
  }) = _Preset;
  factory Preset.fromJson(Map<String, dynamic> json) => _$PresetFromJson(json);
}

@freezed
abstract class SettingsSchema with _$SettingsSchema {
  const factory SettingsSchema({
    @Default(1) int version,
    @Default(<SettingDef>[]) List<SettingDef> settings,
    @Default(<Preset>[]) List<Preset> presets,
  }) = _SettingsSchema;
  factory SettingsSchema.fromJson(Map<String, dynamic> json) => _$SettingsSchemaFromJson(json);
}
