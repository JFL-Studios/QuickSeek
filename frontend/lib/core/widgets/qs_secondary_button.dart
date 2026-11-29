import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../utils/haptics.dart';

class QsSecondaryButton extends StatefulWidget {
  const QsSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  State<QsSecondaryButton> createState() => _QsSecondaryButtonState();
}

class _QsSecondaryButtonState extends State<QsSecondaryButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final fg = _enabled ? c.bark : c.muted;
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 90),
      child: Material(
        color: c.linen,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QsRadii.button),
          side: BorderSide(color: c.kraft, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _enabled
              ? () {
                  QsHaptics.light();
                  widget.onPressed?.call();
                }
              : null,
          onHighlightChanged: (v) {
            if (_enabled && mounted) setState(() => _pressed = v);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: QsSpace.l, vertical: QsSpace.m),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: c.forest),
                    )
                  else if (widget.icon != null)
                    Icon(widget.icon, size: 18, color: fg),
                  if (widget.loading || widget.icon != null) const SizedBox(width: QsSpace.s),
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
