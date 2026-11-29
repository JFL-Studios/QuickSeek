import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class QsToast extends StatelessWidget {
  const QsToast({super.key, required this.message, this.detail});

  final String message;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    return Material(
      color: c.linen,
      elevation: 4,
      shadowColor: c.bark.withValues(alpha: 0.16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QsRadii.small),
        side: BorderSide(color: c.beacon, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: QsSpace.m, vertical: QsSpace.s),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: c.beacon, shape: BoxShape.circle),
            ),
            const SizedBox(width: QsSpace.s),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: text.labelLarge),
                  if (detail != null) Text(detail!, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
