import 'dart:typed_data';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

/// Constructeurs de poses et d'images de test (dans le repère aperçu :
/// `v = 0` en haut, `v = 1` en bas).

/// Une image BGRA 2x2 valide, pour tester `FrameHub().publish(frame)`.
CameraFrame testCameraFrame({
  int timestampMs = 0,
  int rotationDegrees = 0,
  bool isMirrored = false,
}) => CameraFrame(
  bytes: Uint8List(16),
  width: 2,
  height: 2,
  bytesPerRow: 8,
  format: FramePixelFormat.bgra8888,
  rotationDegrees: rotationDegrees,
  isMirrored: isMirrored,
  timestampMs: timestampMs,
);

/// Construit une [PoseFrame] debout par défaut (33 points visibles), avec
/// possibilité de déplacer certains points par indice.
PoseFrame buildPose({
  Map<int, PosePoint> overrides = const {},
  int timestampMs = 0,
  double defaultVisibility = 0.95,
}) {
  final points = List<PosePoint>.filled(
    33,
    PosePoint(u: 0.5, v: 0.5, visibility: defaultVisibility),
  );

  // Silhouette debout centrée, épaules à v=0.30, hanches à v=0.55 (torse=0.25).
  final base = <int, PosePoint>{
    PoseLandmarkIndex.nose: PosePoint(u: 0.50, v: 0.20, visibility: defaultVisibility),
    PoseLandmarkIndex.leftShoulder: PosePoint(u: 0.40, v: 0.30, visibility: defaultVisibility),
    PoseLandmarkIndex.rightShoulder: PosePoint(u: 0.60, v: 0.30, visibility: defaultVisibility),
    PoseLandmarkIndex.leftElbow: PosePoint(u: 0.38, v: 0.42, visibility: defaultVisibility),
    PoseLandmarkIndex.rightElbow: PosePoint(u: 0.62, v: 0.42, visibility: defaultVisibility),
    PoseLandmarkIndex.leftWrist: PosePoint(u: 0.38, v: 0.52, visibility: defaultVisibility),
    PoseLandmarkIndex.rightWrist: PosePoint(u: 0.62, v: 0.52, visibility: defaultVisibility),
    PoseLandmarkIndex.leftHip: PosePoint(u: 0.44, v: 0.55, visibility: defaultVisibility),
    PoseLandmarkIndex.rightHip: PosePoint(u: 0.56, v: 0.55, visibility: defaultVisibility),
    PoseLandmarkIndex.leftKnee: PosePoint(u: 0.44, v: 0.72, visibility: defaultVisibility),
    PoseLandmarkIndex.rightKnee: PosePoint(u: 0.56, v: 0.72, visibility: defaultVisibility),
    PoseLandmarkIndex.leftAnkle: PosePoint(u: 0.44, v: 0.90, visibility: defaultVisibility),
    PoseLandmarkIndex.rightAnkle: PosePoint(u: 0.56, v: 0.90, visibility: defaultVisibility),
  };

  for (final entry in base.entries) {
    points[entry.key] = entry.value;
  }
  for (final entry in overrides.entries) {
    points[entry.key] = entry.value;
  }

  return PoseFrame(landmarks: points, timestampMs: timestampMs);
}

/// Construit une liste de 33 [NormalizedLandmark] à partir d'une [PoseFrame].
List<NormalizedLandmark> normalizedLandmarksFrom(PoseFrame pose) => [
  for (final p in pose.landmarks)
    NormalizedLandmark(x: p.u, y: p.v, z: p.z, visibility: p.visibility, presence: p.presence),
];

/// Pose « jumping jack fermé » (bras le long du corps, pieds rapprochés).
PoseFrame jumpingJackClosedPose({int timestampMs = 0}) => buildPose(
  timestampMs: timestampMs,
  overrides: const {
    PoseLandmarkIndex.leftWrist: PosePoint(u: 0.38, v: 0.52, visibility: 0.95),
    PoseLandmarkIndex.rightWrist: PosePoint(u: 0.62, v: 0.52, visibility: 0.95),
    PoseLandmarkIndex.leftAnkle: PosePoint(u: 0.45, v: 0.90, visibility: 0.95),
    PoseLandmarkIndex.rightAnkle: PosePoint(u: 0.55, v: 0.90, visibility: 0.95),
  },
);

