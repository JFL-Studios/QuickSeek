import 'dart:async';

import 'catalog/catalog_object.dart';
import 'catalog/object_catalog.dart';
import 'challenge/object_challenge.dart';
import 'models/mediapipe_models.dart';
import 'models/recognition_model.dart';
import 'validation/presence_validator.dart';

/// Point d'entrée du module de reconnaissance d'objets.
///
/// - Charge le [catalog] des objets proposés dans les défis.
/// - Démarre un défi à la fois ([startChallenge]) et charge le modèle requis.
/// - Ne garde qu'un modèle en mémoire : il est réutilisé tant que les défis
///   successifs utilisent le même, et libéré quand un autre est nécessaire.
///
/// Les opérations sont exécutées l'une après l'autre dans l'ordre d'appel.
class ObjectRecognizer {
  ObjectRecognizer._(this.catalog, this._modelFactories, this._defaultRule);

  /// Crée le service.
  ///
  /// - [catalog] : par défaut, le catalogue fourni avec le package.
  /// - [models] : les modèles disponibles par identifiant ; par défaut COCO et
  ///   ImageNet. Permet d'ajouter un modèle ou d'en injecter un faux en test.
  /// - [rule] : règle de stabilité appliquée aux défis.
  ///
  /// Lève une [ArgumentError] si le catalogue utilise un modèle inconnu.
  static Future<ObjectRecognizer> create({
    ObjectCatalog? catalog,
    Map<String, RecognitionModelFactory>? models,
    StabilityRule rule = const StabilityRule(),
  }) async {
    final resolvedCatalog = catalog ?? await ObjectCatalog.loadBundled();
    final resolvedModels = Map<String, RecognitionModelFactory>.unmodifiable(
      models ?? defaultRecognitionModels,
    );
    final unknownModels = resolvedCatalog.modelIds.difference(resolvedModels.keys.toSet());
    if (unknownModels.isNotEmpty) {
      throw ArgumentError('Le catalogue utilise des modèles inconnus : $unknownModels.');
    }
    return ObjectRecognizer._(resolvedCatalog, resolvedModels, rule);
  }

  /// Les objets qui peuvent être demandés.
  final ObjectCatalog catalog;

  final Map<String, RecognitionModelFactory> _modelFactories;
  final StabilityRule _defaultRule;

  String? _loadedModelId;
  RecognitionModel? _loadedModel;
  ObjectChallenge? _currentChallenge;
  Future<void> _pending = Future.value();
  bool _isDisposed = false;

  /// Le défi en cours, ou `null`.
  ObjectChallenge? get currentChallenge => _currentChallenge;

  /// Charge à l'avance le modèle de l'objet [objectId], pour que le prochain
  /// [startChallenge] démarre sans délai (par exemple pendant un décompte).
  Future<void> prepare(String objectId) => _serialized(() async {
    await _modelFor(catalog.byId(objectId).modelId);
  });

  /// Arrête le défi en cours, s'il y en a un, et démarre la recherche de
  /// l'objet [objectId].
  ///
  /// [minConfidence] et [rule] remplacent les réglages du catalogue et du
  /// service pour ce défi seulement (utile pour les calibrer).
  ///
  /// Le défi retourné doit ensuite être inscrit auprès du `FrameHub`.
  Future<ObjectChallenge> startChallenge(
    String objectId, {
    double? minConfidence,
    StabilityRule? rule,
  }) => _serialized(() async {
    await _stopCurrentChallenge();
    final target = _targetFor(objectId, minConfidence);
    final challenge = ObjectChallenge(
      target: target,
      model: await _modelFor(target.modelId),
      rule: rule ?? _defaultRule,
    );
    return _currentChallenge = challenge;
  });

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

  CatalogObject _targetFor(String objectId, double? minConfidence) {
    final object = catalog.byId(objectId);
    return minConfidence == null ? object : object.withMinConfidence(minConfidence);
  }

  Future<RecognitionModel> _modelFor(String modelId) async {
    final loaded = _loadedModel;
    if (loaded != null && _loadedModelId == modelId) return loaded;

    await _releaseModel();
    final model = await _modelFactories[modelId]!();
    _loadedModelId = modelId;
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
    _loadedModelId = null;
    await model?.dispose();
  }

  /// Enchaîne [operation] après les opérations déjà demandées. Une opération
  /// qui échoue transmet son erreur à son appelant sans bloquer les suivantes.
  Future<T> _serialized<T>(Future<T> Function() operation) {
    if (_isDisposed) throw StateError('ObjectRecognizer a déjà été libéré.');
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
