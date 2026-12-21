import 'package:quickseek/recognition/camera_frames/camera_frames.dart';

import 'recognition_result.dart';

/// Un modèle de reconnaissance, quel qu'il soit (stratégie interchangeable).
///
/// Le reste du module ne connaît que cette interface : ajouter un modèle
/// consiste à l'implémenter puis à l'enregistrer auprès de `ObjectRecognizer`
/// sous un identifiant, utilisé ensuite dans le catalogue.
abstract interface class RecognitionModel {
  /// Soumet une image. Rend la main immédiatement ; si le modèle est occupé,
  /// l'image peut être abandonnée. Le résultat arrive sur [results].
  void analyze(CameraFrame frame);

  /// Un résultat par image effectivement analysée. Flux diffusé : on peut
  /// l'écouter et s'en désabonner plusieurs fois au fil des défis.
  Stream<RecognitionResult> get results;

  /// Libère le modèle. Il n'est plus utilisable ensuite.
  Future<void> dispose();
}

/// Crée et initialise un [RecognitionModel].
typedef RecognitionModelFactory = Future<RecognitionModel> Function();
