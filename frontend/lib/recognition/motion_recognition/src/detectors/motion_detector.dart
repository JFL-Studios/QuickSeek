import '../models/pose_frame.dart';

/// Avancement d'un détecteur de mouvement après l'analyse d'une [PoseFrame].
final class MotionStep {
  const MotionStep({
    required this.completedReps,
    required this.targetReps,
    required this.isCompleted,
    this.isWarmingUp = false,
    this.debugState = '',
  });

  /// Nombre de répétitions validées jusqu'ici.
  final int completedReps;

  /// Nombre de répétitions demandées pour réussir le défi.
  final int targetReps;

  /// `true` dès que le mouvement demandé est accompli.
  final bool isCompleted;

  /// `true` pendant le délai de préparation initial (aucune répétition n'est
  /// comptée pour éviter les points gratuits pendant la mise en place).
  final bool isWarmingUp;

  /// État interne lisible (phase, angle, écart…) pour calibrer dans le labo.
  final String debugState;

  /// Avancement entre `0` et `1` pour alimenter une jauge d'interface.
  double get progress {
    if (targetReps <= 0) return isCompleted ? 1.0 : 0.0;
    return (completedReps / targetReps).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      other is MotionStep &&
      other.completedReps == completedReps &&
      other.targetReps == targetReps &&
      other.isCompleted == isCompleted &&
      other.isWarmingUp == isWarmingUp &&
      other.debugState == debugState;

  @override
  int get hashCode => Object.hash(completedReps, targetReps, isCompleted, isWarmingUp, debugState);

  @override
  String toString() =>
      'MotionStep($completedReps/$targetReps, completed=$isCompleted, '
      'warmingUp=$isWarmingUp, $debugState)';
}

/// Règle / détecteur d'un mouvement, en logique pure (sans caméra ni MediaPipe).
///
/// Pour ajouter un nouveau mouvement au jeu :
/// 1. Implémentez [MotionDetector] en travaillant sur les coordonnées orientées
///    « tête en haut » de [PoseFrame.landmarks].
/// 2. Déclarez une `MotionDefinition` dans le `MotionCatalog`.
abstract interface class MotionDetector {
  /// Nombre de répétitions nécessaires pour valider le défi.
  int get targetReps;

  /// Analyse la pose suivante et retourne l'avancement courant.
  MotionStep update(PoseFrame pose);

  /// Réinitialise le compteur et la machine à états du détecteur.
  void reset();
}
