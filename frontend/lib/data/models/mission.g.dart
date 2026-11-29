// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mission.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LocalizedText _$LocalizedTextFromJson(Map<String, dynamic> json) =>
    _LocalizedText(fr: json['fr'] as String? ?? '', en: json['en'] as String? ?? '');

Map<String, dynamic> _$LocalizedTextToJson(_LocalizedText instance) => <String, dynamic>{
  'fr': instance.fr,
  'en': instance.en,
};

_Mission _$MissionFromJson(Map<String, dynamic> json) => _Mission(
  id: json['id'] as String,
  targetId: json['targetId'] as String? ?? '',
  pool: json['pool'] as String? ?? '',
  difficulty: (json['difficulty'] as num?)?.toInt() ?? 1,
  label: json['label'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['label'] as Map<String, dynamic>),
  hint: json['hint'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['hint'] as Map<String, dynamic>),
  modelClass: json['modelClass'] as String,
  acceptedClasses:
      (json['acceptedClasses'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  minConfidence: (json['minConfidence'] as num?)?.toDouble() ?? 0.5,
);

Map<String, dynamic> _$MissionToJson(_Mission instance) => <String, dynamic>{
  'id': instance.id,
  'targetId': instance.targetId,
  'pool': instance.pool,
  'difficulty': instance.difficulty,
  'label': instance.label.toJson(),
  'hint': instance.hint.toJson(),
  'modelClass': instance.modelClass,
  'acceptedClasses': instance.acceptedClasses,
  'minConfidence': instance.minConfidence,
};
