import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import '../support/fake_recognition_model.dart';
import '../support/test_data.dart';

void main() {
  late FakeModelFactory coco;
  late FakeModelFactory imageNet;
  late ObjectRecognizer recognizer;

  setUp(() async {
    coco = FakeModelFactory();
    imageNet = FakeModelFactory();
    recognizer = await ObjectRecognizer.create(
      catalog: testCatalog(),
      models: {'coco': coco.call, 'imagenet': imageNet.call},
      rule: const StabilityRule(requiredHits: 1, windowSize: 1),
    );
  });

  tearDown(() => recognizer.dispose());

  test('refuse un catalogue qui utilise un modèle inconnu', () async {
    await expectLater(
      ObjectRecognizer.create(catalog: testCatalog(), models: {'coco': coco.call}),
      throwsArgumentError,
    );
  });

  test('démarre un défi avec le modèle indiqué par le catalogue', () async {
    final challenge = await recognizer.startChallenge('sunglasses');

    expect(challenge.target.id, 'sunglasses');
    expect(imageNet.created, hasLength(1));
    expect(coco.created, isEmpty);
    expect(recognizer.currentChallenge, same(challenge));
  });

  test('le défi reçoit les résultats du modèle et reconnaît l’objet', () async {
    final challenge = await recognizer.startChallenge('fork');
    final recognized = challenge.events.firstWhere((event) => event is ObjectRecognized);

    coco.last.emit({'fork': 0.9});

    expect(await recognized, isA<ObjectRecognized>());
  });

  test('réutilise le modèle chargé pour un défi du même modèle', () async {
    await recognizer.startChallenge('fork');
    await recognizer.startChallenge('fork');

    expect(coco.created, hasLength(1));
    expect(coco.last.isDisposed, isFalse);
  });

  test('libère le modèle précédent quand un autre est nécessaire', () async {
    await recognizer.startChallenge('fork');
    await recognizer.startChallenge('sunglasses');

    expect(coco.last.isDisposed, isTrue);
    expect(imageNet.last.isDisposed, isFalse);
  });

  test('démarrer un défi arrête le précédent', () async {
    final first = await recognizer.startChallenge('fork');
    await recognizer.startChallenge('sunglasses');

    expect(first.isActive, isFalse);
  });

  test('minConfidence remplace le seuil du catalogue pour ce défi seulement', () async {
    final challenge = await recognizer.startChallenge('fork', minConfidence: 0.9);

    expect(challenge.target.minConfidence, 0.9);
    expect(recognizer.catalog.byId('fork').minConfidence, 0.5);
  });

  test('prepare charge le modèle sans démarrer de défi', () async {
    await recognizer.prepare('sunglasses');
    await recognizer.startChallenge('sunglasses');

    expect(imageNet.created, hasLength(1));
  });

  test('signale un objet absent du catalogue', () async {
    await expectLater(recognizer.startChallenge('unicorn'), throwsArgumentError);
  });

  test('stopChallenge arrête le défi en gardant le modèle', () async {
    final challenge = await recognizer.startChallenge('fork');

    await recognizer.stopChallenge();

    expect(challenge.isActive, isFalse);
    expect(recognizer.currentChallenge, isNull);
    expect(coco.last.isDisposed, isFalse);
  });

  test('dispose arrête le défi, libère le modèle et refuse la suite', () async {
    final challenge = await recognizer.startChallenge('fork');

    await recognizer.dispose();

    expect(challenge.isActive, isFalse);
    expect(coco.last.isDisposed, isTrue);
    expect(() => recognizer.startChallenge('fork'), throwsStateError);
  });

  test('les appels rapprochés ne chargent pas deux fois le même modèle', () async {
    await Future.wait([recognizer.startChallenge('fork'), recognizer.startChallenge('fork')]);

    expect(coco.created, hasLength(1));
  });
}
