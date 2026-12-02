import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'labs/motion_recognition_lab/lab_page.dart';

/// Laboratoire de test et de calibration de la reconnaissance de mouvements.
///
/// Outil de développement : permet de valider Pose Landmarker, la calibration
/// d'orientation/miroir et les défis sportifs sur un vrai téléphone. Lancer avec :
/// `flutter run -t lib/main_motion_lab.dart`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MotionRecognitionLabApp());
}

class MotionRecognitionLabApp extends StatelessWidget {
  const MotionRecognitionLabApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Labo mouvements',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.dark),
    home: const LabPage(),
  );
}
