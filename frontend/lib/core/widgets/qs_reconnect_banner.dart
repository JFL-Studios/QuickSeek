import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../theme/tokens.dart';

class QsReconnectBanner extends StatelessWidget {
  const QsReconnectBanner({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, -1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Material(
            color: c.bark,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: QsSpace.l, vertical: QsSpace.s),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: c.beacon),
                  ),
                  const SizedBox(width: QsSpace.s),
                  Text(S.current.reconnecting, style: text.labelLarge?.copyWith(color: c.linen)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
