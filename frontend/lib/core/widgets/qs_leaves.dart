import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class QsLeaves extends StatefulWidget {
  const QsLeaves({super.key});

  @override
  State<QsLeaves> createState() => _QsLeavesState();
}

class _QsLeavesState extends State<QsLeaves> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => CustomPaint(
          painter: _LeavesPainter(
            progress: _ctrl.value,
            primary: c.linen.withValues(alpha: 0.28),
            secondary: c.sand.withValues(alpha: 0.22),
          ),
        ),
      ),
    );
  }
}

class _LeavesPainter extends CustomPainter {
  const _LeavesPainter({required this.progress, required this.primary, required this.secondary});

  final double progress;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 10; i++) {
      final t = (progress + i * 0.13) % 1.0;
      final x = size.width * ((0.08 + i * 0.095) % 0.92) + math.sin(t * math.pi * 2 + i) * 14;
      final y = t * (size.height + 24) - 12;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * math.pi * 2 + i);
      final paint = Paint()..color = i.isEven ? primary : secondary;
      canvas.drawOval(const Rect.fromLTWH(-6, -3, 12, 6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LeavesPainter oldDelegate) => oldDelegate.progress != progress;
}
