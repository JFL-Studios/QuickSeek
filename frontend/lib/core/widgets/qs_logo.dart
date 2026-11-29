import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class QsLogo extends StatefulWidget {
  const QsLogo({super.key, this.size = 40, this.animate = true});

  final double size;
  final bool animate;

  @override
  State<QsLogo> createState() => _QsLogoState();
}

class _QsLogoState extends State<QsLogo> with SingleTickerProviderStateMixin {
  AnimationController? _ctrl;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final svg = SvgPicture.asset(
      'assets/brand/logo.svg',
      width: widget.size,
      height: widget.size,
      semanticsLabel: 'QuickSeek',
    );
    final ctrl = _ctrl;
    if (ctrl == null) return svg;
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, child) => Transform.rotate(
        angle: math.sin(ctrl.value * math.pi * 2) * 0.08,
        child: child,
      ),
      child: svg,
    );
  }
}
