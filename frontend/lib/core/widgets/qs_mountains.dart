import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';

class QsMountains extends StatefulWidget {
  const QsMountains({super.key, required this.podium, this.animate = true});

  final List<(String name, String value)> podium;
  final bool animate;

  @override
  State<QsMountains> createState() => _QsMountainsState();
}

class _QsMountainsState extends State<QsMountains> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: widget.animate ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.podium.isEmpty) return const SizedBox.shrink();
    final c = context.qs;
    final text = Theme.of(context).textTheme;

    // Order visually as [2nd, 1st, 3rd] when available.
    final slots = <(int rank, (String, String)? entry, double height)>[
      if (widget.podium.length > 1) (2, widget.podium[1], 108),
      (1, widget.podium[0], 148),
      if (widget.podium.length > 2) (3, widget.podium[2], 84),
    ];

    return AnimatedBuilder(
      animation: CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
      builder: (_, _) {
        final factor = _ctrl.value;
        return SizedBox(
          height: 224,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (rank, entry, h) in slots)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: QsSpace.xs),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (rank == 1)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: QsSpace.s, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.beacon,
                              borderRadius: BorderRadius.circular(QsRadii.small),
                            ),
                            child: Text(
                              '1ER',
                              style: QsType.display(16, weight: 900, color: c.bark),
                            ),
                          ),
                        const SizedBox(height: QsSpace.xs),
                        Text(
                          entry!.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: text.labelLarge,
                        ),
                        Text(
                          entry.$2,
                          style: QsType.display(
                            20,
                            weight: 800,
                            color: rank == 1 ? c.beaconText : c.muted,
                          ),
                        ),
                        const SizedBox(height: QsSpace.xs),
                        SizedBox(
                          height: h * factor,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _PeakPainter(
                              color: rank == 1 ? c.forest : c.kraft,
                              capColor: c.linen.withValues(alpha: rank == 1 ? 0.22 : 0.4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PeakPainter extends CustomPainter {
  const _PeakPainter({required this.color, required this.capColor});

  final Color color;
  final Color capColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 2) return;
    final peak = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.5, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(peak, Paint()..color = color);

    final cap = Path()
      ..moveTo(size.width * 0.34, size.height * 0.32)
      ..lineTo(size.width * 0.5, 0)
      ..lineTo(size.width * 0.66, size.height * 0.32)
      ..lineTo(size.width * 0.5, size.height * 0.24)
      ..close();
    canvas.drawPath(cap, Paint()..color = capColor);
  }

  @override
  bool shouldRepaint(_PeakPainter oldDelegate) => oldDelegate.color != color;
}
