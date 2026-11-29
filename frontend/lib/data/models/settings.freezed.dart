// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Settings {

// Last preset applied (`classic`, `quick`, `demo`); empty from an older server.
 String get preset; int get roundCount; int get roundDurationSec; int get intermissionSec; int get countdownSec; int get minPlayers; int get maxPlayers; bool get allowLateJoin;// Always 'ranked' now; kept so the server's JSON still decodes.
 String get scoringMode; List<int> get pointsByRank; int get findPoints;// No longer sent by the server (only for the removed scoring modes).
 int get maxPoints; bool get endRoundWhenAllFound; List<String> get missionPools; int get maxDifficulty; bool get allowRepeatMissions;
/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsCopyWith<Settings> get copyWith => _$SettingsCopyWithImpl<Settings>(this as Settings, _$identity);

  /// Serializes this Settings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings&&(identical(other.preset, preset) || other.preset == preset)&&(identical(other.roundCount, roundCount) || other.roundCount == roundCount)&&(identical(other.roundDurationSec, roundDurationSec) || other.roundDurationSec == roundDurationSec)&&(identical(other.intermissionSec, intermissionSec) || other.intermissionSec == intermissionSec)&&(identical(other.countdownSec, countdownSec) || other.countdownSec == countdownSec)&&(identical(other.minPlayers, minPlayers) || other.minPlayers == minPlayers)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.allowLateJoin, allowLateJoin) || other.allowLateJoin == allowLateJoin)&&(identical(other.scoringMode, scoringMode) || other.scoringMode == scoringMode)&&const DeepCollectionEquality().equals(other.pointsByRank, pointsByRank)&&(identical(other.findPoints, findPoints) || other.findPoints == findPoints)&&(identical(other.maxPoints, maxPoints) || other.maxPoints == maxPoints)&&(identical(other.endRoundWhenAllFound, endRoundWhenAllFound) || other.endRoundWhenAllFound == endRoundWhenAllFound)&&const DeepCollectionEquality().equals(other.missionPools, missionPools)&&(identical(other.maxDifficulty, maxDifficulty) || other.maxDifficulty == maxDifficulty)&&(identical(other.allowRepeatMissions, allowRepeatMissions) || other.allowRepeatMissions == allowRepeatMissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,preset,roundCount,roundDurationSec,intermissionSec,countdownSec,minPlayers,maxPlayers,allowLateJoin,scoringMode,const DeepCollectionEquality().hash(pointsByRank),findPoints,maxPoints,endRoundWhenAllFound,const DeepCollectionEquality().hash(missionPools),maxDifficulty,allowRepeatMissions);

@override
String toString() {
  return 'Settings(preset: $preset, roundCount: $roundCount, roundDurationSec: $roundDurationSec, intermissionSec: $intermissionSec, countdownSec: $countdownSec, minPlayers: $minPlayers, maxPlayers: $maxPlayers, allowLateJoin: $allowLateJoin, scoringMode: $scoringMode, pointsByRank: $pointsByRank, findPoints: $findPoints, maxPoints: $maxPoints, endRoundWhenAllFound: $endRoundWhenAllFound, missionPools: $missionPools, maxDifficulty: $maxDifficulty, allowRepeatMissions: $allowRepeatMissions)';
}


}

