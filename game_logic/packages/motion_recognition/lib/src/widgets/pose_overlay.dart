import 'package:flutter/widgets.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';

import '../models/pose_frame.dart';

/// Superpose le squelette détecté par `PoseLandmarker` dans le `Stack` de
/// l'aperçu caméra (`AspectRatio(1 / controller.value.aspectRatio)` +
/// `Stack(fit: StackFit.expand)`).
///
/// Utilise directement [PoseFrame.landmarks], qui sont déjà convertis dans le
/// repère de l'aperçu `(u, v)`.
class PoseOverlay extends StatelessWidget {
  const PoseOverlay({
    required this.pose,
    this.boneColor = const Color(0xFF69F0AE),
    this.pointColor = const Color(0xFFFF5252),
    this.strokeWidth = 3.0,
    this.pointRadius = 4.0,
    this.minVisibility = 0.3,
    super.key,
  });

  /// Dernière pose détectée, ou `null` si aucune pose n'est disponible.
  final PoseFrame? pose;

  /// Couleur des 35 segments du squelette.
  final Color boneColor;

  /// Couleur des 33 articulations.
  final Color pointColor;

  final double strokeWidth;
  final double pointRadius;

  /// Seuil minimal de visibilité pour dessiner un point ou un os.
  final double minVisibility;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      painter: PosePainter(
        pose: pose,
        boneColor: boneColor,
        pointColor: pointColor,
        strokeWidth: strokeWidth,
        pointRadius: pointRadius,
        minVisibility: minVisibility,
      ),
    ),
  );
}

/// `CustomPainter` qui dessine les 35 connexions (`PoseLandmarksConnections.all`)
/// et les 33 points d'une [PoseFrame] dans le rectangle de l'aperçu.
class PosePainter extends CustomPainter {
  PosePainter({
    required this.pose,
    this.boneColor = const Color(0xFF69F0AE),
    this.pointColor = const Color(0xFFFF5252),
    this.strokeWidth = 3.0,
    this.pointRadius = 4.0,
    this.minVisibility = 0.3,
  });

  final PoseFrame? pose;
  final Color boneColor;
  final Color pointColor;
  final double strokeWidth;
  final double pointRadius;
  final double minVisibility;

  @override
  void paint(Canvas canvas, Size size) {
    final currentPose = pose;
    if (currentPose == null || !currentPose.hasPose) return;
    final landmarks = currentPose.landmarks;

    Offset toOffset(PosePoint point) => Offset(point.u * size.width, point.v * size.height);

    final bonePaint = Paint()
      ..color = boneColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final (a, b) in PoseLandmarksConnections.all) {
      final pointA = landmarks[a];
      final pointB = landmarks[b];
      if (!pointA.isVisible(minVisibility: minVisibility) ||
          !pointB.isVisible(minVisibility: minVisibility)) {
        continue;
      }
      canvas.drawLine(toOffset(pointA), toOffset(pointB), bonePaint);
    }

    final pointPaint = Paint()..color = pointColor;
    for (final point in landmarks) {
      if (!point.isVisible(minVisibility: minVisibility)) continue;
      canvas.drawCircle(toOffset(point), pointRadius, pointPaint);
    }
  }

  @override
  bool shouldRepaint(PosePainter oldDelegate) =>
      oldDelegate.pose != pose ||
      oldDelegate.boneColor != boneColor ||
      oldDelegate.pointColor != pointColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.pointRadius != pointRadius ||
      oldDelegate.minVisibility != minVisibility;
}
