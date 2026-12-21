import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../theme/tokens.dart';
import 'qs_primary_button.dart';
import 'qs_secondary_button.dart';

Future<bool> showQsConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QsRadii.card),
        side: BorderSide(color: ctx.qs.kraft, width: 1.5),
      ),
      title: Text(title.toUpperCase()),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(QsSpace.l, 0, QsSpace.l, QsSpace.l),
      actions: [
        Row(
          children: [
            Expanded(
              child: QsSecondaryButton(
                label: S.current.cancel,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ),
            const SizedBox(width: QsSpace.s),
            Expanded(
              child: QsPrimaryButton(
                label: confirmLabel,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}
