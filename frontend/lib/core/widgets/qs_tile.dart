import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import '../utils/haptics.dart';

class QsTile extends StatefulWidget {
  const QsTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;

  @override
  State<QsTile> createState() => _QsTileState();
}

class _QsTileState extends State<QsTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final bg = widget.primary ? c.forest : c.linen;
    final fg = widget.primary ? c.linen : c.bark;
    final sub = widget.primary ? c.linen.withValues(alpha: 0.85) : c.muted;
    final mountain = widget.primary
        ? c.linen.withValues(alpha: 0.12)
        : c.kraft.withValues(alpha: 0.28);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 90),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QsRadii.tile),
          side: widget.primary ? BorderSide.none : BorderSide(color: c.kraft, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap == null
              ? null
              : () {
                  QsHaptics.light();
                  widget.onTap?.call();
                },
          onHighlightChanged: (v) {
            if (widget.onTap != null && mounted) setState(() => _pressed = v);
          },
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _MountainAccentPainter(mountain))),
              Padding(
                padding: const EdgeInsets.all(QsSpace.screen),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: widget.primary ? c.linen.withValues(alpha: 0.16) : c.sand,
                        borderRadius: BorderRadius.circular(QsRadii.small),
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.primary ? c.linen : c.forest,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: QsSpace.l),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title.toUpperCase(),
                            style: QsType.display(26, weight: 800, color: fg),
                          ),
                          const SizedBox(height: QsSpace.xs),
                          Text(widget.subtitle, style: text.bodyMedium?.copyWith(color: sub)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MountainAccentPainter extends CustomPainter {
  const _MountainAccentPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width * 0.56, size.height)
      ..lineTo(size.width * 0.72, size.height * 0.38)
      ..lineTo(size.width * 0.84, size.height * 0.68)
      ..lineTo(size.width * 0.93, size.height * 0.48)
      ..lineTo(size.width, size.height * 0.72)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_MountainAccentPainter oldDelegate) => oldDelegate.color != color;
}
