// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameToast {

 String get id; String get message; String? get detail;
/// Create a copy of GameToast
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameToastCopyWith<GameToast> get copyWith => _$GameToastCopyWithImpl<GameToast>(this as GameToast, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameToast&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,detail);

@override
String toString() {
  return 'GameToast(id: $id, message: $message, detail: $detail)';
}


}

/// @nodoc
abstract mixin class $GameToastCopyWith<$Res>  {
  factory $GameToastCopyWith(GameToast value, $Res Function(GameToast) _then) = _$GameToastCopyWithImpl;
@useResult
$Res call({
 String id, String message, String? detail
});




}
/// @nodoc
class _$GameToastCopyWithImpl<$Res>
    implements $GameToastCopyWith<$Res> {
  _$GameToastCopyWithImpl(this._self, this._then);

  final GameToast _self;
  final $Res Function(GameToast) _then;

/// Create a copy of GameToast
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? message = null,Object? detail = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GameToast].
extension GameToastPatterns on GameToast {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameToast value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameToast() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameToast value)  $default,){
final _that = this;
switch (_that) {
case _GameToast():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameToast value)?  $default,){
final _that = this;
switch (_that) {
case _GameToast() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String message,  String? detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameToast() when $default != null:
return $default(_that.id,_that.message,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String message,  String? detail)  $default,) {final _that = this;
switch (_that) {
case _GameToast():
return $default(_that.id,_that.message,_that.detail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String message,  String? detail)?  $default,) {final _that = this;
switch (_that) {
case _GameToast() when $default != null:
return $default(_that.id,_that.message,_that.detail);case _:
  return null;

}
}

}

/// @nodoc


class _GameToast implements GameToast {
  const _GameToast({required this.id, required this.message, this.detail});
  

@override final  String id;
@override final  String message;
@override final  String? detail;

/// Create a copy of GameToast
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameToastCopyWith<_GameToast> get copyWith => __$GameToastCopyWithImpl<_GameToast>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameToast&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode => Object.hash(runtimeType,id,message,detail);

@override
String toString() {
  return 'GameToast(id: $id, message: $message, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$GameToastCopyWith<$Res> implements $GameToastCopyWith<$Res> {
  factory _$GameToastCopyWith(_GameToast value, $Res Function(_GameToast) _then) = __$GameToastCopyWithImpl;
@override @useResult
$Res call({
 String id, String message, String? detail
});




}
/// @nodoc
class __$GameToastCopyWithImpl<$Res>
    implements _$GameToastCopyWith<$Res> {
  __$GameToastCopyWithImpl(this._self, this._then);

  final _GameToast _self;
  final $Res Function(_GameToast) _then;

/// Create a copy of GameToast
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? message = null,Object? detail = freezed,}) {
  return _then(_GameToast(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GameState {

 String get code; SessionPhase get phase; String get hostId; String get myId; Settings get settings; List<Player> get players; Countdown? get countdown;/// Current round, or the last ended one in `roundResults`
/// (then endedAt/endReason/nextRoundAt/completions are filled).
 RoundView? get round; GameSummary? get summary; List<ScoreEntry> get scoreboard; DateTime? get nextTransitionAt; int get seq; List<GameToast> get toasts;
/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameStateCopyWith<GameState> get copyWith => _$GameStateCopyWithImpl<GameState>(this as GameState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameState&&(identical(other.code, code) || other.code == code)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.myId, myId) || other.myId == myId)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other.players, players)&&(identical(other.countdown, countdown) || other.countdown == countdown)&&(identical(other.round, round) || other.round == round)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.scoreboard, scoreboard)&&(identical(other.nextTransitionAt, nextTransitionAt) || other.nextTransitionAt == nextTransitionAt)&&(identical(other.seq, seq) || other.seq == seq)&&const DeepCollectionEquality().equals(other.toasts, toasts));
}


@override
int get hashCode => Object.hash(runtimeType,code,phase,hostId,myId,settings,const DeepCollectionEquality().hash(players),countdown,round,summary,const DeepCollectionEquality().hash(scoreboard),nextTransitionAt,seq,const DeepCollectionEquality().hash(toasts));

@override
String toString() {
  return 'GameState(code: $code, phase: $phase, hostId: $hostId, myId: $myId, settings: $settings, players: $players, countdown: $countdown, round: $round, summary: $summary, scoreboard: $scoreboard, nextTransitionAt: $nextTransitionAt, seq: $seq, toasts: $toasts)';
}


}

