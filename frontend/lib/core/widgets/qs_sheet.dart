import 'package:flutter/material.dart';

import '../theme/tokens.dart';

Future<T?> showQsSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  final c = context.qs;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.linen,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: QsSpace.s),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: c.kraft,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: QsSpace.xs),
          Flexible(child: builder(ctx)),
        ],
      ),
    ),
  );
}
