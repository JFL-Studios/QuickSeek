import '../models/mission.dart';
import 'object_detector.dart';

/// Phase 1 detector: immediately returns the expected modelClass with 1.0 confidence.
class SimulatedDetector implements ObjectDetector {
  const SimulatedDetector();

  @override
  Future<DetectionMatch> detect(Mission mission) async =>
      DetectionMatch(detectedClass: mission.modelClass, confidence: 1.0);
}
