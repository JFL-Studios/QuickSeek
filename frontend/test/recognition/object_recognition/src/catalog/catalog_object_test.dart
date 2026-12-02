import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import '../../support/fake_recognition_model.dart';
import '../../support/test_data.dart';

void main() {
  group('construction', () {
    test('refuse un objet sans label', () {
      expect(() => catalogObject(labels: []), throwsArgumentError);
    });

    test('refuse un seuil hors de ]0, 1]', () {
      expect(() => catalogObject(minConfidence: 0), throwsArgumentError);
      expect(() => catalogObject(minConfidence: 1.2), throwsArgumentError);
    });
  });

  group('fromJson', () {
    Map<String, Object?> validJson() => {
      'id': 'fork',
      'displayName': 'Fourchette',
      'model': 'coco',
      'labels': ['fork'],
      'minConfidence': 0.5,
    };

    test('lit un objet complet', () {
      final object = CatalogObject.fromJson({...validJson(), 'note': 'à calibrer'});

      expect(object.id, 'fork');
      expect(object.displayName, 'Fourchette');
      expect(object.modelId, 'coco');
      expect(object.labels, {'fork'});
      expect(object.minConfidence, 0.5);
      expect(object.note, 'à calibrer');
    });

    test('un objet est désactivé par défaut', () {
      expect(CatalogObject.fromJson(validJson()).isEnabled, isFalse);
    });

    test('lit « enabled »', () {
      expect(CatalogObject.fromJson({...validJson(), 'enabled': true}).isEnabled, isTrue);
    });

    test('refuse un « enabled » qui n’est pas un booléen', () {
      expect(
        () => CatalogObject.fromJson({...validJson(), 'enabled': 'oui'}),
        throwsFormatException,
      );
    });

    test('accepte un seuil entier', () {
      expect(CatalogObject.fromJson({...validJson(), 'minConfidence': 1}).minConfidence, 1.0);
    });

    test('refuse une clé inconnue (faute de frappe)', () {
      final json = validJson()
        ..remove('minConfidence')
        ..['minConfidance'] = 0.5;

      expect(() => CatalogObject.fromJson(json), throwsFormatException);
    });

    test('refuse un champ manquant ou du mauvais type', () {
      expect(() => CatalogObject.fromJson(validJson()..remove('model')), throwsFormatException);
      expect(
        () => CatalogObject.fromJson({...validJson(), 'minConfidence': '0.5'}),
        throwsFormatException,
      );
    });

    test('refuse des labels qui ne sont pas des textes', () {
      expect(
        () => CatalogObject.fromJson({
          ...validJson(),
          'labels': ['fork', 3],
        }),
        throwsFormatException,
      );
    });
  });

  group('confidenceIn', () {
    final sunglasses = catalogObject(labels: ['sunglasses', 'sunglass']);

    test('détecteur : garde le meilleur score parmi les labels de l’objet', () {
      final result = resultOf({'sunglass': 0.3, 'sunglasses': 0.6, 'mask': 0.9});

      expect(sunglasses.confidenceIn(result), 0.6);
    });

    test('classifieur : additionne les scores des labels de l’objet', () {
      final phone = catalogObject(labels: ['cellular telephone', 'iPod']);
      final result = resultOf({
        'iPod': 0.3,
        'cellular telephone': 0.25,
        'remote control': 0.2,
      }, fromClassifier: true);

      expect(phone.confidenceIn(result), closeTo(0.55, 1e-9));
    });

    test('classifieur : la somme ne dépasse jamais 1', () {
      final result = resultOf({'sunglass': 0.7, 'sunglasses': 0.6}, fromClassifier: true);

      expect(sunglasses.confidenceIn(result), 1);
    });

    test('retourne 0 si aucun label de l’objet n’est présent', () {
      expect(sunglasses.confidenceIn(resultOf({'mask': 0.9})), 0);
    });

    test('compare les labels exactement', () {
      expect(sunglasses.confidenceIn(resultOf({'Sunglasses': 0.9})), 0);
    });
  });

  test('withMinConfidence ne change que le seuil', () {
    final original = catalogObject(minConfidence: 0.5, isEnabled: true);

    final adjusted = original.withMinConfidence(0.8);

    expect(adjusted.minConfidence, 0.8);
    expect(adjusted.id, original.id);
    expect(adjusted.labels, original.labels);
    expect(adjusted.isEnabled, isTrue);
  });
}
