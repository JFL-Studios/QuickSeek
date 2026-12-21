import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';

import '../catalog/catalog_object.dart';
import '../models/recognition_model.dart';
import '../models/recognition_result.dart';
import '../validation/presence_validator.dart';
import 'object_challenge_event.dart';

/// Un défi en cours : chercher [target] dans les images reçues.
///
/// À inscrire auprès du `FrameHub` pour recevoir les images, puis à écouter
/// via [events]. Créé par `ObjectRecognizer.startChallenge`.
///
/// Le défi se termine de lui-même quand l'objet est reconnu (après
/// [ObjectRecognized]) ou quand on appelle [stop] ; [events] est alors fermé
/// et les images suivantes sont ignorées.
class ObjectChallenge implements FrameConsumer {
  ObjectChallenge({
    required this.target,
    required RecognitionModel model,
    required StabilityRule rule,
  }) : _model = model,
       _validator = PresenceValidator(rule) {
    _modelSubscription = model.results.listen(_onResult, onError: _events.addError);
  }

  /// L'objet recherché, avec le seuil de confiance appliqué.
  final CatalogObject target;

  final RecognitionModel _model;
  final PresenceValidator _validator;
  late final StreamSubscription<RecognitionResult> _modelSubscription;

  // Un seul abonné, et les événements sont conservés tant qu'il n'écoute pas :
  // un ObjectRecognized ne peut pas être perdu.
  final StreamController<ObjectChallengeEvent> _events = StreamController();
  bool _isActive = true;

  /// Les événements du défi. Un seul abonné.
  Stream<ObjectChallengeEvent> get events => _events.stream;

  /// `false` une fois l'objet reconnu ou le défi arrêté.
  bool get isActive => _isActive;

  @override
  void addFrame(CameraFrame frame) {
    if (_isActive) _model.analyze(frame);
  }

  /// Arrête le défi sans reconnaissance. Sans effet s'il est déjà terminé.
  Future<void> stop() => _finish();

  void _onResult(RecognitionResult result) {
    if (!_isActive) return;

    final confidence = target.confidenceIn(result);
    final isConfirmed = _validator.record(isPresent: confidence >= target.minConfidence);

    _events.add(
      ObjectChallengeProgress(
        target,
        confidence: confidence,
        stability: _validator.stability,
        result: result,
      ),
    );
    if (isConfirmed) {
      _events.add(ObjectRecognized(target, confidence: confidence));
      unawaited(_finish());
    }
  }

  Future<void> _finish() async {
    if (!_isActive) return;
    _isActive = false;
    await _modelSubscription.cancel();
    // Pas de await : la fermeture ne se termine qu'une fois les événements lus,
    // ce qui n'arrive jamais si personne n'écoute.
    unawaited(_events.close());
  }
}
