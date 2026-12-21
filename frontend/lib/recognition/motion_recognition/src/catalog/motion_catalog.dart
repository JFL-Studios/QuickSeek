import '../detectors/jumping_jacks_detector.dart';
import '../detectors/jumps_detector.dart';
import '../detectors/pose_quality.dart';
import '../detectors/push_ups_detector.dart';
import '../detectors/six_seven_detector.dart';
import 'motion_definition.dart';

/// Identifiants des mouvements inclus dans le catalogue par défaut.
abstract final class DefaultMotionIds {
  static const String jumpingJacks = 'jumping_jacks';
  static const String jumps = 'jumps';
  static const String pushUps = 'push_ups';
  static const String sixSeven = 'six_seven';
}

/// Catalogue des mouvements disponibles pour les défis QuickSeek.
///
/// Le jeu peut tirer un défi au hasard dans [motions] et ajouter de nouveaux
/// mouvements simplement en construisant un [MotionCatalog] enrichi avec de
/// nouvelles [MotionDefinition].
final class MotionCatalog {
  MotionCatalog(Iterable<MotionDefinition> motions) : motions = List.unmodifiable(motions) {
    final map = <String, MotionDefinition>{};
    for (final motion in this.motions) {
      if (map.containsKey(motion.id)) {
        throw ArgumentError('Identifiant de mouvement en double : "${motion.id}".');
      }
      map[motion.id] = motion;
    }
    _byId = Map.unmodifiable(map);
  }

  /// Catalogue par défaut avec les 4 mouvements sportifs et gestuels :
  /// jumping jacks, sauts, push-ups et geste « 6-7 ».
  factory MotionCatalog.defaults() => MotionCatalog([
    MotionDefinition(
      id: DefaultMotionIds.jumpingJacks,
      displayName: 'Jumping jacks',
      defaultReps: 5,
      basePoints: 100,
      framing: PoseFraming.fullBody,
      instruction: 'Reculez pour être visible en entier, bras et jambes ouverts puis fermés.',
      detectorFactory: (reps) => JumpingJacksDetector(targetReps: reps),
    ),
    MotionDefinition(
      id: DefaultMotionIds.jumps,
      displayName: 'Sauts',
      defaultReps: 5,
      basePoints: 100,
      framing: PoseFraming.fullBody,
      instruction: 'Restez immobile un instant pour la calibration, puis sautez sur place.',
      detectorFactory: (reps) => JumpsDetector(targetReps: reps),
    ),
    MotionDefinition(
      id: DefaultMotionIds.pushUps,
      displayName: 'Push-ups',
      defaultReps: 5,
      basePoints: 150,
      framing: PoseFraming.any,
      instruction: 'Placez-vous de profil ou 3/4, bras tendus puis pliez les coudes.',
      detectorFactory: (reps) => PushUpsDetector(targetReps: reps),
    ),
    MotionDefinition(
      id: DefaultMotionIds.sixSeven,
      displayName: 'Mouvement 6-7',
      defaultReps: 6,
      basePoints: 80,
      framing: PoseFraming.upperBody,
      instruction: 'Alternez rapidement les mains gauche et droite vers le haut et le bas.',
      detectorFactory: (reps) => SixSevenDetector(targetReps: reps),
    ),
  ]);

  /// Liste ordonnée des mouvements du catalogue.
  final List<MotionDefinition> motions;

  late final Map<String, MotionDefinition> _byId;

  /// Retourne un nouveau catalogue combinant celui-ci avec [extra].
  MotionCatalog withAdded(Iterable<MotionDefinition> extra) =>
      MotionCatalog([...motions, ...extra]);

  /// Retourne la définition correspondant à [id], ou lève une [ArgumentError].
  MotionDefinition byId(String id) {
    final found = _byId[id];
    if (found == null) throw ArgumentError('Mouvement inconnu dans le catalogue : "$id".');
    return found;
  }
}
