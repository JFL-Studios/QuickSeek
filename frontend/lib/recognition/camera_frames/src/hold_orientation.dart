/// Comment le téléphone est tenu physiquement, d'après la gravité.
enum HoldOrientation { portrait, landscape }

/// Une mesure de l'accéléromètre, en m/s², dans le repère de l'appareil :
/// x vers la droite de l'écran, y vers le haut, z vers l'utilisateur.
typedef GravityReading = ({double x, double y, double z});

/// Déduit [HoldOrientation] des mesures de gravité.
///
/// Logique pure, sans capteur, pour être testée facilement :
/// - **Hystérésis** : pour changer d'état, l'inclinaison doit dépasser
///   nettement la diagonale. Un téléphone tenu vers 45° ne fait donc pas
///   clignoter l'état.
/// - **Téléphone à plat** (posé sur une table, écran vers le haut) : la gravité
///   ne dit rien de l'orientation, l'état précédent est conservé.
class HoldOrientationDetector {
  HoldOrientationDetector({HoldOrientation initial = HoldOrientation.portrait})
    : _current = initial;

  /// Rapport minimal entre les deux axes pour changer d'état (≈ 56° au lieu
  /// de 45°).
  static const switchRatio = 1.5;

  /// Gravité minimale dans le plan de l'écran pour en déduire une orientation
  /// (≈ 18° d'inclinaison par rapport à l'horizontale).
  static const minInPlaneGravity = 3.0;

  HoldOrientation _current;

  HoldOrientation get current => _current;

  /// Met à jour l'état avec une nouvelle mesure et le retourne.
  HoldOrientation update(GravityReading reading) {
    final horizontal = reading.x.abs();
    final vertical = reading.y.abs();
    if (horizontal < minInPlaneGravity && vertical < minInPlaneGravity) return _current;

    _current = switch (_current) {
      HoldOrientation.portrait when horizontal > vertical * switchRatio =>
        HoldOrientation.landscape,
      HoldOrientation.landscape when vertical > horizontal * switchRatio =>
        HoldOrientation.portrait,
      final unchanged => unchanged,
    };
    return _current;
  }
}
