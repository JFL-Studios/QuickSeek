import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  test('calcule un angle droit (90°) et un angle plat (180°)', () {
    const a = PosePoint(u: 0, v: 1);
    const vertex = PosePoint(u: 0, v: 0);
    const cRight = PosePoint(u: 1, v: 0);
    const cStraight = PosePoint(u: 0, v: -1);

    expect(PoseGeometry.angleDegrees(a, vertex, cRight), closeTo(90, 1e-6));
    expect(PoseGeometry.angleDegrees(a, vertex, cStraight), closeTo(180, 1e-6));
    expect(PoseGeometry.angleDegrees(vertex, vertex, cRight), isNull);
  });

  test('mesure la largeur des épaules et la hauteur du torse', () {
    final pose = buildPose();

    expect(PoseGeometry.shoulderWidth(pose), closeTo(0.20, 1e-6));
    expect(PoseGeometry.torsoHeight(pose), closeTo(0.25, 1e-6));
    expect(PoseGeometry.referenceScale(pose), closeTo(0.25, 1e-6));
  });

  test('referenceScale se replie sur la largeur des épaules si les hanches sont cachées', () {
    final pose = buildPose(
      overrides: const {
        PoseLandmarkIndex.leftHip: PosePoint(u: 0.44, v: 0.55, visibility: 0.1),
        PoseLandmarkIndex.rightHip: PosePoint(u: 0.56, v: 0.55, visibility: 0.1),
      },
    );

    expect(PoseGeometry.torsoHeight(pose), isNull);
    expect(PoseGeometry.referenceScale(pose), closeTo(0.20 * 1.4, 1e-6));
  });
}
