import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import '../../support/test_data.dart';

void main() {
  group('fromJsonString', () {
    test('lit la liste des objets dans l’ordre', () {
      final catalog = ObjectCatalog.fromJsonString('''
        {"objects": [
          {"id": "fork", "displayName": "Fourchette", "model": "coco", "labels": ["fork"], "minConfidence": 0.5},
          {"id": "sock", "displayName": "Chaussette", "model": "imagenet", "labels": ["sock"], "minConfidence": 0.4}
        ]}''');

      expect([for (final object in catalog.objects) object.id], ['fork', 'sock']);
      expect(catalog.modelIds, {'coco', 'imagenet'});
    });

    test('refuse un document qui n’a pas la forme attendue', () {
      expect(() => ObjectCatalog.fromJsonString('[]'), throwsFormatException);
      expect(() => ObjectCatalog.fromJsonString('{"objects": [1]}'), throwsFormatException);
    });
  });

  test('refuse deux objets avec le même id', () {
    expect(() => ObjectCatalog([catalogObject(), catalogObject()]), throwsArgumentError);
  });

  test('enabledObjects ne garde que les objets activés, dans l’ordre', () {
    final catalog = ObjectCatalog([
      catalogObject(id: 'cup', isEnabled: true),
      catalogObject(id: 'plate'),
      catalogObject(id: 'phone', isEnabled: true),
    ]);

    expect([for (final object in catalog.enabledObjects) object.id], ['cup', 'phone']);
    expect(catalog.objects, hasLength(3));
  });

  test('byId signale un objet absent', () {
    expect(() => testCatalog().byId('unicorn'), throwsArgumentError);
  });

  group('catalogue fourni avec le package', () {
    // `flutter test` s'exécute à la racine du package.
    final catalog = ObjectCatalog.fromJsonString(
      File('assets/object_catalog.json').readAsStringSync(),
    );

    /// Labels extraits des modèles officiels épinglés par mediapipe_vision
    /// (provenance : voir le README du dépôt).
    Set<String> modelLabels(String file) =>
        File('test/recognition/object_recognition/model_labels/$file').readAsLinesSync().toSet();
    final knownLabels = {
      cocoModelId: modelLabels('coco.txt'),
      imageNetModelId: modelLabels('imagenet.txt'),
    };

    test('active au moins un objet pour le jeu', () {
      expect(catalog.enabledObjects, isNotEmpty);
    });

    test('n’utilise que des modèles disponibles par défaut', () {
      expect(defaultRecognitionModels.keys, containsAll(catalog.modelIds));
    });

    test('chaque label existe exactement dans son modèle', () {
      final unknown = [
        for (final object in catalog.objects)
          for (final label in object.labels)
            if (!knownLabels[object.modelId]!.contains(label)) '${object.id} → « $label »',
      ];

      expect(
        unknown,
        isEmpty,
        reason: 'Labels absents du modèle : un tel objet ne serait jamais reconnu.',
      );
    });
  });
}
