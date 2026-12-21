import 'dart:math' as math;

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';

/// Mesures de gravité de référence (m/s²), dans le repère de l'appareil.
const _g = 9.81;

/// Téléphone tenu droit, en portrait.
const GravityReading upright = (x: 0, y: _g, z: 0);

/// Téléphone tourné à l'horizontale.
const GravityReading sideways = (x: _g, y: 0, z: 0);

/// Téléphone tourné à l'horizontale de l'autre côté.
const GravityReading sidewaysOtherSide = (x: -_g, y: 0, z: 0);

/// Téléphone posé à plat, écran vers le haut.
const GravityReading flat = (x: 0.2, y: 0.3, z: _g);

/// Téléphone incliné de [degrees] depuis la position portrait (0 = droit,
/// 90 = paysage).
GravityReading tiltedAt(double degrees) {
  final radians = degrees * math.pi / 180;
  return (x: _g * math.sin(radians), y: _g * math.cos(radians), z: 0);
}
