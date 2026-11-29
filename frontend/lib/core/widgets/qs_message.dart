import 'package:flutter/material.dart';

import '../theme/tokens.dart';

void showQsMessage(BuildContext context, String message) {
  final c = context.qs;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.linen),
        ),
        backgroundColor: c.bark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(QsRadii.small)),
      ),
    );
}
