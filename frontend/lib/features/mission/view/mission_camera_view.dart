import 'package:quickseek/recognition/camera_frames/camera_frames.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';
import 'package:quickseek/recognition/object_recognition/object_recognition.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/detection/recognition_engine.dart';

/// Live camera viewport styled with Exploration theme tokens.
///
/// Renders either:
/// - object recognition (with ImageNet center analysis square when needed), or
/// - motion recognition (with [PoseOverlay] and the "Tu es bien détecté !" pill).
class MissionCameraView extends StatelessWidget {
  const MissionCameraView({required this.engine, required this.onRetry, super.key});

  final RecognitionEngine engine;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final state = engine.state;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: QsSpace.screen, vertical: QsSpace.s),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(QsRadii.card),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.bark,
            borderRadius: BorderRadius.circular(QsRadii.card),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (state.mode == RecognitionMode.error)
                _CameraError(
                  message: state.errorMessage ?? context.l10n.cameraError,
                  onRetry: onRetry,
                )
              else
                ValueListenableBuilder(
                  valueListenable: engine.cameraController,
                  builder: (context, controller, _) {
                    if (controller == null || !controller.value.isInitialized) {
                      return Center(child: CircularProgressIndicator(color: c.linen));
                    }
                    final preview = state.mode == RecognitionMode.motion
                        ? CameraPreview(
                            controller,
                            child: PoseOverlay(
                              pose: state.pose,
                              boneColor: c.forest,
                              pointColor: c.beacon,
                            ),
                          )
                        : CameraPreview(
                            controller,
                            child: state.showAnalysisRegion ? const _AnalysisSquareOverlay() : null,
                          );
                    return Center(child: preview);
                  },
                ),

              // Motion detection guidance + "Tu es bien détecté !" pop-up.
              if (state.mode == RecognitionMode.motion)
                _MotionStatusPill(
                  poseQuality: state.poseQuality,
                  showDetectedBanner: state.showDetectedPopup,
                ),

              // Camera switch button (top-right).
              if (state.mode == RecognitionMode.object || state.mode == RecognitionMode.motion)
                Positioned(
                  top: QsSpace.m,
                  right: QsSpace.m,
                  child: Material(
                    color: c.bark.withValues(alpha: 0.65),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: context.l10n.switchCamera,
                      icon: Icon(LucideIcons.switchCamera, color: c.linen, size: 20),
                      onPressed: engine.switchLens,
                    ),
                  ),
                ),

              // Live lock-on progress bar at the bottom edge of the camera frame.
              if (state.mode == RecognitionMode.object && state.stability > 0)
                Positioned(
                  left: QsSpace.l,
                  right: QsSpace.l,
                  bottom: QsSpace.m,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(QsRadii.small),
                    child: LinearProgressIndicator(
                      value: state.stability,
                      minHeight: 8,
                      color: c.forest,
                      backgroundColor: c.linen.withValues(alpha: 0.35),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalysisSquareOverlay extends StatelessWidget {
  const _AnalysisSquareOverlay();

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = imageNetAnalysisRegionFraction * constraints.biggest.shortestSide;
          return Center(
            child: Container(
              width: side,
              height: side,
              alignment: Alignment.topCenter,
              decoration: BoxDecoration(
                border: Border.all(color: c.linen.withValues(alpha: 0.9), width: 2.5),
                borderRadius: BorderRadius.circular(QsRadii.small),
              ),
              child: Container(
                margin: const EdgeInsets.only(top: QsSpace.s),
                padding: const EdgeInsets.symmetric(horizontal: QsSpace.s, vertical: QsSpace.xs),
                decoration: BoxDecoration(
                  color: c.bark.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(QsRadii.small),
                ),
                child: Text(
                  context.l10n.fillSquare,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c.linen),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MotionStatusPill extends StatelessWidget {
  const _MotionStatusPill({required this.poseQuality, required this.showDetectedBanner});

  final PoseQualityStatus? poseQuality;
  final bool showDetectedBanner;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final quality = poseQuality;
    final showHint = quality != null && !quality.isReady;
    final visible = showDetectedBanner || showHint;

    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(QsSpace.l, QsSpace.m, 64, 0),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: visible ? 1 : 0,
            child: showDetectedBanner
                ? _PillBody(
                    background: c.forest.withValues(alpha: 0.92),
                    foreground: c.linen,
                    icon: LucideIcons.circleCheck,
                    text: context.l10n.youAreDetected,
                  )
                : (showHint
                      ? _PillBody(
                          background: c.bark.withValues(alpha: 0.82),
                          foreground: c.linen,
                          iconColor: c.beacon,
                          icon: LucideIcons.scan,
                          text: quality.hint,
                          stability: quality.stability,
                        )
                      : const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

class _PillBody extends StatelessWidget {
  const _PillBody({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.text,
    this.iconColor,
    this.stability,
  });

  final Color background;
  final Color foreground;
  final Color? iconColor;
  final IconData icon;
  final String text;
  final double? stability;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(QsRadii.tile),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: QsSpace.m, vertical: QsSpace.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: iconColor ?? foreground, size: 18),
                const SizedBox(width: QsSpace.s),
                Flexible(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (stability != null && stability! > 0) ...[
              const SizedBox(height: QsSpace.xs),
              SizedBox(
                width: 140,
                child: LinearProgressIndicator(
                  value: stability,
                  minHeight: 4,
                  color: c.beacon,
                  backgroundColor: foreground.withValues(alpha: 0.25),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(QsSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.cameraOff, size: 40, color: c.beacon),
            const SizedBox(height: QsSpace.m),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.linen),
            ),
            const SizedBox(height: QsSpace.l),
            QsSecondaryButton(
              label: context.l10n.retry,
              icon: LucideIcons.refreshCw,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
