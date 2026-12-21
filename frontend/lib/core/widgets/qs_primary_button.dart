import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../utils/haptics.dart';

class QsPrimaryButton extends StatefulWidget {
  const QsPrimaryButton({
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
  State<QsPrimaryButton> createState() => _QsPrimaryButtonState();
}

class _QsPrimaryButtonState extends State<QsPrimaryButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 90),
      child: Material(
        color: _enabled ? c.forest : c.kraft,
        borderRadius: BorderRadius.circular(QsRadii.button),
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
          child: SizedBox(
            height: 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: QsSpace.l),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading)
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: c.linen),
                    )
                  else if (widget.icon != null)
                    Icon(widget.icon, size: 20, color: _enabled ? c.linen : c.muted),
                  if (widget.loading || widget.icon != null) const SizedBox(width: QsSpace.s),
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(color: _enabled ? c.linen : c.muted),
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
