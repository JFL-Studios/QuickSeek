import 'package:flutter/material.dart';

/// Exploration colors. The only place where hex values may appear.
@immutable
class QsColors extends ThemeExtension<QsColors> {
  const QsColors({
    this.sand = const Color(0xFFF1E8D6),
    this.linen = const Color(0xFFFBF6EC),
    this.kraft = const Color(0xFFD8C6A3),
    this.forest = const Color(0xFF2E5E45),
    this.beacon = const Color(0xFFE07A2E),
    this.beaconText = const Color(0xFFB4561A),
    this.bark = const Color(0xFF2A2419),
    this.muted = const Color(0xFF6B6250),
  });

  final Color sand, linen, kraft, forest, beacon, beaconText, bark, muted;

  @override
  QsColors copyWith() => this;

  @override
  QsColors lerp(QsColors? other, double t) => this;
}

extension QsColorsContext on BuildContext {
  QsColors get qs => Theme.of(this).extension<QsColors>()!;
}

abstract final class QsRadii {
  static const small = 14.0;
  static const button = 18.0;
  static const tile = 22.0;
  static const card = 26.0;
}

/// 4 pt grid.
abstract final class QsSpace {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const screen = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const minTap = 44.0;
}
