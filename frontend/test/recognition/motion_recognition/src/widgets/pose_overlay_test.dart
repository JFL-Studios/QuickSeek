import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  testWidgets('dessine sans erreur avec une pose nulle, vide ou complète (33 points)', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 200, height: 300, child: PoseOverlay(pose: null)),
      ),
    );
    expect(find.byType(PoseOverlay), findsOneWidget);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 300,
          child: PoseOverlay(pose: PoseFrame(landmarks: const [])),
        ),
      ),
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 200, height: 300, child: PoseOverlay(pose: buildPose())),
      ),
    );
    expect(find.byType(CustomPaint), findsOneWidget);
  });
}
