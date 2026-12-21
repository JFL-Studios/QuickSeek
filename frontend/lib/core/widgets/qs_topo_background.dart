import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class QsTopoBackground extends StatelessWidget {
  const QsTopoBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      IgnorePointer(
        child: CustomPaint(painter: _TopoPainter(context.qs.kraft.withValues(alpha: 0.35))),
      ),
      child,
    ],
  );
}

class _TopoPainter extends CustomPainter {
  const _TopoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    final w = size.width;
    final h = size.height;
    for (var i = 0; i < 6; i++) {
      final y = h * (0.12 + i * 0.16);
      final path = Path()
        ..moveTo(-20, y)
        ..cubicTo(w * 0.25, y - 34 + (i % 2) * 20, w * 0.65, y + 36 - (i % 3) * 14, w + 20, y - 8);
      canvas.drawPath(path, paint);
    }

    // Subtle concentric contour rings in the top-right corner.
    final center = Offset(w * 0.92, h * 0.08);
    for (final r in const [56.0, 92.0, 132.0]) {
      canvas.drawOval(Rect.fromCenter(center: center, width: r * 1.4, height: r), paint);
    }
  }

  @override
  bool shouldRepaint(_TopoPainter oldDelegate) => oldDelegate.color != color;
}
