import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

ThemeData buildQsTheme() {
  const c = QsColors();
  final text = QsType.textTheme(c.bark, c.muted);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: c.sand,
    textTheme: text,
    extensions: const [c],
    colorScheme: ColorScheme.light(
      primary: c.forest,
      onPrimary: c.linen,
      secondary: c.beacon,
      onSecondary: c.bark,
      surface: c.linen,
      onSurface: c.bark,
      onSurfaceVariant: c.muted,
      outline: c.kraft,
      outlineVariant: c.kraft,
      error: c.beaconText,
      onError: c.linen,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.linen,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(QsRadii.card)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.linen,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyLarge,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.linen,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QsRadii.button),
        borderSide: BorderSide(color: c.kraft, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QsRadii.button),
        borderSide: BorderSide(color: c.kraft, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(QsRadii.button),
        borderSide: BorderSide(color: c.forest, width: 2),
      ),
    ),
  );
}
