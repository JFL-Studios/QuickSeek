// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Player _$PlayerFromJson(Map<String, dynamic> json) => _Player(
  id: json['id'] as String,
  nickname: json['nickname'] as String,
  status:
      $enumDecodeNullable(_$PlayerStatusEnumMap, json['status'], unknownValue: PlayerStatus.left) ??
      PlayerStatus.active,
  connected: json['connected'] as bool? ?? true,
  joinedAt: json['joinedAt'] == null ? null : DateTime.parse(json['joinedAt'] as String),
  score: (json['score'] as num?)?.toInt() ?? 0,
  missionsFound: (json['missionsFound'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PlayerToJson(_Player instance) => <String, dynamic>{
  'id': instance.id,
  'nickname': instance.nickname,
  'status': _$PlayerStatusEnumMap[instance.status]!,
  'connected': instance.connected,
  'joinedAt': instance.joinedAt?.toIso8601String(),
  'score': instance.score,
  'missionsFound': instance.missionsFound,
};

const _$PlayerStatusEnumMap = {
  PlayerStatus.active: 'active',
  PlayerStatus.left: 'left',
  PlayerStatus.kicked: 'kicked',
};

_ScoreEntry _$ScoreEntryFromJson(Map<String, dynamic> json) => _ScoreEntry(
  rank: (json['rank'] as num).toInt(),
  playerId: json['playerId'] as String,
  nickname: json['nickname'] as String,
  score: (json['score'] as num?)?.toInt() ?? 0,
  missionsFound: (json['missionsFound'] as num?)?.toInt() ?? 0,
  connected: json['connected'] as bool? ?? true,
  status:
      $enumDecodeNullable(_$PlayerStatusEnumMap, json['status'], unknownValue: PlayerStatus.left) ??
      PlayerStatus.active,
);

Map<String, dynamic> _$ScoreEntryToJson(_ScoreEntry instance) => <String, dynamic>{
  'rank': instance.rank,
  'playerId': instance.playerId,
  'nickname': instance.nickname,
  'score': instance.score,
  'missionsFound': instance.missionsFound,
  'connected': instance.connected,
  'status': _$PlayerStatusEnumMap[instance.status]!,
};

_Completion _$CompletionFromJson(Map<String, dynamic> json) => _Completion(
  playerId: json['playerId'] as String,
  nickname: json['nickname'] as String,
  receivedAt: json['receivedAt'] == null ? null : DateTime.parse(json['receivedAt'] as String),
  elapsedMs: (json['elapsedMs'] as num?)?.toInt() ?? 0,
  rank: (json['rank'] as num?)?.toInt() ?? 0,
  points: (json['points'] as num?)?.toInt() ?? 0,
  confidence: (json['confidence'] as num?)?.toDouble() ?? 1,
);

Map<String, dynamic> _$CompletionToJson(_Completion instance) => <String, dynamic>{
  'playerId': instance.playerId,
  'nickname': instance.nickname,
  'receivedAt': instance.receivedAt?.toIso8601String(),
  'elapsedMs': instance.elapsedMs,
  'rank': instance.rank,
  'points': instance.points,
  'confidence': instance.confidence,
};

_Countdown _$CountdownFromJson(Map<String, dynamic> json) => _Countdown(
  countdownSec: (json['countdownSec'] as num).toInt(),
  startsAt: DateTime.parse(json['startsAt'] as String),
);

Map<String, dynamic> _$CountdownToJson(_Countdown instance) => <String, dynamic>{
  'countdownSec': instance.countdownSec,
  'startsAt': instance.startsAt.toIso8601String(),
};

_RoundView _$RoundViewFromJson(Map<String, dynamic> json) => _RoundView(
  number: (json['number'] as num).toInt(),
  totalRounds: (json['totalRounds'] as num).toInt(),
  mission: Mission.fromJson(json['mission'] as Map<String, dynamic>),
  startedAt: DateTime.parse(json['startedAt'] as String),
  endsAt: DateTime.parse(json['endsAt'] as String),
  endedAt: json['endedAt'] == null ? null : DateTime.parse(json['endedAt'] as String),
  endReason: json['endReason'] as String?,
  nextRoundAt: json['nextRoundAt'] == null ? null : DateTime.parse(json['nextRoundAt'] as String),
  completions:
      (json['completions'] as List<dynamic>?)
          ?.map((e) => Completion.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Completion>[],
);

Map<String, dynamic> _$RoundViewToJson(_RoundView instance) => <String, dynamic>{
  'number': instance.number,
  'totalRounds': instance.totalRounds,
  'mission': instance.mission.toJson(),
  'startedAt': instance.startedAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'endedAt': instance.endedAt?.toIso8601String(),
  'endReason': instance.endReason,
  'nextRoundAt': instance.nextRoundAt?.toIso8601String(),
  'completions': instance.completions.map((e) => e.toJson()).toList(),
};

_FastestFind _$FastestFindFromJson(Map<String, dynamic> json) => _FastestFind(
  playerId: json['playerId'] as String,
  nickname: json['nickname'] as String,
  roundNumber: (json['roundNumber'] as num).toInt(),
  missionLabel: json['missionLabel'] == null
      ? const LocalizedText()
      : LocalizedText.fromJson(json['missionLabel'] as Map<String, dynamic>),
  elapsedMs: (json['elapsedMs'] as num).toInt(),
);

Map<String, dynamic> _$FastestFindToJson(_FastestFind instance) => <String, dynamic>{
  'playerId': instance.playerId,
  'nickname': instance.nickname,
  'roundNumber': instance.roundNumber,
  'missionLabel': instance.missionLabel.toJson(),
  'elapsedMs': instance.elapsedMs,
};

_PlayerGameStats _$PlayerGameStatsFromJson(Map<String, dynamic> json) => _PlayerGameStats(
  playerId: json['playerId'] as String,
  nickname: json['nickname'] as String,
  missionsFound: (json['missionsFound'] as num?)?.toInt() ?? 0,
  bestRank: (json['bestRank'] as num?)?.toInt(),
  averageFindMs: (json['averageFindMs'] as num?)?.toInt(),
);

Map<String, dynamic> _$PlayerGameStatsToJson(_PlayerGameStats instance) => <String, dynamic>{
  'playerId': instance.playerId,
  'nickname': instance.nickname,
  'missionsFound': instance.missionsFound,
  'bestRank': instance.bestRank,
  'averageFindMs': instance.averageFindMs,
};

_GameStats _$GameStatsFromJson(Map<String, dynamic> json) => _GameStats(
  totalRoundsPlayed: (json['totalRoundsPlayed'] as num?)?.toInt() ?? 0,
  totalCompletions: (json['totalCompletions'] as num?)?.toInt() ?? 0,
  averageFindMs: (json['averageFindMs'] as num?)?.toInt() ?? 0,
  fastestFind: json['fastestFind'] == null
      ? null
      : FastestFind.fromJson(json['fastestFind'] as Map<String, dynamic>),
  players:
      (json['players'] as List<dynamic>?)
          ?.map((e) => PlayerGameStats.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PlayerGameStats>[],
);

Map<String, dynamic> _$GameStatsToJson(_GameStats instance) => <String, dynamic>{
  'totalRoundsPlayed': instance.totalRoundsPlayed,
  'totalCompletions': instance.totalCompletions,
  'averageFindMs': instance.averageFindMs,
  'fastestFind': instance.fastestFind?.toJson(),
  'players': instance.players.map((e) => e.toJson()).toList(),
};

_GameSummary _$GameSummaryFromJson(Map<String, dynamic> json) => _GameSummary(
  reason: json['reason'] as String? ?? 'completed',
  finishedAt: json['finishedAt'] == null ? null : DateTime.parse(json['finishedAt'] as String),
  podium:
      (json['podium'] as List<dynamic>?)
          ?.map((e) => ScoreEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ScoreEntry>[],
  stats: json['stats'] == null
      ? const GameStats()
      : GameStats.fromJson(json['stats'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GameSummaryToJson(_GameSummary instance) => <String, dynamic>{
  'reason': instance.reason,
  'finishedAt': instance.finishedAt?.toIso8601String(),
  'podium': instance.podium.map((e) => e.toJson()).toList(),
  'stats': instance.stats.toJson(),
};

_SessionSnapshot _$SessionSnapshotFromJson(Map<String, dynamic> json) => _SessionSnapshot(
  code: json['code'] as String,
  state: $enumDecode(_$SessionPhaseEnumMap, json['state']),
  hostId: json['hostId'] as String,
  selfPlayerId: json['selfPlayerId'] as String? ?? '',
  settings: json['settings'] == null
      ? const Settings()
      : Settings.fromJson(json['settings'] as Map<String, dynamic>),
  players:
      (json['players'] as List<dynamic>?)
          ?.map((e) => Player.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Player>[],
  scoreboard:
      (json['scoreboard'] as List<dynamic>?)
          ?.map((e) => ScoreEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ScoreEntry>[],
  countdown: json['countdown'] == null
      ? null
      : Countdown.fromJson(json['countdown'] as Map<String, dynamic>),
  round: json['round'] == null ? null : RoundView.fromJson(json['round'] as Map<String, dynamic>),
  summary: json['summary'] == null
      ? null
      : GameSummary.fromJson(json['summary'] as Map<String, dynamic>),
  seq: (json['seq'] as num?)?.toInt() ?? 0,
  serverTime: DateTime.parse(json['serverTime'] as String),
  nextTransitionAt: json['nextTransitionAt'] == null
      ? null
      : DateTime.parse(json['nextTransitionAt'] as String),
);

Map<String, dynamic> _$SessionSnapshotToJson(_SessionSnapshot instance) => <String, dynamic>{
  'code': instance.code,
  'state': _$SessionPhaseEnumMap[instance.state]!,
  'hostId': instance.hostId,
  'selfPlayerId': instance.selfPlayerId,
  'settings': instance.settings.toJson(),
  'players': instance.players.map((e) => e.toJson()).toList(),
  'scoreboard': instance.scoreboard.map((e) => e.toJson()).toList(),
  'countdown': instance.countdown?.toJson(),
  'round': instance.round?.toJson(),
  'summary': instance.summary?.toJson(),
  'seq': instance.seq,
  'serverTime': instance.serverTime.toIso8601String(),
  'nextTransitionAt': instance.nextTransitionAt?.toIso8601String(),
};

const _$SessionPhaseEnumMap = {
  SessionPhase.lobby: 'lobby',
  SessionPhase.countdown: 'countdown',
  SessionPhase.roundActive: 'round_active',
  SessionPhase.roundResults: 'round_results',
  SessionPhase.finished: 'finished',
  SessionPhase.closed: 'closed',
};

_SessionPreview _$SessionPreviewFromJson(Map<String, dynamic> json) => _SessionPreview(
  code: json['code'] as String,
  state: $enumDecode(_$SessionPhaseEnumMap, json['state']),
  joinable: json['joinable'] as bool,
  playerCount: (json['playerCount'] as num).toInt(),
  maxPlayers: (json['maxPlayers'] as num).toInt(),
  allowLateJoin: json['allowLateJoin'] as bool? ?? true,
  hostNickname: json['hostNickname'] as String? ?? '',
  settings: json['settings'] == null
      ? const Settings()
      : Settings.fromJson(json['settings'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SessionPreviewToJson(_SessionPreview instance) => <String, dynamic>{
  'code': instance.code,
  'state': _$SessionPhaseEnumMap[instance.state]!,
  'joinable': instance.joinable,
  'playerCount': instance.playerCount,
  'maxPlayers': instance.maxPlayers,
  'allowLateJoin': instance.allowLateJoin,
  'hostNickname': instance.hostNickname,
  'settings': instance.settings.toJson(),
};

_JoinResult _$JoinResultFromJson(Map<String, dynamic> json) => _JoinResult(
  session: SessionSnapshot.fromJson(json['session'] as Map<String, dynamic>),
  playerId: json['playerId'] as String,
  playerToken: json['playerToken'] as String,
  wsUrl: json['wsUrl'] as String? ?? '',
);

Map<String, dynamic> _$JoinResultToJson(_JoinResult instance) => <String, dynamic>{
  'session': instance.session.toJson(),
  'playerId': instance.playerId,
  'playerToken': instance.playerToken,
  'wsUrl': instance.wsUrl,
};

_CompletionRequest _$CompletionRequestFromJson(Map<String, dynamic> json) => _CompletionRequest(
  missionId: json['missionId'] as String,
  detectedClass: json['detectedClass'] as String,
  confidence: (json['confidence'] as num).toDouble(),
  roundNumber: (json['roundNumber'] as num).toInt(),
  clientRequestId: json['clientRequestId'] as String,
);

Map<String, dynamic> _$CompletionRequestToJson(_CompletionRequest instance) => <String, dynamic>{
  'missionId': instance.missionId,
  'detectedClass': instance.detectedClass,
  'confidence': instance.confidence,
  'roundNumber': instance.roundNumber,
  'clientRequestId': instance.clientRequestId,
};

_CompletionResult _$CompletionResultFromJson(Map<String, dynamic> json) => _CompletionResult(
  alreadyCompleted: json['alreadyCompleted'] as bool? ?? false,
  completion: Completion.fromJson(json['completion'] as Map<String, dynamic>),
  totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
  missionsFound: (json['missionsFound'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CompletionResultToJson(_CompletionResult instance) => <String, dynamic>{
  'alreadyCompleted': instance.alreadyCompleted,
  'completion': instance.completion.toJson(),
  'totalScore': instance.totalScore,
  'missionsFound': instance.missionsFound,
};

_ActiveSession _$ActiveSessionFromJson(Map<String, dynamic> json) => _ActiveSession(
  code: json['code'] as String,
  playerId: json['playerId'] as String,
  token: json['token'] as String,
);

Map<String, dynamic> _$ActiveSessionToJson(_ActiveSession instance) => <String, dynamic>{
  'code': instance.code,
  'playerId': instance.playerId,
  'token': instance.token,
};
