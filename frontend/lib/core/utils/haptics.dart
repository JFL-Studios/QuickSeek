import 'dart:async';

import 'package:flutter/services.dart';

abstract final class QsHaptics {
  static void light() => unawaited(HapticFeedback.lightImpact());
  static void medium() => unawaited(HapticFeedback.mediumImpact());

  /// Two beats, distinct from a simple tap.
  static void success() {
    unawaited(HapticFeedback.heavyImpact());
    unawaited(HapticFeedback.vibrate());
  }
}
