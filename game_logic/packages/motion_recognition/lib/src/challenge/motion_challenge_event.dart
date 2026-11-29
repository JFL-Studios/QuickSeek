import '../catalog/motion_definition.dart';
import '../detectors/motion_detector.dart';
import '../detectors/pose_quality.dart';
import '../models/pose_frame.dart';

/// Ce que publie un défi de mouvement pendant qu'il est en cours.
sealed class MotionChallengeEvent {
  const MotionChallengeEvent(this.target);

  /// Le mouvement demandé pour ce défi.
  final MotionDefinition target;
}

/// Une pose a été analysée.
///
/// Fournit le compteur de répétitions (`completedReps` / `targetReps`), la
/// jauge `progress` (0 à 1), l'état de qualité/cadrage ([poseQuality], utile
/// pour afficher le pop-up « Tu es bien détecté ! »), la [pose] déjà orientée
/// pour afficher le squelette, et `debugState` pour calibrer dans le labo.
final class MotionChallengeProgress extends MotionChallengeEvent {
  const MotionChallengeProgress(
    super.target, {
    required this.step,
    required this.pose,
    this.poseQuality,
  });

  /// Avancement calculé par le détecteur.
  final MotionStep step;

  /// Pose détectée (points transformés dans le repère de l'aperçu + bruts).
  final PoseFrame pose;

  /// Qualité et stabilisation de la détection (proportions anatomiques et
  /// cadrage). Permet de guider le joueur puis d'afficher « Tu es bien détecté ! ».
  final PoseQualityStatus? poseQuality;

  int get completedReps => step.completedReps;
  int get targetReps => step.targetReps;
  double get progress => step.progress;
  bool get isWarmingUp => step.isWarmingUp;
  bool get isPoseReady => poseQuality?.isReady ?? !step.isWarmingUp;
  String get debugState => step.debugState;
}

/// Le mouvement demandé a été accompli. C'est le dernier événement du défi.
///
/// Expose [basePoints], [completedReps] et [elapsed] pour que la logique du
/// jeu attribue les points (et d'éventuels bonus de rapidité).
final class MotionCompleted extends MotionChallengeEvent {
  const MotionCompleted(super.target, {required this.completedReps, required this.elapsed});

  /// Nombre de répétitions validées.
  final int completedReps;

  /// Temps écoulé entre le démarrage du défi et sa validation.
  final Duration elapsed;

  /// Points de base définis sur [target] (le jeu peut les utiliser tels quels
  /// ou les pondérer selon [elapsed]).
  int get basePoints => target.basePoints;
}
