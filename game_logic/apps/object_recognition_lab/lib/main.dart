import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'lab_controller.dart';
import 'lab_page.dart';

/// Laboratoire de test de la reconnaissance d'objets.
///
/// Outil de développement : il sert à vérifier les modèles sur un vrai
/// téléphone et à calibrer le catalogue. Ce n'est pas l'application du jeu.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait uniquement : l'interface du labo n'est pas pensée pour le paysage.
  // La caméra est verrouillée sur la même orientation (voir LabController).
  await SystemChrome.setPreferredOrientations([LabController.orientation]);
  runApp(const ObjectRecognitionLabApp());
}

class ObjectRecognitionLabApp extends StatelessWidget {
  const ObjectRecognitionLabApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Labo objets',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
    home: const LabPage(),
  );
}
