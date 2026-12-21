import 'dart:async';

import 'package:flutter/material.dart';

class QsCountdownText extends StatefulWidget {
  const QsCountdownText({
    super.key,
    required this.target,
    required this.now,
    required this.builder,
  });

  final DateTime target;
  final DateTime Function() now;
  final Widget Function(BuildContext, Duration) builder;

  @override
  State<QsCountdownText> createState() => _QsCountdownTextState();
}

class _QsCountdownTextState extends State<QsCountdownText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final raw = widget.target.difference(widget.now());
    return widget.builder(context, raw.isNegative ? Duration.zero : raw);
  }
}
