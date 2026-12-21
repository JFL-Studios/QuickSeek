import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../utils/haptics.dart';

class QsIconButton extends StatelessWidget {
  const QsIconButton({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: c.linen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(QsRadii.small),
            side: BorderSide(color: c.kraft, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed == null
                ? null
                : () {
                    QsHaptics.light();
                    onPressed?.call();
                  },
            child: SizedBox(
              width: QsSpace.minTap,
              height: QsSpace.minTap,
              child: Icon(icon, size: 20, color: onPressed == null ? c.muted : c.bark),
            ),
          ),
        ),
      ),
    );
  }
}
