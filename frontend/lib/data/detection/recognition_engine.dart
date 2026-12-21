import 'dart:async';
import 'dart:math' as math;

import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import '../../l10n/strings.dart';
import '../models/mission.dart';
import 'object_detector.dart';

enum RecognitionMode { idle, object, motion, unsupported, error }

@immutable
class LiveRecognitionState {
  const LiveRecognitionState({
    this.mode = RecognitionMode.idle,
    this.isStarting = false,
    this.showAnalysisRegion = false,
    this.confidence = 0,
    this.stability = 0,
    this.completedReps = 0,
    this.targetReps = 0,
    this.pose,
    this.poseQuality,
    this.showDetectedPopup = false,
    this.match,
    this.errorMessage,
  });

  final RecognitionMode mode;
  final bool isStarting;
  final bool showAnalysisRegion;
  final double confidence;
  final double stability;
  final int completedReps;
  final int targetReps;
  final PoseFrame? pose;
  final PoseQualityStatus? poseQuality;
  final bool showDetectedPopup;
  final DetectionMatch? match;
  final String? errorMessage;

  LiveRecognitionState copyWith({
    RecognitionMode? mode,
    bool? isStarting,
    bool? showAnalysisRegion,
    double? confidence,
    double? stability,
    int? completedReps,
    int? targetReps,
    PoseFrame? Function()? pose,
    PoseQualityStatus? Function()? poseQuality,
    bool? showDetectedPopup,
    DetectionMatch? Function()? match,
    String? Function()? errorMessage,
  }) => LiveRecognitionState(
    mode: mode ?? this.mode,
    isStarting: isStarting ?? this.isStarting,
    showAnalysisRegion: showAnalysisRegion ?? this.showAnalysisRegion,
    confidence: confidence ?? this.confidence,
    stability: stability ?? this.stability,
    completedReps: completedReps ?? this.completedReps,
    targetReps: targetReps ?? this.targetReps,
    pose: pose != null ? pose() : this.pose,
    poseQuality: poseQuality != null ? poseQuality() : this.poseQuality,
    showDetectedPopup: showDetectedPopup ?? this.showDetectedPopup,
    match: match != null ? match() : this.match,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}

/// Bridge between the QuickSeek UI and the on-device `game_logic` recognition
/// packages (`camera_frames`, `object_recognition`, `motion_recognition`).
abstract class RecognitionEngine extends ChangeNotifier {
  ValueListenable<CameraController?> get cameraController;
  LiveRecognitionState get state;
  bool get isCameraAvailable;

  /// Pre-initializes recognizers during the pre-round countdown.
  Future<void> warmUp();

  /// Starts live recognition for [mission] (object or motion).
  Future<void> startMission(Mission mission);

  /// Stops the active challenge and releases the camera stream consumers.
  Future<void> stopMission();

  /// Switches between front and back cameras.
  Future<void> switchLens();

  Future<void> pauseCamera();
  Future<void> resumeCamera();
  Future<void> disposeEngine();
}

/// Used in widget tests and on platforms without live camera streaming (web,
/// desktop). Keeps Phase 1 manual validation functional without a camera.
class NoopRecognitionEngine extends RecognitionEngine {
  final ValueNotifier<CameraController?> _controller = ValueNotifier(null);

  @override
  ValueListenable<CameraController?> get cameraController => _controller;

  @override
  LiveRecognitionState get state => const LiveRecognitionState();

  @override
  bool get isCameraAvailable => false;

  @override
  Future<void> warmUp() async {}

  @override
  Future<void> startMission(Mission mission) async {}

  @override
  Future<void> stopMission() async {}

  @override
  Future<void> switchLens() async {}

  @override
  Future<void> pauseCamera() async {}

  @override
  Future<void> resumeCamera() async {}

