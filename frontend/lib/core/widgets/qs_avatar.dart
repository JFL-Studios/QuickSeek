import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import '../utils/format.dart';

class QsAvatar extends StatelessWidget {
  const QsAvatar({super.key, required this.name, this.size = 40, this.dimmed = false});

  final String name;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final palette = [
      (c.forest, c.linen),
      (c.beacon, c.bark),
      (c.bark, c.linen),
      (c.muted, c.linen),
    ];
    final hash = name.runes.fold<int>(0, (a, b) => a * 31 + b);
    final (bg, fg) = palette[hash.abs() % palette.length];
    return Opacity(
      opacity: dimmed ? 0.45 : 1,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Text(
          initials(name),
          style: QsType.display(size * 0.44, weight: 800, color: fg),
        ),
      ),
    );
  }
}
