/// Caméra partagée entre les modules de reconnaissance (objets, mouvements).
///
/// - [RecognitionCamera] : ouvre, change et libère la caméra.
/// - [FrameHub] : diffuse chaque image aux modules inscrits.
/// - [FrameConsumer] : interface implémentée par chaque module.
/// - [CameraFrame] : l'image reçue par les modules.
///
/// Voir le README pour l'intégration complète.
library;

// Types du plugin camera utiles à l'intégration, pour ne pas avoir à
// l'importer séparément.
export 'package:camera/camera.dart'
    show CameraController, CameraException, CameraLensDirection, CameraPreview, ResolutionPreset;

export 'src/camera_frame.dart';
export 'src/frame_consumer.dart';
export 'src/frame_hub.dart';
export 'src/recognition_camera.dart';
