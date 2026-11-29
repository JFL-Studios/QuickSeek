/// Formats d'affichage communs aux widgets du labo.
library;

/// `0.823` → `82 %`
String percent(double value) => '${(value * 100).round()} %';

/// `Duration(milliseconds: 2350)` → `2,4 s`
String seconds(Duration duration) =>
    '${(duration.inMilliseconds / 1000).toStringAsFixed(1).replaceAll('.', ',')} s';

/// `Duration(microseconds: 23400)` → `23 ms`
String milliseconds(Duration duration) => '${duration.inMilliseconds} ms';
