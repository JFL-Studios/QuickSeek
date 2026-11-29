import 'package:freezed_annotation/freezed_annotation.dart';

part 'mission.freezed.dart';
part 'mission.g.dart';

@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();
  const factory LocalizedText({@Default('') String fr, @Default('') String en}) = _LocalizedText;
  factory LocalizedText.fromJson(Map<String, dynamic> json) => _$LocalizedTextFromJson(json);

  /// French unless [languageCode] is `en`.
  String of(String languageCode) => languageCode == 'en' && en.isNotEmpty ? en : fr;
}

@freezed
abstract class Mission with _$Mission {
  const factory Mission({
    required String id,
    @Default('') String targetId,
    @Default('') String pool,
    @Default(1) int difficulty,
    @Default(LocalizedText()) LocalizedText label,
    @Default(LocalizedText()) LocalizedText hint,
    required String modelClass,
    @Default(<String>[]) List<String> acceptedClasses,
    @Default(0.5) double minConfidence,
  }) = _Mission;
  factory Mission.fromJson(Map<String, dynamic> json) => _$MissionFromJson(json);
}