/// @nodoc
abstract mixin class $GameStateCopyWith<$Res>  {
  factory $GameStateCopyWith(GameState value, $Res Function(GameState) _then) = _$GameStateCopyWithImpl;
@useResult
$Res call({
 String code, SessionPhase phase, String hostId, String myId, Settings settings, List<Player> players, Countdown? countdown, RoundView? round, GameSummary? summary, List<ScoreEntry> scoreboard, DateTime? nextTransitionAt, int seq, List<GameToast> toasts
});


$SettingsCopyWith<$Res> get settings;$CountdownCopyWith<$Res>? get countdown;$RoundViewCopyWith<$Res>? get round;$GameSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class _$GameStateCopyWithImpl<$Res>
    implements $GameStateCopyWith<$Res> {
  _$GameStateCopyWithImpl(this._self, this._then);

  final GameState _self;
  final $Res Function(GameState) _then;

/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? phase = null,Object? hostId = null,Object? myId = null,Object? settings = null,Object? players = null,Object? countdown = freezed,Object? round = freezed,Object? summary = freezed,Object? scoreboard = null,Object? nextTransitionAt = freezed,Object? seq = null,Object? toasts = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SessionPhase,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,myId: null == myId ? _self.myId : myId // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<Player>,countdown: freezed == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Countdown?,round: freezed == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as RoundView?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as GameSummary?,scoreboard: null == scoreboard ? _self.scoreboard : scoreboard // ignore: cast_nullable_to_non_nullable
as List<ScoreEntry>,nextTransitionAt: freezed == nextTransitionAt ? _self.nextTransitionAt : nextTransitionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,toasts: null == toasts ? _self.toasts : toasts // ignore: cast_nullable_to_non_nullable
as List<GameToast>,
  ));
}
/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CountdownCopyWith<$Res>? get countdown {
    if (_self.countdown == null) {
    return null;
  }

  return $CountdownCopyWith<$Res>(_self.countdown!, (value) {
    return _then(_self.copyWith(countdown: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoundViewCopyWith<$Res>? get round {
    if (_self.round == null) {
    return null;
  }

  return $RoundViewCopyWith<$Res>(_self.round!, (value) {
    return _then(_self.copyWith(round: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $GameSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameState].
extension GameStatePatterns on GameState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameState value)  $default,){
final _that = this;
switch (_that) {
case _GameState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameState value)?  $default,){
final _that = this;
switch (_that) {
case _GameState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  SessionPhase phase,  String hostId,  String myId,  Settings settings,  List<Player> players,  Countdown? countdown,  RoundView? round,  GameSummary? summary,  List<ScoreEntry> scoreboard,  DateTime? nextTransitionAt,  int seq,  List<GameToast> toasts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameState() when $default != null:
return $default(_that.code,_that.phase,_that.hostId,_that.myId,_that.settings,_that.players,_that.countdown,_that.round,_that.summary,_that.scoreboard,_that.nextTransitionAt,_that.seq,_that.toasts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  SessionPhase phase,  String hostId,  String myId,  Settings settings,  List<Player> players,  Countdown? countdown,  RoundView? round,  GameSummary? summary,  List<ScoreEntry> scoreboard,  DateTime? nextTransitionAt,  int seq,  List<GameToast> toasts)  $default,) {final _that = this;
switch (_that) {
case _GameState():
return $default(_that.code,_that.phase,_that.hostId,_that.myId,_that.settings,_that.players,_that.countdown,_that.round,_that.summary,_that.scoreboard,_that.nextTransitionAt,_that.seq,_that.toasts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  SessionPhase phase,  String hostId,  String myId,  Settings settings,  List<Player> players,  Countdown? countdown,  RoundView? round,  GameSummary? summary,  List<ScoreEntry> scoreboard,  DateTime? nextTransitionAt,  int seq,  List<GameToast> toasts)?  $default,) {final _that = this;
switch (_that) {
case _GameState() when $default != null:
return $default(_that.code,_that.phase,_that.hostId,_that.myId,_that.settings,_that.players,_that.countdown,_that.round,_that.summary,_that.scoreboard,_that.nextTransitionAt,_that.seq,_that.toasts);case _:
  return null;

}
}

}

/// @nodoc


class _GameState extends GameState {
  const _GameState({required this.code, required this.phase, required this.hostId, required this.myId, required this.settings, required final  List<Player> players, this.countdown, this.round, this.summary, required final  List<ScoreEntry> scoreboard, this.nextTransitionAt, required this.seq, final  List<GameToast> toasts = const <GameToast>[]}): _players = players,_scoreboard = scoreboard,_toasts = toasts,super._();
  

@override final  String code;
@override final  SessionPhase phase;
@override final  String hostId;
@override final  String myId;
@override final  Settings settings;
 final  List<Player> _players;
@override List<Player> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}

@override final  Countdown? countdown;
/// Current round, or the last ended one in `roundResults`
/// (then endedAt/endReason/nextRoundAt/completions are filled).
@override final  RoundView? round;
@override final  GameSummary? summary;
 final  List<ScoreEntry> _scoreboard;
@override List<ScoreEntry> get scoreboard {
  if (_scoreboard is EqualUnmodifiableListView) return _scoreboard;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scoreboard);
}

@override final  DateTime? nextTransitionAt;
@override final  int seq;
 final  List<GameToast> _toasts;
@override@JsonKey() List<GameToast> get toasts {
  if (_toasts is EqualUnmodifiableListView) return _toasts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_toasts);
}


/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameStateCopyWith<_GameState> get copyWith => __$GameStateCopyWithImpl<_GameState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameState&&(identical(other.code, code) || other.code == code)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.myId, myId) || other.myId == myId)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.countdown, countdown) || other.countdown == countdown)&&(identical(other.round, round) || other.round == round)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other._scoreboard, _scoreboard)&&(identical(other.nextTransitionAt, nextTransitionAt) || other.nextTransitionAt == nextTransitionAt)&&(identical(other.seq, seq) || other.seq == seq)&&const DeepCollectionEquality().equals(other._toasts, _toasts));
}


