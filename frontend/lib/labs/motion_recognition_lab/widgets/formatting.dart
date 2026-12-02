/// Formats d'affichage communs aux widgets du labo mouvements.
library;

/// `Duration(milliseconds: 2350)` → `2,4 s`
String seconds(Duration duration) =>
    '${(duration.inMilliseconds / 1000).toStringAsFixed(1).replaceAll('.', ',')} s';

/// `Duration(microseconds: 51200)` → `51 ms`
String milliseconds(Duration duration) => '${duration.inMilliseconds} ms';
