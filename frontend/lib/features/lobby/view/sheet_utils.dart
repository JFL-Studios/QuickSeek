import 'package:flutter/material.dart';

/// Closes the sheet containing [context], and nothing else: the router may
/// already have removed it, or something may sit above it.
void closeOwnSheet(BuildContext context) {
  if (!context.mounted) return;
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  final navigator = Navigator.of(context);
  if (route.isCurrent) {
    navigator.pop();
  } else {
    navigator.removeRoute(route);
  }
}
