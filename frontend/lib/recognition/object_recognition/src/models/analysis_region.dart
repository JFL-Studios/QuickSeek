import 'package:mediapipe_vision/mediapipe_vision.dart';

/// Taille de la zone analysée par le classifieur ImageNet, en fraction du plus
/// petit côté de l'image.
///
/// Un classifieur décrit toute la zone qu'il reçoit : en ne lui donnant que le
/// centre de l'image, l'objet que le joueur présente la remplit davantage et le
/// décor (bureau, mur…) pèse moins. L'interface doit montrer ce carré au joueur.
const imageNetAnalysisRegionFraction = 0.7;

/// Un carré centré dont le côté vaut [fraction] × le plus petit côté de
/// l'image, en coordonnées normalisées.
///
/// Carré **en pixels** et centré : il reste exactement le même après une
/// rotation de 90, 180 ou 270°. La zone ne dépend donc pas de l'ordre dans
/// lequel MediaPipe applique la rotation et la zone d'intérêt.
VisionRegionOfInterest centeredSquareRegion({
  required int width,
  required int height,
  required double fraction,
}) {
  if (fraction <= 0 || fraction > 1) {
    throw ArgumentError.value(fraction, 'fraction', 'Doit être dans ]0, 1].');
  }
  final side = fraction * (width < height ? width : height);
  final horizontalMargin = (width - side) / 2 / width;
  final verticalMargin = (height - side) / 2 / height;
  return VisionRegionOfInterest(
    left: horizontalMargin,
    top: verticalMargin,
    right: 1 - horizontalMargin,
    bottom: 1 - verticalMargin,
  );
}
