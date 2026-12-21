import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickseek/core/theme/qs_theme.dart';
import 'package:quickseek/data/models/session.dart';
import 'package:quickseek/features/home/view/home_screen.dart';
import 'package:quickseek/logic/contracts.dart';
import 'package:quickseek/logic/providers.dart';

class _FakeSessionController extends SessionController {
  @override
  ActiveSession? build() => null;
  @override
  Future<void> create(String nickname, {String preset = 'classic'}) async {}
  @override
  Future<void> join(String code, String nickname) async {}
  @override
  Future<SessionPreview> preview(String code) => Future.error(UnimplementedError());
  @override
  Future<ActiveSession?> findResumable() async => null;
  @override
  Future<void> resume(ActiveSession session) async {}
  @override
  Future<void> discard(ActiveSession session) async {}
  @override
  Future<void> leave() async {}
  @override
  void endLocally(String? message) {}
}

void main() {
  const steps = ['Forme ton équipe', "Découvre l'objectif", 'Réussis-le', 'Grimpe au classement'];
  final button = find.byKey(const ValueKey('how-to-play'));

  setUpAll(() async {
    // Real fonts: the default test font is far wider and would hide real layouts.
    for (final (family, file) in const [
      ('Inter', 'Inter.ttf'),
      ('BigShouldersDisplay', 'BigShouldersDisplay.ttf'),
    ]) {
      final bytes = File('assets/fonts/$file').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(400, 900),
    double textScale = 1,
    bool disableAnimations = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionControllerProvider.overrideWith(_FakeSessionController.new)],
        child: MaterialApp(
          theme: buildQsTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: disableAnimations,
            ),
            child: child!,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  /// The logo never stops moving: pumpAndSettle would time out.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapButton(WidgetTester tester) async {
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await settle(tester);
  }

  testWidgets('How to play is folded by default: only its button shows', (tester) async {
    await pumpHome(tester);

    expect(find.text('COMMENT JOUER'), findsOneWidget);
    for (final step in steps) {
      expect(find.text(step), findsNothing, reason: step);
    }
  });

  testWidgets('How to play unfolds, then folds again', (tester) async {
    await pumpHome(tester);

    await tapButton(tester);
    for (final step in steps) {
      expect(find.text(step), findsOneWidget, reason: step);
    }
    expect(find.text('Un objet à trouver'), findsOneWidget);
    expect(find.text('Un mouvement à faire'), findsOneWidget);

    await tapButton(tester);
    for (final step in steps) {
      expect(find.text(step), findsNothing, reason: step);
    }
  });

  testWidgets('a tap during the animation folds it back', (tester) async {
    await pumpHome(tester);

    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text(steps.first), findsOneWidget);

    await tester.tap(button);
    await settle(tester);
    expect(find.text(steps.first), findsNothing);
  });

  testWidgets('works without animations', (tester) async {
    await pumpHome(tester, disableAnimations: true);

    await tester.tap(button);
    await tester.pump();
    await tester.pump();
    expect(find.text(steps.last), findsOneWidget);

    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    expect(find.text(steps.last), findsNothing);
  });

  testWidgets('screen readers know it is a button and whether it is unfolded', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpHome(tester);

    Matcher state({required bool expanded}) => containsSemantics(
      label: 'COMMENT JOUER',
      isButton: true,
      hasTapAction: true,
      hasExpandedState: true,
      isExpanded: expanded,
    );
    expect(tester.getSemantics(button), state(expanded: false));
    await tapButton(tester);
    expect(tester.getSemantics(button), state(expanded: true));
    semantics.dispose();
  });

  testWidgets('its touch target is at least 44 px high', (tester) async {
    await pumpHome(tester);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
  });

  for (final (name, size, scale) in const [
    ('small phone', Size(360, 640), 1.0),
    ('small phone, large text', Size(360, 640), 1.3),
    ('tall phone', Size(412, 915), 1.0),
  ]) {
    testWidgets('unfolding brings the steps into view ($name)', (tester) async {
      await pumpHome(tester, size: size, textScale: scale);
      await tapButton(tester);

      final card = tester.getRect(find.ancestor(of: button, matching: find.byType(Material)).first);
      final top = tester.getTopLeft(button).dy;
      expect(top, greaterThanOrEqualTo(-0.5), reason: 'the button must stay on screen');
      if (card.height <= size.height) {
        expect(
          tester.getBottomLeft(find.textContaining('Le meilleur score atteint')).dy,
          lessThanOrEqualTo(size.height),
          reason: 'the last step must be on screen',
        );
      } else {
        expect(top, lessThanOrEqualTo(1), reason: 'a tall card starts at the top');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
