import 'package:flutter/widgets.dart';

/// Every player-facing text of the app, in French and English.
///
/// The language is chosen once at startup from the phone ([S.load] in
/// `main()`), the same value as `languageProvider`, so the interface and the
/// texts sent by the server (`LocalizedText.of`) always use one language.
/// French is the default (tests, unknown languages).
class S {
  const S._(this.code);

  static const fr = S._('fr');
  static const en = S._('en');

  /// Current language for code that has no [BuildContext] (errors, toasts).
  static S current = fr;

  static S forCode(String code) => code == 'en' ? en : fr;

  /// Sets [current] and returns its language code.
  static String load(String code) {
    current = forCode(code);
    return current.code;
  }

  static const supportedLocales = [Locale('fr'), Locale('en')];

  /// `fr` or `en`.
  final String code;

  bool get _en => code == 'en';

  String _t(String fr, String en) => _en ? en : fr;

  // ---------------------------------------------------------------- Common
  String get retry => _t('Réessayer', 'Try again');
  String get cancel => _t('Annuler', 'Cancel');
  String get quit => _t('Quitter', 'Leave');
  String get more => _t('Plus', 'More');
  String get options => 'OPTIONS';
  String get share => _t('Partager', 'Share');
  String you(String name) => _t('$name (toi)', '$name (you)');
  String pts(int points) => '$points pts';
  String ptsUpper(int points) => '$points PTS';
  String plusPts(int points) => '+$points pts';
  String plusPtsUpper(int points) => '+$points PTS';
  String get guide => 'GUIDE';
  String get disconnected => _t('déconnecté', 'disconnected');
  String get playerLeft => _t('parti', 'left');
  String get reconnecting => _t('Reconnexion…', 'Reconnecting…');
  String get backHome => _t("Retour à l'accueil", 'Back to home');