/// @nodoc
abstract mixin class $SettingsCopyWith<$Res>  {
  factory $SettingsCopyWith(Settings value, $Res Function(Settings) _then) = _$SettingsCopyWithImpl;
@useResult
$Res call({
 String preset, int roundCount, int roundDurationSec, int intermissionSec, int countdownSec, int minPlayers, int maxPlayers, bool allowLateJoin, String scoringMode, List<int> pointsByRank, int findPoints, int maxPoints, bool endRoundWhenAllFound, List<String> missionPools, int maxDifficulty, bool allowRepeatMissions
});




}
/// @nodoc
class _$SettingsCopyWithImpl<$Res>
    implements $SettingsCopyWith<$Res> {
  _$SettingsCopyWithImpl(this._self, this._then);

  final Settings _self;
  final $Res Function(Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? preset = null,Object? roundCount = null,Object? roundDurationSec = null,Object? intermissionSec = null,Object? countdownSec = null,Object? minPlayers = null,Object? maxPlayers = null,Object? allowLateJoin = null,Object? scoringMode = null,Object? pointsByRank = null,Object? findPoints = null,Object? maxPoints = null,Object? endRoundWhenAllFound = null,Object? missionPools = null,Object? maxDifficulty = null,Object? allowRepeatMissions = null,}) {
  return _then(_self.copyWith(
preset: null == preset ? _self.preset : preset // ignore: cast_nullable_to_non_nullable
as String,roundCount: null == roundCount ? _self.roundCount : roundCount // ignore: cast_nullable_to_non_nullable
as int,roundDurationSec: null == roundDurationSec ? _self.roundDurationSec : roundDurationSec // ignore: cast_nullable_to_non_nullable
as int,intermissionSec: null == intermissionSec ? _self.intermissionSec : intermissionSec // ignore: cast_nullable_to_non_nullable
as int,countdownSec: null == countdownSec ? _self.countdownSec : countdownSec // ignore: cast_nullable_to_non_nullable
as int,minPlayers: null == minPlayers ? _self.minPlayers : minPlayers // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,allowLateJoin: null == allowLateJoin ? _self.allowLateJoin : allowLateJoin // ignore: cast_nullable_to_non_nullable
as bool,scoringMode: null == scoringMode ? _self.scoringMode : scoringMode // ignore: cast_nullable_to_non_nullable
as String,pointsByRank: null == pointsByRank ? _self.pointsByRank : pointsByRank // ignore: cast_nullable_to_non_nullable
as List<int>,findPoints: null == findPoints ? _self.findPoints : findPoints // ignore: cast_nullable_to_non_nullable
as int,maxPoints: null == maxPoints ? _self.maxPoints : maxPoints // ignore: cast_nullable_to_non_nullable
as int,endRoundWhenAllFound: null == endRoundWhenAllFound ? _self.endRoundWhenAllFound : endRoundWhenAllFound // ignore: cast_nullable_to_non_nullable
as bool,missionPools: null == missionPools ? _self.missionPools : missionPools // ignore: cast_nullable_to_non_nullable
as List<String>,maxDifficulty: null == maxDifficulty ? _self.maxDifficulty : maxDifficulty // ignore: cast_nullable_to_non_nullable
as int,allowRepeatMissions: null == allowRepeatMissions ? _self.allowRepeatMissions : allowRepeatMissions // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Settings].
extension SettingsPatterns on Settings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Settings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Settings value)  $default,){
final _that = this;
switch (_that) {
case _Settings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Settings value)?  $default,){
final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String preset,  int roundCount,  int roundDurationSec,  int intermissionSec,  int countdownSec,  int minPlayers,  int maxPlayers,  bool allowLateJoin,  String scoringMode,  List<int> pointsByRank,  int findPoints,  int maxPoints,  bool endRoundWhenAllFound,  List<String> missionPools,  int maxDifficulty,  bool allowRepeatMissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.preset,_that.roundCount,_that.roundDurationSec,_that.intermissionSec,_that.countdownSec,_that.minPlayers,_that.maxPlayers,_that.allowLateJoin,_that.scoringMode,_that.pointsByRank,_that.findPoints,_that.maxPoints,_that.endRoundWhenAllFound,_that.missionPools,_that.maxDifficulty,_that.allowRepeatMissions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String preset,  int roundCount,  int roundDurationSec,  int intermissionSec,  int countdownSec,  int minPlayers,  int maxPlayers,  bool allowLateJoin,  String scoringMode,  List<int> pointsByRank,  int findPoints,  int maxPoints,  bool endRoundWhenAllFound,  List<String> missionPools,  int maxDifficulty,  bool allowRepeatMissions)  $default,) {final _that = this;
switch (_that) {
case _Settings():
return $default(_that.preset,_that.roundCount,_that.roundDurationSec,_that.intermissionSec,_that.countdownSec,_that.minPlayers,_that.maxPlayers,_that.allowLateJoin,_that.scoringMode,_that.pointsByRank,_that.findPoints,_that.maxPoints,_that.endRoundWhenAllFound,_that.missionPools,_that.maxDifficulty,_that.allowRepeatMissions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String preset,  int roundCount,  int roundDurationSec,  int intermissionSec,  int countdownSec,  int minPlayers,  int maxPlayers,  bool allowLateJoin,  String scoringMode,  List<int> pointsByRank,  int findPoints,  int maxPoints,  bool endRoundWhenAllFound,  List<String> missionPools,  int maxDifficulty,  bool allowRepeatMissions)?  $default,) {final _that = this;
switch (_that) {
case _Settings() when $default != null:
return $default(_that.preset,_that.roundCount,_that.roundDurationSec,_that.intermissionSec,_that.countdownSec,_that.minPlayers,_that.maxPlayers,_that.allowLateJoin,_that.scoringMode,_that.pointsByRank,_that.findPoints,_that.maxPoints,_that.endRoundWhenAllFound,_that.missionPools,_that.maxDifficulty,_that.allowRepeatMissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Settings implements Settings {
  const _Settings({this.preset = '', this.roundCount = 5, this.roundDurationSec = 120, this.intermissionSec = 5, this.countdownSec = 3, this.minPlayers = 1, this.maxPlayers = 12, this.allowLateJoin = true, this.scoringMode = 'ranked', final  List<int> pointsByRank = const <int>[100, 75, 50], this.findPoints = 25, this.maxPoints = 100, this.endRoundWhenAllFound = true, final  List<String> missionPools = const <String>['outdoor'], this.maxDifficulty = 3, this.allowRepeatMissions = false}): _pointsByRank = pointsByRank,_missionPools = missionPools;
  factory _Settings.fromJson(Map<String, dynamic> json) => _$SettingsFromJson(json);

// Last preset applied (`classic`, `quick`, `demo`); empty from an older server.
@override@JsonKey() final  String preset;
@override@JsonKey() final  int roundCount;
@override@JsonKey() final  int roundDurationSec;
@override@JsonKey() final  int intermissionSec;
@override@JsonKey() final  int countdownSec;
@override@JsonKey() final  int minPlayers;
@override@JsonKey() final  int maxPlayers;
@override@JsonKey() final  bool allowLateJoin;
// Always 'ranked' now; kept so the server's JSON still decodes.
@override@JsonKey() final  String scoringMode;
 final  List<int> _pointsByRank;
@override@JsonKey() List<int> get pointsByRank {
  if (_pointsByRank is EqualUnmodifiableListView) return _pointsByRank;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pointsByRank);
}

@override@JsonKey() final  int findPoints;
// No longer sent by the server (only for the removed scoring modes).
@override@JsonKey() final  int maxPoints;
@override@JsonKey() final  bool endRoundWhenAllFound;
 final  List<String> _missionPools;
@override@JsonKey() List<String> get missionPools {
  if (_missionPools is EqualUnmodifiableListView) return _missionPools;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missionPools);
}

@override@JsonKey() final  int maxDifficulty;
@override@JsonKey() final  bool allowRepeatMissions;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsCopyWith<_Settings> get copyWith => __$SettingsCopyWithImpl<_Settings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings&&(identical(other.preset, preset) || other.preset == preset)&&(identical(other.roundCount, roundCount) || other.roundCount == roundCount)&&(identical(other.roundDurationSec, roundDurationSec) || other.roundDurationSec == roundDurationSec)&&(identical(other.intermissionSec, intermissionSec) || other.intermissionSec == intermissionSec)&&(identical(other.countdownSec, countdownSec) || other.countdownSec == countdownSec)&&(identical(other.minPlayers, minPlayers) || other.minPlayers == minPlayers)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.allowLateJoin, allowLateJoin) || other.allowLateJoin == allowLateJoin)&&(identical(other.scoringMode, scoringMode) || other.scoringMode == scoringMode)&&const DeepCollectionEquality().equals(other._pointsByRank, _pointsByRank)&&(identical(other.findPoints, findPoints) || other.findPoints == findPoints)&&(identical(other.maxPoints, maxPoints) || other.maxPoints == maxPoints)&&(identical(other.endRoundWhenAllFound, endRoundWhenAllFound) || other.endRoundWhenAllFound == endRoundWhenAllFound)&&const DeepCollectionEquality().equals(other._missionPools, _missionPools)&&(identical(other.maxDifficulty, maxDifficulty) || other.maxDifficulty == maxDifficulty)&&(identical(other.allowRepeatMissions, allowRepeatMissions) || other.allowRepeatMissions == allowRepeatMissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,preset,roundCount,roundDurationSec,intermissionSec,countdownSec,minPlayers,maxPlayers,allowLateJoin,scoringMode,const DeepCollectionEquality().hash(_pointsByRank),findPoints,maxPoints,endRoundWhenAllFound,const DeepCollectionEquality().hash(_missionPools),maxDifficulty,allowRepeatMissions);

@override
String toString() {
  return 'Settings(preset: $preset, roundCount: $roundCount, roundDurationSec: $roundDurationSec, intermissionSec: $intermissionSec, countdownSec: $countdownSec, minPlayers: $minPlayers, maxPlayers: $maxPlayers, allowLateJoin: $allowLateJoin, scoringMode: $scoringMode, pointsByRank: $pointsByRank, findPoints: $findPoints, maxPoints: $maxPoints, endRoundWhenAllFound: $endRoundWhenAllFound, missionPools: $missionPools, maxDifficulty: $maxDifficulty, allowRepeatMissions: $allowRepeatMissions)';
}


}

