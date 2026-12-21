import 'package:uuid/uuid.dart';

import '../core/utils/haptics.dart';
import '../data/api/api_error.dart';
import '../data/detection/object_detector.dart';
import '../data/models/session.dart';
import 'contracts.dart';
import 'providers.dart';

class MissionControllerImpl extends MissionController {
  static const _uuid = Uuid();

  @override
  MissionState build() {
    // Automatically reset whenever the active mission changes.
    ref.watch(gameControllerProvider.select((g) => g?.round?.mission.id));
    return const MissionState();
  }

  @override
  Future<void> validate({DetectionMatch? match}) async {
    if (state.status == MissionSubmitStatus.sending ||
        state.status == MissionSubmitStatus.accepted) {
      return;
    }
    final session = ref.read(sessionControllerProvider);
    final game = ref.read(gameControllerProvider);
    final round = game?.round;
    if (session == null || round == null) return;

    state = const MissionState(status: MissionSubmitStatus.sending);
    final missionId = round.mission.id;
    try {
      final resolved = match ?? await ref.read(objectDetectorProvider).detect(round.mission);
      final req = CompletionRequest(
        missionId: missionId,
        detectedClass: resolved.detectedClass,
        confidence: resolved.confidence,
        roundNumber: round.number,
        clientRequestId: _uuid.v4(),
      );
      final res = await ref.read(completionQueueProvider).enqueue(session.code, req);
      if (ref.read(gameControllerProvider)?.round?.mission.id != missionId) return;
      QsHaptics.success();
      state = MissionState(status: MissionSubmitStatus.accepted, result: res);
      if (!(ref.read(gameControllerProvider)?.iFoundCurrent ?? false)) {
        await ref.read(gameControllerProvider.notifier).refresh();
      }
    } on ApiException catch (e) {
      if (e.endsSession) {
        ref.read(sessionControllerProvider.notifier).endLocally(e.userMessage);
        return;
      }
      if (e.code == ApiErrorCode.roundNotActive || e.code == ApiErrorCode.missionMismatch) {
        try {
          await ref.read(gameControllerProvider.notifier).refresh();
        } catch (_) {}
      }
      if (ref.read(gameControllerProvider)?.round?.mission.id == missionId) {
        state = MissionState(status: MissionSubmitStatus.rejected, message: e.userMessage);
      }
    } catch (_) {
      if (ref.read(gameControllerProvider)?.round?.mission.id == missionId) {
        state = MissionState(
          status: MissionSubmitStatus.rejected,
          message: const ApiException(ApiErrorCode.unknown).userMessage,
        );
      }
    }
  }
}
