import '../models/mission.dart';

class DetectionMatch {
  const DetectionMatch({required this.detectedClass, required this.confidence});

  final String detectedClass;
  final double confidence;
}

/// Phase 1 uses [SimulatedDetector]; camera-based detection will implement this
/// same interface without touching any screen.
abstract interface class ObjectDetector {
  Future<DetectionMatch> detect(Mission mission);
}
