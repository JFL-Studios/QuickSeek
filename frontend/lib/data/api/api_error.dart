import '../../l10n/strings.dart';

enum ApiErrorCode {
  validationError('VALIDATION_ERROR'),
  unauthorized('UNAUTHORIZED'),
  notHost('NOT_HOST'),
  playerNotActive('PLAYER_NOT_ACTIVE'),
  sessionNotFound('SESSION_NOT_FOUND'),
  playerNotFound('PLAYER_NOT_FOUND'),
  nicknameTaken('NICKNAME_TAKEN'),
  sessionFull('SESSION_FULL'),
  gameInProgress('GAME_IN_PROGRESS'),
  sessionFinished('SESSION_FINISHED'),
  invalidState('INVALID_STATE'),
  notEnoughPlayers('NOT_ENOUGH_PLAYERS'),
  notEnoughMissions('NOT_ENOUGH_MISSIONS'),
  roundNotActive('ROUND_NOT_ACTIVE'),
  missionMismatch('MISSION_MISMATCH'),
  wrongClass('WRONG_CLASS'),
  lowConfidence('LOW_CONFIDENCE'),
  tooFast('TOO_FAST'),
  rateLimited('RATE_LIMITED'),
  internal('INTERNAL'),
  serverFull('SERVER_FULL'),
  timeout('TIMEOUT'),

  /// No HTTP response (offline, DNS, client timeout).
  network('_NETWORK'),
  unknown('_UNKNOWN');

  const ApiErrorCode(this.wire);
  final String wire;

  static ApiErrorCode fromWire(String? wire) =>
      values.firstWhere((c) => c.wire == wire, orElse: () => unknown);
}

class ApiException implements Exception {
  const ApiException(
    this.code, {
    this.message = '',
    this.field,
    this.requestId,
    this.statusCode,
    this.retryAfter,
  });

  final ApiErrorCode code;
  final String message;
  final String? field;
  final String? requestId;
  final int? statusCode;
  final Duration? retryAfter;

  /// The local session is dead and must be erased.
  bool get endsSession => const {
    ApiErrorCode.sessionNotFound,
    ApiErrorCode.unauthorized,
    ApiErrorCode.playerNotActive,
  }.contains(code);

  bool get isTransient =>
      const {ApiErrorCode.network, ApiErrorCode.timeout, ApiErrorCode.internal}.contains(code);

  /// Player-facing text, in the app language.
  String get userMessage {
    final s = S.current;
    return switch (code) {
      ApiErrorCode.sessionNotFound || ApiErrorCode.unauthorized => s.errExpeditionGone,
      ApiErrorCode.playerNotActive => s.errNotInExpedition,
      ApiErrorCode.validationError => s.invalidValue,
      ApiErrorCode.nicknameTaken => s.errNicknameTaken,
      ApiErrorCode.sessionFull => s.errSessionFull,
      ApiErrorCode.gameInProgress => s.errGameInProgress,
      ApiErrorCode.sessionFinished => s.errSessionFinished,
      ApiErrorCode.notEnoughPlayers => s.errNotEnoughPlayers,
      ApiErrorCode.notEnoughMissions => s.errNotEnoughMissions,
      ApiErrorCode.roundNotActive || ApiErrorCode.missionMismatch => s.errTooLate,
      ApiErrorCode.wrongClass || ApiErrorCode.lowConfidence => s.errNotQuite,
      ApiErrorCode.tooFast => s.errTooFast,
      ApiErrorCode.rateLimited => s.errRateLimited,
      ApiErrorCode.serverFull => s.errServerFull,
      ApiErrorCode.network || ApiErrorCode.timeout => s.errNetwork,
      ApiErrorCode.notHost => s.errNotHost,
      ApiErrorCode.playerNotFound => s.errPlayerGone,
      ApiErrorCode.invalidState || ApiErrorCode.internal || ApiErrorCode.unknown => s.errUnknown,
    };
  }

  @override
  String toString() => 'ApiException(${code.wire}, requestId: $requestId)';
}