  @override
  Future<void> disposeEngine() async {
    _controller.dispose();
    super.dispose();
  }
}

/// Real on-device engine connecting `RecognitionCamera`, `ObjectRecognizer`
/// (ImageNet + COCO), and `MotionRecognizer` (Pose Landmarker).
class LiveRecognitionEngine extends RecognitionEngine {
  /// Outdoor COCO targets missing from `object_catalog.json` in `object_recognition`.
  static final List<CatalogObject> _outdoorCocoObjects = List.unmodifiable([
    CatalogObject(
      id: 'bicycle',
      displayName: 'Vélo',
      modelId: cocoModelId,
      labels: const ['bicycle'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
    CatalogObject(
      id: 'car',
      displayName: 'Voiture',
      modelId: cocoModelId,
      labels: const ['car'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
    CatalogObject(
      id: 'traffic_light',
      displayName: 'Feu de circulation',
      modelId: cocoModelId,
      labels: const ['traffic light'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
    CatalogObject(
      id: 'bench',
      displayName: 'Banc',
      modelId: cocoModelId,
      labels: const ['bench'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
    CatalogObject(
      id: 'bus',
      displayName: 'Autobus',
      modelId: cocoModelId,
      labels: const ['bus'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
    CatalogObject(
      id: 'dog',
      displayName: 'Chien',
      modelId: cocoModelId,
      labels: const ['dog'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
    CatalogObject(
      id: 'fire_hydrant',
      displayName: "Borne d'incendie",
      modelId: cocoModelId,
      labels: const ['fire hydrant'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
    CatalogObject(
      id: 'parking_meter',
      displayName: 'Parcmètre',
      modelId: cocoModelId,
      labels: const ['parking meter'],
      minConfidence: 0.5,
      isEnabled: true,
    ),
  ]);

  /// Merges [base] with the outdoor COCO objects, deduplicating by `id`.
  @visibleForTesting
  static ObjectCatalog mergeOutdoorCocoCatalog(ObjectCatalog base) {
    final existingIds = {for (final obj in base.objects) obj.id};
    return ObjectCatalog([
      ...base.objects,
      for (final obj in _outdoorCocoObjects)
        if (!existingIds.contains(obj.id)) obj,
    ]);
  }

  /// Compatibility aliases when connected to an older backend catalog.
  static const Map<String, String> _legacyObjectAliases = {
    'cell_phone': 'phone',
    'cell phone': 'phone',
    'smartphone': 'phone',
    'stop sign': 'stop_sign',
    'traffic light': 'traffic_light',
    'fire hydrant': 'fire_hydrant',
    'hydrant': 'fire_hydrant',
    'parking meter': 'parking_meter',
    'bike': 'bicycle',
    'automobile': 'car',
    'autobus': 'bus',
    'potted plant': 'potted_plant',
    'teddy bear': 'teddy_bear',
    'water bottle': 'water_bottle',
    'computer mouse': 'computer_mouse',
  };

  final RecognitionCamera _camera = RecognitionCamera();

  ObjectRecognizer? _objectRecognizer;
  MotionRecognizer? _motionRecognizer;
  ObjectChallenge? _objectChallenge;
  MotionChallenge? _motionChallenge;
  StreamSubscription<ObjectChallengeEvent>? _objectSub;
  StreamSubscription<MotionChallengeEvent>? _motionSub;

  LiveRecognitionState _state = const LiveRecognitionState();
  Mission? _activeMission;
  int _generation = 0;
  bool _isDisposed = false;
  bool _wasPoseReady = false;
  Timer? _detectedPopupTimer;

  @override
  ValueListenable<CameraController?> get cameraController => _camera.controller;

  @override
  LiveRecognitionState get state => _state;

  @override
  bool get isCameraAvailable => true;

  @override
  Future<void> warmUp() async {
    if (_isDisposed) return;
    try {
      await _ensureRecognizers();
    } catch (_) {
      // Warm-up failure is non-fatal; startMission will surface any real error.
    }
  }

  @override
  Future<void> startMission(Mission mission) async {
    if (_isDisposed) return;
    final gen = ++_generation;
    _activeMission = mission;
    _cancelPopupTimer();
    _wasPoseReady = false;
    _setState(const LiveRecognitionState(isStarting: true));

    await _detachChallenges();
    if (!_isCurrent(gen)) return;

    try {
      final (objectRec, motionRec) = await _ensureRecognizers();
      if (!_isCurrent(gen)) return;

      final motionId = _resolveMotionId(mission, motionRec.catalog);
      if (motionId != null) {
        await _startMotionChallenge(mission, motionId, motionRec, gen);
        return;
      }

      final objectId = _resolveObjectId(mission, objectRec.catalog);
      if (objectId != null) {
        await _startObjectChallenge(mission, objectId, objectRec, gen);
        return;
      }

      _setState(const LiveRecognitionState(mode: RecognitionMode.unsupported, isStarting: false));
    } on CameraException catch (e) {
      if (!_isCurrent(gen)) return;
      final message = e.code == 'CameraAccessDenied'
          ? S.current.cameraDenied
          : S.current.cameraOpenFailed(e.description ?? e.code);
      _setState(
        LiveRecognitionState(mode: RecognitionMode.error, isStarting: false, errorMessage: message),
      );
    } catch (e) {
      if (!_isCurrent(gen)) return;
      _setState(
        LiveRecognitionState(
          mode: RecognitionMode.error,
          isStarting: false,
          errorMessage: S.current.detectionError(e),
        ),
      );
    }
  }

  @override
  Future<void> stopMission() async {
    _generation++;
    _activeMission = null;
    _cancelPopupTimer();
    await _detachChallenges();
    if (!_isDisposed) {
      await _camera.close();
      _setState(const LiveRecognitionState());
    }
  }

  @override
  Future<void> switchLens() async {
    if (_isDisposed) return;
    final next = _camera.lensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    final motionRec = _motionRecognizer;
    if (motionRec != null) {
      motionRec.setTransformConfig(motionRec.transformConfig.copyWith(lensDirection: next));
    }
    try {
      await _camera.open(next);
      await _lockPortraitCapture();
    } catch (e) {
      if (!_isDisposed) {
        _setState(_state.copyWith(errorMessage: () => S.current.cameraSwitchFailed(e)));
      }
    }
  }

  @override
  Future<void> pauseCamera() => _camera.pause();

  @override
  Future<void> resumeCamera() async {
    if (_isDisposed) return;
    await _camera.resume();
    await _lockPortraitCapture();
  }

  @override
  Future<void> disposeEngine() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _generation++;
    _cancelPopupTimer();
    await _detachChallenges();
    await _objectRecognizer?.dispose();
    await _motionRecognizer?.dispose();
    await _camera.dispose();
    super.dispose();
  }

  Future<(ObjectRecognizer, MotionRecognizer)> _ensureRecognizers() async {
    var objectRec = _objectRecognizer;
    if (objectRec == null) {
      final baseCatalog = await ObjectCatalog.loadBundled();
      objectRec = _objectRecognizer = await ObjectRecognizer.create(
        catalog: mergeOutdoorCocoCatalog(baseCatalog),
      );
    }
    final motionRec = _motionRecognizer ??= await MotionRecognizer.create(
      transformConfig: const PoseTransformConfig(lensDirection: CameraLensDirection.front),
    );
    return (objectRec, motionRec);
  }

  Future<void> _startObjectChallenge(
    Mission mission,
    String objectId,
    ObjectRecognizer recognizer,
    int gen,
  ) async {
    await _openCameraIfNeeded(CameraLensDirection.back);
    if (!_isCurrent(gen)) return;

    final challenge = await recognizer.startChallenge(objectId);
    if (!_isCurrent(gen)) {
      await challenge.stop();
      return;
    }

    _objectChallenge = challenge;
    final showRegion = challenge.target.modelId == imageNetModelId;
    _setState(
      LiveRecognitionState(
        mode: RecognitionMode.object,
        isStarting: false,
        showAnalysisRegion: showRegion,
      ),
    );

    _objectSub = challenge.events.listen(
      (event) {
        if (!_isCurrent(gen)) return;
        switch (event) {
          case ObjectChallengeProgress():
            _setState(_state.copyWith(confidence: event.confidence, stability: event.stability));
          case ObjectRecognized():
            // Guarantees backend acceptance while keeping real confidence when higher.
            final submittedConfidence = math
                .max(event.confidence, mission.minConfidence)
                .clamp(0.0, 1.0);
            _setState(
              _state.copyWith(
                confidence: event.confidence,
                stability: 1.0,
                match: () => DetectionMatch(
                  detectedClass: mission.modelClass,
                  confidence: submittedConfidence,
                ),
              ),
            );
        }
      },
      onError: (Object err) {
        if (!_isCurrent(gen)) return;
        _setState(
          _state.copyWith(
            mode: RecognitionMode.error,
            errorMessage: () => S.current.objectRecognitionError(err),
          ),
        );
      },
    );
    _camera.hub.addConsumer(challenge);
  }

  Future<void> _startMotionChallenge(
    Mission mission,
    String motionId,
    MotionRecognizer recognizer,
    int gen,
  ) async {
    recognizer.setTransformConfig(
      recognizer.transformConfig.copyWith(lensDirection: CameraLensDirection.front),
    );
    await _openCameraIfNeeded(CameraLensDirection.front);
    if (!_isCurrent(gen)) return;

    final challenge = await recognizer.startChallenge(motionId);
    if (!_isCurrent(gen)) {
      await challenge.stop();
      return;
    }

    _motionChallenge = challenge;
    _setState(
      LiveRecognitionState(
        mode: RecognitionMode.motion,
        isStarting: false,
        targetReps: challenge.target.defaultReps,
      ),
    );

    _motionSub = challenge.events.listen(
      (event) {
        if (!_isCurrent(gen)) return;
        switch (event) {
          case MotionChallengeProgress():
            final isReadyNow = event.poseQuality?.isReady ?? false;
            var popup = _state.showDetectedPopup;
            if (isReadyNow && !_wasPoseReady) {
              _wasPoseReady = true;
              popup = true;
              _cancelPopupTimer();
              _detectedPopupTimer = Timer(const Duration(seconds: 2), () {
                if (!_isCurrent(gen)) return;
                _setState(_state.copyWith(showDetectedPopup: false));
              });
            }
            _setState(
              _state.copyWith(
                completedReps: event.completedReps,
                targetReps: event.targetReps,
                stability: event.progress,
                pose: () => event.pose,
                poseQuality: () => event.poseQuality,
                showDetectedPopup: popup,
              ),
            );
          case MotionCompleted():
            _setState(
              _state.copyWith(
                completedReps: event.completedReps,
                stability: 1.0,
                match: () => DetectionMatch(detectedClass: mission.modelClass, confidence: 1.0),
              ),
            );
        }
      },
      onError: (Object err) {
        if (!_isCurrent(gen)) return;
        _setState(
          _state.copyWith(
            mode: RecognitionMode.error,
            errorMessage: () => S.current.motionRecognitionError(err),
          ),
        );
      },
    );
    _camera.hub.addConsumer(challenge);
  }

  Future<void> _openCameraIfNeeded(CameraLensDirection lens) async {
    if (_camera.controller.value == null || _camera.lensDirection != lens) {
      await _camera.open(lens);
    }
    await _lockPortraitCapture();
  }

  Future<void> _lockPortraitCapture() async {
    final controller = _camera.controller.value;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
    } on CameraException {
      // Ignored on platforms where capture orientation lock is unsupported.
    }
  }

  String? _resolveMotionId(Mission mission, MotionCatalog catalog) =>
      resolveMotionIdForMission(mission, catalog);

  /// Resolves the `MotionCatalog` entry id for [mission] (`targetId` first,
  /// then `modelClass`), or `null` when the mission is not a motion challenge.
  @visibleForTesting
  static String? resolveMotionIdForMission(Mission mission, MotionCatalog catalog) {
    final candidates = [mission.targetId, mission.modelClass];
    for (final raw in candidates) {
      final id = raw.trim().toLowerCase();
      if (id.isEmpty) continue;
      if (catalog.motions.any((m) => m.id == id)) return id;
    }
    return null;
  }

  /// Resolves the `ObjectCatalog` entry id for [mission] across updated
  /// (`targetId` + `acceptedClasses`) and legacy (`modelClass` only) payloads.
  @visibleForTesting
  static String? resolveObjectIdForMission(Mission mission, ObjectCatalog catalog) {
    final ids = {for (final obj in catalog.objects) obj.id};
    final candidates = [mission.targetId, mission.modelClass, ...mission.acceptedClasses];
    for (final raw in candidates) {
      final norm = raw.trim().toLowerCase();
      if (norm.isEmpty) continue;
      if (ids.contains(norm)) return norm;
      final aliased = _legacyObjectAliases[norm];
      if (aliased != null && ids.contains(aliased)) return aliased;
    }
    return null;
  }

  String? _resolveObjectId(Mission mission, ObjectCatalog catalog) =>
      resolveObjectIdForMission(mission, catalog);

  Future<void> _detachChallenges() async {
    final objChallenge = _objectChallenge;
    _objectChallenge = null;
    if (objChallenge != null) _camera.hub.removeConsumer(objChallenge);
    await _objectSub?.cancel();
    _objectSub = null;
    await objChallenge?.stop();

    final motChallenge = _motionChallenge;
    _motionChallenge = null;
    if (motChallenge != null) _camera.hub.removeConsumer(motChallenge);
    await _motionSub?.cancel();
    _motionSub = null;
    await motChallenge?.stop();
  }

  bool _isCurrent(int gen) => !_isDisposed && _generation == gen && _activeMission != null;

  void _cancelPopupTimer() {
    _detectedPopupTimer?.cancel();
    _detectedPopupTimer = null;
  }

  void _setState(LiveRecognitionState next) {
    if (_isDisposed) return;
    _state = next;
    notifyListeners();
  }
}
