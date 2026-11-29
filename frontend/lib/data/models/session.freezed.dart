// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Player {

 String get id; String get nickname;@JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus get status; bool get connected; DateTime? get joinedAt; int get score; int get missionsFound;
/// Create a copy of Player
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerCopyWith<Player> get copyWith => _$PlayerCopyWithImpl<Player>(this as Player, _$identity);

  /// Serializes this Player to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Player&&(identical(other.id, id) || other.id == id)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.status, status) || other.status == status)&&(identical(other.connected, connected) || other.connected == connected)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.score, score) || other.score == score)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nickname,status,connected,joinedAt,score,missionsFound);

@override
String toString() {
  return 'Player(id: $id, nickname: $nickname, status: $status, connected: $connected, joinedAt: $joinedAt, score: $score, missionsFound: $missionsFound)';
}


}

/// @nodoc
abstract mixin class $PlayerCopyWith<$Res>  {
  factory $PlayerCopyWith(Player value, $Res Function(Player) _then) = _$PlayerCopyWithImpl;
@useResult
$Res call({
 String id, String nickname,@JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus status, bool connected, DateTime? joinedAt, int score, int missionsFound
});




}
/// @nodoc
class _$PlayerCopyWithImpl<$Res>
    implements $PlayerCopyWith<$Res> {
  _$PlayerCopyWithImpl(this._self, this._then);

  final Player _self;
  final $Res Function(Player) _then;

/// Create a copy of Player
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nickname = null,Object? status = null,Object? connected = null,Object? joinedAt = freezed,Object? score = null,Object? missionsFound = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlayerStatus,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Player].
extension PlayerPatterns on Player {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Player value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Player() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Player value)  $default,){
final _that = this;
switch (_that) {
case _Player():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Player value)?  $default,){
final _that = this;
switch (_that) {
case _Player() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nickname, @JsonKey(unknownEnumValue: PlayerStatus.left)  PlayerStatus status,  bool connected,  DateTime? joinedAt,  int score,  int missionsFound)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Player() when $default != null:
return $default(_that.id,_that.nickname,_that.status,_that.connected,_that.joinedAt,_that.score,_that.missionsFound);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nickname, @JsonKey(unknownEnumValue: PlayerStatus.left)  PlayerStatus status,  bool connected,  DateTime? joinedAt,  int score,  int missionsFound)  $default,) {final _that = this;
switch (_that) {
case _Player():
return $default(_that.id,_that.nickname,_that.status,_that.connected,_that.joinedAt,_that.score,_that.missionsFound);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nickname, @JsonKey(unknownEnumValue: PlayerStatus.left)  PlayerStatus status,  bool connected,  DateTime? joinedAt,  int score,  int missionsFound)?  $default,) {final _that = this;
switch (_that) {
case _Player() when $default != null:
return $default(_that.id,_that.nickname,_that.status,_that.connected,_that.joinedAt,_that.score,_that.missionsFound);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Player implements Player {
  const _Player({required this.id, required this.nickname, @JsonKey(unknownEnumValue: PlayerStatus.left) this.status = PlayerStatus.active, this.connected = true, this.joinedAt, this.score = 0, this.missionsFound = 0});
  factory _Player.fromJson(Map<String, dynamic> json) => _$PlayerFromJson(json);

@override final  String id;
@override final  String nickname;
@override@JsonKey(unknownEnumValue: PlayerStatus.left) final  PlayerStatus status;
@override@JsonKey() final  bool connected;
@override final  DateTime? joinedAt;
@override@JsonKey() final  int score;
@override@JsonKey() final  int missionsFound;

/// Create a copy of Player
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerCopyWith<_Player> get copyWith => __$PlayerCopyWithImpl<_Player>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlayerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Player&&(identical(other.id, id) || other.id == id)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.status, status) || other.status == status)&&(identical(other.connected, connected) || other.connected == connected)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.score, score) || other.score == score)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,nickname,status,connected,joinedAt,score,missionsFound);

@override
String toString() {
  return 'Player(id: $id, nickname: $nickname, status: $status, connected: $connected, joinedAt: $joinedAt, score: $score, missionsFound: $missionsFound)';
}


}