/// @nodoc
abstract mixin class _$SettingsCopyWith<$Res> implements $SettingsCopyWith<$Res> {
  factory _$SettingsCopyWith(_Settings value, $Res Function(_Settings) _then) = __$SettingsCopyWithImpl;
@override @useResult
$Res call({
 String preset, int roundCount, int roundDurationSec, int intermissionSec, int countdownSec, int minPlayers, int maxPlayers, bool allowLateJoin, String scoringMode, List<int> pointsByRank, int findPoints, int maxPoints, bool endRoundWhenAllFound, List<String> missionPools, int maxDifficulty, bool allowRepeatMissions
});




}
/// @nodoc
class __$SettingsCopyWithImpl<$Res>
    implements _$SettingsCopyWith<$Res> {
  __$SettingsCopyWithImpl(this._self, this._then);

  final _Settings _self;
  final $Res Function(_Settings) _then;

/// Create a copy of Settings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? preset = null,Object? roundCount = null,Object? roundDurationSec = null,Object? intermissionSec = null,Object? countdownSec = null,Object? minPlayers = null,Object? maxPlayers = null,Object? allowLateJoin = null,Object? scoringMode = null,Object? pointsByRank = null,Object? findPoints = null,Object? maxPoints = null,Object? endRoundWhenAllFound = null,Object? missionPools = null,Object? maxDifficulty = null,Object? allowRepeatMissions = null,}) {
  return _then(_Settings(
preset: null == preset ? _self.preset : preset // ignore: cast_nullable_to_non_nullable
as String,roundCount: null == roundCount ? _self.roundCount : roundCount // ignore: cast_nullable_to_non_nullable
as int,roundDurationSec: null == roundDurationSec ? _self.roundDurationSec : roundDurationSec // ignore: cast_nullable_to_non_nullable
as int,intermissionSec: null == intermissionSec ? _self.intermissionSec : intermissionSec // ignore: cast_nullable_to_non_nullable
as int,countdownSec: null == countdownSec ? _self.countdownSec : countdownSec // ignore: cast_nullable_to_non_nullable
as int,minPlayers: null == minPlayers ? _self.minPlayers : minPlayers // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,allowLateJoin: null == allowLateJoin ? _self.allowLateJoin : allowLateJoin // ignore: cast_nullable_to_non_nullable
as bool,scoringMode: null == scoringMode ? _self.scoringMode : scoringMode // ignore: cast_nullable_to_non_nullable
as String,pointsByRank: null == pointsByRank ? _self._pointsByRank : pointsByRank // ignore: cast_nullable_to_non_nullable
as List<int>,findPoints: null == findPoints ? _self.findPoints : findPoints // ignore: cast_nullable_to_non_nullable
as int,maxPoints: null == maxPoints ? _self.maxPoints : maxPoints // ignore: cast_nullable_to_non_nullable
as int,endRoundWhenAllFound: null == endRoundWhenAllFound ? _self.endRoundWhenAllFound : endRoundWhenAllFound // ignore: cast_nullable_to_non_nullable
as bool,missionPools: null == missionPools ? _self._missionPools : missionPools // ignore: cast_nullable_to_non_nullable
as List<String>,maxDifficulty: null == maxDifficulty ? _self.maxDifficulty : maxDifficulty // ignore: cast_nullable_to_non_nullable
as int,allowRepeatMissions: null == allowRepeatMissions ? _self.allowRepeatMissions : allowRepeatMissions // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SettingOption {

 String get value; LocalizedText get label;
/// Create a copy of SettingOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingOptionCopyWith<SettingOption> get copyWith => _$SettingOptionCopyWithImpl<SettingOption>(this as SettingOption, _$identity);

  /// Serializes this SettingOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingOption&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,value,label);

@override
String toString() {
  return 'SettingOption(value: $value, label: $label)';
}


}

/// @nodoc
abstract mixin class $SettingOptionCopyWith<$Res>  {
  factory $SettingOptionCopyWith(SettingOption value, $Res Function(SettingOption) _then) = _$SettingOptionCopyWithImpl;
@useResult
$Res call({
 String value, LocalizedText label
});


$LocalizedTextCopyWith<$Res> get label;

}
/// @nodoc
class _$SettingOptionCopyWithImpl<$Res>
    implements $SettingOptionCopyWith<$Res> {
  _$SettingOptionCopyWithImpl(this._self, this._then);

  final SettingOption _self;
  final $Res Function(SettingOption) _then;

/// Create a copy of SettingOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? label = null,}) {
  return _then(_self.copyWith(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}
/// Create a copy of SettingOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}
}


/// Adds pattern-matching-related methods to [SettingOption].
extension SettingOptionPatterns on SettingOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettingOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettingOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettingOption value)  $default,){
final _that = this;
switch (_that) {
case _SettingOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettingOption value)?  $default,){
final _that = this;
switch (_that) {
case _SettingOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  LocalizedText label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettingOption() when $default != null:
return $default(_that.value,_that.label);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  LocalizedText label)  $default,) {final _that = this;
switch (_that) {
case _SettingOption():
return $default(_that.value,_that.label);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  LocalizedText label)?  $default,) {final _that = this;
switch (_that) {
case _SettingOption() when $default != null:
return $default(_that.value,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SettingOption implements SettingOption {
  const _SettingOption({required this.value, this.label = const LocalizedText()});
  factory _SettingOption.fromJson(Map<String, dynamic> json) => _$SettingOptionFromJson(json);

@override final  String value;
@override@JsonKey() final  LocalizedText label;

/// Create a copy of SettingOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingOptionCopyWith<_SettingOption> get copyWith => __$SettingOptionCopyWithImpl<_SettingOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettingOptionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingOption&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,value,label);

@override
String toString() {
  return 'SettingOption(value: $value, label: $label)';
}


}

/// @nodoc
abstract mixin class _$SettingOptionCopyWith<$Res> implements $SettingOptionCopyWith<$Res> {
  factory _$SettingOptionCopyWith(_SettingOption value, $Res Function(_SettingOption) _then) = __$SettingOptionCopyWithImpl;
@override @useResult
$Res call({
 String value, LocalizedText label
});


@override $LocalizedTextCopyWith<$Res> get label;

}
/// @nodoc
class __$SettingOptionCopyWithImpl<$Res>
    implements _$SettingOptionCopyWith<$Res> {
  __$SettingOptionCopyWithImpl(this._self, this._then);

  final _SettingOption _self;
  final $Res Function(_SettingOption) _then;

/// Create a copy of SettingOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? label = null,}) {
  return _then(_SettingOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,
  ));
}

/// Create a copy of SettingOption
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}
}


/// @nodoc
mixin _$SettingDef {

 String get key; String get type; LocalizedText get label; LocalizedText get description;@JsonKey(name: 'default') Object? get defaultValue; int? get min; int? get max; int? get minItems; int? get maxItems; List<SettingOption> get options; Map<String, List<String>> get visibleWhen;
/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingDefCopyWith<SettingDef> get copyWith => _$SettingDefCopyWithImpl<SettingDef>(this as SettingDef, _$identity);

  /// Serializes this SettingDef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingDef&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.defaultValue, defaultValue)&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max)&&(identical(other.minItems, minItems) || other.minItems == minItems)&&(identical(other.maxItems, maxItems) || other.maxItems == maxItems)&&const DeepCollectionEquality().equals(other.options, options)&&const DeepCollectionEquality().equals(other.visibleWhen, visibleWhen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,type,label,description,const DeepCollectionEquality().hash(defaultValue),min,max,minItems,maxItems,const DeepCollectionEquality().hash(options),const DeepCollectionEquality().hash(visibleWhen));

@override
String toString() {
  return 'SettingDef(key: $key, type: $type, label: $label, description: $description, defaultValue: $defaultValue, min: $min, max: $max, minItems: $minItems, maxItems: $maxItems, options: $options, visibleWhen: $visibleWhen)';
}


}

/// @nodoc
abstract mixin class $SettingDefCopyWith<$Res>  {
  factory $SettingDefCopyWith(SettingDef value, $Res Function(SettingDef) _then) = _$SettingDefCopyWithImpl;
@useResult
$Res call({
 String key, String type, LocalizedText label, LocalizedText description,@JsonKey(name: 'default') Object? defaultValue, int? min, int? max, int? minItems, int? maxItems, List<SettingOption> options, Map<String, List<String>> visibleWhen
});


$LocalizedTextCopyWith<$Res> get label;$LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class _$SettingDefCopyWithImpl<$Res>
    implements $SettingDefCopyWith<$Res> {
  _$SettingDefCopyWithImpl(this._self, this._then);

  final SettingDef _self;
  final $Res Function(SettingDef) _then;

/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? type = null,Object? label = null,Object? description = null,Object? defaultValue = freezed,Object? min = freezed,Object? max = freezed,Object? minItems = freezed,Object? maxItems = freezed,Object? options = null,Object? visibleWhen = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,defaultValue: freezed == defaultValue ? _self.defaultValue : defaultValue ,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as int?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int?,minItems: freezed == minItems ? _self.minItems : minItems // ignore: cast_nullable_to_non_nullable
as int?,maxItems: freezed == maxItems ? _self.maxItems : maxItems // ignore: cast_nullable_to_non_nullable
as int?,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<SettingOption>,visibleWhen: null == visibleWhen ? _self.visibleWhen : visibleWhen // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}
/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// Adds pattern-matching-related methods to [SettingDef].
extension SettingDefPatterns on SettingDef {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettingDef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettingDef() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettingDef value)  $default,){
final _that = this;
switch (_that) {
case _SettingDef():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettingDef value)?  $default,){
final _that = this;
switch (_that) {
case _SettingDef() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String type,  LocalizedText label,  LocalizedText description, @JsonKey(name: 'default')  Object? defaultValue,  int? min,  int? max,  int? minItems,  int? maxItems,  List<SettingOption> options,  Map<String, List<String>> visibleWhen)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettingDef() when $default != null:
return $default(_that.key,_that.type,_that.label,_that.description,_that.defaultValue,_that.min,_that.max,_that.minItems,_that.maxItems,_that.options,_that.visibleWhen);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String type,  LocalizedText label,  LocalizedText description, @JsonKey(name: 'default')  Object? defaultValue,  int? min,  int? max,  int? minItems,  int? maxItems,  List<SettingOption> options,  Map<String, List<String>> visibleWhen)  $default,) {final _that = this;
switch (_that) {
case _SettingDef():
return $default(_that.key,_that.type,_that.label,_that.description,_that.defaultValue,_that.min,_that.max,_that.minItems,_that.maxItems,_that.options,_that.visibleWhen);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String type,  LocalizedText label,  LocalizedText description, @JsonKey(name: 'default')  Object? defaultValue,  int? min,  int? max,  int? minItems,  int? maxItems,  List<SettingOption> options,  Map<String, List<String>> visibleWhen)?  $default,) {final _that = this;
switch (_that) {
case _SettingDef() when $default != null:
return $default(_that.key,_that.type,_that.label,_that.description,_that.defaultValue,_that.min,_that.max,_that.minItems,_that.maxItems,_that.options,_that.visibleWhen);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SettingDef implements SettingDef {
  const _SettingDef({required this.key, required this.type, this.label = const LocalizedText(), this.description = const LocalizedText(), @JsonKey(name: 'default') this.defaultValue, this.min, this.max, this.minItems, this.maxItems, final  List<SettingOption> options = const <SettingOption>[], final  Map<String, List<String>> visibleWhen = const <String, List<String>>{}}): _options = options,_visibleWhen = visibleWhen;
  factory _SettingDef.fromJson(Map<String, dynamic> json) => _$SettingDefFromJson(json);

@override final  String key;
@override final  String type;
@override@JsonKey() final  LocalizedText label;
@override@JsonKey() final  LocalizedText description;
@override@JsonKey(name: 'default') final  Object? defaultValue;
@override final  int? min;
@override final  int? max;
@override final  int? minItems;
@override final  int? maxItems;
 final  List<SettingOption> _options;
@override@JsonKey() List<SettingOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

 final  Map<String, List<String>> _visibleWhen;
@override@JsonKey() Map<String, List<String>> get visibleWhen {
  if (_visibleWhen is EqualUnmodifiableMapView) return _visibleWhen;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_visibleWhen);
}


/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingDefCopyWith<_SettingDef> get copyWith => __$SettingDefCopyWithImpl<_SettingDef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettingDefToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingDef&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.defaultValue, defaultValue)&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max)&&(identical(other.minItems, minItems) || other.minItems == minItems)&&(identical(other.maxItems, maxItems) || other.maxItems == maxItems)&&const DeepCollectionEquality().equals(other._options, _options)&&const DeepCollectionEquality().equals(other._visibleWhen, _visibleWhen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,type,label,description,const DeepCollectionEquality().hash(defaultValue),min,max,minItems,maxItems,const DeepCollectionEquality().hash(_options),const DeepCollectionEquality().hash(_visibleWhen));

@override
String toString() {
  return 'SettingDef(key: $key, type: $type, label: $label, description: $description, defaultValue: $defaultValue, min: $min, max: $max, minItems: $minItems, maxItems: $maxItems, options: $options, visibleWhen: $visibleWhen)';
}


}

