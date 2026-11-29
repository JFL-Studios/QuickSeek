import 'package:flutter/material.dart';

import '../theme/tokens.dart';

class QsMarquee extends StatefulWidget {
  const QsMarquee({super.key, required this.items});

  final List<String> items;

  @override
  State<QsMarquee> createState() => _QsMarqueeState();
}

class _QsMarqueeState extends State<QsMarquee> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final c = context.qs;
    final text = Theme.of(context).textTheme;

    Widget strip() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in widget.items)
          Container(
            margin: const EdgeInsets.only(right: QsSpace.s),
            padding: const EdgeInsets.symmetric(horizontal: QsSpace.m, vertical: QsSpace.xs + 2),
            decoration: BoxDecoration(
              color: c.linen,
              borderRadius: BorderRadius.circular(QsRadii.small),
              border: Border.all(color: c.kraft),
            ),
            child: Text(item.toUpperCase(), style: text.labelSmall?.copyWith(color: c.bark)),
          ),
      ],
    );

    return SizedBox(
      height: 34,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) => FractionalTranslation(
            translation: Offset(-_ctrl.value * 0.5, 0),
            child: child,
          ),
          child: OverflowBox(
            maxWidth: double.infinity,
            alignment: Alignment.centerLeft,
            child: Row(mainAxisSize: MainAxisSize.min, children: [strip(), strip()]),
          ),
        ),
      ),
    );
  }
}
