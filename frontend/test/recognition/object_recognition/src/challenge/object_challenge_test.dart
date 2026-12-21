import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import '../../support/fake_recognition_model.dart';
import '../../support/test_data.dart';

void main() {
  late FakeRecognitionModel model;
  late ObjectChallenge challenge;
  late List<ObjectChallengeEvent> events;

  /// Laisse le temps aux résultats simulés de traverser les flux.
  Future<void> flush() => Future<void>.delayed(Duration.zero);

  setUp(() {
    model = FakeRecognitionModel();
    challenge = ObjectChallenge(
      target: catalogObject(labels: ['fork'], minConfidence: 0.5),
      model: model,
      rule: const StabilityRule(requiredHits: 2, windowSize: 3),
    );
    events = [];
    challenge.events.listen(events.add);
  });

  test('transmet les images au modèle', () {
    final frame = testFrame();

    challenge.addFrame(frame);

    expect(model.analyzedFrames, [frame]);
  });

  test('publie la confiance et la stabilité de chaque résultat', () async {
    model.emit({'fork': 0.7, 'knife': 0.2});
    await flush();

    final progress = events.single as ObjectChallengeProgress;
    expect(progress.confidence, 0.7);
    expect(progress.stability, 0.5);
    expect(progress.result.recognitions, hasLength(2));
  });

  test('reconnaît l’objet une fois la règle de stabilité satisfaite', () async {
    model
      ..emit({'fork': 0.7})
      ..emit({'fork': 0.8});
    await flush();

    expect(events.last, isA<ObjectRecognized>().having((e) => e.confidence, 'confidence', 0.8));
    expect(challenge.isActive, isFalse);
  });

  test('ne compte pas un score sous le seuil de l’objet', () async {
    model
      ..emit({'fork': 0.7})
      ..emit({'fork': 0.4})
      ..emit({'fork': 0.3});
    await flush();

    expect(events.whereType<ObjectRecognized>(), isEmpty);
  });

  test('ignore les autres objets, même très confiants', () async {
    model
      ..emit({'knife': 0.99})
      ..emit({'knife': 0.99});
    await flush();

    expect(events.whereType<ObjectRecognized>(), isEmpty);
    expect(events.cast<ObjectChallengeProgress>().map((e) => e.confidence), [0, 0]);
  });

  test('une fois terminé, n’analyse plus d’image et ne publie plus rien', () async {
    model
      ..emit({'fork': 0.9})
      ..emit({'fork': 0.9});
    await flush();
    final eventCount = events.length;

    challenge.addFrame(testFrame());
    model.emit({'fork': 0.9});
    await flush();

    expect(model.analyzedFrames, isEmpty);
    expect(events, hasLength(eventCount));
  });

  test('stop termine le défi sans reconnaissance et ferme les événements', () async {
    // Défi séparé : celui du setUp a déjà son unique abonné.
    final stoppable = ObjectChallenge(
      target: catalogObject(),
      model: FakeRecognitionModel(),
      rule: const StabilityRule(),
    );
    final done = expectLater(stoppable.events, emitsDone);

    await stoppable.stop();

    expect(stoppable.isActive, isFalse);
    await done;
  });

  test('transmet les erreurs du modèle', () async {
    final errors = <Object>[];
    final failingModel = FakeRecognitionModel();
    final failing = ObjectChallenge(
      target: catalogObject(),
      model: failingModel,
      rule: const StabilityRule(),
    );
    failing.events.listen(null, onError: errors.add);

    failingModel.emitError(StateError('échec du modèle'));
    await flush();

    expect(errors.single, isStateError);
  });
}
