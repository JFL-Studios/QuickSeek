import 'package:freezed_annotation/freezed_annotation.dart';

import 'mission.dart';
import 'settings.dart';

part 'session.freezed.dart';
part 'session.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum SessionPhase { lobby, countdown, roundActive, roundResults, finished, closed }

enum PlayerStatus { active, left, kicked }

@freezed
abstract class Player with _$Player {
  const factory Player({
    required String id,
    required String nickname,
    @Default(PlayerStatus.active) @JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus status,
    @Default(true) bool connected,
    DateTime? joinedAt,
    @Default(0) int score,
    @Default(0) int missionsFound,
  }) = _Player;
  factory Player.fromJson(Map<String, dynamic> json) => _$PlayerFromJson(json);
}

@freezed
abstract class ScoreEntry with _$ScoreEntry {
  const factory ScoreEntry({
    required int rank,
    required String playerId,
    required String nickname,
    @Default(0) int score,
    @Default(0) int missionsFound,
    @Default(true) bool connected,
    @Default(PlayerStatus.active) @JsonKey(unknownEnumValue: PlayerStatus.left) PlayerStatus status,
  }) = _ScoreEntry;
  factory ScoreEntry.fromJson(Map<String, dynamic> json) => _$ScoreEntryFromJson(json);
}

@freezed
abstract class Completion with _$Completion {
  const factory Completion({
    required String playerId,
    required String nickname,
    DateTime? receivedAt,
    @Default(0) int elapsedMs,
    @Default(0) int rank,
    @Default(0) int points,
    @Default(1) double confidence,
  }) = _Completion;
  factory Completion.fromJson(Map<String, dynamic> json) => _$CompletionFromJson(json);
}

@freezed
abstract class Countdown with _$Countdown {
  const factory Countdown({required int countdownSec, required DateTime startsAt}) = _Countdown;
  factory Countdown.fromJson(Map<String, dynamic> json) => _$CountdownFromJson(json);
}

@freezed
abstract class RoundView with _$RoundView {
  const factory RoundView({
    required int number,
    required int totalRounds,
    required Mission mission,
    required DateTime startedAt,
    required DateTime endsAt,
    DateTime? endedAt,

    /// `time_up`, `host_skipped`, `first_found`, `all_found`…
    String? endReason,
    DateTime? nextRoundAt,
    @Default(<Completion>[]) List<Completion> completions,
  }) = _RoundView;
  factory RoundView.fromJson(Map<String, dynamic> json) => _$RoundViewFromJson(json);
}

@freezed
abstract class FastestFind with _$FastestFind {
  const factory FastestFind({
    required String playerId,
    required String nickname,
    required int roundNumber,
    @Default(LocalizedText()) LocalizedText missionLabel,
    required int elapsedMs,
  }) = _FastestFind;
  factory FastestFind.fromJson(Map<String, dynamic> json) => _$FastestFindFromJson(json);
}

@freezed
abstract class PlayerGameStats with _$PlayerGameStats {
  const factory PlayerGameStats({
    required String playerId,
    required String nickname,
    @Default(0) int missionsFound,
    int? bestRank,
    int? averageFindMs,
  }) = _PlayerGameStats;
  factory PlayerGameStats.fromJson(Map<String, dynamic> json) => _$PlayerGameStatsFromJson(json);
}

@freezed
abstract class GameStats with _$GameStats {
  const factory GameStats({
    @Default(0) int totalRoundsPlayed,
    @Default(0) int totalCompletions,
    @Default(0) int averageFindMs,
    FastestFind? fastestFind,
    @Default(<PlayerGameStats>[]) List<PlayerGameStats> players,
  }) = _GameStats;
  factory GameStats.fromJson(Map<String, dynamic> json) => _$GameStatsFromJson(json);
}

@freezed
abstract class GameSummary with _$GameSummary {
  const factory GameSummary({
    @Default('completed') String reason,
    DateTime? finishedAt,
    @Default(<ScoreEntry>[]) List<ScoreEntry> podium,
    @Default(GameStats()) GameStats stats,
  }) = _GameSummary;
  factory GameSummary.fromJson(Map<String, dynamic> json) => _$GameSummaryFromJson(json);
}

@freezed
abstract class SessionSnapshot with _$SessionSnapshot {
  const factory SessionSnapshot({
    required String code,
    required SessionPhase state,
    required String hostId,
    @Default('') String selfPlayerId,
    @Default(Settings()) Settings settings,
    @Default(<Player>[]) List<Player> players,
    @Default(<ScoreEntry>[]) List<ScoreEntry> scoreboard,
    Countdown? countdown,
    RoundView? round,
    GameSummary? summary,
    @Default(0) int seq,
    required DateTime serverTime,
    DateTime? nextTransitionAt,
  }) = _SessionSnapshot;
  factory SessionSnapshot.fromJson(Map<String, dynamic> json) => _$SessionSnapshotFromJson(json);
}

@freezed
abstract class SessionPreview with _$SessionPreview {
  const factory SessionPreview({
    required String code,
    required SessionPhase state,
    required bool joinable,
    required int playerCount,
    required int maxPlayers,
    @Default(true) bool allowLateJoin,
    @Default('') String hostNickname,
    @Default(Settings()) Settings settings,
  }) = _SessionPreview;
  factory SessionPreview.fromJson(Map<String, dynamic> json) => _$SessionPreviewFromJson(json);
}

/// Secret-bearing: never log.
@freezed
abstract class JoinResult with _$JoinResult {
  const factory JoinResult({
    required SessionSnapshot session,
    required String playerId,
    required String playerToken,
    @Default('') String wsUrl,
  }) = _JoinResult;
  factory JoinResult.fromJson(Map<String, dynamic> json) => _$JoinResultFromJson(json);
}

@freezed
abstract class CompletionRequest with _$CompletionRequest {
  const factory CompletionRequest({
    required String missionId,
    required String detectedClass,
    required double confidence,
    required int roundNumber,
    required String clientRequestId,
  }) = _CompletionRequest;
  factory CompletionRequest.fromJson(Map<String, dynamic> json) =>
      _$CompletionRequestFromJson(json);
}

@freezed
abstract class CompletionResult with _$CompletionResult {
  const factory CompletionResult({
    @Default(false) bool alreadyCompleted,
    required Completion completion,
    @Default(0) int totalScore,
    @Default(0) int missionsFound,
  }) = _CompletionResult;
  factory CompletionResult.fromJson(Map<String, dynamic> json) => _$CompletionResultFromJson(json);
}

/// The session saved on this phone, used to resume. Secret-bearing: never log.
@freezed
abstract class ActiveSession with _$ActiveSession {
  const ActiveSession._();
  const factory ActiveSession({
    required String code,
    required String playerId,
    required String token,
  }) = _ActiveSession;
  factory ActiveSession.fromJson(Map<String, dynamic> json) => _$ActiveSessionFromJson(json);

  @override
  String toString() => 'ActiveSession($code, $playerId)';
}