/// @nodoc
abstract mixin class _$SettingDefCopyWith<$Res> implements $SettingDefCopyWith<$Res> {
  factory _$SettingDefCopyWith(_SettingDef value, $Res Function(_SettingDef) _then) = __$SettingDefCopyWithImpl;
@override @useResult
$Res call({
 String key, String type, LocalizedText label, LocalizedText description,@JsonKey(name: 'default') Object? defaultValue, int? min, int? max, int? minItems, int? maxItems, List<SettingOption> options, Map<String, List<String>> visibleWhen
});


@override $LocalizedTextCopyWith<$Res> get label;@override $LocalizedTextCopyWith<$Res> get description;

}
/// @nodoc
class __$SettingDefCopyWithImpl<$Res>
    implements _$SettingDefCopyWith<$Res> {
  __$SettingDefCopyWithImpl(this._self, this._then);

  final _SettingDef _self;
  final $Res Function(_SettingDef) _then;

/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? type = null,Object? label = null,Object? description = null,Object? defaultValue = freezed,Object? min = freezed,Object? max = freezed,Object? minItems = freezed,Object? maxItems = freezed,Object? options = null,Object? visibleWhen = null,}) {
  return _then(_SettingDef(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,defaultValue: freezed == defaultValue ? _self.defaultValue : defaultValue ,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as int?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int?,minItems: freezed == minItems ? _self.minItems : minItems // ignore: cast_nullable_to_non_nullable
as int?,maxItems: freezed == maxItems ? _self.maxItems : maxItems // ignore: cast_nullable_to_non_nullable
as int?,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<SettingOption>,visibleWhen: null == visibleWhen ? _self._visibleWhen : visibleWhen // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}

/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}/// Create a copy of SettingDef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}
}


/// @nodoc
mixin _$Preset {

 String get id; LocalizedText get label; LocalizedText get description; Settings get settings;
/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PresetCopyWith<Preset> get copyWith => _$PresetCopyWithImpl<Preset>(this as Preset, _$identity);

  /// Serializes this Preset to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Preset&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.settings, settings) || other.settings == settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,description,settings);

@override
String toString() {
  return 'Preset(id: $id, label: $label, description: $description, settings: $settings)';
}


}

/// @nodoc
abstract mixin class $PresetCopyWith<$Res>  {
  factory $PresetCopyWith(Preset value, $Res Function(Preset) _then) = _$PresetCopyWithImpl;
@useResult
$Res call({
 String id, LocalizedText label, LocalizedText description, Settings settings
});


$LocalizedTextCopyWith<$Res> get label;$LocalizedTextCopyWith<$Res> get description;$SettingsCopyWith<$Res> get settings;

}
/// @nodoc
class _$PresetCopyWithImpl<$Res>
    implements $PresetCopyWith<$Res> {
  _$PresetCopyWithImpl(this._self, this._then);

  final Preset _self;
  final $Res Function(Preset) _then;

/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? description = null,Object? settings = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,
  ));
}
/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [Preset].
extension PresetPatterns on Preset {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Preset value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Preset() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Preset value)  $default,){
final _that = this;
switch (_that) {
case _Preset():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Preset value)?  $default,){
final _that = this;
switch (_that) {
case _Preset() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  LocalizedText label,  LocalizedText description,  Settings settings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Preset() when $default != null:
return $default(_that.id,_that.label,_that.description,_that.settings);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  LocalizedText label,  LocalizedText description,  Settings settings)  $default,) {final _that = this;
switch (_that) {
case _Preset():
return $default(_that.id,_that.label,_that.description,_that.settings);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  LocalizedText label,  LocalizedText description,  Settings settings)?  $default,) {final _that = this;
switch (_that) {
case _Preset() when $default != null:
return $default(_that.id,_that.label,_that.description,_that.settings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Preset implements Preset {
  const _Preset({required this.id, this.label = const LocalizedText(), this.description = const LocalizedText(), this.settings = const Settings()});
  factory _Preset.fromJson(Map<String, dynamic> json) => _$PresetFromJson(json);

@override final  String id;
@override@JsonKey() final  LocalizedText label;
@override@JsonKey() final  LocalizedText description;
@override@JsonKey() final  Settings settings;

/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PresetCopyWith<_Preset> get copyWith => __$PresetCopyWithImpl<_Preset>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PresetToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Preset&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.settings, settings) || other.settings == settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,description,settings);

@override
String toString() {
  return 'Preset(id: $id, label: $label, description: $description, settings: $settings)';
}


}

/// @nodoc
abstract mixin class _$PresetCopyWith<$Res> implements $PresetCopyWith<$Res> {
  factory _$PresetCopyWith(_Preset value, $Res Function(_Preset) _then) = __$PresetCopyWithImpl;
@override @useResult
$Res call({
 String id, LocalizedText label, LocalizedText description, Settings settings
});


@override $LocalizedTextCopyWith<$Res> get label;@override $LocalizedTextCopyWith<$Res> get description;@override $SettingsCopyWith<$Res> get settings;

}
/// @nodoc
class __$PresetCopyWithImpl<$Res>
    implements _$PresetCopyWith<$Res> {
  __$PresetCopyWithImpl(this._self, this._then);

  final _Preset _self;
  final $Res Function(_Preset) _then;

/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? description = null,Object? settings = null,}) {
  return _then(_Preset(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as LocalizedText,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as LocalizedText,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,
  ));
}

