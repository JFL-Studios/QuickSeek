import 'dart:async';

import 'catalog/motion_catalog.dart';
import 'catalog/motion_definition.dart';
import 'challenge/motion_challenge.dart';
import 'detectors/motion_detector.dart';
import 'models/mediapipe_pose_model.dart';
import 'models/pose_model.dart';
import 'models/pose_transform.dart';

/// Point d'entrée du module de reconnaissance de mouvements.
///
/// - Expose le [catalog] des mouvements disponibles.
/// - Charge le modèle `PoseLandmarker` une seule fois et le réutilise d'un défi
///   à l'autre ([prepare], [startChallenge]).
/// - Exécute toutes les opérations de cycle de vie de façon sérialisée, dans
///   l'ordre d'appel (comme `ObjectRecognizer`).
class MotionRecognizer {
  MotionRecognizer._(
    this.catalog,
    this._modelFactory,
    this._transformConfig,
    this._defaultWarmupDuration,
    this._defaultRequireStablePose,
    this._elapsed,
  );

  /// Crée le service.
  ///
  /// - [catalog] : catalogue de mouvements ; par défaut [MotionCatalog.defaults].
  /// - [modelFactory] : fabrique de [PoseModel] ; par défaut
  ///   [MediaPipePoseModel.createDefault]. Permet d'injecter un faux modèle en test.
  /// - [transformConfig] : règle de transformation appliquée aux landmarks.
  /// - [warmupDuration] : délai de préparation initial avant de compter les
  ///   répétitions (évite les points gratuits à la mise en place).
  /// - [requireStablePose] : si `true` (défaut), attend une pose anatomiquement
  ///   crédible et stable avant de compter les répétitions.
  /// - [elapsed] : horloge facultative (pour tester la durée des défis).
  static Future<MotionRecognizer> create({
    MotionCatalog? catalog,
    PoseModelFactory? modelFactory,
    PoseTransformConfig transformConfig = const PoseTransformConfig(),
    Duration warmupDuration = MotionChallenge.defaultWarmupDuration,
    bool requireStablePose = true,
    Duration Function()? elapsed,
  }) async => MotionRecognizer._(
    catalog ?? MotionCatalog.defaults(),
    modelFactory ?? MediaPipePoseModel.createDefault,
    transformConfig,
    warmupDuration,
    requireStablePose,
    elapsed,
  );

  /// Les mouvements proposés dans les défis.
  final MotionCatalog catalog;

  final PoseModelFactory _modelFactory;
  final Duration _defaultWarmupDuration;
  final bool _defaultRequireStablePose;
  final Duration Function()? _elapsed;

  PoseTransformConfig _transformConfig;
  int? _rotationDegreesOverride;
  PoseModel? _loadedModel;
  MotionChallenge? _currentChallenge;
  Future<void> _pending = Future.value();
  bool _isDisposed = false;

  /// Le défi en cours, ou `null`.
  MotionChallenge? get currentChallenge => _currentChallenge;

  /// Configuration de transformation par défaut appliquée aux défis.
  PoseTransformConfig get transformConfig => _transformConfig;

  /// Surcharge facultative de la rotation envoyée au modèle (calibration labo).
  int? get rotationDegreesOverride => _rotationDegreesOverride;

  /// Met à jour la configuration de transformation par défaut ainsi que celle
  /// du défi en cours, sans redémarrer le modèle.
  void setTransformConfig(PoseTransformConfig config) {
    _transformConfig = config;
    _currentChallenge?.transformConfig = config;
  }

  /// Force (ou rétablit à `null` = auto) la rotation transmise au modèle
  /// MediaPipe, sans redémarrer la tâche.
  void setRotationDegreesOverride(int? degrees) {
    if (degrees != null && (degrees % 90 != 0 || degrees < 0 || degrees >= 360)) {
      throw ArgumentError.value(degrees, 'degrees', 'Doit valoir null, 0, 90, 180 ou 270.');
    }
    _rotationDegreesOverride = degrees;
    _loadedModel?.rotationDegreesOverride = degrees;
  }