/// Pose « jumping jack ouvert » (bras au-dessus des épaules, pieds écartés).
PoseFrame jumpingJackOpenPose({int timestampMs = 0}) => buildPose(
  timestampMs: timestampMs,
  overrides: const {
    PoseLandmarkIndex.leftWrist: PosePoint(u: 0.32, v: 0.12, visibility: 0.95),
    PoseLandmarkIndex.rightWrist: PosePoint(u: 0.68, v: 0.12, visibility: 0.95),
    PoseLandmarkIndex.leftAnkle: PosePoint(u: 0.30, v: 0.90, visibility: 0.95),
    PoseLandmarkIndex.rightAnkle: PosePoint(u: 0.70, v: 0.90, visibility: 0.95),
  },
);

/// Pose décalée verticalement de [verticalShift] (négatif = vers le haut).
PoseFrame shiftedBodyPose({required double verticalShift, int timestampMs = 0}) => buildPose(
  timestampMs: timestampMs,
  overrides: {
    PoseLandmarkIndex.leftShoulder: PosePoint(u: 0.40, v: 0.30 + verticalShift, visibility: 0.95),
    PoseLandmarkIndex.rightShoulder: PosePoint(u: 0.60, v: 0.30 + verticalShift, visibility: 0.95),
    PoseLandmarkIndex.leftHip: PosePoint(u: 0.44, v: 0.55 + verticalShift, visibility: 0.95),
    PoseLandmarkIndex.rightHip: PosePoint(u: 0.56, v: 0.55 + verticalShift, visibility: 0.95),
  },
);

/// Pose de push-up de profil : coude tendu (`170°` environ) ou fléchi (`85°` environ).
PoseFrame pushUpPose({required bool isDown, int timestampMs = 0}) => buildPose(
  timestampMs: timestampMs,
  overrides: isDown
      ? const {
          // Épaule → coude → poignet formant ~90° (mains sous les épaules).
          PoseLandmarkIndex.leftShoulder: PosePoint(u: 0.40, v: 0.55, visibility: 0.95),
          PoseLandmarkIndex.leftElbow: PosePoint(u: 0.30, v: 0.65, visibility: 0.95),
          PoseLandmarkIndex.leftWrist: PosePoint(u: 0.40, v: 0.75, visibility: 0.95),
          PoseLandmarkIndex.rightShoulder: PosePoint(u: 0.42, v: 0.55, visibility: 0.20),
          PoseLandmarkIndex.rightElbow: PosePoint(u: 0.32, v: 0.65, visibility: 0.20),
          PoseLandmarkIndex.rightWrist: PosePoint(u: 0.42, v: 0.75, visibility: 0.20),
        }
      : const {
          // Bras quasi tendu (~175°), main sous l'épaule.
          PoseLandmarkIndex.leftShoulder: PosePoint(u: 0.40, v: 0.40, visibility: 0.95),
          PoseLandmarkIndex.leftElbow: PosePoint(u: 0.39, v: 0.58, visibility: 0.95),
          PoseLandmarkIndex.leftWrist: PosePoint(u: 0.40, v: 0.75, visibility: 0.95),
          PoseLandmarkIndex.rightShoulder: PosePoint(u: 0.42, v: 0.40, visibility: 0.20),
          PoseLandmarkIndex.rightElbow: PosePoint(u: 0.41, v: 0.58, visibility: 0.20),
          PoseLandmarkIndex.rightWrist: PosePoint(u: 0.42, v: 0.75, visibility: 0.20),
        },
);

/// Pose du geste « 6-7 » : [leftUp] = true met le poignet gauche plus haut.
PoseFrame sixSevenPose({required bool leftUp, int timestampMs = 0}) => buildPose(
  timestampMs: timestampMs,
  overrides: leftUp
      ? const {
          PoseLandmarkIndex.leftWrist: PosePoint(u: 0.38, v: 0.38, visibility: 0.95),
          PoseLandmarkIndex.rightWrist: PosePoint(u: 0.62, v: 0.52, visibility: 0.95),
        }
      : const {
          PoseLandmarkIndex.leftWrist: PosePoint(u: 0.38, v: 0.52, visibility: 0.95),
          PoseLandmarkIndex.rightWrist: PosePoint(u: 0.62, v: 0.38, visibility: 0.95),
        },
);
