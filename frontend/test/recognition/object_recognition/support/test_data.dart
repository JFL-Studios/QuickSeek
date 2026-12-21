import 'dart:typed_data';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

/// Une image BGRA 2x2 valide ; son contenu n'a pas d'importance pour les
/// tests qui utilisent un modèle simulé.
CameraFrame testFrame({int timestampMs = 0, int rotationDegrees = 0}) => CameraFrame(
  bytes: Uint8List(16),
  width: 2,
  height: 2,
  bytesPerRow: 8,
  format: FramePixelFormat.bgra8888,
  rotationDegrees: rotationDegrees,
  isMirrored: false,
  timestampMs: timestampMs,
);

/// Un objet de catalogue avec des valeurs par défaut raisonnables.
CatalogObject catalogObject({
  String id = 'fork',
  String modelId = 'coco',
  List<String> labels = const ['fork'],
  double minConfidence = 0.5,
  bool isEnabled = false,
}) => CatalogObject(
  id: id,
  displayName: id,
  modelId: modelId,
  labels: labels,
  minConfidence: minConfidence,
  isEnabled: isEnabled,
);

/// Catalogue minimal : une fourchette (COCO) et des lunettes (ImageNet).
ObjectCatalog testCatalog() => ObjectCatalog([
  catalogObject(id: 'fork', modelId: 'coco', labels: ['fork']),
  catalogObject(id: 'sunglasses', modelId: 'imagenet', labels: ['sunglasses', 'sunglass']),
]);
