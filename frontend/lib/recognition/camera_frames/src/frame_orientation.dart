import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

/// Rotation horaire (en degrés) à appliquer à une image du flux caméra pour
/// la remettre à l'endroit.
///
/// - **iOS** : `camera_avfoundation` oriente déjà la connexion vidéo selon
///   l'orientation de l'appareil, les images arrivent donc droites → 0.
/// - **Android** : CameraX livre les images dans l'orientation du capteur ; on
///   compense avec l'orientation du capteur et celle de l'appareil. Le plugin
///   fournit l'orientation *de l'interface* : si l'app est verrouillée en
///   portrait et que le téléphone est tourné, les images arrivent couchées.
///
/// À valider sur appareil physique pour chaque plateforme.
int frameRotationDegrees({
  required TargetPlatform platform,
  required int sensorOrientation,
  required CameraLensDirection lensDirection,
  required DeviceOrientation deviceOrientation,
}) {
  if (platform != TargetPlatform.android) return 0;

  final device = _deviceOrientationDegrees[deviceOrientation]!;
  final rotation = lensDirection == CameraLensDirection.front
      ? sensorOrientation + device
      : sensorOrientation - device;
  return (rotation % 360 + 360) % 360;
}

/// `true` si les images du flux sont déjà inversées gauche-droite.
///
/// Sur iOS, `camera_avfoundation` active `isVideoMirrored` pour la caméra avant.
/// Sur Android, les images restent celles du capteur (non inversées).
bool frameIsMirrored({
  required TargetPlatform platform,
  required CameraLensDirection lensDirection,
}) => platform == TargetPlatform.iOS && lensDirection == CameraLensDirection.front;

const _deviceOrientationDegrees = {
  DeviceOrientation.portraitUp: 0,
  DeviceOrientation.landscapeLeft: 90,
  DeviceOrientation.portraitDown: 180,
  DeviceOrientation.landscapeRight: 270,
};
