import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quickseek/data/api/api_client.dart';
import 'package:quickseek/data/api/api_error.dart';
import 'package:quickseek/data/completion_queue.dart';
import 'package:quickseek/data/detection/simulated_detector.dart';
import 'package:quickseek/data/models/mission.dart';
import 'package:quickseek/data/models/session.dart';
import 'package:quickseek/data/socket/close_codes.dart';
import 'package:quickseek/data/storage/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const CompletionRequest(
        missionId: 'm1',
        detectedClass: 'cup',
        confidence: 1,
        roundNumber: 1,
        clientRequestId: 'req-1',
      ),
    );
  });

  test('decideClose maps all WS close codes accurately', () {
    expect(decideClose(WsCloseCodes.normal), isA<IgnoreClose>());
    expect(decideClose(WsCloseCodes.replaced), isA<IgnoreClose>());
    expect(decideClose(WsCloseCodes.slowConsumer), isA<ReconnectImmediately>());
    expect(decideClose(WsCloseCodes.goingAway), isA<ReconnectBackoff>());
    expect(decideClose(WsCloseCodes.serviceRestart), isA<ReconnectBackoff>());
    expect(decideClose(null), isA<ReconnectBackoff>());
    expect(decideClose(WsCloseCodes.unauthorized), isA<StopSession>());
    expect(decideClose(WsCloseCodes.sessionNotFound), isA<StopSession>());
    expect(decideClose(WsCloseCodes.sessionClosed), isA<StopSession>());
    final kicked = decideClose(WsCloseCodes.kicked);
    expect(kicked, isA<StopSession>());
    expect((kicked as StopSession).message, contains('retiré'));
  });

  test('SimulatedDetector returns modelClass with 1.0 confidence', () async {
    const detector = SimulatedDetector();
    const m = Mission(id: 'm1', modelClass: 'stop sign');
    final match = await detector.detect(m);
    expect(match.detectedClass, 'stop sign');
    expect(match.confidence, 1.0);
  });

  test('SessionStore roundtrip save/load/clear', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = SessionStore(prefs);
    expect(store.load(), isNull);

    const active = ActiveSession(code: 'K7QF3X', playerId: 'p1', token: 'secret');
    await store.save(active);
    expect(store.load(), active);

    await store.clear();
    expect(store.load(), isNull);
  });

  test('CompletionQueue persists, resolves on success, and prunes on mission change', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final api = _MockApiClient();
    const req = CompletionRequest(
      missionId: 'm1',
      detectedClass: 'cup',
      confidence: 1,
      roundNumber: 1,
      clientRequestId: 'uuid-1',
    );
    const expected = CompletionResult(
      completion: Completion(playerId: 'p1', nickname: 'Alice', rank: 1, points: 100),
      totalScore: 100,
      missionsFound: 1,
    );

    when(() => api.complete('K7QF3X', any())).thenAnswer((_) async => expected);
    final queue = CompletionQueue(prefs: prefs, api: api);
    final res = await queue.enqueue('K7QF3X', req);
    expect(res.totalScore, 100);
    expect(queue.pendingRequest, isNull);

    // Transient failure stays queued until pruned by a new mission.
    when(() => api.complete('K7QF3X', any())).thenThrow(const ApiException(ApiErrorCode.network));
    final pendingFuture = queue.enqueue('K7QF3X', req);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(queue.pendingRequest?.missionId, 'm1');
    queue.pruneForMission('m2');
    await expectLater(pendingFuture, throwsA(isA<ApiException>()));
    expect(queue.pendingRequest, isNull);
  });
}
