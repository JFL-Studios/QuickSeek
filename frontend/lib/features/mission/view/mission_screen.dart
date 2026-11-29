import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/rules.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/detection/object_detector.dart';
import '../../../data/detection/recognition_engine.dart';
import '../../../data/models/mission.dart';
import '../../../logic/contracts.dart';
import '../../../logic/game_state.dart';
import '../../../logic/providers.dart';
import 'mission_camera_view.dart';

class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key});

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen> with WidgetsBindingObserver {
  Timer? _unlockTimer;
  Timer? _deferredSubmitTimer;
  String? _trackedMissionId;
  String? _startedCameraMissionId;
  String? _autoSubmittedMissionId;
  late final RecognitionEngine _engine;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _engine = ref.read(recognitionEngineProvider);
    _engine.addListener(_onEngineChanged);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_engine.isCameraAvailable) return;
    if (state == AppLifecycleState.inactive) _engine.pauseCamera();
    if (state == AppLifecycleState.resumed) _engine.resumeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _engine.removeListener(_onEngineChanged);
    if (_engine.isCameraAvailable) {
      unawaited(_engine.stopMission());
    }
    _unlockTimer?.cancel();
    _deferredSubmitTimer?.cancel();
    super.dispose();
  }

  void _onEngineChanged() {
    if (!mounted) return;
    setState(() {});
    final match = _engine.state.match;
    if (match != null) {
      _triggerAutoSubmit(match);
    }
  }

  void _ensureMissionStarted(Mission mission) {
    if (!_engine.isCameraAvailable || _startedCameraMissionId == mission.id) return;
    _startedCameraMissionId = mission.id;
    _autoSubmittedMissionId = null;
    _deferredSubmitTimer?.cancel();
    unawaited(_engine.startMission(mission));
  }

  void _triggerAutoSubmit(DetectionMatch match) {
    final game = ref.read(gameControllerProvider);
    final round = game?.round;
    if (round == null || _autoSubmittedMissionId == round.mission.id) return;

    final serverNow = ref.read(serverNowProvider);
    final remaining = round.startedAt.add(Rules.minCompletionDelay).difference(serverNow());
    if (remaining > Duration.zero) {
      _deferredSubmitTimer?.cancel();
      _deferredSubmitTimer = Timer(remaining + const Duration(milliseconds: 50), () {
        if (mounted) _triggerAutoSubmit(match);
      });
      return;
    }

    _autoSubmittedMissionId = round.mission.id;
    unawaited(ref.read(missionControllerProvider.notifier).validate(match: match));
  }

  void _scheduleUnlockIfNeeded(String missionId, DateTime startedAt, ServerNow serverNow) {
    if (_trackedMissionId == missionId) return;
    _trackedMissionId = missionId;
    _unlockTimer?.cancel();
    final remaining = startedAt.add(Rules.minCompletionDelay).difference(serverNow());
    if (remaining > Duration.zero) {
      _unlockTimer = Timer(remaining + const Duration(milliseconds: 50), () {
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _openMoreSheet(GameState game) async {
    await showQsSheet<void>(
      context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(QsSpace.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('OPTIONS', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: QsSpace.l),
            if (game.isHost) ...[
              QsSecondaryButton(
                label: 'Passer la balise',
                icon: LucideIcons.skipForward,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  final ok = await showQsConfirm(
                    context,
                    title: 'Passer la balise ?',
                    message: 'Cette balise se terminera immédiatement pour toute l’équipe.',
                    confirmLabel: 'Passer',
                  );
                  if (!ok || !mounted) return;
                  try {
                    await ref.read(gameControllerProvider.notifier).skip();
                  } on ApiException catch (e) {
                    if (mounted && !e.endsSession) showQsMessage(context, e.userMessage);
                  }
                },
              ),
              const SizedBox(height: QsSpace.s),
              QsSecondaryButton(
                label: "Terminer l'expédition",
                icon: LucideIcons.flag,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  final ok = await showQsConfirm(
                    context,
                    title: "Terminer l'expédition ?",
                    message: 'La partie prendra fin immédiatement et affichera le sommet.',
                    confirmLabel: 'Terminer',
                  );
                  if (!ok || !mounted) return;
                  try {
                    await ref.read(gameControllerProvider.notifier).end();
                  } on ApiException catch (e) {
                    if (mounted && !e.endsSession) showQsMessage(context, e.userMessage);
                  }
                },
              ),
              const SizedBox(height: QsSpace.s),
            ],
            QsSecondaryButton(
              label: "Quitter l'expédition",
              icon: LucideIcons.logOut,
              onPressed: () async {
                Navigator.of(ctx).pop();
                final ok = await showQsConfirm(
                  context,
                  title: "Quitter l'expédition ?",
                  message: "Tu quitteras la partie en cours.",
                  confirmLabel: 'Quitter',
                );
                if (ok && mounted) {
                  await ref.read(sessionControllerProvider.notifier).leave();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final game = ref.watch(gameControllerProvider);
    final missionState = ref.watch(missionControllerProvider);
    final serverNow = ref.watch(serverNowProvider);
    final lang = ref.watch(languageProvider);
    final round = game?.round;

    if (game == null || round == null) {
      return const QsScreen(scroll: false, child: Center(child: QsLogo(size: 72)));
    }

    _scheduleUnlockIfNeeded(round.mission.id, round.startedAt, serverNow);
    _ensureMissionStarted(round.mission);
    final engineState = _engine.state;
    final useLiveCamera =
        _engine.isCameraAvailable && engineState.mode != RecognitionMode.unsupported;
    final isMotionMission = engineState.mode == RecognitionMode.motion;
    final elapsed = serverNow().difference(round.startedAt);
    final canSubmit =
        elapsed >= Rules.minCompletionDelay &&
        missionState.status != MissionSubmitStatus.sending &&
        missionState.status != MissionSubmitStatus.accepted;
    final myPoints = game.myScore?.score ?? 0;
    final hint = round.mission.hint.of(lang);

    return PopScope(
      canPop: false,
      child: QsScreen(
        scroll: false,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // Top HUD bar.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                QsSpace.screen,
                QsSpace.m,
                QsSpace.screen,
                QsSpace.s,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: QsSpace.m, vertical: QsSpace.s),
                    decoration: BoxDecoration(
                      color: c.linen,
                      borderRadius: BorderRadius.circular(QsRadii.small),
                      border: Border.all(color: c.kraft, width: 1.5),
                    ),
                    child: Text(
                      'BALISE ${round.number} / ${round.totalRounds}',
                      style: QsType.display(18, weight: 800, color: c.bark),
                    ),
                  ),
                  const Spacer(),
                  QsTimerRing(
                    endsAt: round.endsAt,
                    total: Duration(seconds: game.settings.roundDurationSec),
                    now: serverNow,
                    size: 56,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: QsSpace.m, vertical: QsSpace.s),
                    decoration: BoxDecoration(
                      color: c.linen,
                      borderRadius: BorderRadius.circular(QsRadii.small),
                      border: Border.all(color: c.kraft, width: 1.5),
                    ),
                    child: Text(
                      '$myPoints PTS',
                      style: QsType.display(18, weight: 800, color: c.beaconText),
                    ),
                  ),
                  const SizedBox(width: QsSpace.s),
                  QsIconButton(
                    icon: LucideIcons.ellipsisVertical,
                    label: 'Plus',
                    onPressed: () => _openMoreSheet(game),
                  ),
                ],
              ),
            ),

            // Live camera viewport (or Phase 1 no-camera viewfinder) + floating toasts.
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (useLiveCamera)
                    MissionCameraView(
                      engine: _engine,
                      onRetry: () => _engine.startMission(round.mission),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.all(QsSpace.xxl),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: CustomPaint(
                          painter: _ViewfinderPainter(c.kraft),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.compass, size: 40, color: c.muted),
                                const SizedBox(height: QsSpace.s),
                                Text(
                                  'Trouve-le autour de toi',
                                  style: text.bodyLarge?.copyWith(color: c.muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (game.toasts.isNotEmpty)
                    Positioned(
                      top: QsSpace.s,
                      left: QsSpace.screen,
                      right: QsSpace.screen,
                      child: Column(
                        children: [
                          for (final toast in game.toasts.take(2))
                            Padding(
                              padding: const EdgeInsets.only(bottom: QsSpace.xs),
                              child: QsToast(message: toast.message, detail: toast.detail),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Bottom linen mission panel.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                QsSpace.screen,
                QsSpace.l,
                QsSpace.screen,
                QsSpace.l,
              ),
              decoration: BoxDecoration(
                color: c.linen,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(QsRadii.card)),
                border: Border(top: BorderSide(color: c.kraft, width: 1.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        isMotionMission ? 'DÉFI MOUVEMENT' : 'PROCHAINE BALISE',
                        style: text.labelSmall?.copyWith(color: c.beaconText),
                      ),
                      const Spacer(),
                      if (isMotionMission && engineState.targetReps > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: QsSpace.m,
                            vertical: QsSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: c.forest,
                            borderRadius: BorderRadius.circular(QsRadii.small),
                          ),
                          child: Text(
                            '${engineState.completedReps} / ${engineState.targetReps}',
                            style: QsType.display(18, weight: 800, color: c.linen),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: QsSpace.xs),
                  Text(round.mission.label.of(lang).toUpperCase(), style: text.headlineMedium),
                  if (hint.isNotEmpty) ...[
                    const SizedBox(height: QsSpace.xs),
                    Text(hint, style: text.bodyMedium?.copyWith(color: c.muted)),
                  ],
                  if (isMotionMission && engineState.targetReps > 0) ...[
                    const SizedBox(height: QsSpace.m),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(QsRadii.small),
                      child: LinearProgressIndicator(
                        value: engineState.stability,
                        minHeight: 10,
                        color: c.forest,
                        backgroundColor: c.kraft,
                      ),
                    ),
                  ],
                  if (round.completions.isNotEmpty) ...[
                    const SizedBox(height: QsSpace.m),
                    Row(
                      children: [
                        for (final comp in round.completions.take(5))
                          Padding(
                            padding: const EdgeInsets.only(right: QsSpace.xs),
                            child: QsAvatar(name: comp.nickname, size: 28),
                          ),
                        const SizedBox(width: QsSpace.xs),
                        Text(
                          round.completions.length == 1
                              ? '1 trouvaille'
                              : '${round.completions.length} trouvailles',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ],
                  if (missionState.status == MissionSubmitStatus.rejected &&
                      missionState.message != null) ...[
                    const SizedBox(height: QsSpace.s),
                    Text(
                      missionState.message!,
                      style: text.bodyMedium?.copyWith(color: c.beaconText),
                    ),
                  ],
                  const SizedBox(height: QsSpace.m),
                  if (useLiveCamera)
                    _AutoDetectionStatus(
                      missionStatus: missionState.status,
                      engineState: engineState,
                    )
                  else
                    QsPrimaryButton(
                      label: missionState.status == MissionSubmitStatus.sending
                          ? 'Envoi de ta trouvaille…'
                          : 'Valider la trouvaille',
                      icon: LucideIcons.check,
                      loading: missionState.status == MissionSubmitStatus.sending,
                      onPressed: canSubmit
                          ? () => ref.read(missionControllerProvider.notifier).validate()
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoDetectionStatus extends StatelessWidget {
  const _AutoDetectionStatus({required this.missionStatus, required this.engineState});

  final MissionSubmitStatus missionStatus;
  final LiveRecognitionState engineState;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final (IconData icon, String label, Color bg, Color fg) = switch (missionStatus) {
      MissionSubmitStatus.sending => (
        LucideIcons.loader,
        'Envoi de ta trouvaille…',
        c.forest,
        c.linen,
      ),
      MissionSubmitStatus.accepted => (
        LucideIcons.circleCheck,
        'Trouvaille validée !',
        c.forest,
        c.linen,
      ),
      _ =>
        engineState.isStarting
            ? (LucideIcons.camera, 'Démarrage de la caméra…', c.sand, c.bark)
            : (
                engineState.mode == RecognitionMode.motion
                    ? LucideIcons.activity
                    : LucideIcons.scanSearch,
                engineState.mode == RecognitionMode.motion
                    ? 'Validation automatique dès les répétitions complétées'
                    : 'Validation automatique dès que l’objet est reconnu',
                c.sand,
                c.bark,
              ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: QsSpace.l, vertical: QsSpace.m),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(QsRadii.button),
        border: Border.all(color: c.kraft, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: QsSpace.s),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewfinderPainter extends CustomPainter {
  const _ViewfinderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const len = 28.0;
    final w = size.width;
    final h = size.height;

    canvas
      ..drawLine(const Offset(0, len), Offset.zero, paint)
      ..drawLine(Offset.zero, const Offset(len, 0), paint)
      ..drawLine(Offset(w - len, 0), Offset(w, 0), paint)
      ..drawLine(Offset(w, 0), Offset(w, len), paint)
      ..drawLine(Offset(0, h - len), Offset(0, h), paint)
      ..drawLine(Offset(0, h), Offset(len, h), paint)
      ..drawLine(Offset(w - len, h), Offset(w, h), paint)
      ..drawLine(Offset(w, h), Offset(w, h - len), paint);
  }

  @override
  bool shouldRepaint(_ViewfinderPainter oldDelegate) => oldDelegate.color != color;
}