/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get label {
  
  return $LocalizedTextCopyWith<$Res>(_self.label, (value) {
    return _then(_self.copyWith(label: value));
  });
}/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get description {
  
  return $LocalizedTextCopyWith<$Res>(_self.description, (value) {
    return _then(_self.copyWith(description: value));
  });
}/// Create a copy of Preset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// @nodoc
mixin _$SettingsSchema {

 int get version; List<SettingDef> get settings; List<Preset> get presets;
/// Create a copy of SettingsSchema
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsSchemaCopyWith<SettingsSchema> get copyWith => _$SettingsSchemaCopyWithImpl<SettingsSchema>(this as SettingsSchema, _$identity);

  /// Serializes this SettingsSchema to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsSchema&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.settings, settings)&&const DeepCollectionEquality().equals(other.presets, presets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,const DeepCollectionEquality().hash(settings),const DeepCollectionEquality().hash(presets));

@override
String toString() {
  return 'SettingsSchema(version: $version, settings: $settings, presets: $presets)';
}


}

/// @nodoc
abstract mixin class $SettingsSchemaCopyWith<$Res>  {
  factory $SettingsSchemaCopyWith(SettingsSchema value, $Res Function(SettingsSchema) _then) = _$SettingsSchemaCopyWithImpl;
@useResult
$Res call({
 int version, List<SettingDef> settings, List<Preset> presets
});




}
/// @nodoc
class _$SettingsSchemaCopyWithImpl<$Res>
    implements $SettingsSchemaCopyWith<$Res> {
  _$SettingsSchemaCopyWithImpl(this._self, this._then);

  final SettingsSchema _self;
  final $Res Function(SettingsSchema) _then;

/// Create a copy of SettingsSchema
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? settings = null,Object? presets = null,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as List<SettingDef>,presets: null == presets ? _self.presets : presets // ignore: cast_nullable_to_non_nullable
as List<Preset>,
  ));
}

}


