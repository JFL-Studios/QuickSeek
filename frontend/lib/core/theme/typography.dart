import 'package:flutter/material.dart';

abstract final class QsType {
  /// Big Shoulders Display. Callers uppercase their text.
  static TextStyle display(double size, {int weight = 800, Color? color, double height = 1}) =>
      TextStyle(
        fontFamily: 'BigShouldersDisplay',
        fontSize: size,
        height: height,
        color: color,
        fontWeight: FontWeight.values[weight ~/ 100 - 1],
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );

  static TextStyle body(double size, {int weight = 400, Color? color, double? spacing}) =>
      TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        height: 1.35,
        color: color,
        letterSpacing: spacing,
        fontWeight: FontWeight.values[weight ~/ 100 - 1],
        fontVariations: [FontVariation('wght', weight.toDouble())],
      );

  static TextTheme textTheme(Color bark, Color muted) => TextTheme(
    displayLarge: display(50, weight: 900, color: bark),
    headlineMedium: display(40, weight: 900, color: bark),
    titleLarge: display(24, color: bark),
    titleMedium: body(16, weight: 600, color: bark),
    bodyLarge: body(15, color: bark),
    bodyMedium: body(14, color: bark),
    bodySmall: body(13, color: muted),
    labelLarge: body(15, weight: 700, color: bark),
    labelSmall: body(12, weight: 600, color: muted, spacing: 12 * 0.14),
  );
}
