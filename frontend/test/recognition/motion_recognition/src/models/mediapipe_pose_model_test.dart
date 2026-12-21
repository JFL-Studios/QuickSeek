import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediapipe_vision/mediapipe_vision.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

import '../../support/test_poses.dart';

void main() {
  late StreamController<PoseLandmarkerResult> taskResults;
  late List<({int timestampMs, int rotationDegrees})> submitted;
  var disposedCount = 0;

  setUp(() {
    taskResults = StreamController<PoseLandmarkerResult>();
    submitted = [];
    disposedCount = 0;
  });

  tearDown(() async {
    if (!taskResults.isClosed) await taskResults.close();
  });

  MediaPipePoseModel createModel({bool dropWhileBusy = true, PoseAnalysisTimer? timer}) =>
      MediaPipePoseModel(
        submit: (image, {required timestampMs, required rotationDegrees}) {
          submitted.add((timestampMs: timestampMs, rotationDegrees: rotationDegrees));
        },
        taskResults: taskResults.stream,
        disposeTask: () async => disposedCount++,
        dropWhileBusy: dropWhileBusy,
        timer: timer,
      );

  test('soumet les images et publie le résultat avec temps d’analyse', () async {
    var now = Duration.zero;
    final model = createModel(timer: PoseAnalysisTimer(elapsed: () => now));
    final firstResult = model.results.first;

    model.analyze(testCameraFrame(timestampMs: 100, rotationDegrees: 270));
    expect(submitted, [(timestampMs: 100, rotationDegrees: 270)]);

    now = const Duration(milliseconds: 48);
    taskResults.add(
      PoseLandmarkerResult(
        poseLandmarks: [normalizedLandmarksFrom(buildPose())],
        poseWorldLandmarks: const [],
        imageWidth: 720,
        imageHeight: 480,
        timestampMilliseconds: 100,
      ),
    );

    final result = await firstResult;
    expect(result.landmarks, hasLength(33));
    expect(result.frameRotationDegrees, 270);
    expect(result.sentRotationDegrees, 270);
    expect(result.analysisTime, const Duration(milliseconds: 48));

    await model.dispose();
    expect(disposedCount, 1);
  });

  test('dropWhileBusy ignore les images reçues pendant une analyse en cours', () async {
    final model = createModel(dropWhileBusy: true);

    model.analyze(testCameraFrame(timestampMs: 1));
    model.analyze(testCameraFrame(timestampMs: 2));
    expect(submitted, hasLength(1));

    // Une fois le résultat arrivé, une nouvelle image peut être soumise.
    final next = model.results.first;
    taskResults.add(
      PoseLandmarkerResult(
        poseLandmarks: const [],
        poseWorldLandmarks: const [],
        imageWidth: 720,
        imageHeight: 480,
        timestampMilliseconds: 1,
      ),
    );
    await next;

    model.analyze(testCameraFrame(timestampMs: 3));
    expect(submitted.map((e) => e.timestampMs), [1, 3]);

    await model.dispose();
  });

  test('rotationDegreesOverride remplace la rotation transmise à MediaPipe', () async {
    final model = createModel(dropWhileBusy: false);
    model.rotationDegreesOverride = 0;

    model.analyze(testCameraFrame(timestampMs: 5, rotationDegrees: 270));
    expect(submitted, [(timestampMs: 5, rotationDegrees: 0)]);
    expect(() => model.rotationDegreesOverride = 45, throwsArgumentError);

    await model.dispose();
  });

  test('transmet les erreurs du flux MediaPipe sans les avaler et libère _isBusy', () async {
    final model = createModel(dropWhileBusy: true);
    final errorFuture = expectLater(model.results, emitsError(isA<StateError>()));

    model.analyze(testCameraFrame(timestampMs: 1));
    taskResults.addError(StateError('échec natif'));
    await errorFuture;

    // Après l'erreur, le drapeau occupé est réinitialisé.
    model.analyze(testCameraFrame(timestampMs: 2));
    expect(submitted, hasLength(2));

    await model.dispose();
  });

  test('ignore les images après dispose', () async {
    final model = createModel();
    await model.dispose();

    model.analyze(testCameraFrame(timestampMs: 1));
    expect(submitted, isEmpty);
  });
}