  /// Charge à l'avance le modèle `PoseLandmarker` pour éviter le délai (~0,4 s)
  /// au lancement du premier défi (par exemple pendant le décompte).
  Future<void> prepare() => _serialized(() async {
    await _ensureModel();
  });

  /// Arrête le défi en cours, s'il y en a un, et démarre le défi [motionId].
  ///
  /// [targetReps] remplace le nombre de répétitions par défaut du catalogue
  /// pour ce défi seulement. Le défi retourné doit ensuite être inscrit auprès
  /// du `FrameHub`.
  Future<MotionChallenge> startChallenge(
    String motionId, {
    int? targetReps,
    PoseTransformConfig? transformConfig,
    Duration? warmupDuration,
    bool? requireStablePose,
  }) => _serialized(() async {
    final target = catalog.byId(motionId);
    final detector = target.createDetector(targetReps: targetReps);
    return _startWith(
      target: target,
      detector: detector,
      transformConfig: transformConfig,
      warmupDuration: warmupDuration ?? _defaultWarmupDuration,
      requireStablePose: requireStablePose ?? _defaultRequireStablePose,
    );
  });

  /// Démarre un défi personnalisé avec un [detector] fourni par l'appelant
  /// (utile pour prototyper un geste ou observer le squelette en mode libre).
  Future<MotionChallenge> startCustomChallenge({
    required MotionDefinition target,
    required MotionDetector detector,
    PoseTransformConfig? transformConfig,
    Duration warmupDuration = Duration.zero,
    bool requireStablePose = false,
  }) => _serialized(
    () => _startWith(
      target: target,
      detector: detector,
      transformConfig: transformConfig,
      warmupDuration: warmupDuration,
      requireStablePose: requireStablePose,
    ),
  );

  /// Arrête le défi en cours, s'il y en a un. Le modèle reste chargé.
  Future<void> stopChallenge() => _serialized(_stopCurrentChallenge);

  /// Arrête le défi en cours et libère le modèle. L'instance n'est plus
  /// utilisable ensuite.
  Future<void> dispose() async {
    if (_isDisposed) return;
    final releasing = _serialized(() async {
      await _stopCurrentChallenge();
      await _releaseModel();
    });
    _isDisposed = true;
    await releasing;
  }

  Future<MotionChallenge> _startWith({
    required MotionDefinition target,
    required MotionDetector detector,
    PoseTransformConfig? transformConfig,
    required Duration warmupDuration,
    required bool requireStablePose,
  }) async {
    await _stopCurrentChallenge();
    final model = await _ensureModel();
    final challenge = MotionChallenge(
      target: target,
      model: model,
      detector: detector,
      transformConfig: transformConfig ?? _transformConfig,
      warmupDuration: warmupDuration,
      requireStablePose: requireStablePose,
      elapsed: _elapsed,
    );
    return _currentChallenge = challenge;
  }

  Future<PoseModel> _ensureModel() async {
    final loaded = _loadedModel;
    if (loaded != null) return loaded;

    final model = await _modelFactory();
    model.rotationDegreesOverride = _rotationDegreesOverride;
    _loadedModel = model;
    return model;
  }

  Future<void> _stopCurrentChallenge() async {
    await _currentChallenge?.stop();
    _currentChallenge = null;
  }

  Future<void> _releaseModel() async {
    final model = _loadedModel;
    _loadedModel = null;
    await model?.dispose();
  }

  /// Enchaîne [operation] après les opérations déjà demandées. Une erreur est
  /// transmise à son appelant sans bloquer les opérations suivantes.
  Future<T> _serialized<T>(Future<T> Function() operation) {
    if (_isDisposed) throw StateError('MotionRecognizer a déjà été libéré.');
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