@override
int get hashCode => Object.hash(runtimeType,code,phase,hostId,myId,settings,const DeepCollectionEquality().hash(_players),countdown,round,summary,const DeepCollectionEquality().hash(_scoreboard),nextTransitionAt,seq,const DeepCollectionEquality().hash(_toasts));

@override
String toString() {
  return 'GameState(code: $code, phase: $phase, hostId: $hostId, myId: $myId, settings: $settings, players: $players, countdown: $countdown, round: $round, summary: $summary, scoreboard: $scoreboard, nextTransitionAt: $nextTransitionAt, seq: $seq, toasts: $toasts)';
}


}

/// @nodoc
abstract mixin class _$GameStateCopyWith<$Res> implements $GameStateCopyWith<$Res> {
  factory _$GameStateCopyWith(_GameState value, $Res Function(_GameState) _then) = __$GameStateCopyWithImpl;
@override @useResult
$Res call({
 String code, SessionPhase phase, String hostId, String myId, Settings settings, List<Player> players, Countdown? countdown, RoundView? round, GameSummary? summary, List<ScoreEntry> scoreboard, DateTime? nextTransitionAt, int seq, List<GameToast> toasts
});


@override $SettingsCopyWith<$Res> get settings;@override $CountdownCopyWith<$Res>? get countdown;@override $RoundViewCopyWith<$Res>? get round;@override $GameSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class __$GameStateCopyWithImpl<$Res>
    implements _$GameStateCopyWith<$Res> {
  __$GameStateCopyWithImpl(this._self, this._then);

  final _GameState _self;
  final $Res Function(_GameState) _then;

/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? phase = null,Object? hostId = null,Object? myId = null,Object? settings = null,Object? players = null,Object? countdown = freezed,Object? round = freezed,Object? summary = freezed,Object? scoreboard = null,Object? nextTransitionAt = freezed,Object? seq = null,Object? toasts = null,}) {
  return _then(_GameState(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as SessionPhase,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,myId: null == myId ? _self.myId : myId // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<Player>,countdown: freezed == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Countdown?,round: freezed == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as RoundView?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as GameSummary?,scoreboard: null == scoreboard ? _self._scoreboard : scoreboard // ignore: cast_nullable_to_non_nullable
as List<ScoreEntry>,nextTransitionAt: freezed == nextTransitionAt ? _self.nextTransitionAt : nextTransitionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,toasts: null == toasts ? _self._toasts : toasts // ignore: cast_nullable_to_non_nullable
as List<GameToast>,
  ));
}

/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CountdownCopyWith<$Res>? get countdown {
    if (_self.countdown == null) {
    return null;
  }

  return $CountdownCopyWith<$Res>(_self.countdown!, (value) {
    return _then(_self.copyWith(countdown: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RoundViewCopyWith<$Res>? get round {
    if (_self.round == null) {
    return null;
  }

  return $RoundViewCopyWith<$Res>(_self.round!, (value) {
    return _then(_self.copyWith(round: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameSummaryCopyWith<$Res>? get summary {
    if (_self.summary == null) {
    return null;
  }

  return $GameSummaryCopyWith<$Res>(_self.summary!, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
