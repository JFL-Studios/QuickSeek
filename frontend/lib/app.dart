import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'core/theme/qs_theme.dart';
import 'core/widgets/widgets.dart';
import 'logic/contracts.dart';
import 'logic/providers.dart';
import 'router.dart';

class QuickSeekApp extends ConsumerWidget {
  const QuickSeekApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Screen stays on while a session is active.
    ref.listen(sessionControllerProvider.select((s) => s != null), (_, active) {
      unawaited(WakelockPlus.toggle(enable: active).catchError((Object _) {}));
    });
    return MaterialApp.router(
      title: 'QuickSeek',
      debugShowCheckedModeBanner: false,
      theme: buildQsTheme(),
      // One language for the interface and for the server's texts.
      locale: Locale(ref.watch(languageProvider)),
      supportedLocales: S.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => Stack(
        children: [
          Positioned.fill(child: child ?? const SizedBox.shrink()),
          const Positioned(top: 0, left: 0, right: 0, child: _ReconnectOverlay()),
        ],
      ),
    );
  }
}

class _ReconnectOverlay extends ConsumerWidget {
  const _ReconnectOverlay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(sessionControllerProvider) != null;
    final phase = ref.watch(socketPhaseProvider);
    return SafeArea(
      bottom: false,
      child: QsReconnectBanner(visible: active && phase == SocketPhase.reconnecting),
    );
  }
}
