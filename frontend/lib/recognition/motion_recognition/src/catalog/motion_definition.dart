import '../detectors/motion_detector.dart';
import '../detectors/pose_quality.dart';

/// Fabrique d'un [MotionDetector] pour un nombre donné de répétitions.
typedef MotionDetectorFactory = MotionDetector Function(int targetReps);

/// Définition d'un mouvement reconnu dans le catalogue QuickSeek.
///
/// Regroupe les métadonnées affichées par le jeu (nom, répétitions par défaut,
/// points de base, cadrage attendu) et la fabrique de son détecteur.
final class MotionDefinition {
  MotionDefinition({
    required this.id,
    required this.displayName,
    required this.defaultReps,
    required this.basePoints,
    required MotionDetectorFactory detectorFactory,
    this.framing = PoseFraming.upperBody,
    this.instruction,
  }) : _detectorFactory = detectorFactory {
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'Ne doit pas être vide.');
    if (displayName.isEmpty) {
      throw ArgumentError.value(displayName, 'displayName', 'Ne doit pas être vide.');
    }
    if (defaultReps < 1) {
      throw ArgumentError.value(defaultReps, 'defaultReps', 'Doit être au moins 1.');
    }
    if (basePoints < 0) {
      throw ArgumentError.value(basePoints, 'basePoints', 'Doit être positif ou nul.');
    }
  }

  /// Identifiant stable (ex. `'jumping_jacks'`, `'push_ups'`).
  final String id;

  /// Nom lisible affiché au joueur (en français).
  final String displayName;

  /// Nombre de répétitions demandé par défaut pour valider le défi.
  final int defaultReps;

  /// Points de base suggérés au jeu lorsque le défi est réussi.
  final int basePoints;

  /// Type de cadrage attendu devant la caméra pour confirmer que le joueur est
  /// bien détecté avant de démarrer le comptage.
  final PoseFraming framing;

  /// Courte consigne facultative pour guider le joueur devant la caméra.
  final String? instruction;

  final MotionDetectorFactory _detectorFactory;

  /// Crée une nouvelle instance du détecteur configuré pour [targetReps]
  /// répétitions (ou [defaultReps] si omis).
  MotionDetector createDetector({int? targetReps}) {
    final reps = targetReps ?? defaultReps;
    if (reps < 1) throw ArgumentError.value(reps, 'targetReps', 'Doit être au moins 1.');
    return _detectorFactory(reps);
  }

  @override
  String toString() =>
      'MotionDefinition($id, "$displayName", reps=$defaultReps, points=$basePoints)';
}
