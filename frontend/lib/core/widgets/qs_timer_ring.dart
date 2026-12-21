import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import '../utils/format.dart';

class QsTimerRing extends StatefulWidget {
  const QsTimerRing({
    super.key,
    required this.endsAt,
    required this.total,
    required this.now,
    this.size = 64,
  });

  final DateTime endsAt;
  final Duration total;
  final DateTime Function() now;
  final double size;

  @override
  State<QsTimerRing> createState() => _QsTimerRingState();
}

class _QsTimerRingState extends State<QsTimerRing> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final raw = widget.endsAt.difference(widget.now());
    final remaining = raw.isNegative ? Duration.zero : raw;
    final totalMs = widget.total.inMilliseconds;
    final progress = totalMs <= 0 ? 0.0 : (remaining.inMilliseconds / totalMs).clamp(0.0, 1.0);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          trackColor: c.kraft,
          arcColor: remaining.inSeconds <= 10 ? c.beaconText : c.beacon,
        ),
        child: Center(
          child: Text(
            formatDuration(remaining),
            style: QsType.display(widget.size * 0.34, weight: 900, color: c.bark),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.trackColor, required this.arcColor});

  final double progress;
  final Color trackColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.09;
    final rect = Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..color = arcColor
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.arcColor != arcColor;
}