  /// "1er", "2e" / "1st", "2nd".
  String ordinal(int n) {
    if (!_en) return n == 1 ? '1er' : '${n}e';
    final lastTwo = n % 100;
    if (lastTwo >= 11 && lastTwo <= 13) return '${n}th';
    return switch (n % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }

  // ------------------------------------------------------------------ Home
  String get startExpedition => _t('Lancer une expédition', 'Start an expedition');
  String get startExpeditionSubtitle => _t('Tu es le guide', 'You are the guide');
  String get joinTeam => _t('Rejoindre une équipe', 'Join a team');
  String get joinTeamSubtitle => _t('Avec un code à 6 caractères', 'With a 6-character code');
  String resumeTitle(String code) =>
      _t('EXPÉDITION $code EN COURS', 'EXPEDITION $code IN PROGRESS');
  String resumeButton(String code) =>
      _t("Reprendre l'expédition $code", 'Resume expedition $code');
  String get abandon => _t('Abandonner', 'Abandon');
  String get abandonTitle => _t("Abandonner l'expédition ?", 'Abandon the expedition?');
  String abandonMessage(String code) =>
      _t("Tu quitteras l'équipe $code pour de bon.", 'You will leave team $code for good.');

  String get howToPlay => _t('COMMENT JOUER', 'HOW TO PLAY');
  String get step1Title => _t('Forme ton équipe', 'Build your team');
  String get step1Text => _t(
    "Lance une expédition ou entre le code d'un ami. Le guide règle la partie puis donne le départ.",
    "Start an expedition or enter a friend's code. The guide sets up the game, then gives the start signal.",
  );
  String get step2Title => _t("Découvre l'objectif", 'Discover the objective');
  String get step2Text => _t(
    'À chaque manche, tout le monde reçoit le même objectif en même temps :',
    'Each round, everyone gets the same objective at the same time:',
  );
  String get objectiveKindObject => _t('Un objet à trouver', 'An object to find');
  String get objectiveKindMovement => _t('Un mouvement à faire', 'A movement to do');
  String get step3Title => _t('Réussis-le', 'Complete it');
  String get step3Text => _t(
    "Montre l'objet à la caméra ou fais le mouvement devant elle : c'est validé dès qu'il est reconnu.",
    "Show the object to the camera or do the movement in front of it: it counts as soon as it's recognized.",
  );
  String get step4Title => _t('Grimpe au classement', 'Climb the ranking');
  String get step4Text => _t(
    'Plus tu es rapide, plus tu gagnes de points. Le meilleur score atteint le sommet.',
    'The faster you are, the more points you get. The best score reaches the summit.',
  );

  // ---------------------------------------------------------- Create / join
  String get createTitle => _t('LANCER UNE EXPÉDITION', 'START AN EXPEDITION');
  String get createHint => _t(
    'Tu seras le guide : tu règles la partie dans le camp de base, puis tu donnes le départ.',
    'You will be the guide: set up the game at base camp, then give the start signal.',
  );
  String get setUpCamp => _t('Monter le camp', 'Set up camp');
  String get joinTitle => _t('REJOINDRE UNE ÉQUIPE', 'JOIN A TEAM');
  String get joinHint => _t("Entre le code de l'expédition.", 'Enter the expedition code.');
  String get searching => _t("Recherche de l'expédition…", 'Looking for the expedition…');
  String previewLine(String host, int count, int max) =>
      _t('Expédition de $host · $count/$max', "$host's expedition · $count/$max");
  String get joinTheTeam => _t("Rejoindre l'équipe", 'Join the team');
  String get nicknameLabel => _t('Ton pseudonyme', 'Your nickname');
  String trySuggestion(String suggestion) =>
      _t('Essayer « $suggestion »', 'Try "$suggestion"');
  String get nicknameRequired => _t('Choisis un pseudonyme', 'Choose a nickname');
  String nicknameTooLong(int max) => _t('$max caractères maximum', '$max characters max');
  String get nicknameBadChar => _t('Caractère non permis', 'Character not allowed');

  // ----------------------------------------------------------------- Lobby
  String get baseCamp => _t('CAMP DE BASE', 'BASE CAMP');
  String team(int count, int max) => _t("L'ÉQUIPE · $count/$max", 'TEAM · $count/$max');
  String get expeditionCode => _t("CODE DE L'EXPÉDITION", 'EXPEDITION CODE');
  String get tapToCopy => _t('Touche pour copier le code', 'Tap to copy the code');
  String get copyCode => _t('Copier le code', 'Copy the code');
  String get codeCopied => _t('Code copié', 'Code copied');
  String get showQr => _t('Afficher le code QR', 'Show the QR code');
  String get shareCode => _t('Partager le code', 'Share the code');
  String shareInvite(String code, String link) => _t(
    'Rejoins mon expédition QuickSeek avec le code $code\n$link',
    'Join my QuickSeek expedition with the code $code\n$link',
  );
  String get shareFailed =>
      _t('Partage impossible sur ce téléphone', 'Sharing is not available on this phone');
  String get leaveExpedition => _t("Quitter l'expédition", 'Leave the expedition');
  String get leaveTitle => _t("Quitter l'expédition ?", 'Leave the expedition?');
  String get leaveLobbyMessage => _t(
    'Tu quitteras le camp de base et ton équipe continuera sans toi.',
    'You will leave base camp and your team will go on without you.',
  );
  String kickTitle(String name) => _t('Exclure $name ?', 'Remove $name?');
  String get kickMessage => _t(
    "Cette personne sera retirée de l'expédition.",
    'This person will be removed from the expedition.',
  );
  String get kick => _t('Exclure', 'Remove');
  String kickTooltip(String name) => _t('Exclure $name', 'Remove $name');
  String get summaryObjectives => _t('Objectifs', 'Objectives');
  String get summaryDuration => _t('Durée', 'Duration');
  String get summaryTerrain => _t('Terrain', 'Terrain');
  String summarySemantics(String label, String value, {required bool editable}) => editable
      ? _t('$label : $value. Modifier', '$label: $value. Edit')
      : _t('$label : $value', '$label: $value');
  String get terrainOutdoor => _t('Extérieur', 'Outdoor');
  String get terrainIndoor => _t('Intérieur', 'Indoor');
  String get terrainMotion => _t('Mouvements', 'Movements');
  String get terrainMixed => _t('Mixte', 'Mixed');
  String missingExplorers(int missing) => missing == 1
      ? _t('Il manque 1 explorateur', '1 more explorer needed')
      : _t('Il manque $missing explorateurs', '$missing more explorers needed');
  String get setOff => _t('Partir en expédition', 'Set off');
  String get openSettings => _t('Ouvrir les paramètres', 'Open the settings');
  String get waitingForGuide => _t('En attente du guide…', 'Waiting for the guide…');
  String get qrTitle => _t("REJOINS L'EXPÉDITION", 'JOIN THE EXPEDITION');
  String qrSemantics(String spelledCode) =>
      _t("Code QR de l'expédition $spelledCode", 'Expedition QR code $spelledCode');

  // -------------------------------------------------------------- Settings
  String get settingsTitle => _t('PARAMÈTRES', 'SETTINGS');
  String get loadingSettings => _t('Chargement des paramètres…', 'Loading the settings…');
  String get save => _t('Enregistrer', 'Save');
  String valueCount(int min, int max) => _t('De $min à $max valeurs', '$min to $max values');
  String valueRange(int min, int max) => _t(
    'Chaque valeur doit être entre $min et $max',
    'Each value must be between $min and $max',
  );
  String get pointsMustDecrease =>
      _t('Les points doivent aller en diminuant', 'Points must go down from one rank to the next');
  String get chooseAtLeastOne => _t('Choisis au moins une option', 'Choose at least one option');
  String get minPlayersTooHigh =>
      _t('Ne doit pas dépasser le maximum de joueurs', 'Must not exceed the maximum players');
  String get maxPlayersTooLow => _t(
    "Trop bas pour l'équipe ou pour le minimum de joueurs",
    'Too low for the team or for the minimum players',
  );
  String chooseBetween(int min, int max) =>
      _t('Choisis une valeur entre $min et $max', 'Choose a value between $min and $max');
  String get invalidValue => _t('Valeur non valide', 'Invalid value');
  String decrease(String label) => _t('Diminuer : $label', 'Decrease: $label');
  String increase(String label) => _t('Augmenter : $label', 'Increase: $label');
  String sliderValue(String label, String value) => _t('$label : $value', '$label: $value');
  String get addRank => _t('Ajouter un rang', 'Add a rank');
  String get removeLastRank => _t('Retirer le dernier', 'Remove the last one');

  // ------------------------------------------------------------- Countdown
  String get startingSoon => _t('DÉPART IMMINENT', 'STARTING SOON');
  String get go => _t('GO!', 'GO!');
  String get getReady => _t('Tiens-toi prêt à explorer', 'Get ready to explore');

  // --------------------------------------------------------------- Mission
  String objectiveProgress(int number, int total) =>
      _t('OBJECTIF $number / $total', 'OBJECTIVE $number / $total');
  String get skipObjective => _t("Passer l'objectif", 'Skip the objective');
  String get skipTitle => _t("Passer l'objectif ?", 'Skip this objective?');
  String get skipMessage => _t(
    "Cet objectif se terminera immédiatement pour toute l'équipe.",
    'This objective will end right away for the whole team.',
  );
  String get skip => _t('Passer', 'Skip');
  String get endExpedition => _t("Terminer l'expédition", 'End the expedition');
  String get endTitle => _t("Terminer l'expédition ?", 'End the expedition?');
  String get endMessage => _t(
    'La partie prendra fin immédiatement et affichera le sommet.',
    'The game will end right away and show the summit.',
  );
  String get end => _t('Terminer', 'End');
  String get leaveGameMessage =>
      _t('Tu quitteras la partie en cours.', 'You will leave the current game.');
  String get findItAround => _t('Trouve-le autour de toi', 'Find it around you');
  String get movementChallenge => _t('DÉFI MOUVEMENT', 'MOVEMENT CHALLENGE');
  String get currentObjective => _t('OBJECTIF EN COURS', 'CURRENT OBJECTIVE');
  String completions(int count) => count == 1
      ? _t('1 réussite', '1 completed')
      : _t('$count réussites', '$count completed');
  String get sendingFind => _t('Envoi de ta réussite…', 'Sending your result…');
  String get validateFind => _t("Valider l'objectif", 'Confirm the objective');
  String get findValidated => _t('Objectif validé !', 'Objective confirmed!');
  String get startingCamera => _t('Démarrage de la caméra…', 'Starting the camera…');
  String get autoValidateMotion => _t(
    'Validation automatique dès les répétitions complétées',
    'Confirmed automatically once the reps are done',
  );
  String get autoValidateObject => _t(
    'Validation automatique dès que l’objet est reconnu',
    'Confirmed automatically as soon as the object is recognized',
  );
  String get cameraError => _t('Erreur caméra.', 'Camera error.');
  String get switchCamera => _t('Changer de caméra', 'Switch camera');
  String get fillSquare => _t('Remplis le carré', 'Fill the square');
  String get youAreDetected => _t('Tu es bien détecté !', "You're detected!");
  String get cameraDenied => _t(
    'Autorise l’accès à la caméra dans les réglages pour détecter les objectifs.',
    'Allow camera access in the settings to detect objectives.',
  );
  String cameraOpenFailed(String detail) =>
      _t('Impossible d’ouvrir la caméra ($detail).', "Can't open the camera ($detail).");
  String detectionError(Object e) => _t('Erreur de détection : $e', 'Detection error: $e');
  String cameraSwitchFailed(Object e) =>
      _t('Changement de caméra impossible : $e', "Can't switch camera: $e");
  String objectRecognitionError(Object e) =>
      _t('Erreur reconnaissance objet : $e', 'Object recognition error: $e');
  String motionRecognitionError(Object e) =>
      _t('Erreur reconnaissance mouvement : $e', 'Movement recognition error: $e');
  String completedToast(String nickname) =>
      _t('$nickname a réussi l’objectif !', '$nickname completed the objective!');

  // --------------------------------------------------------------- Results
  String nextObjectiveIn(int seconds) =>
      _t('Objectif suivant dans $seconds s', 'Next objective in $seconds s');
  String objectiveEndsIn(String time) =>
      _t("Fin de l'objectif dans $time", 'Objective ends in $time');
  String get objectiveDone => _t('OBJECTIF RÉUSSI !', 'OBJECTIVE COMPLETE!');
  String get objectiveSkipped => _t('OBJECTIF PASSÉ', 'OBJECTIVE SKIPPED');
  String get timeUp => _t('TEMPS ÉCOULÉ', "TIME'S UP");
  String get objectiveRanking => _t("CLASSEMENT DE L'OBJECTIF", 'OBJECTIVE RANKING');
  String get nobodyCompleted =>
      _t("Personne n'a réussi cet objectif.", 'Nobody completed this objective.');
  String get notCompleted => _t('Non réussi', 'Not completed');

  // ---------------------------------------------------------------- Summit
  String get leaveSummitMessage =>
      _t("Tu reviendras à l'accueil.", "You'll go back to the home screen.");
  String get newExpedition => _t('Nouvelle expédition', 'New expedition');
  String get waitingNewExpedition => _t(
    'En attente du guide pour une nouvelle expédition…',
    'Waiting for the guide to start a new expedition…',
  );
  String get expeditionOver => _t('EXPÉDITION TERMINÉE', 'EXPEDITION OVER');
  String get summitReached => _t('SOMMET ATTEINT', 'SUMMIT REACHED');
  String shareSummit(String top) =>
      _t('QuickSeek — Sommet atteint !\n$top', 'QuickSeek — Summit reached!\n$top');
  String get ranking => _t('CLASSEMENT', 'RANKING');
  String get fastestObjective => _t('OBJECTIF LE PLUS RAPIDE', 'FASTEST OBJECTIVE');
  String get yourFinds => _t('TES RÉUSSITES', 'YOUR COMPLETIONS');
  String get bestRank => _t('MEILLEUR RANG', 'BEST RANK');

  // ---------------------------------------------------------------- Errors
  String get errExpeditionGone => _t("Cette expédition n'existe plus", 'This expedition no longer exists');
  String get errNotInExpedition =>
      _t('Tu ne fais plus partie de cette expédition', 'You are no longer part of this expedition');
  String get errNicknameTaken => _t('Ce pseudonyme est déjà pris', 'This nickname is already taken');
  String get errSessionFull => _t('Cette expédition est complète', 'This expedition is full');
  String get errGameInProgress =>
      _t('Cette expédition est déjà partie', 'This expedition has already set off');
  String get errSessionFinished => _t('Cette expédition est terminée', 'This expedition is over');
  String get errNotEnoughPlayers =>
      _t('Il manque des explorateurs pour partir', 'More explorers are needed to set off');
  String get errNotEnoughMissions => _t(
    "Pas assez d'objectifs pour ce nombre de manches",
    'Not enough objectives for this number of rounds',
  );
  String get errTooLate => _t('Trop tard pour cet objectif', 'Too late for this objective');
  String get errNotQuite => _t('Pas tout à fait, vise mieux', 'Not quite, aim better');
  String get errTooFast => _t('Un instant…', 'One moment…');
  String get errRateLimited =>
      _t('Trop de demandes, patiente un peu', 'Too many requests, please wait a bit');
  String get errServerFull =>
      _t('Serveur plein, réessaie dans un moment', 'Server full, try again in a moment');
  String get errNetwork => _t('Connexion impossible, réessaie', "Can't connect, try again");
  String get errNotHost => _t('Action réservée au guide', 'Only the guide can do this');
  String get errPlayerGone => _t("Cet explorateur n'est plus là", 'This explorer is no longer here');
  String get errUnknown => _t('Un problème est survenu, réessaie', 'Something went wrong, try again');
  String get errKicked =>
      _t("Tu as été retiré de l'expédition", 'You were removed from the expedition');
}

extension SContext on BuildContext {
  /// Texts in the language chosen at startup.
  S get l10n => S.current;
}
