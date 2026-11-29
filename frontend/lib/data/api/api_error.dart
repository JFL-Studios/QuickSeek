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

  /// Player-facing French text.
  String get userMessage => switch (code) {
    ApiErrorCode.sessionNotFound || ApiErrorCode.unauthorized => "Cette expédition n'existe plus",
    ApiErrorCode.playerNotActive => 'Tu ne fais plus partie de cette expédition',
    ApiErrorCode.validationError => 'Valeur non valide',
    ApiErrorCode.nicknameTaken => 'Ce pseudonyme est déjà pris',
    ApiErrorCode.sessionFull => 'Cette expédition est complète',
    ApiErrorCode.gameInProgress => 'Cette expédition est déjà partie',
    ApiErrorCode.sessionFinished => 'Cette expédition est terminée',
    ApiErrorCode.notEnoughPlayers => 'Il manque des explorateurs pour partir',
    ApiErrorCode.notEnoughMissions => "Pas assez d'objets pour ce nombre de balises",
    ApiErrorCode.roundNotActive || ApiErrorCode.missionMismatch => 'Trop tard pour cette balise',
    ApiErrorCode.wrongClass || ApiErrorCode.lowConfidence => 'Pas tout à fait, vise mieux',
    ApiErrorCode.tooFast => 'Un instant…',
    ApiErrorCode.rateLimited => 'Trop de demandes, patiente un peu',
    ApiErrorCode.serverFull => 'Serveur plein, réessaie dans un moment',
    ApiErrorCode.network || ApiErrorCode.timeout => 'Connexion impossible, réessaie',
    ApiErrorCode.notHost => 'Action réservée au guide',
    ApiErrorCode.playerNotFound => "Cet explorateur n'est plus là",
    ApiErrorCode.invalidState ||
    ApiErrorCode.internal ||
    ApiErrorCode.unknown => 'Un problème est survenu, réessaie',
  };

  @override
  String toString() => 'ApiException(${code.wire}, requestId: $requestId)';
}