/// @nodoc
abstract mixin class _$PlayerCopyWith<$Res> implements $PlayerCopyWith<$Res> {
  factory _$PlayerCopyWith(_Player value, $Res Function(_Player) _then) = __$PlayerCopyWithImpl;
@override @useResult
$Res call({
 String id, String nickname,@JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus status, bool connected, DateTime? joinedAt, int score, int missionsFound
});




}
/// @nodoc
class __$PlayerCopyWithImpl<$Res>
    implements _$PlayerCopyWith<$Res> {
  __$PlayerCopyWithImpl(this._self, this._then);

  final _Player _self;
  final $Res Function(_Player) _then;

/// Create a copy of Player
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nickname = null,Object? status = null,Object? connected = null,Object? joinedAt = freezed,Object? score = null,Object? missionsFound = null,}) {
  return _then(_Player(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlayerStatus,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ScoreEntry {

 int get rank; String get playerId; String get nickname; int get score; int get missionsFound; bool get connected;@JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus get status;
/// Create a copy of ScoreEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScoreEntryCopyWith<ScoreEntry> get copyWith => _$ScoreEntryCopyWithImpl<ScoreEntry>(this as ScoreEntry, _$identity);

  /// Serializes this ScoreEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScoreEntry&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.score, score) || other.score == score)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound)&&(identical(other.connected, connected) || other.connected == connected)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,rank,playerId,nickname,score,missionsFound,connected,status);

@override
String toString() {
  return 'ScoreEntry(rank: $rank, playerId: $playerId, nickname: $nickname, score: $score, missionsFound: $missionsFound, connected: $connected, status: $status)';
}


}

/// @nodoc
abstract mixin class $ScoreEntryCopyWith<$Res>  {
  factory $ScoreEntryCopyWith(ScoreEntry value, $Res Function(ScoreEntry) _then) = _$ScoreEntryCopyWithImpl;
@useResult
$Res call({
 int rank, String playerId, String nickname, int score, int missionsFound, bool connected,@JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus status
});




}
/// @nodoc
class _$ScoreEntryCopyWithImpl<$Res>
    implements $ScoreEntryCopyWith<$Res> {
  _$ScoreEntryCopyWithImpl(this._self, this._then);

  final ScoreEntry _self;
  final $Res Function(ScoreEntry) _then;

/// Create a copy of ScoreEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rank = null,Object? playerId = null,Object? nickname = null,Object? score = null,Object? missionsFound = null,Object? connected = null,Object? status = null,}) {
  return _then(_self.copyWith(
rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlayerStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [ScoreEntry].
extension ScoreEntryPatterns on ScoreEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScoreEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScoreEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScoreEntry value)  $default,){
final _that = this;
switch (_that) {
case _ScoreEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScoreEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ScoreEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rank,  String playerId,  String nickname,  int score,  int missionsFound,  bool connected, @JsonKey(unknownEnumValue: PlayerStatus.left)  PlayerStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScoreEntry() when $default != null:
return $default(_that.rank,_that.playerId,_that.nickname,_that.score,_that.missionsFound,_that.connected,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rank,  String playerId,  String nickname,  int score,  int missionsFound,  bool connected, @JsonKey(unknownEnumValue: PlayerStatus.left)  PlayerStatus status)  $default,) {final _that = this;
switch (_that) {
case _ScoreEntry():
return $default(_that.rank,_that.playerId,_that.nickname,_that.score,_that.missionsFound,_that.connected,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rank,  String playerId,  String nickname,  int score,  int missionsFound,  bool connected, @JsonKey(unknownEnumValue: PlayerStatus.left)  PlayerStatus status)?  $default,) {final _that = this;
switch (_that) {
case _ScoreEntry() when $default != null:
return $default(_that.rank,_that.playerId,_that.nickname,_that.score,_that.missionsFound,_that.connected,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScoreEntry implements ScoreEntry {
  const _ScoreEntry({required this.rank, required this.playerId, required this.nickname, this.score = 0, this.missionsFound = 0, this.connected = true, @JsonKey(unknownEnumValue: PlayerStatus.left) this.status = PlayerStatus.active});
  factory _ScoreEntry.fromJson(Map<String, dynamic> json) => _$ScoreEntryFromJson(json);

@override final  int rank;
@override final  String playerId;
@override final  String nickname;
@override@JsonKey() final  int score;
@override@JsonKey() final  int missionsFound;
@override@JsonKey() final  bool connected;
@override@JsonKey(unknownEnumValue: PlayerStatus.left) final  PlayerStatus status;

/// Create a copy of ScoreEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScoreEntryCopyWith<_ScoreEntry> get copyWith => __$ScoreEntryCopyWithImpl<_ScoreEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScoreEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScoreEntry&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.score, score) || other.score == score)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound)&&(identical(other.connected, connected) || other.connected == connected)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,rank,playerId,nickname,score,missionsFound,connected,status);

@override
String toString() {
  return 'ScoreEntry(rank: $rank, playerId: $playerId, nickname: $nickname, score: $score, missionsFound: $missionsFound, connected: $connected, status: $status)';
}


}

/// @nodoc
abstract mixin class _$ScoreEntryCopyWith<$Res> implements $ScoreEntryCopyWith<$Res> {
  factory _$ScoreEntryCopyWith(_ScoreEntry value, $Res Function(_ScoreEntry) _then) = __$ScoreEntryCopyWithImpl;
@override @useResult
$Res call({
 int rank, String playerId, String nickname, int score, int missionsFound, bool connected,@JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus status
});




}
/// @nodoc
class __$ScoreEntryCopyWithImpl<$Res>
    implements _$ScoreEntryCopyWith<$Res> {
  __$ScoreEntryCopyWithImpl(this._self, this._then);

  final _ScoreEntry _self;
  final $Res Function(_ScoreEntry) _then;

/// Create a copy of ScoreEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rank = null,Object? playerId = null,Object? nickname = null,Object? score = null,Object? missionsFound = null,Object? connected = null,Object? status = null,}) {
  return _then(_ScoreEntry(
rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlayerStatus,
  ));
}


}


/// @nodoc
mixin _$Completion {

 String get playerId; String get nickname; DateTime? get receivedAt; int get elapsedMs; int get rank; int get points; double get confidence;
/// Create a copy of Completion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompletionCopyWith<Completion> get copyWith => _$CompletionCopyWithImpl<Completion>(this as Completion, _$identity);

  /// Serializes this Completion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Completion&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.elapsedMs, elapsedMs) || other.elapsedMs == elapsedMs)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.points, points) || other.points == points)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,playerId,nickname,receivedAt,elapsedMs,rank,points,confidence);

@override
String toString() {
  return 'Completion(playerId: $playerId, nickname: $nickname, receivedAt: $receivedAt, elapsedMs: $elapsedMs, rank: $rank, points: $points, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class $CompletionCopyWith<$Res>  {
  factory $CompletionCopyWith(Completion value, $Res Function(Completion) _then) = _$CompletionCopyWithImpl;
@useResult
$Res call({
 String playerId, String nickname, DateTime? receivedAt, int elapsedMs, int rank, int points, double confidence
});




}
/// @nodoc
class _$CompletionCopyWithImpl<$Res>
    implements $CompletionCopyWith<$Res> {
  _$CompletionCopyWithImpl(this._self, this._then);

  final Completion _self;
  final $Res Function(Completion) _then;

/// Create a copy of Completion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playerId = null,Object? nickname = null,Object? receivedAt = freezed,Object? elapsedMs = null,Object? rank = null,Object? points = null,Object? confidence = null,}) {
  return _then(_self.copyWith(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,elapsedMs: null == elapsedMs ? _self.elapsedMs : elapsedMs // ignore: cast_nullable_to_non_nullable
as int,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Completion].
extension CompletionPatterns on Completion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Completion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Completion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Completion value)  $default,){
final _that = this;
switch (_that) {
case _Completion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Completion value)?  $default,){
final _that = this;
switch (_that) {
case _Completion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playerId,  String nickname,  DateTime? receivedAt,  int elapsedMs,  int rank,  int points,  double confidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Completion() when $default != null:
return $default(_that.playerId,_that.nickname,_that.receivedAt,_that.elapsedMs,_that.rank,_that.points,_that.confidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playerId,  String nickname,  DateTime? receivedAt,  int elapsedMs,  int rank,  int points,  double confidence)  $default,) {final _that = this;
switch (_that) {
case _Completion():
return $default(_that.playerId,_that.nickname,_that.receivedAt,_that.elapsedMs,_that.rank,_that.points,_that.confidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playerId,  String nickname,  DateTime? receivedAt,  int elapsedMs,  int rank,  int points,  double confidence)?  $default,) {final _that = this;
switch (_that) {
case _Completion() when $default != null:
return $default(_that.playerId,_that.nickname,_that.receivedAt,_that.elapsedMs,_that.rank,_that.points,_that.confidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Completion implements Completion {
  const _Completion({required this.playerId, required this.nickname, this.receivedAt, this.elapsedMs = 0, this.rank = 0, this.points = 0, this.confidence = 1});
  factory _Completion.fromJson(Map<String, dynamic> json) => _$CompletionFromJson(json);

@override final  String playerId;
@override final  String nickname;
@override final  DateTime? receivedAt;
@override@JsonKey() final  int elapsedMs;
@override@JsonKey() final  int rank;
@override@JsonKey() final  int points;
@override@JsonKey() final  double confidence;

/// Create a copy of Completion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompletionCopyWith<_Completion> get copyWith => __$CompletionCopyWithImpl<_Completion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompletionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Completion&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.elapsedMs, elapsedMs) || other.elapsedMs == elapsedMs)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.points, points) || other.points == points)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,playerId,nickname,receivedAt,elapsedMs,rank,points,confidence);

@override
String toString() {
  return 'Completion(playerId: $playerId, nickname: $nickname, receivedAt: $receivedAt, elapsedMs: $elapsedMs, rank: $rank, points: $points, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class _$CompletionCopyWith<$Res> implements $CompletionCopyWith<$Res> {
  factory _$CompletionCopyWith(_Completion value, $Res Function(_Completion) _then) = __$CompletionCopyWithImpl;
@override @useResult
$Res call({
 String playerId, String nickname, DateTime? receivedAt, int elapsedMs, int rank, int points, double confidence
});




}
/// @nodoc
class __$CompletionCopyWithImpl<$Res>
    implements _$CompletionCopyWith<$Res> {
  __$CompletionCopyWithImpl(this._self, this._then);

  final _Completion _self;
  final $Res Function(_Completion) _then;

/// Create a copy of Completion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playerId = null,Object? nickname = null,Object? receivedAt = freezed,Object? elapsedMs = null,Object? rank = null,Object? points = null,Object? confidence = null,}) {
  return _then(_Completion(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,elapsedMs: null == elapsedMs ? _self.elapsedMs : elapsedMs // ignore: cast_nullable_to_non_nullable
as int,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$Countdown {

 int get countdownSec; DateTime get startsAt;
/// Create a copy of Countdown
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CountdownCopyWith<Countdown> get copyWith => _$CountdownCopyWithImpl<Countdown>(this as Countdown, _$identity);

  /// Serializes this Countdown to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Countdown&&(identical(other.countdownSec, countdownSec) || other.countdownSec == countdownSec)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,countdownSec,startsAt);

@override
String toString() {
  return 'Countdown(countdownSec: $countdownSec, startsAt: $startsAt)';
}


}

/// @nodoc
abstract mixin class $CountdownCopyWith<$Res>  {
  factory $CountdownCopyWith(Countdown value, $Res Function(Countdown) _then) = _$CountdownCopyWithImpl;
@useResult
$Res call({
 int countdownSec, DateTime startsAt
});




}
/// @nodoc
class _$CountdownCopyWithImpl<$Res>
    implements $CountdownCopyWith<$Res> {
  _$CountdownCopyWithImpl(this._self, this._then);

  final Countdown _self;
  final $Res Function(Countdown) _then;

/// Create a copy of Countdown
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? countdownSec = null,Object? startsAt = null,}) {
  return _then(_self.copyWith(
countdownSec: null == countdownSec ? _self.countdownSec : countdownSec // ignore: cast_nullable_to_non_nullable
as int,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Countdown].
extension CountdownPatterns on Countdown {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Countdown value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Countdown() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Countdown value)  $default,){
final _that = this;
switch (_that) {
case _Countdown():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Countdown value)?  $default,){
final _that = this;
switch (_that) {
case _Countdown() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int countdownSec,  DateTime startsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Countdown() when $default != null:
return $default(_that.countdownSec,_that.startsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int countdownSec,  DateTime startsAt)  $default,) {final _that = this;
switch (_that) {
case _Countdown():
return $default(_that.countdownSec,_that.startsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int countdownSec,  DateTime startsAt)?  $default,) {final _that = this;
switch (_that) {
case _Countdown() when $default != null:
return $default(_that.countdownSec,_that.startsAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Countdown implements Countdown {
  const _Countdown({required this.countdownSec, required this.startsAt});
  factory _Countdown.fromJson(Map<String, dynamic> json) => _$CountdownFromJson(json);

@override final  int countdownSec;
@override final  DateTime startsAt;

/// Create a copy of Countdown
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountdownCopyWith<_Countdown> get copyWith => __$CountdownCopyWithImpl<_Countdown>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CountdownToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Countdown&&(identical(other.countdownSec, countdownSec) || other.countdownSec == countdownSec)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,countdownSec,startsAt);

@override
String toString() {
  return 'Countdown(countdownSec: $countdownSec, startsAt: $startsAt)';
}


}

/// @nodoc
abstract mixin class _$CountdownCopyWith<$Res> implements $CountdownCopyWith<$Res> {
  factory _$CountdownCopyWith(_Countdown value, $Res Function(_Countdown) _then) = __$CountdownCopyWithImpl;
@override @useResult
$Res call({
 int countdownSec, DateTime startsAt
});




}
/// @nodoc
class __$CountdownCopyWithImpl<$Res>
    implements _$CountdownCopyWith<$Res> {
  __$CountdownCopyWithImpl(this._self, this._then);

  final _Countdown _self;
  final $Res Function(_Countdown) _then;

/// Create a copy of Countdown
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? countdownSec = null,Object? startsAt = null,}) {
  return _then(_Countdown(
countdownSec: null == countdownSec ? _self.countdownSec : countdownSec // ignore: cast_nullable_to_non_nullable
as int,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$RoundView {

 int get number; int get totalRounds; Mission get mission; DateTime get startedAt; DateTime get endsAt; DateTime? get endedAt;/// `time_up`, `host_skipped`, `first_found`, `all_found`…
 String? get endReason; DateTime? get nextRoundAt; List<Completion> get completions;
/// Create a copy of RoundView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoundViewCopyWith<RoundView> get copyWith => _$RoundViewCopyWithImpl<RoundView>(this as RoundView, _$identity);

  /// Serializes this RoundView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoundView&&(identical(other.number, number) || other.number == number)&&(identical(other.totalRounds, totalRounds) || other.totalRounds == totalRounds)&&(identical(other.mission, mission) || other.mission == mission)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.endReason, endReason) || other.endReason == endReason)&&(identical(other.nextRoundAt, nextRoundAt) || other.nextRoundAt == nextRoundAt)&&const DeepCollectionEquality().equals(other.completions, completions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,number,totalRounds,mission,startedAt,endsAt,endedAt,endReason,nextRoundAt,const DeepCollectionEquality().hash(completions));

@override
String toString() {
  return 'RoundView(number: $number, totalRounds: $totalRounds, mission: $mission, startedAt: $startedAt, endsAt: $endsAt, endedAt: $endedAt, endReason: $endReason, nextRoundAt: $nextRoundAt, completions: $completions)';
}


}

/// @nodoc
abstract mixin class $RoundViewCopyWith<$Res>  {
  factory $RoundViewCopyWith(RoundView value, $Res Function(RoundView) _then) = _$RoundViewCopyWithImpl;
@useResult
$Res call({
 int number, int totalRounds, Mission mission, DateTime startedAt, DateTime endsAt, DateTime? endedAt, String? endReason, DateTime? nextRoundAt, List<Completion> completions
});


$MissionCopyWith<$Res> get mission;

}
/// @nodoc
class _$RoundViewCopyWithImpl<$Res>
    implements $RoundViewCopyWith<$Res> {
  _$RoundViewCopyWithImpl(this._self, this._then);

  final RoundView _self;
  final $Res Function(RoundView) _then;

/// Create a copy of RoundView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? totalRounds = null,Object? mission = null,Object? startedAt = null,Object? endsAt = null,Object? endedAt = freezed,Object? endReason = freezed,Object? nextRoundAt = freezed,Object? completions = null,}) {
  return _then(_self.copyWith(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,totalRounds: null == totalRounds ? _self.totalRounds : totalRounds // ignore: cast_nullable_to_non_nullable
as int,mission: null == mission ? _self.mission : mission // ignore: cast_nullable_to_non_nullable
as Mission,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as String?,nextRoundAt: freezed == nextRoundAt ? _self.nextRoundAt : nextRoundAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completions: null == completions ? _self.completions : completions // ignore: cast_nullable_to_non_nullable
as List<Completion>,
  ));
}
/// Create a copy of RoundView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MissionCopyWith<$Res> get mission {
  
  return $MissionCopyWith<$Res>(_self.mission, (value) {
    return _then(_self.copyWith(mission: value));
  });
}
}


/// Adds pattern-matching-related methods to [RoundView].
extension RoundViewPatterns on RoundView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoundView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoundView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoundView value)  $default,){
final _that = this;
switch (_that) {
case _RoundView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoundView value)?  $default,){
final _that = this;
switch (_that) {
case _RoundView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int number,  int totalRounds,  Mission mission,  DateTime startedAt,  DateTime endsAt,  DateTime? endedAt,  String? endReason,  DateTime? nextRoundAt,  List<Completion> completions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoundView() when $default != null:
return $default(_that.number,_that.totalRounds,_that.mission,_that.startedAt,_that.endsAt,_that.endedAt,_that.endReason,_that.nextRoundAt,_that.completions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int number,  int totalRounds,  Mission mission,  DateTime startedAt,  DateTime endsAt,  DateTime? endedAt,  String? endReason,  DateTime? nextRoundAt,  List<Completion> completions)  $default,) {final _that = this;
switch (_that) {
case _RoundView():
return $default(_that.number,_that.totalRounds,_that.mission,_that.startedAt,_that.endsAt,_that.endedAt,_that.endReason,_that.nextRoundAt,_that.completions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int number,  int totalRounds,  Mission mission,  DateTime startedAt,  DateTime endsAt,  DateTime? endedAt,  String? endReason,  DateTime? nextRoundAt,  List<Completion> completions)?  $default,) {final _that = this;
switch (_that) {
case _RoundView() when $default != null:
return $default(_that.number,_that.totalRounds,_that.mission,_that.startedAt,_that.endsAt,_that.endedAt,_that.endReason,_that.nextRoundAt,_that.completions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RoundView implements RoundView {
  const _RoundView({required this.number, required this.totalRounds, required this.mission, required this.startedAt, required this.endsAt, this.endedAt, this.endReason, this.nextRoundAt, final  List<Completion> completions = const <Completion>[]}): _completions = completions;
  factory _RoundView.fromJson(Map<String, dynamic> json) => _$RoundViewFromJson(json);

@override final  int number;
@override final  int totalRounds;
@override final  Mission mission;
@override final  DateTime startedAt;
@override final  DateTime endsAt;
@override final  DateTime? endedAt;
/// `time_up`, `host_skipped`, `first_found`, `all_found`…
@override final  String? endReason;
@override final  DateTime? nextRoundAt;
 final  List<Completion> _completions;
@override@JsonKey() List<Completion> get completions {
  if (_completions is EqualUnmodifiableListView) return _completions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_completions);
}


/// Create a copy of RoundView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoundViewCopyWith<_RoundView> get copyWith => __$RoundViewCopyWithImpl<_RoundView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoundViewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoundView&&(identical(other.number, number) || other.number == number)&&(identical(other.totalRounds, totalRounds) || other.totalRounds == totalRounds)&&(identical(other.mission, mission) || other.mission == mission)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.endReason, endReason) || other.endReason == endReason)&&(identical(other.nextRoundAt, nextRoundAt) || other.nextRoundAt == nextRoundAt)&&const DeepCollectionEquality().equals(other._completions, _completions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,number,totalRounds,mission,startedAt,endsAt,endedAt,endReason,nextRoundAt,const DeepCollectionEquality().hash(_completions));

@override
String toString() {
  return 'RoundView(number: $number, totalRounds: $totalRounds, mission: $mission, startedAt: $startedAt, endsAt: $endsAt, endedAt: $endedAt, endReason: $endReason, nextRoundAt: $nextRoundAt, completions: $completions)';
}


}

/// @nodoc
abstract mixin class _$RoundViewCopyWith<$Res> implements $RoundViewCopyWith<$Res> {
  factory _$RoundViewCopyWith(_RoundView value, $Res Function(_RoundView) _then) = __$RoundViewCopyWithImpl;
@override @useResult
$Res call({
 int number, int totalRounds, Mission mission, DateTime startedAt, DateTime endsAt, DateTime? endedAt, String? endReason, DateTime? nextRoundAt, List<Completion> completions
});


@override $MissionCopyWith<$Res> get mission;

}
/// @nodoc
class __$RoundViewCopyWithImpl<$Res>
    implements _$RoundViewCopyWith<$Res> {
  __$RoundViewCopyWithImpl(this._self, this._then);

  final _RoundView _self;
  final $Res Function(_RoundView) _then;

/// Create a copy of RoundView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? totalRounds = null,Object? mission = null,Object? startedAt = null,Object? endsAt = null,Object? endedAt = freezed,Object? endReason = freezed,Object? nextRoundAt = freezed,Object? completions = null,}) {
  return _then(_RoundView(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,totalRounds: null == totalRounds ? _self.totalRounds : totalRounds // ignore: cast_nullable_to_non_nullable
as int,mission: null == mission ? _self.mission : mission // ignore: cast_nullable_to_non_nullable
as Mission,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endReason: freezed == endReason ? _self.endReason : endReason // ignore: cast_nullable_to_non_nullable
as String?,nextRoundAt: freezed == nextRoundAt ? _self.nextRoundAt : nextRoundAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completions: null == completions ? _self._completions : completions // ignore: cast_nullable_to_non_nullable
as List<Completion>,
  ));
}

/// Create a copy of RoundView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MissionCopyWith<$Res> get mission {
  
  return $MissionCopyWith<$Res>(_self.mission, (value) {
    return _then(_self.copyWith(mission: value));
  });
}
}


/// @nodoc
mixin _$FastestFind {

 String get playerId; String get nickname; int get roundNumber; LocalizedText get missionLabel; int get elapsedMs;
/// Create a copy of FastestFind
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FastestFindCopyWith<FastestFind> get copyWith => _$FastestFindCopyWithImpl<FastestFind>(this as FastestFind, _$identity);

  /// Serializes this FastestFind to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FastestFind&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.roundNumber, roundNumber) || other.roundNumber == roundNumber)&&(identical(other.missionLabel, missionLabel) || other.missionLabel == missionLabel)&&(identical(other.elapsedMs, elapsedMs) || other.elapsedMs == elapsedMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,playerId,nickname,roundNumber,missionLabel,elapsedMs);

@override
String toString() {
  return 'FastestFind(playerId: $playerId, nickname: $nickname, roundNumber: $roundNumber, missionLabel: $missionLabel, elapsedMs: $elapsedMs)';
}


}

/// @nodoc
abstract mixin class $FastestFindCopyWith<$Res>  {
  factory $FastestFindCopyWith(FastestFind value, $Res Function(FastestFind) _then) = _$FastestFindCopyWithImpl;
@useResult
$Res call({
 String playerId, String nickname, int roundNumber, LocalizedText missionLabel, int elapsedMs
});


$LocalizedTextCopyWith<$Res> get missionLabel;

}
/// @nodoc
class _$FastestFindCopyWithImpl<$Res>
    implements $FastestFindCopyWith<$Res> {
  _$FastestFindCopyWithImpl(this._self, this._then);

  final FastestFind _self;
  final $Res Function(FastestFind) _then;

/// Create a copy of FastestFind
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playerId = null,Object? nickname = null,Object? roundNumber = null,Object? missionLabel = null,Object? elapsedMs = null,}) {
  return _then(_self.copyWith(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,roundNumber: null == roundNumber ? _self.roundNumber : roundNumber // ignore: cast_nullable_to_non_nullable
as int,missionLabel: null == missionLabel ? _self.missionLabel : missionLabel // ignore: cast_nullable_to_non_nullable
as LocalizedText,elapsedMs: null == elapsedMs ? _self.elapsedMs : elapsedMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of FastestFind
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get missionLabel {
  
  return $LocalizedTextCopyWith<$Res>(_self.missionLabel, (value) {
    return _then(_self.copyWith(missionLabel: value));
  });
}
}


/// Adds pattern-matching-related methods to [FastestFind].
extension FastestFindPatterns on FastestFind {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FastestFind value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FastestFind() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FastestFind value)  $default,){
final _that = this;
switch (_that) {
case _FastestFind():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FastestFind value)?  $default,){
final _that = this;
switch (_that) {
case _FastestFind() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playerId,  String nickname,  int roundNumber,  LocalizedText missionLabel,  int elapsedMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FastestFind() when $default != null:
return $default(_that.playerId,_that.nickname,_that.roundNumber,_that.missionLabel,_that.elapsedMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playerId,  String nickname,  int roundNumber,  LocalizedText missionLabel,  int elapsedMs)  $default,) {final _that = this;
switch (_that) {
case _FastestFind():
return $default(_that.playerId,_that.nickname,_that.roundNumber,_that.missionLabel,_that.elapsedMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playerId,  String nickname,  int roundNumber,  LocalizedText missionLabel,  int elapsedMs)?  $default,) {final _that = this;
switch (_that) {
case _FastestFind() when $default != null:
return $default(_that.playerId,_that.nickname,_that.roundNumber,_that.missionLabel,_that.elapsedMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FastestFind implements FastestFind {
  const _FastestFind({required this.playerId, required this.nickname, required this.roundNumber, this.missionLabel = const LocalizedText(), required this.elapsedMs});
  factory _FastestFind.fromJson(Map<String, dynamic> json) => _$FastestFindFromJson(json);

@override final  String playerId;
@override final  String nickname;
@override final  int roundNumber;
@override@JsonKey() final  LocalizedText missionLabel;
@override final  int elapsedMs;

/// Create a copy of FastestFind
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FastestFindCopyWith<_FastestFind> get copyWith => __$FastestFindCopyWithImpl<_FastestFind>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FastestFindToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FastestFind&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.roundNumber, roundNumber) || other.roundNumber == roundNumber)&&(identical(other.missionLabel, missionLabel) || other.missionLabel == missionLabel)&&(identical(other.elapsedMs, elapsedMs) || other.elapsedMs == elapsedMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,playerId,nickname,roundNumber,missionLabel,elapsedMs);

@override
String toString() {
  return 'FastestFind(playerId: $playerId, nickname: $nickname, roundNumber: $roundNumber, missionLabel: $missionLabel, elapsedMs: $elapsedMs)';
}


}

/// @nodoc
abstract mixin class _$FastestFindCopyWith<$Res> implements $FastestFindCopyWith<$Res> {
  factory _$FastestFindCopyWith(_FastestFind value, $Res Function(_FastestFind) _then) = __$FastestFindCopyWithImpl;
@override @useResult
$Res call({
 String playerId, String nickname, int roundNumber, LocalizedText missionLabel, int elapsedMs
});


@override $LocalizedTextCopyWith<$Res> get missionLabel;

}
/// @nodoc
class __$FastestFindCopyWithImpl<$Res>
    implements _$FastestFindCopyWith<$Res> {
  __$FastestFindCopyWithImpl(this._self, this._then);

  final _FastestFind _self;
  final $Res Function(_FastestFind) _then;

/// Create a copy of FastestFind
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playerId = null,Object? nickname = null,Object? roundNumber = null,Object? missionLabel = null,Object? elapsedMs = null,}) {
  return _then(_FastestFind(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,roundNumber: null == roundNumber ? _self.roundNumber : roundNumber // ignore: cast_nullable_to_non_nullable
as int,missionLabel: null == missionLabel ? _self.missionLabel : missionLabel // ignore: cast_nullable_to_non_nullable
as LocalizedText,elapsedMs: null == elapsedMs ? _self.elapsedMs : elapsedMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of FastestFind
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocalizedTextCopyWith<$Res> get missionLabel {
  
  return $LocalizedTextCopyWith<$Res>(_self.missionLabel, (value) {
    return _then(_self.copyWith(missionLabel: value));
  });
}
}


/// @nodoc
mixin _$PlayerGameStats {

 String get playerId; String get nickname; int get missionsFound; int? get bestRank; int? get averageFindMs;
/// Create a copy of PlayerGameStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerGameStatsCopyWith<PlayerGameStats> get copyWith => _$PlayerGameStatsCopyWithImpl<PlayerGameStats>(this as PlayerGameStats, _$identity);

  /// Serializes this PlayerGameStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerGameStats&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound)&&(identical(other.bestRank, bestRank) || other.bestRank == bestRank)&&(identical(other.averageFindMs, averageFindMs) || other.averageFindMs == averageFindMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,playerId,nickname,missionsFound,bestRank,averageFindMs);

@override
String toString() {
  return 'PlayerGameStats(playerId: $playerId, nickname: $nickname, missionsFound: $missionsFound, bestRank: $bestRank, averageFindMs: $averageFindMs)';
}


}

/// @nodoc
abstract mixin class $PlayerGameStatsCopyWith<$Res>  {
  factory $PlayerGameStatsCopyWith(PlayerGameStats value, $Res Function(PlayerGameStats) _then) = _$PlayerGameStatsCopyWithImpl;
@useResult
$Res call({
 String playerId, String nickname, int missionsFound, int? bestRank, int? averageFindMs
});




}
/// @nodoc
class _$PlayerGameStatsCopyWithImpl<$Res>
    implements $PlayerGameStatsCopyWith<$Res> {
  _$PlayerGameStatsCopyWithImpl(this._self, this._then);

  final PlayerGameStats _self;
  final $Res Function(PlayerGameStats) _then;

/// Create a copy of PlayerGameStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playerId = null,Object? nickname = null,Object? missionsFound = null,Object? bestRank = freezed,Object? averageFindMs = freezed,}) {
  return _then(_self.copyWith(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,bestRank: freezed == bestRank ? _self.bestRank : bestRank // ignore: cast_nullable_to_non_nullable
as int?,averageFindMs: freezed == averageFindMs ? _self.averageFindMs : averageFindMs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayerGameStats].
extension PlayerGameStatsPatterns on PlayerGameStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerGameStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerGameStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerGameStats value)  $default,){
final _that = this;
switch (_that) {
case _PlayerGameStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerGameStats value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerGameStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String playerId,  String nickname,  int missionsFound,  int? bestRank,  int? averageFindMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerGameStats() when $default != null:
return $default(_that.playerId,_that.nickname,_that.missionsFound,_that.bestRank,_that.averageFindMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String playerId,  String nickname,  int missionsFound,  int? bestRank,  int? averageFindMs)  $default,) {final _that = this;
switch (_that) {
case _PlayerGameStats():
return $default(_that.playerId,_that.nickname,_that.missionsFound,_that.bestRank,_that.averageFindMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String playerId,  String nickname,  int missionsFound,  int? bestRank,  int? averageFindMs)?  $default,) {final _that = this;
switch (_that) {
case _PlayerGameStats() when $default != null:
return $default(_that.playerId,_that.nickname,_that.missionsFound,_that.bestRank,_that.averageFindMs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlayerGameStats implements PlayerGameStats {
  const _PlayerGameStats({required this.playerId, required this.nickname, this.missionsFound = 0, this.bestRank, this.averageFindMs});
  factory _PlayerGameStats.fromJson(Map<String, dynamic> json) => _$PlayerGameStatsFromJson(json);

@override final  String playerId;
@override final  String nickname;
@override@JsonKey() final  int missionsFound;
@override final  int? bestRank;
@override final  int? averageFindMs;

/// Create a copy of PlayerGameStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerGameStatsCopyWith<_PlayerGameStats> get copyWith => __$PlayerGameStatsCopyWithImpl<_PlayerGameStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlayerGameStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerGameStats&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound)&&(identical(other.bestRank, bestRank) || other.bestRank == bestRank)&&(identical(other.averageFindMs, averageFindMs) || other.averageFindMs == averageFindMs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,playerId,nickname,missionsFound,bestRank,averageFindMs);

@override
String toString() {
  return 'PlayerGameStats(playerId: $playerId, nickname: $nickname, missionsFound: $missionsFound, bestRank: $bestRank, averageFindMs: $averageFindMs)';
}


}

/// @nodoc
abstract mixin class _$PlayerGameStatsCopyWith<$Res> implements $PlayerGameStatsCopyWith<$Res> {
  factory _$PlayerGameStatsCopyWith(_PlayerGameStats value, $Res Function(_PlayerGameStats) _then) = __$PlayerGameStatsCopyWithImpl;
@override @useResult
$Res call({
 String playerId, String nickname, int missionsFound, int? bestRank, int? averageFindMs
});




}
/// @nodoc
class __$PlayerGameStatsCopyWithImpl<$Res>
    implements _$PlayerGameStatsCopyWith<$Res> {
  __$PlayerGameStatsCopyWithImpl(this._self, this._then);

  final _PlayerGameStats _self;
  final $Res Function(_PlayerGameStats) _then;

/// Create a copy of PlayerGameStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playerId = null,Object? nickname = null,Object? missionsFound = null,Object? bestRank = freezed,Object? averageFindMs = freezed,}) {
  return _then(_PlayerGameStats(
playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,bestRank: freezed == bestRank ? _self.bestRank : bestRank // ignore: cast_nullable_to_non_nullable
as int?,averageFindMs: freezed == averageFindMs ? _self.averageFindMs : averageFindMs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$GameStats {

 int get totalRoundsPlayed; int get totalCompletions; int get averageFindMs; FastestFind? get fastestFind; List<PlayerGameStats> get players;
/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameStatsCopyWith<GameStats> get copyWith => _$GameStatsCopyWithImpl<GameStats>(this as GameStats, _$identity);

  /// Serializes this GameStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameStats&&(identical(other.totalRoundsPlayed, totalRoundsPlayed) || other.totalRoundsPlayed == totalRoundsPlayed)&&(identical(other.totalCompletions, totalCompletions) || other.totalCompletions == totalCompletions)&&(identical(other.averageFindMs, averageFindMs) || other.averageFindMs == averageFindMs)&&(identical(other.fastestFind, fastestFind) || other.fastestFind == fastestFind)&&const DeepCollectionEquality().equals(other.players, players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalRoundsPlayed,totalCompletions,averageFindMs,fastestFind,const DeepCollectionEquality().hash(players));

@override
String toString() {
  return 'GameStats(totalRoundsPlayed: $totalRoundsPlayed, totalCompletions: $totalCompletions, averageFindMs: $averageFindMs, fastestFind: $fastestFind, players: $players)';
}


}

/// @nodoc
abstract mixin class $GameStatsCopyWith<$Res>  {
  factory $GameStatsCopyWith(GameStats value, $Res Function(GameStats) _then) = _$GameStatsCopyWithImpl;
@useResult
$Res call({
 int totalRoundsPlayed, int totalCompletions, int averageFindMs, FastestFind? fastestFind, List<PlayerGameStats> players
});


$FastestFindCopyWith<$Res>? get fastestFind;

}
/// @nodoc
class _$GameStatsCopyWithImpl<$Res>
    implements $GameStatsCopyWith<$Res> {
  _$GameStatsCopyWithImpl(this._self, this._then);

  final GameStats _self;
  final $Res Function(GameStats) _then;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalRoundsPlayed = null,Object? totalCompletions = null,Object? averageFindMs = null,Object? fastestFind = freezed,Object? players = null,}) {
  return _then(_self.copyWith(
totalRoundsPlayed: null == totalRoundsPlayed ? _self.totalRoundsPlayed : totalRoundsPlayed // ignore: cast_nullable_to_non_nullable
as int,totalCompletions: null == totalCompletions ? _self.totalCompletions : totalCompletions // ignore: cast_nullable_to_non_nullable
as int,averageFindMs: null == averageFindMs ? _self.averageFindMs : averageFindMs // ignore: cast_nullable_to_non_nullable
as int,fastestFind: freezed == fastestFind ? _self.fastestFind : fastestFind // ignore: cast_nullable_to_non_nullable
as FastestFind?,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<PlayerGameStats>,
  ));
}
/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FastestFindCopyWith<$Res>? get fastestFind {
    if (_self.fastestFind == null) {
    return null;
  }

  return $FastestFindCopyWith<$Res>(_self.fastestFind!, (value) {
    return _then(_self.copyWith(fastestFind: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameStats].
extension GameStatsPatterns on GameStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameStats value)  $default,){
final _that = this;
switch (_that) {
case _GameStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameStats value)?  $default,){
final _that = this;
switch (_that) {
case _GameStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalRoundsPlayed,  int totalCompletions,  int averageFindMs,  FastestFind? fastestFind,  List<PlayerGameStats> players)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameStats() when $default != null:
return $default(_that.totalRoundsPlayed,_that.totalCompletions,_that.averageFindMs,_that.fastestFind,_that.players);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalRoundsPlayed,  int totalCompletions,  int averageFindMs,  FastestFind? fastestFind,  List<PlayerGameStats> players)  $default,) {final _that = this;
switch (_that) {
case _GameStats():
return $default(_that.totalRoundsPlayed,_that.totalCompletions,_that.averageFindMs,_that.fastestFind,_that.players);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalRoundsPlayed,  int totalCompletions,  int averageFindMs,  FastestFind? fastestFind,  List<PlayerGameStats> players)?  $default,) {final _that = this;
switch (_that) {
case _GameStats() when $default != null:
return $default(_that.totalRoundsPlayed,_that.totalCompletions,_that.averageFindMs,_that.fastestFind,_that.players);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GameStats implements GameStats {
  const _GameStats({this.totalRoundsPlayed = 0, this.totalCompletions = 0, this.averageFindMs = 0, this.fastestFind, final  List<PlayerGameStats> players = const <PlayerGameStats>[]}): _players = players;
  factory _GameStats.fromJson(Map<String, dynamic> json) => _$GameStatsFromJson(json);

@override@JsonKey() final  int totalRoundsPlayed;
@override@JsonKey() final  int totalCompletions;
@override@JsonKey() final  int averageFindMs;
@override final  FastestFind? fastestFind;
 final  List<PlayerGameStats> _players;
@override@JsonKey() List<PlayerGameStats> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}


/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameStatsCopyWith<_GameStats> get copyWith => __$GameStatsCopyWithImpl<_GameStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GameStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameStats&&(identical(other.totalRoundsPlayed, totalRoundsPlayed) || other.totalRoundsPlayed == totalRoundsPlayed)&&(identical(other.totalCompletions, totalCompletions) || other.totalCompletions == totalCompletions)&&(identical(other.averageFindMs, averageFindMs) || other.averageFindMs == averageFindMs)&&(identical(other.fastestFind, fastestFind) || other.fastestFind == fastestFind)&&const DeepCollectionEquality().equals(other._players, _players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalRoundsPlayed,totalCompletions,averageFindMs,fastestFind,const DeepCollectionEquality().hash(_players));

@override
String toString() {
  return 'GameStats(totalRoundsPlayed: $totalRoundsPlayed, totalCompletions: $totalCompletions, averageFindMs: $averageFindMs, fastestFind: $fastestFind, players: $players)';
}


}

/// @nodoc
abstract mixin class _$GameStatsCopyWith<$Res> implements $GameStatsCopyWith<$Res> {
  factory _$GameStatsCopyWith(_GameStats value, $Res Function(_GameStats) _then) = __$GameStatsCopyWithImpl;
@override @useResult
$Res call({
 int totalRoundsPlayed, int totalCompletions, int averageFindMs, FastestFind? fastestFind, List<PlayerGameStats> players
});


@override $FastestFindCopyWith<$Res>? get fastestFind;

}
/// @nodoc
class __$GameStatsCopyWithImpl<$Res>
    implements _$GameStatsCopyWith<$Res> {
  __$GameStatsCopyWithImpl(this._self, this._then);

  final _GameStats _self;
  final $Res Function(_GameStats) _then;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalRoundsPlayed = null,Object? totalCompletions = null,Object? averageFindMs = null,Object? fastestFind = freezed,Object? players = null,}) {
  return _then(_GameStats(
totalRoundsPlayed: null == totalRoundsPlayed ? _self.totalRoundsPlayed : totalRoundsPlayed // ignore: cast_nullable_to_non_nullable
as int,totalCompletions: null == totalCompletions ? _self.totalCompletions : totalCompletions // ignore: cast_nullable_to_non_nullable
as int,averageFindMs: null == averageFindMs ? _self.averageFindMs : averageFindMs // ignore: cast_nullable_to_non_nullable
as int,fastestFind: freezed == fastestFind ? _self.fastestFind : fastestFind // ignore: cast_nullable_to_non_nullable
as FastestFind?,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<PlayerGameStats>,
  ));
}

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FastestFindCopyWith<$Res>? get fastestFind {
    if (_self.fastestFind == null) {
    return null;
  }

  return $FastestFindCopyWith<$Res>(_self.fastestFind!, (value) {
    return _then(_self.copyWith(fastestFind: value));
  });
}
}


/// @nodoc
mixin _$GameSummary {

 String get reason; DateTime? get finishedAt; List<ScoreEntry> get podium; GameStats get stats;
/// Create a copy of GameSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameSummaryCopyWith<GameSummary> get copyWith => _$GameSummaryCopyWithImpl<GameSummary>(this as GameSummary, _$identity);

  /// Serializes this GameSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameSummary&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&const DeepCollectionEquality().equals(other.podium, podium)&&(identical(other.stats, stats) || other.stats == stats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reason,finishedAt,const DeepCollectionEquality().hash(podium),stats);

@override
String toString() {
  return 'GameSummary(reason: $reason, finishedAt: $finishedAt, podium: $podium, stats: $stats)';
}


}

/// @nodoc
abstract mixin class $GameSummaryCopyWith<$Res>  {
  factory $GameSummaryCopyWith(GameSummary value, $Res Function(GameSummary) _then) = _$GameSummaryCopyWithImpl;
@useResult
$Res call({
 String reason, DateTime? finishedAt, List<ScoreEntry> podium, GameStats stats
});


$GameStatsCopyWith<$Res> get stats;

}
/// @nodoc
class _$GameSummaryCopyWithImpl<$Res>
    implements $GameSummaryCopyWith<$Res> {
  _$GameSummaryCopyWithImpl(this._self, this._then);

  final GameSummary _self;
  final $Res Function(GameSummary) _then;

/// Create a copy of GameSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reason = null,Object? finishedAt = freezed,Object? podium = null,Object? stats = null,}) {
  return _then(_self.copyWith(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,podium: null == podium ? _self.podium : podium // ignore: cast_nullable_to_non_nullable
as List<ScoreEntry>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as GameStats,
  ));
}
/// Create a copy of GameSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameStatsCopyWith<$Res> get stats {
  
  return $GameStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameSummary].
extension GameSummaryPatterns on GameSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameSummary value)  $default,){
final _that = this;
switch (_that) {
case _GameSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameSummary value)?  $default,){
final _that = this;
switch (_that) {
case _GameSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reason,  DateTime? finishedAt,  List<ScoreEntry> podium,  GameStats stats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameSummary() when $default != null:
return $default(_that.reason,_that.finishedAt,_that.podium,_that.stats);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reason,  DateTime? finishedAt,  List<ScoreEntry> podium,  GameStats stats)  $default,) {final _that = this;
switch (_that) {
case _GameSummary():
return $default(_that.reason,_that.finishedAt,_that.podium,_that.stats);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reason,  DateTime? finishedAt,  List<ScoreEntry> podium,  GameStats stats)?  $default,) {final _that = this;
switch (_that) {
case _GameSummary() when $default != null:
return $default(_that.reason,_that.finishedAt,_that.podium,_that.stats);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GameSummary implements GameSummary {
  const _GameSummary({this.reason = 'completed', this.finishedAt, final  List<ScoreEntry> podium = const <ScoreEntry>[], this.stats = const GameStats()}): _podium = podium;
  factory _GameSummary.fromJson(Map<String, dynamic> json) => _$GameSummaryFromJson(json);

@override@JsonKey() final  String reason;
@override final  DateTime? finishedAt;
 final  List<ScoreEntry> _podium;
@override@JsonKey() List<ScoreEntry> get podium {
  if (_podium is EqualUnmodifiableListView) return _podium;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_podium);
}

@override@JsonKey() final  GameStats stats;

/// Create a copy of GameSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameSummaryCopyWith<_GameSummary> get copyWith => __$GameSummaryCopyWithImpl<_GameSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GameSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameSummary&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&const DeepCollectionEquality().equals(other._podium, _podium)&&(identical(other.stats, stats) || other.stats == stats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reason,finishedAt,const DeepCollectionEquality().hash(_podium),stats);

@override
String toString() {
  return 'GameSummary(reason: $reason, finishedAt: $finishedAt, podium: $podium, stats: $stats)';
}


}

/// @nodoc
abstract mixin class _$GameSummaryCopyWith<$Res> implements $GameSummaryCopyWith<$Res> {
  factory _$GameSummaryCopyWith(_GameSummary value, $Res Function(_GameSummary) _then) = __$GameSummaryCopyWithImpl;
@override @useResult
$Res call({
 String reason, DateTime? finishedAt, List<ScoreEntry> podium, GameStats stats
});


@override $GameStatsCopyWith<$Res> get stats;

}
/// @nodoc
class __$GameSummaryCopyWithImpl<$Res>
    implements _$GameSummaryCopyWith<$Res> {
  __$GameSummaryCopyWithImpl(this._self, this._then);

  final _GameSummary _self;
  final $Res Function(_GameSummary) _then;

/// Create a copy of GameSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? finishedAt = freezed,Object? podium = null,Object? stats = null,}) {
  return _then(_GameSummary(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,podium: null == podium ? _self._podium : podium // ignore: cast_nullable_to_non_nullable
as List<ScoreEntry>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as GameStats,
  ));
}

/// Create a copy of GameSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GameStatsCopyWith<$Res> get stats {
  
  return $GameStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// @nodoc
mixin _$SessionSnapshot {

 String get code; SessionPhase get state; String get hostId; String get selfPlayerId; Settings get settings; List<Player> get players; List<ScoreEntry> get scoreboard; Countdown? get countdown; RoundView? get round; GameSummary? get summary; int get seq; DateTime get serverTime; DateTime? get nextTransitionAt;
/// Create a copy of SessionSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionSnapshotCopyWith<SessionSnapshot> get copyWith => _$SessionSnapshotCopyWithImpl<SessionSnapshot>(this as SessionSnapshot, _$identity);

  /// Serializes this SessionSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSnapshot&&(identical(other.code, code) || other.code == code)&&(identical(other.state, state) || other.state == state)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.selfPlayerId, selfPlayerId) || other.selfPlayerId == selfPlayerId)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other.players, players)&&const DeepCollectionEquality().equals(other.scoreboard, scoreboard)&&(identical(other.countdown, countdown) || other.countdown == countdown)&&(identical(other.round, round) || other.round == round)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.nextTransitionAt, nextTransitionAt) || other.nextTransitionAt == nextTransitionAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,state,hostId,selfPlayerId,settings,const DeepCollectionEquality().hash(players),const DeepCollectionEquality().hash(scoreboard),countdown,round,summary,seq,serverTime,nextTransitionAt);

@override
String toString() {
  return 'SessionSnapshot(code: $code, state: $state, hostId: $hostId, selfPlayerId: $selfPlayerId, settings: $settings, players: $players, scoreboard: $scoreboard, countdown: $countdown, round: $round, summary: $summary, seq: $seq, serverTime: $serverTime, nextTransitionAt: $nextTransitionAt)';
}


}

/// @nodoc
abstract mixin class $SessionSnapshotCopyWith<$Res>  {
  factory $SessionSnapshotCopyWith(SessionSnapshot value, $Res Function(SessionSnapshot) _then) = _$SessionSnapshotCopyWithImpl;
@useResult
$Res call({
 String code, SessionPhase state, String hostId, String selfPlayerId, Settings settings, List<Player> players, List<ScoreEntry> scoreboard, Countdown? countdown, RoundView? round, GameSummary? summary, int seq, DateTime serverTime, DateTime? nextTransitionAt
});


$SettingsCopyWith<$Res> get settings;$CountdownCopyWith<$Res>? get countdown;$RoundViewCopyWith<$Res>? get round;$GameSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class _$SessionSnapshotCopyWithImpl<$Res>
    implements $SessionSnapshotCopyWith<$Res> {
  _$SessionSnapshotCopyWithImpl(this._self, this._then);

  final SessionSnapshot _self;
  final $Res Function(SessionSnapshot) _then;

/// Create a copy of SessionSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? state = null,Object? hostId = null,Object? selfPlayerId = null,Object? settings = null,Object? players = null,Object? scoreboard = null,Object? countdown = freezed,Object? round = freezed,Object? summary = freezed,Object? seq = null,Object? serverTime = null,Object? nextTransitionAt = freezed,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SessionPhase,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,selfPlayerId: null == selfPlayerId ? _self.selfPlayerId : selfPlayerId // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<Player>,scoreboard: null == scoreboard ? _self.scoreboard : scoreboard // ignore: cast_nullable_to_non_nullable
as List<ScoreEntry>,countdown: freezed == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Countdown?,round: freezed == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as RoundView?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as GameSummary?,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,nextTransitionAt: freezed == nextTransitionAt ? _self.nextTransitionAt : nextTransitionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of SessionSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of SessionSnapshot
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
}/// Create a copy of SessionSnapshot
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
}/// Create a copy of SessionSnapshot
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


/// Adds pattern-matching-related methods to [SessionSnapshot].
extension SessionSnapshotPatterns on SessionSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _SessionSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _SessionSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  SessionPhase state,  String hostId,  String selfPlayerId,  Settings settings,  List<Player> players,  List<ScoreEntry> scoreboard,  Countdown? countdown,  RoundView? round,  GameSummary? summary,  int seq,  DateTime serverTime,  DateTime? nextTransitionAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionSnapshot() when $default != null:
return $default(_that.code,_that.state,_that.hostId,_that.selfPlayerId,_that.settings,_that.players,_that.scoreboard,_that.countdown,_that.round,_that.summary,_that.seq,_that.serverTime,_that.nextTransitionAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  SessionPhase state,  String hostId,  String selfPlayerId,  Settings settings,  List<Player> players,  List<ScoreEntry> scoreboard,  Countdown? countdown,  RoundView? round,  GameSummary? summary,  int seq,  DateTime serverTime,  DateTime? nextTransitionAt)  $default,) {final _that = this;
switch (_that) {
case _SessionSnapshot():
return $default(_that.code,_that.state,_that.hostId,_that.selfPlayerId,_that.settings,_that.players,_that.scoreboard,_that.countdown,_that.round,_that.summary,_that.seq,_that.serverTime,_that.nextTransitionAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  SessionPhase state,  String hostId,  String selfPlayerId,  Settings settings,  List<Player> players,  List<ScoreEntry> scoreboard,  Countdown? countdown,  RoundView? round,  GameSummary? summary,  int seq,  DateTime serverTime,  DateTime? nextTransitionAt)?  $default,) {final _that = this;
switch (_that) {
case _SessionSnapshot() when $default != null:
return $default(_that.code,_that.state,_that.hostId,_that.selfPlayerId,_that.settings,_that.players,_that.scoreboard,_that.countdown,_that.round,_that.summary,_that.seq,_that.serverTime,_that.nextTransitionAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SessionSnapshot implements SessionSnapshot {
  const _SessionSnapshot({required this.code, required this.state, required this.hostId, this.selfPlayerId = '', this.settings = const Settings(), final  List<Player> players = const <Player>[], final  List<ScoreEntry> scoreboard = const <ScoreEntry>[], this.countdown, this.round, this.summary, this.seq = 0, required this.serverTime, this.nextTransitionAt}): _players = players,_scoreboard = scoreboard;
  factory _SessionSnapshot.fromJson(Map<String, dynamic> json) => _$SessionSnapshotFromJson(json);

@override final  String code;
@override final  SessionPhase state;
@override final  String hostId;
@override@JsonKey() final  String selfPlayerId;
@override@JsonKey() final  Settings settings;
 final  List<Player> _players;
@override@JsonKey() List<Player> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}

 final  List<ScoreEntry> _scoreboard;
@override@JsonKey() List<ScoreEntry> get scoreboard {
  if (_scoreboard is EqualUnmodifiableListView) return _scoreboard;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scoreboard);
}

@override final  Countdown? countdown;
@override final  RoundView? round;
@override final  GameSummary? summary;
@override@JsonKey() final  int seq;
@override final  DateTime serverTime;
@override final  DateTime? nextTransitionAt;

/// Create a copy of SessionSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionSnapshotCopyWith<_SessionSnapshot> get copyWith => __$SessionSnapshotCopyWithImpl<_SessionSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionSnapshot&&(identical(other.code, code) || other.code == code)&&(identical(other.state, state) || other.state == state)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.selfPlayerId, selfPlayerId) || other.selfPlayerId == selfPlayerId)&&(identical(other.settings, settings) || other.settings == settings)&&const DeepCollectionEquality().equals(other._players, _players)&&const DeepCollectionEquality().equals(other._scoreboard, _scoreboard)&&(identical(other.countdown, countdown) || other.countdown == countdown)&&(identical(other.round, round) || other.round == round)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.nextTransitionAt, nextTransitionAt) || other.nextTransitionAt == nextTransitionAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,state,hostId,selfPlayerId,settings,const DeepCollectionEquality().hash(_players),const DeepCollectionEquality().hash(_scoreboard),countdown,round,summary,seq,serverTime,nextTransitionAt);

@override
String toString() {
  return 'SessionSnapshot(code: $code, state: $state, hostId: $hostId, selfPlayerId: $selfPlayerId, settings: $settings, players: $players, scoreboard: $scoreboard, countdown: $countdown, round: $round, summary: $summary, seq: $seq, serverTime: $serverTime, nextTransitionAt: $nextTransitionAt)';
}


}

/// @nodoc
abstract mixin class _$SessionSnapshotCopyWith<$Res> implements $SessionSnapshotCopyWith<$Res> {
  factory _$SessionSnapshotCopyWith(_SessionSnapshot value, $Res Function(_SessionSnapshot) _then) = __$SessionSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String code, SessionPhase state, String hostId, String selfPlayerId, Settings settings, List<Player> players, List<ScoreEntry> scoreboard, Countdown? countdown, RoundView? round, GameSummary? summary, int seq, DateTime serverTime, DateTime? nextTransitionAt
});


@override $SettingsCopyWith<$Res> get settings;@override $CountdownCopyWith<$Res>? get countdown;@override $RoundViewCopyWith<$Res>? get round;@override $GameSummaryCopyWith<$Res>? get summary;

}
/// @nodoc
class __$SessionSnapshotCopyWithImpl<$Res>
    implements _$SessionSnapshotCopyWith<$Res> {
  __$SessionSnapshotCopyWithImpl(this._self, this._then);

  final _SessionSnapshot _self;
  final $Res Function(_SessionSnapshot) _then;

/// Create a copy of SessionSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? state = null,Object? hostId = null,Object? selfPlayerId = null,Object? settings = null,Object? players = null,Object? scoreboard = null,Object? countdown = freezed,Object? round = freezed,Object? summary = freezed,Object? seq = null,Object? serverTime = null,Object? nextTransitionAt = freezed,}) {
  return _then(_SessionSnapshot(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SessionPhase,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,selfPlayerId: null == selfPlayerId ? _self.selfPlayerId : selfPlayerId // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<Player>,scoreboard: null == scoreboard ? _self._scoreboard : scoreboard // ignore: cast_nullable_to_non_nullable
as List<ScoreEntry>,countdown: freezed == countdown ? _self.countdown : countdown // ignore: cast_nullable_to_non_nullable
as Countdown?,round: freezed == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as RoundView?,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as GameSummary?,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,nextTransitionAt: freezed == nextTransitionAt ? _self.nextTransitionAt : nextTransitionAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of SessionSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}/// Create a copy of SessionSnapshot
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
}/// Create a copy of SessionSnapshot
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
}/// Create a copy of SessionSnapshot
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


/// @nodoc
mixin _$SessionPreview {

 String get code; SessionPhase get state; bool get joinable; int get playerCount; int get maxPlayers; bool get allowLateJoin; String get hostNickname; Settings get settings;
/// Create a copy of SessionPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionPreviewCopyWith<SessionPreview> get copyWith => _$SessionPreviewCopyWithImpl<SessionPreview>(this as SessionPreview, _$identity);

  /// Serializes this SessionPreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionPreview&&(identical(other.code, code) || other.code == code)&&(identical(other.state, state) || other.state == state)&&(identical(other.joinable, joinable) || other.joinable == joinable)&&(identical(other.playerCount, playerCount) || other.playerCount == playerCount)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.allowLateJoin, allowLateJoin) || other.allowLateJoin == allowLateJoin)&&(identical(other.hostNickname, hostNickname) || other.hostNickname == hostNickname)&&(identical(other.settings, settings) || other.settings == settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,state,joinable,playerCount,maxPlayers,allowLateJoin,hostNickname,settings);

@override
String toString() {
  return 'SessionPreview(code: $code, state: $state, joinable: $joinable, playerCount: $playerCount, maxPlayers: $maxPlayers, allowLateJoin: $allowLateJoin, hostNickname: $hostNickname, settings: $settings)';
}


}

/// @nodoc
abstract mixin class $SessionPreviewCopyWith<$Res>  {
  factory $SessionPreviewCopyWith(SessionPreview value, $Res Function(SessionPreview) _then) = _$SessionPreviewCopyWithImpl;
@useResult
$Res call({
 String code, SessionPhase state, bool joinable, int playerCount, int maxPlayers, bool allowLateJoin, String hostNickname, Settings settings
});


$SettingsCopyWith<$Res> get settings;

}
/// @nodoc
class _$SessionPreviewCopyWithImpl<$Res>
    implements $SessionPreviewCopyWith<$Res> {
  _$SessionPreviewCopyWithImpl(this._self, this._then);

  final SessionPreview _self;
  final $Res Function(SessionPreview) _then;

/// Create a copy of SessionPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? state = null,Object? joinable = null,Object? playerCount = null,Object? maxPlayers = null,Object? allowLateJoin = null,Object? hostNickname = null,Object? settings = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SessionPhase,joinable: null == joinable ? _self.joinable : joinable // ignore: cast_nullable_to_non_nullable
as bool,playerCount: null == playerCount ? _self.playerCount : playerCount // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,allowLateJoin: null == allowLateJoin ? _self.allowLateJoin : allowLateJoin // ignore: cast_nullable_to_non_nullable
as bool,hostNickname: null == hostNickname ? _self.hostNickname : hostNickname // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,
  ));
}
/// Create a copy of SessionPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SettingsCopyWith<$Res> get settings {
  
  return $SettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [SessionPreview].
extension SessionPreviewPatterns on SessionPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionPreview value)  $default,){
final _that = this;
switch (_that) {
case _SessionPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionPreview value)?  $default,){
final _that = this;
switch (_that) {
case _SessionPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  SessionPhase state,  bool joinable,  int playerCount,  int maxPlayers,  bool allowLateJoin,  String hostNickname,  Settings settings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionPreview() when $default != null:
return $default(_that.code,_that.state,_that.joinable,_that.playerCount,_that.maxPlayers,_that.allowLateJoin,_that.hostNickname,_that.settings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  SessionPhase state,  bool joinable,  int playerCount,  int maxPlayers,  bool allowLateJoin,  String hostNickname,  Settings settings)  $default,) {final _that = this;
switch (_that) {
case _SessionPreview():
return $default(_that.code,_that.state,_that.joinable,_that.playerCount,_that.maxPlayers,_that.allowLateJoin,_that.hostNickname,_that.settings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  SessionPhase state,  bool joinable,  int playerCount,  int maxPlayers,  bool allowLateJoin,  String hostNickname,  Settings settings)?  $default,) {final _that = this;
switch (_that) {
case _SessionPreview() when $default != null:
return $default(_that.code,_that.state,_that.joinable,_that.playerCount,_that.maxPlayers,_that.allowLateJoin,_that.hostNickname,_that.settings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SessionPreview implements SessionPreview {
  const _SessionPreview({required this.code, required this.state, required this.joinable, required this.playerCount, required this.maxPlayers, this.allowLateJoin = true, this.hostNickname = '', this.settings = const Settings()});
  factory _SessionPreview.fromJson(Map<String, dynamic> json) => _$SessionPreviewFromJson(json);

@override final  String code;
@override final  SessionPhase state;
@override final  bool joinable;
@override final  int playerCount;
@override final  int maxPlayers;
@override@JsonKey() final  bool allowLateJoin;
@override@JsonKey() final  String hostNickname;
@override@JsonKey() final  Settings settings;

/// Create a copy of SessionPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionPreviewCopyWith<_SessionPreview> get copyWith => __$SessionPreviewCopyWithImpl<_SessionPreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionPreviewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionPreview&&(identical(other.code, code) || other.code == code)&&(identical(other.state, state) || other.state == state)&&(identical(other.joinable, joinable) || other.joinable == joinable)&&(identical(other.playerCount, playerCount) || other.playerCount == playerCount)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.allowLateJoin, allowLateJoin) || other.allowLateJoin == allowLateJoin)&&(identical(other.hostNickname, hostNickname) || other.hostNickname == hostNickname)&&(identical(other.settings, settings) || other.settings == settings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,state,joinable,playerCount,maxPlayers,allowLateJoin,hostNickname,settings);

@override
String toString() {
  return 'SessionPreview(code: $code, state: $state, joinable: $joinable, playerCount: $playerCount, maxPlayers: $maxPlayers, allowLateJoin: $allowLateJoin, hostNickname: $hostNickname, settings: $settings)';
}


}

/// @nodoc
abstract mixin class _$SessionPreviewCopyWith<$Res> implements $SessionPreviewCopyWith<$Res> {
  factory _$SessionPreviewCopyWith(_SessionPreview value, $Res Function(_SessionPreview) _then) = __$SessionPreviewCopyWithImpl;
@override @useResult
$Res call({
 String code, SessionPhase state, bool joinable, int playerCount, int maxPlayers, bool allowLateJoin, String hostNickname, Settings settings
});


@override $SettingsCopyWith<$Res> get settings;

}
/// @nodoc
class __$SessionPreviewCopyWithImpl<$Res>
    implements _$SessionPreviewCopyWith<$Res> {
  __$SessionPreviewCopyWithImpl(this._self, this._then);

  final _SessionPreview _self;
  final $Res Function(_SessionPreview) _then;

/// Create a copy of SessionPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? state = null,Object? joinable = null,Object? playerCount = null,Object? maxPlayers = null,Object? allowLateJoin = null,Object? hostNickname = null,Object? settings = null,}) {
  return _then(_SessionPreview(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as SessionPhase,joinable: null == joinable ? _self.joinable : joinable // ignore: cast_nullable_to_non_nullable
as bool,playerCount: null == playerCount ? _self.playerCount : playerCount // ignore: cast_nullable_to_non_nullable
as int,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,allowLateJoin: null == allowLateJoin ? _self.allowLateJoin : allowLateJoin // ignore: cast_nullable_to_non_nullable
as bool,hostNickname: null == hostNickname ? _self.hostNickname : hostNickname // ignore: cast_nullable_to_non_nullable
as String,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Settings,
  ));
}

/// Create a copy of SessionPreview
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
mixin _$JoinResult {

 SessionSnapshot get session; String get playerId; String get playerToken; String get wsUrl;
/// Create a copy of JoinResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinResultCopyWith<JoinResult> get copyWith => _$JoinResultCopyWithImpl<JoinResult>(this as JoinResult, _$identity);

  /// Serializes this JoinResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinResult&&(identical(other.session, session) || other.session == session)&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.playerToken, playerToken) || other.playerToken == playerToken)&&(identical(other.wsUrl, wsUrl) || other.wsUrl == wsUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,session,playerId,playerToken,wsUrl);

@override
String toString() {
  return 'JoinResult(session: $session, playerId: $playerId, playerToken: $playerToken, wsUrl: $wsUrl)';
}


}

/// @nodoc
abstract mixin class $JoinResultCopyWith<$Res>  {
  factory $JoinResultCopyWith(JoinResult value, $Res Function(JoinResult) _then) = _$JoinResultCopyWithImpl;
@useResult
$Res call({
 SessionSnapshot session, String playerId, String playerToken, String wsUrl
});


$SessionSnapshotCopyWith<$Res> get session;

}
/// @nodoc
class _$JoinResultCopyWithImpl<$Res>
    implements $JoinResultCopyWith<$Res> {
  _$JoinResultCopyWithImpl(this._self, this._then);

  final JoinResult _self;
  final $Res Function(JoinResult) _then;

/// Create a copy of JoinResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? session = null,Object? playerId = null,Object? playerToken = null,Object? wsUrl = null,}) {
  return _then(_self.copyWith(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as SessionSnapshot,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,playerToken: null == playerToken ? _self.playerToken : playerToken // ignore: cast_nullable_to_non_nullable
as String,wsUrl: null == wsUrl ? _self.wsUrl : wsUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of JoinResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionSnapshotCopyWith<$Res> get session {
  
  return $SessionSnapshotCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// Adds pattern-matching-related methods to [JoinResult].
extension JoinResultPatterns on JoinResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinResult value)  $default,){
final _that = this;
switch (_that) {
case _JoinResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinResult value)?  $default,){
final _that = this;
switch (_that) {
case _JoinResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SessionSnapshot session,  String playerId,  String playerToken,  String wsUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinResult() when $default != null:
return $default(_that.session,_that.playerId,_that.playerToken,_that.wsUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SessionSnapshot session,  String playerId,  String playerToken,  String wsUrl)  $default,) {final _that = this;
switch (_that) {
case _JoinResult():
return $default(_that.session,_that.playerId,_that.playerToken,_that.wsUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SessionSnapshot session,  String playerId,  String playerToken,  String wsUrl)?  $default,) {final _that = this;
switch (_that) {
case _JoinResult() when $default != null:
return $default(_that.session,_that.playerId,_that.playerToken,_that.wsUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinResult implements JoinResult {
  const _JoinResult({required this.session, required this.playerId, required this.playerToken, this.wsUrl = ''});
  factory _JoinResult.fromJson(Map<String, dynamic> json) => _$JoinResultFromJson(json);

@override final  SessionSnapshot session;
@override final  String playerId;
@override final  String playerToken;
@override@JsonKey() final  String wsUrl;

/// Create a copy of JoinResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinResultCopyWith<_JoinResult> get copyWith => __$JoinResultCopyWithImpl<_JoinResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JoinResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinResult&&(identical(other.session, session) || other.session == session)&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.playerToken, playerToken) || other.playerToken == playerToken)&&(identical(other.wsUrl, wsUrl) || other.wsUrl == wsUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,session,playerId,playerToken,wsUrl);

@override
String toString() {
  return 'JoinResult(session: $session, playerId: $playerId, playerToken: $playerToken, wsUrl: $wsUrl)';
}


}

/// @nodoc
abstract mixin class _$JoinResultCopyWith<$Res> implements $JoinResultCopyWith<$Res> {
  factory _$JoinResultCopyWith(_JoinResult value, $Res Function(_JoinResult) _then) = __$JoinResultCopyWithImpl;
@override @useResult
$Res call({
 SessionSnapshot session, String playerId, String playerToken, String wsUrl
});


@override $SessionSnapshotCopyWith<$Res> get session;

}
/// @nodoc
class __$JoinResultCopyWithImpl<$Res>
    implements _$JoinResultCopyWith<$Res> {
  __$JoinResultCopyWithImpl(this._self, this._then);

  final _JoinResult _self;
  final $Res Function(_JoinResult) _then;

/// Create a copy of JoinResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? session = null,Object? playerId = null,Object? playerToken = null,Object? wsUrl = null,}) {
  return _then(_JoinResult(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as SessionSnapshot,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,playerToken: null == playerToken ? _self.playerToken : playerToken // ignore: cast_nullable_to_non_nullable
as String,wsUrl: null == wsUrl ? _self.wsUrl : wsUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of JoinResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionSnapshotCopyWith<$Res> get session {
  
  return $SessionSnapshotCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// @nodoc
mixin _$CompletionRequest {

 String get missionId; String get detectedClass; double get confidence; int get roundNumber; String get clientRequestId;
/// Create a copy of CompletionRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompletionRequestCopyWith<CompletionRequest> get copyWith => _$CompletionRequestCopyWithImpl<CompletionRequest>(this as CompletionRequest, _$identity);

  /// Serializes this CompletionRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompletionRequest&&(identical(other.missionId, missionId) || other.missionId == missionId)&&(identical(other.detectedClass, detectedClass) || other.detectedClass == detectedClass)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.roundNumber, roundNumber) || other.roundNumber == roundNumber)&&(identical(other.clientRequestId, clientRequestId) || other.clientRequestId == clientRequestId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,missionId,detectedClass,confidence,roundNumber,clientRequestId);

@override
String toString() {
  return 'CompletionRequest(missionId: $missionId, detectedClass: $detectedClass, confidence: $confidence, roundNumber: $roundNumber, clientRequestId: $clientRequestId)';
}


}

/// @nodoc
abstract mixin class $CompletionRequestCopyWith<$Res>  {
  factory $CompletionRequestCopyWith(CompletionRequest value, $Res Function(CompletionRequest) _then) = _$CompletionRequestCopyWithImpl;
@useResult
$Res call({
 String missionId, String detectedClass, double confidence, int roundNumber, String clientRequestId
});




}
/// @nodoc
class _$CompletionRequestCopyWithImpl<$Res>
    implements $CompletionRequestCopyWith<$Res> {
  _$CompletionRequestCopyWithImpl(this._self, this._then);

  final CompletionRequest _self;
  final $Res Function(CompletionRequest) _then;

/// Create a copy of CompletionRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? missionId = null,Object? detectedClass = null,Object? confidence = null,Object? roundNumber = null,Object? clientRequestId = null,}) {
  return _then(_self.copyWith(
missionId: null == missionId ? _self.missionId : missionId // ignore: cast_nullable_to_non_nullable
as String,detectedClass: null == detectedClass ? _self.detectedClass : detectedClass // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,roundNumber: null == roundNumber ? _self.roundNumber : roundNumber // ignore: cast_nullable_to_non_nullable
as int,clientRequestId: null == clientRequestId ? _self.clientRequestId : clientRequestId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CompletionRequest].
extension CompletionRequestPatterns on CompletionRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompletionRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompletionRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompletionRequest value)  $default,){
final _that = this;
switch (_that) {
case _CompletionRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompletionRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CompletionRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String missionId,  String detectedClass,  double confidence,  int roundNumber,  String clientRequestId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompletionRequest() when $default != null:
return $default(_that.missionId,_that.detectedClass,_that.confidence,_that.roundNumber,_that.clientRequestId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String missionId,  String detectedClass,  double confidence,  int roundNumber,  String clientRequestId)  $default,) {final _that = this;
switch (_that) {
case _CompletionRequest():
return $default(_that.missionId,_that.detectedClass,_that.confidence,_that.roundNumber,_that.clientRequestId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String missionId,  String detectedClass,  double confidence,  int roundNumber,  String clientRequestId)?  $default,) {final _that = this;
switch (_that) {
case _CompletionRequest() when $default != null:
return $default(_that.missionId,_that.detectedClass,_that.confidence,_that.roundNumber,_that.clientRequestId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompletionRequest implements CompletionRequest {
  const _CompletionRequest({required this.missionId, required this.detectedClass, required this.confidence, required this.roundNumber, required this.clientRequestId});
  factory _CompletionRequest.fromJson(Map<String, dynamic> json) => _$CompletionRequestFromJson(json);

@override final  String missionId;
@override final  String detectedClass;
@override final  double confidence;
@override final  int roundNumber;
@override final  String clientRequestId;

/// Create a copy of CompletionRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompletionRequestCopyWith<_CompletionRequest> get copyWith => __$CompletionRequestCopyWithImpl<_CompletionRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompletionRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompletionRequest&&(identical(other.missionId, missionId) || other.missionId == missionId)&&(identical(other.detectedClass, detectedClass) || other.detectedClass == detectedClass)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.roundNumber, roundNumber) || other.roundNumber == roundNumber)&&(identical(other.clientRequestId, clientRequestId) || other.clientRequestId == clientRequestId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,missionId,detectedClass,confidence,roundNumber,clientRequestId);

@override
String toString() {
  return 'CompletionRequest(missionId: $missionId, detectedClass: $detectedClass, confidence: $confidence, roundNumber: $roundNumber, clientRequestId: $clientRequestId)';
}


}

/// @nodoc
abstract mixin class _$CompletionRequestCopyWith<$Res> implements $CompletionRequestCopyWith<$Res> {
  factory _$CompletionRequestCopyWith(_CompletionRequest value, $Res Function(_CompletionRequest) _then) = __$CompletionRequestCopyWithImpl;
@override @useResult
$Res call({
 String missionId, String detectedClass, double confidence, int roundNumber, String clientRequestId
});




}
/// @nodoc
class __$CompletionRequestCopyWithImpl<$Res>
    implements _$CompletionRequestCopyWith<$Res> {
  __$CompletionRequestCopyWithImpl(this._self, this._then);

  final _CompletionRequest _self;
  final $Res Function(_CompletionRequest) _then;

/// Create a copy of CompletionRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? missionId = null,Object? detectedClass = null,Object? confidence = null,Object? roundNumber = null,Object? clientRequestId = null,}) {
  return _then(_CompletionRequest(
missionId: null == missionId ? _self.missionId : missionId // ignore: cast_nullable_to_non_nullable
as String,detectedClass: null == detectedClass ? _self.detectedClass : detectedClass // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,roundNumber: null == roundNumber ? _self.roundNumber : roundNumber // ignore: cast_nullable_to_non_nullable
as int,clientRequestId: null == clientRequestId ? _self.clientRequestId : clientRequestId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CompletionResult {

 bool get alreadyCompleted; Completion get completion; int get totalScore; int get missionsFound;
/// Create a copy of CompletionResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompletionResultCopyWith<CompletionResult> get copyWith => _$CompletionResultCopyWithImpl<CompletionResult>(this as CompletionResult, _$identity);

  /// Serializes this CompletionResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompletionResult&&(identical(other.alreadyCompleted, alreadyCompleted) || other.alreadyCompleted == alreadyCompleted)&&(identical(other.completion, completion) || other.completion == completion)&&(identical(other.totalScore, totalScore) || other.totalScore == totalScore)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,alreadyCompleted,completion,totalScore,missionsFound);

@override
String toString() {
  return 'CompletionResult(alreadyCompleted: $alreadyCompleted, completion: $completion, totalScore: $totalScore, missionsFound: $missionsFound)';
}


}

/// @nodoc
abstract mixin class $CompletionResultCopyWith<$Res>  {
  factory $CompletionResultCopyWith(CompletionResult value, $Res Function(CompletionResult) _then) = _$CompletionResultCopyWithImpl;
@useResult
$Res call({
 bool alreadyCompleted, Completion completion, int totalScore, int missionsFound
});


$CompletionCopyWith<$Res> get completion;

}
/// @nodoc
class _$CompletionResultCopyWithImpl<$Res>
    implements $CompletionResultCopyWith<$Res> {
  _$CompletionResultCopyWithImpl(this._self, this._then);

  final CompletionResult _self;
  final $Res Function(CompletionResult) _then;

/// Create a copy of CompletionResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alreadyCompleted = null,Object? completion = null,Object? totalScore = null,Object? missionsFound = null,}) {
  return _then(_self.copyWith(
alreadyCompleted: null == alreadyCompleted ? _self.alreadyCompleted : alreadyCompleted // ignore: cast_nullable_to_non_nullable
as bool,completion: null == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as Completion,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of CompletionResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompletionCopyWith<$Res> get completion {
  
  return $CompletionCopyWith<$Res>(_self.completion, (value) {
    return _then(_self.copyWith(completion: value));
  });
}
}


/// Adds pattern-matching-related methods to [CompletionResult].
extension CompletionResultPatterns on CompletionResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompletionResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompletionResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompletionResult value)  $default,){
final _that = this;
switch (_that) {
case _CompletionResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompletionResult value)?  $default,){
final _that = this;
switch (_that) {
case _CompletionResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool alreadyCompleted,  Completion completion,  int totalScore,  int missionsFound)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompletionResult() when $default != null:
return $default(_that.alreadyCompleted,_that.completion,_that.totalScore,_that.missionsFound);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool alreadyCompleted,  Completion completion,  int totalScore,  int missionsFound)  $default,) {final _that = this;
switch (_that) {
case _CompletionResult():
return $default(_that.alreadyCompleted,_that.completion,_that.totalScore,_that.missionsFound);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool alreadyCompleted,  Completion completion,  int totalScore,  int missionsFound)?  $default,) {final _that = this;
switch (_that) {
case _CompletionResult() when $default != null:
return $default(_that.alreadyCompleted,_that.completion,_that.totalScore,_that.missionsFound);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompletionResult implements CompletionResult {
  const _CompletionResult({this.alreadyCompleted = false, required this.completion, this.totalScore = 0, this.missionsFound = 0});
  factory _CompletionResult.fromJson(Map<String, dynamic> json) => _$CompletionResultFromJson(json);

@override@JsonKey() final  bool alreadyCompleted;
@override final  Completion completion;
@override@JsonKey() final  int totalScore;
@override@JsonKey() final  int missionsFound;

/// Create a copy of CompletionResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompletionResultCopyWith<_CompletionResult> get copyWith => __$CompletionResultCopyWithImpl<_CompletionResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompletionResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompletionResult&&(identical(other.alreadyCompleted, alreadyCompleted) || other.alreadyCompleted == alreadyCompleted)&&(identical(other.completion, completion) || other.completion == completion)&&(identical(other.totalScore, totalScore) || other.totalScore == totalScore)&&(identical(other.missionsFound, missionsFound) || other.missionsFound == missionsFound));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,alreadyCompleted,completion,totalScore,missionsFound);

@override
String toString() {
  return 'CompletionResult(alreadyCompleted: $alreadyCompleted, completion: $completion, totalScore: $totalScore, missionsFound: $missionsFound)';
}


}

/// @nodoc
abstract mixin class _$CompletionResultCopyWith<$Res> implements $CompletionResultCopyWith<$Res> {
  factory _$CompletionResultCopyWith(_CompletionResult value, $Res Function(_CompletionResult) _then) = __$CompletionResultCopyWithImpl;
@override @useResult
$Res call({
 bool alreadyCompleted, Completion completion, int totalScore, int missionsFound
});


@override $CompletionCopyWith<$Res> get completion;

}
/// @nodoc
class __$CompletionResultCopyWithImpl<$Res>
    implements _$CompletionResultCopyWith<$Res> {
  __$CompletionResultCopyWithImpl(this._self, this._then);

  final _CompletionResult _self;
  final $Res Function(_CompletionResult) _then;

/// Create a copy of CompletionResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alreadyCompleted = null,Object? completion = null,Object? totalScore = null,Object? missionsFound = null,}) {
  return _then(_CompletionResult(
alreadyCompleted: null == alreadyCompleted ? _self.alreadyCompleted : alreadyCompleted // ignore: cast_nullable_to_non_nullable
as bool,completion: null == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as Completion,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,missionsFound: null == missionsFound ? _self.missionsFound : missionsFound // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of CompletionResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CompletionCopyWith<$Res> get completion {
  
  return $CompletionCopyWith<$Res>(_self.completion, (value) {
    return _then(_self.copyWith(completion: value));
  });
}
}


/// @nodoc
mixin _$ActiveSession {

 String get code; String get playerId; String get token;
/// Create a copy of ActiveSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActiveSessionCopyWith<ActiveSession> get copyWith => _$ActiveSessionCopyWithImpl<ActiveSession>(this as ActiveSession, _$identity);

  /// Serializes this ActiveSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActiveSession&&(identical(other.code, code) || other.code == code)&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.token, token) || other.token == token));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,playerId,token);



}

/// @nodoc
abstract mixin class $ActiveSessionCopyWith<$Res>  {
  factory $ActiveSessionCopyWith(ActiveSession value, $Res Function(ActiveSession) _then) = _$ActiveSessionCopyWithImpl;
@useResult
$Res call({
 String code, String playerId, String token
});




}
/// @nodoc
class _$ActiveSessionCopyWithImpl<$Res>
    implements $ActiveSessionCopyWith<$Res> {
  _$ActiveSessionCopyWithImpl(this._self, this._then);

  final ActiveSession _self;
  final $Res Function(ActiveSession) _then;

/// Create a copy of ActiveSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? playerId = null,Object? token = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ActiveSession].
extension ActiveSessionPatterns on ActiveSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActiveSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActiveSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActiveSession value)  $default,){
final _that = this;
switch (_that) {
case _ActiveSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActiveSession value)?  $default,){
final _that = this;
switch (_that) {
case _ActiveSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String playerId,  String token)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActiveSession() when $default != null:
return $default(_that.code,_that.playerId,_that.token);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String playerId,  String token)  $default,) {final _that = this;
switch (_that) {
case _ActiveSession():
return $default(_that.code,_that.playerId,_that.token);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String playerId,  String token)?  $default,) {final _that = this;
switch (_that) {
case _ActiveSession() when $default != null:
return $default(_that.code,_that.playerId,_that.token);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActiveSession extends ActiveSession {
  const _ActiveSession({required this.code, required this.playerId, required this.token}): super._();
  factory _ActiveSession.fromJson(Map<String, dynamic> json) => _$ActiveSessionFromJson(json);

@override final  String code;
@override final  String playerId;
@override final  String token;

/// Create a copy of ActiveSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActiveSessionCopyWith<_ActiveSession> get copyWith => __$ActiveSessionCopyWithImpl<_ActiveSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActiveSessionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActiveSession&&(identical(other.code, code) || other.code == code)&&(identical(other.playerId, playerId) || other.playerId == playerId)&&(identical(other.token, token) || other.token == token));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,playerId,token);



}

/// @nodoc
abstract mixin class _$ActiveSessionCopyWith<$Res> implements $ActiveSessionCopyWith<$Res> {
  factory _$ActiveSessionCopyWith(_ActiveSession value, $Res Function(_ActiveSession) _then) = __$ActiveSessionCopyWithImpl;
@override @useResult
$Res call({
 String code, String playerId, String token
});




}
/// @nodoc
class __$ActiveSessionCopyWithImpl<$Res>
    implements _$ActiveSessionCopyWith<$Res> {
  __$ActiveSessionCopyWithImpl(this._self, this._then);

  final _ActiveSession _self;
  final $Res Function(_ActiveSession) _then;

/// Create a copy of ActiveSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? playerId = null,Object? token = null,}) {
  return _then(_ActiveSession(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,playerId: null == playerId ? _self.playerId : playerId // ignore: cast_nullable_to_non_nullable
as String,token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
