import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'qs_topo_background.dart';

class QsScreen extends StatelessWidget {
  const QsScreen({
    super.key,
    required this.child,
    this.topo = true,
    this.bottom,
    this.scroll = true,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final bool topo;
  final Widget? bottom;
  final bool scroll;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    Widget body = scroll
        ? SingleChildScrollView(padding: padding, child: child)
        : Padding(padding: padding, child: child);

    if (bottom != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: body),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                QsSpace.screen,
                QsSpace.s,
                QsSpace.screen,
                QsSpace.l,
              ),
              child: bottom,
            ),
          ),
        ],
      );
    }

    final safe = SafeArea(bottom: bottom == null, child: body);
    return Scaffold(
      backgroundColor: c.sand,
      body: topo ? QsTopoBackground(child: safe) : safe,
    );
  }
}
