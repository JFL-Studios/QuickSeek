import 'package:flutter/widgets.dart';

import '../../l10n/strings.dart';

/// "1:05". Rounds up so that "0:00" is only shown once the time is over.
String formatDuration(Duration value) {
  final seconds = value <= Duration.zero ? 0 : (value.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// "12,4 s" under one minute, "1 min 05 s" above.
String formatElapsed(int ms) {
  final safe = ms < 0 ? 0 : ms;
  if (safe < 60000) {
    final tenths = safe ~/ 100;
    final separator = S.current.code == 'en' ? '.' : ',';
    return '${tenths ~/ 10}$separator${tenths % 10} s';
  }
  final seconds = safe ~/ 1000;
  return '${seconds ~/ 60} min ${(seconds % 60).toString().padLeft(2, '0')} s';
}

/// "1er" / "1st", in the app language.
String ordinal(int value) => S.current.ordinal(value);

/// One or two uppercase initials, "?" for a blank name. Grapheme safe.
String initials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '?';
  final picked = words.length == 1 ? [words.first] : [words.first, words.last];
  return picked.map((w) => w.characters.first).join().toUpperCase();
}
