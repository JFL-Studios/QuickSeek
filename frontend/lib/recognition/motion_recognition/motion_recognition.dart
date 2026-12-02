/// Reconnaissance de mouvements (Pose Landmarker) pour les défis QuickSeek.
///
/// ```dart
/// final recognizer = await MotionRecognizer.create();
/// final challenge = await recognizer.startChallenge(DefaultMotionIds.jumpingJacks);
/// camera.hub.addConsumer(challenge);
/// challenge.events.listen((event) {
///   if (event is MotionCompleted) { /* défi réussi : attribuer les points */ }
/// });
/// ```
///
/// Voir le README du dépôt pour l'intégration complète.
library;

export 'src/catalog/motion_catalog.dart';
export 'src/catalog/motion_definition.dart';
export 'src/challenge/motion_challenge.dart';
export 'src/challenge/motion_challenge_event.dart';
export 'src/detectors/jumping_jacks_detector.dart';
export 'src/detectors/jumps_detector.dart';
export 'src/detectors/motion_detector.dart';
export 'src/detectors/pose_geometry.dart';
export 'src/detectors/pose_quality.dart';
export 'src/detectors/push_ups_detector.dart';
export 'src/detectors/six_seven_detector.dart';
export 'src/models/mediapipe_pose_model.dart';
export 'src/models/pose_analysis_timer.dart';
export 'src/models/pose_frame.dart';
export 'src/models/pose_model.dart';
export 'src/models/pose_transform.dart';
export 'src/motion_recognizer.dart';
export 'src/widgets/pose_overlay.dart';
