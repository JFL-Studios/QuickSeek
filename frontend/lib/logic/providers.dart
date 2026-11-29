import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import '../data/api/api_client.dart';
import '../data/completion_queue.dart';
import '../data/detection/object_detector.dart';
import '../data/detection/recognition_engine.dart';
import '../data/detection/simulated_detector.dart';
import '../data/models/mission.dart';
import '../data/models/session.dart';
import '../data/models/settings.dart';
import '../data/storage/session_store.dart';
import 'contracts.dart';
import 'game_controller.dart';
import 'game_state.dart';
import 'mission_controller.dart';
import 'session_controller.dart';

/// Every provider used by screens.

final configProvider = Provider<AppConfig>((ref) => const AppConfig());

/// Overridden in `main()` with the loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override in main()'),
);

final sessionStoreProvider = Provider<SessionStore>(
  (ref) => SessionStore(ref.watch(sharedPreferencesProvider)),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    config: ref.watch(configProvider),
    tokenProvider: () => ref.read(sessionControllerProvider)?.token,
  ),
);

final objectDetectorProvider = Provider<ObjectDetector>((ref) => const SimulatedDetector());

/// On-device camera + MediaPipe engine (overridden with [LiveRecognitionEngine]
/// in `main()` on Android & iOS; defaults to [NoopRecognitionEngine] in tests).
final recognitionEngineProvider = Provider<RecognitionEngine>((ref) {
  final engine = NoopRecognitionEngine();
  ref.onDispose(engine.disposeEngine);
  return engine;
});

final completionQueueProvider = Provider<CompletionQueue>((ref) {
  final queue = CompletionQueue(
    prefs: ref.watch(sharedPreferencesProvider),
    api: ref.watch(apiClientProvider),
  )..restore();
  return queue;
});

/// Holds the initial snapshot returned by create/join/resume so GameController
/// renders immediately without waiting for the first WebSocket frame.
final seedSnapshotProvider = StateProvider<(SessionSnapshot, String)?>((ref) => null);

final sessionControllerProvider = NotifierProvider<SessionController, ActiveSession?>(
  SessionControllerImpl.new,
);

final gameControllerProvider = NotifierProvider<GameController, GameState?>(GameControllerImpl.new);

final missionControllerProvider = NotifierProvider<MissionController, MissionState>(
  MissionControllerImpl.new,
);

/// Socket status, for the reconnect banner.
final socketPhaseProvider = StateProvider<SocketPhase>((ref) => SocketPhase.idle);

/// serverTime − local time, smoothed over the last 5 samples.
final clockOffsetProvider = StateProvider<Duration>((ref) => Duration.zero);

/// Call the returned function each time a timestamp is needed.
final serverNowProvider = Provider<ServerNow>((ref) {
  final offset = ref.watch(clockOffsetProvider);
  return () => DateTime.now().toUtc().add(offset);
});

/// One-shot message for the home screen ("Tu as été retiré de l'expédition").
final homeMessageProvider = StateProvider<String?>((ref) => null);

/// Code coming from a deep link, to prefill the join sheet.
final pendingJoinCodeProvider = StateProvider<String?>((ref) => null);

final settingsSchemaProvider = FutureProvider<SettingsSchema>(
  (ref) => ref.watch(apiClientProvider).settingsSchema(),
);

final catalogProvider = FutureProvider<List<Mission>>(
  (ref) => ref.watch(apiClientProvider).catalog(),
);

/// `fr` or `en`, from the phone; French by default.
final languageProvider = StateProvider<String>((ref) => 'fr');
