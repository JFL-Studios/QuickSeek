import 'dart:convert';

import 'package:flutter/services.dart';

import 'catalog_object.dart';

/// Les objets réellement proposés dans les défis.
///
/// Le catalogue est une donnée (`assets/object_catalog.json`) : ajouter un
/// objet ne demande aucune modification du code.
final class ObjectCatalog {
  ObjectCatalog(Iterable<CatalogObject> objects) : objects = List.unmodifiable(objects) {
    final seen = <String>{};
    for (final object in this.objects) {
      if (!seen.add(object.id)) throw ArgumentError('Id « ${object.id} » présent deux fois.');
    }
  }

  /// Lit un catalogue au format `{"objects": [ {...}, ... ]}`.
  factory ObjectCatalog.fromJsonString(String source) {
    final json = jsonDecode(source);
    if (json is! Map<String, Object?> || json['objects'] is! List<Object?>) {
      throw const FormatException('Le catalogue doit être de la forme {"objects": [...]}.');
    }
    return ObjectCatalog([
      for (final entry in json['objects']! as List<Object?>)
        if (entry is Map<String, Object?>)
          CatalogObject.fromJson(entry)
        else
          throw FormatException('Entrée de catalogue invalide : $entry.'),
    ]);
  }

  /// Chemin de l'asset du catalogue fourni avec ce package.
  static const bundledAssetKey = 'packages/object_recognition/assets/object_catalog.json';

  /// Charge le catalogue fourni avec ce package.
  static Future<ObjectCatalog> loadBundled({AssetBundle? bundle}) async =>
      ObjectCatalog.fromJsonString(await (bundle ?? rootBundle).loadString(bundledAssetKey));

  /// Tous les objets, dans l'ordre du fichier, activés ou non. Le labo s'en
  /// sert pour les essayer.
  final List<CatalogObject> objects;

  /// La banque d'objets du jeu (`"enabled": true`) : **les seuls à proposer
  /// dans les défis.**
  List<CatalogObject> get enabledObjects => [
    for (final object in objects)
      if (object.isEnabled) object,
  ];

  /// L'objet [id]. Lève une [ArgumentError] s'il n'existe pas.
  CatalogObject byId(String id) => objects.firstWhere(
    (object) => object.id == id,
    orElse: () => throw ArgumentError.value(id, 'id', 'Objet absent du catalogue'),
  );

  /// Les identifiants de tous les modèles utilisés par le catalogue.
  Set<String> get modelIds => {for (final object in objects) object.modelId};
}
