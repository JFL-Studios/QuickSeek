import 'package:material_ui/material_ui.dart';
import 'package:quickseek/recognition/motion_recognition/motion_recognition.dart';

/// Pop-up flottant au-dessus de l'aperçu caméra :
/// - guide le joueur tant que la détection n'est pas verrouillée
///   (ex. « Reculez pour montrer tout le corps ») ;
/// - affiche le pop-up vert « Tu es bien détecté ! » dès que les proportions
///   sont réalistes et stables, puis disparaît automatiquement.
class DetectionStatusPopup extends StatelessWidget {
  const DetectionStatusPopup({
    required this.poseQuality,
    required this.showDetectedBanner,
    super.key,
  });

  final PoseQualityStatus? poseQuality;
  final bool showDetectedBanner;

  @override
  Widget build(BuildContext context) {
    final quality = poseQuality;
    final showHint = quality != null && !quality.isReady;
    final visible = showDetectedBanner || showHint;

    return IgnorePointer(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: visible ? 1 : 0,
            child: showDetectedBanner
                ? const _StatusPill(
                    color: Color(0xE62E7D32),
                    icon: Icons.check_circle,
                    text: 'Tu es bien détecté !',
                  )
                : (showHint
                      ? _StatusPill(
                          color: const Color(0xCC212121),
                          icon: Icons.center_focus_weak,
                          iconColor: Colors.amberAccent,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.color,
    required this.icon,
    required this.text,
    this.iconColor = Colors.white,
    this.stability,
  });

  final Color color;
  final IconData icon;
  final Color iconColor;
  final String text;
  final double? stability;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    elevation: 4,
    borderRadius: BorderRadius.circular(24),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          if (stability != null && stability! > 0) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: 160,
              child: LinearProgressIndicator(
                value: stability,
                minHeight: 4,
                color: Colors.amberAccent,
                backgroundColor: Colors.white24,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