/// Adds pattern-matching-related methods to [SettingsSchema].
extension SettingsSchemaPatterns on SettingsSchema {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettingsSchema value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettingsSchema() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettingsSchema value)  $default,){
final _that = this;
switch (_that) {
case _SettingsSchema():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettingsSchema value)?  $default,){
final _that = this;
switch (_that) {
case _SettingsSchema() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  List<SettingDef> settings,  List<Preset> presets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettingsSchema() when $default != null:
return $default(_that.version,_that.settings,_that.presets);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  List<SettingDef> settings,  List<Preset> presets)  $default,) {final _that = this;
switch (_that) {
case _SettingsSchema():
return $default(_that.version,_that.settings,_that.presets);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  List<SettingDef> settings,  List<Preset> presets)?  $default,) {final _that = this;
switch (_that) {
case _SettingsSchema() when $default != null:
return $default(_that.version,_that.settings,_that.presets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SettingsSchema implements SettingsSchema {
  const _SettingsSchema({this.version = 1, final  List<SettingDef> settings = const <SettingDef>[], final  List<Preset> presets = const <Preset>[]}): _settings = settings,_presets = presets;
  factory _SettingsSchema.fromJson(Map<String, dynamic> json) => _$SettingsSchemaFromJson(json);

@override@JsonKey() final  int version;
 final  List<SettingDef> _settings;
@override@JsonKey() List<SettingDef> get settings {
  if (_settings is EqualUnmodifiableListView) return _settings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_settings);
}

 final  List<Preset> _presets;
@override@JsonKey() List<Preset> get presets {
  if (_presets is EqualUnmodifiableListView) return _presets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_presets);
}


/// Create a copy of SettingsSchema
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsSchemaCopyWith<_SettingsSchema> get copyWith => __$SettingsSchemaCopyWithImpl<_SettingsSchema>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettingsSchemaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsSchema&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other._settings, _settings)&&const DeepCollectionEquality().equals(other._presets, _presets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,const DeepCollectionEquality().hash(_settings),const DeepCollectionEquality().hash(_presets));

@override
String toString() {
  return 'SettingsSchema(version: $version, settings: $settings, presets: $presets)';
}


}

/// @nodoc
abstract mixin class _$SettingsSchemaCopyWith<$Res> implements $SettingsSchemaCopyWith<$Res> {
  factory _$SettingsSchemaCopyWith(_SettingsSchema value, $Res Function(_SettingsSchema) _then) = __$SettingsSchemaCopyWithImpl;
@override @useResult
$Res call({
 int version, List<SettingDef> settings, List<Preset> presets
});




}
/// @nodoc
class __$SettingsSchemaCopyWithImpl<$Res>
    implements _$SettingsSchemaCopyWith<$Res> {
  __$SettingsSchemaCopyWithImpl(this._self, this._then);

  final _SettingsSchema _self;
  final $Res Function(_SettingsSchema) _then;

/// Create a copy of SettingsSchema
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? settings = null,Object? presets = null,}) {
  return _then(_SettingsSchema(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,settings: null == settings ? _self._settings : settings // ignore: cast_nullable_to_non_nullable
as List<SettingDef>,presets: null == presets ? _self._presets : presets // ignore: cast_nullable_to_non_nullable
as List<Preset>,
  ));
}


}

// dart format on
