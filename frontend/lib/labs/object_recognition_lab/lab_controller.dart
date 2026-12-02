import 'dart:async';

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import 'lab_metrics.dart';

/// L'état du labo et les actions possibles, indépendamment de l'affichage.
///
/// Branche la caméra partagée (`camera_frames`) sur le module de
/// reconnaissance (`object_recognition`) exactement comme le fera
/// l'application du jeu, et expose ce qu'il faut pour déboguer.
class LabController extends ChangeNotifier {
  LabController._(this.camera, this.recognizer, this._target);

  /// Orientation de l'interface du labo, imposée aussi à la caméra pour que
  /// l'aperçu et les images analysées restent cohérents.
  static const orientation = DeviceOrientation.portraitUp;

  /// Ouvre la caméra arrière, charge le catalogue et démarre la recherche du
  /// premier objet.
  static Future<LabController> create() async {
    final camera = RecognitionCamera(lockedOrientation: orientation);
    final recognizer = await ObjectRecognizer.create();
    final controller = LabController._(camera, recognizer, recognizer.catalog.objects.first);
    await camera.open(CameraLensDirection.back);
    await controller.restart();
    return controller;
  }

  final RecognitionCamera camera;
  final ObjectRecognizer recognizer;
  final LabMetrics metrics = LabMetrics();

  CatalogObject _target;
  double? _minConfidenceOverride;
  StabilityRule _rule = const StabilityRule();

  ObjectChallenge? _challenge;
  StreamSubscription<ObjectChallengeEvent>? _eventsSubscription;
  final Stopwatch _sinceStart = Stopwatch();

  ObjectChallengeProgress? _lastProgress;
  double _peakConfidence = 0;
  ObjectRecognized? _recognized;
  Duration? _timeToRecognize;
  Object? _error;
  bool _isStarting = false;

  // --- État lu par l'interface ---

  List<CatalogObject> get catalog => recognizer.catalog.objects;
  CatalogObject get target => _target;
  double get minConfidence => _minConfidenceOverride ?? _target.minConfidence;
  bool get isThresholdModified => _minConfidenceOverride != null;
  StabilityRule get rule => _rule;
  ObjectChallengeProgress? get lastProgress => _lastProgress;

  /// Plus haute confiance accordée à l'objet cherché depuis le dernier
  /// (re)démarrage : la valeur à noter pendant la calibration.
  double get peakConfidence => _peakConfidence;
  ObjectRecognized? get recognized => _recognized;
  Duration? get timeToRecognize => _timeToRecognize;
  Object? get error => _error;
  bool get isStarting => _isStarting;

  // --- Actions ---

  /// Cherche un autre objet, avec le seuil du catalogue.
  Future<void> selectTarget(CatalogObject object) {
    _target = object;
    _minConfidenceOverride = null;
    return restart();
  }

  /// Change le seuil de l'objet courant pour ce défi (le catalogue est inchangé).
  Future<void> setMinConfidence(double value) {
    _minConfidenceOverride = value;
    return restart();
  }

  Future<void> setRule(StabilityRule rule) {
    _rule = rule;
    return restart();
  }

  Future<void> switchLens() async {
    final next = camera.lensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    await _guard(() => camera.open(next));
  }

  /// (Re)démarre la recherche de l'objet courant avec les réglages courants.
  Future<void> restart() => _guard(() async {
    _isStarting = true;
    _resetResults();
    notifyListeners();

    await _detachChallenge();
    final challenge = await recognizer.startChallenge(
      _target.id,
      minConfidence: _minConfidenceOverride,
      rule: _rule,
    );
    _challenge = challenge;
    _eventsSubscription = challenge.events.listen(_onEvent, onError: _onError);
    camera.hub.addConsumer(challenge);
    _sinceStart
      ..reset()
      ..start();
    _isStarting = false;
  });

  /// À appeler quand l'application passe en arrière-plan / revient.
  Future<void> pause() => camera.pause();
  Future<void> resume() => camera.resume();

  @override
  Future<void> dispose() async {
    await _detachChallenge();
    await recognizer.dispose();
    await camera.dispose();
    super.dispose();
  }

  // --- Interne ---

  void _onEvent(ObjectChallengeEvent event) {
    switch (event) {
      case ObjectChallengeProgress():
        _lastProgress = event;
        if (event.confidence > _peakConfidence) _peakConfidence = event.confidence;
        metrics.addResult(event.result.analysisTime);
      case ObjectRecognized():
        _recognized = event;
        _timeToRecognize = _sinceStart.elapsed;
        _sinceStart.stop();
    }
    notifyListeners();
  }

  void _onError(Object error) {
    _error = error;
    notifyListeners();
  }

  Future<void> _detachChallenge() async {
    final challenge = _challenge;
    _challenge = null;
    if (challenge != null) camera.hub.removeConsumer(challenge);
    await _eventsSubscription?.cancel();
    _eventsSubscription = null;
    await challenge?.stop();
  }

  void _resetResults() {
    _lastProgress = null;
    _peakConfidence = 0;
    _recognized = null;
    _timeToRecognize = null;
    _error = null;
    metrics.reset();
  }

  /// Exécute [action] en affichant son erreur éventuelle au lieu de planter.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      _isStarting = false;
      _onError(error);
    }
    notifyListeners();
  }
}
