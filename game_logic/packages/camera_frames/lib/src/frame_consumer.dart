import 'camera_frame.dart';

/// Reçoit les images diffusées par le `FrameHub`.
///
/// Implémenté par chaque module de reconnaissance (objets, mouvements…).
abstract interface class FrameConsumer {
  /// Appelé pour chaque image, sur l'isolate principal.
  ///
  /// Doit rendre la main immédiatement : déléguez le travail, par exemple à
  /// `detectAsync(VisionImage.deferred(frame.toVisionImage), ...)` en mode
  /// `RunningMode.liveStream`, qui abandonne de lui-même les images reçues
  /// pendant qu'une analyse est en cours.
  void addFrame(CameraFrame frame);
}
