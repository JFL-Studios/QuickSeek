import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class QsCard extends StatelessWidget {
  const QsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final radius = BorderRadius.circular(QsRadii.card);
    return Material(
      color: c.linen,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: c.kraft, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
