import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Every screen is checked with Flutter's accessibility guidelines: tap targets of at least
/// 48 px (Android) and 44 px (iOS), a label on everything tappable, and readable text contrast.
/// Each screen must also lay out without overflowing, in German and with large text.
void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer()
      ..addQuote('quote-1', site: 'site-shop', number: '2026-0001', status: 'sent')
      ..addInvoice('inv-1', jobId: 'job-fuse', status: 'issued', number: '2026-0001');
  });

  const ownerScreens = [
    '/jobs',
    '/jobs/new',
    '/jobs/job-fuse',
    '/jobs/job-fuse/edit',
    '/customers',
    '/customers/new',
    '/customers/cust-hoffmann',
    '/customers/cust-hoffmann/edit',
    '/quotes',
    '/quotes/new',
    '/quotes/quote-1',
    '/invoices',
    '/invoices/inv-1',
    '/team',
    '/company',
    '/notifications',
    '/map',
  ];
  const workerScreens = ['/jobs', '/jobs/job-fuse', '/notifications', '/map'];

  /// Problems on the screen as it is now: layout errors and failed guidelines.
  Future<List<String>> check(WidgetTester tester, {bool guidelines = true}) async {
    final problems = <String>[];
    if (tester.takeException() case final error?) {
      problems.add(error.toString().split('\n').first);
    }
    if (!guidelines) return problems;
    for (final guideline in [
      androidTapTargetGuideline,
      iOSTapTargetGuideline,
      labeledTapTargetGuideline,
      textContrastGuideline,
    ]) {
      final result = await guideline.evaluate(tester);
      if (!result.passed) problems.add(result.reason ?? guideline.description);
    }
    return problems;
  }

  /// Opens each of [screens] in turn and lists what [check] finds on each.
  Future<List<String>> checkScreens(
    WidgetTester tester,
    List<String> screens, {
    bool guidelines = true,
  }) async {
    final problems = <String>[];
    for (final screen in screens) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(screen);
      await tester.pumpAndSettle();
      // Down the whole screen, as lists build what's below only when it's scrolled to.
      final pages = find.byWidgetPredicate(
        (widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down,
      );
      for (var step = 0; ; step++) {
        for (final problem in await check(tester, guidelines: guidelines)) {
          problems.add('$screen (scrolled $step): $problem');
        }
        final page = pages.evaluate().isEmpty
            ? null
            : tester.state<ScrollableState>(pages.last).position;
        if (page == null || page.pixels >= page.maxScrollExtent) break;
        page.jumpTo((page.pixels + 400).clamp(0, page.maxScrollExtent));
        await tester.pumpAndSettle();
      }
    }
    return problems;
  }

  Future<void> start(
    WidgetTester tester, {
    required bool worker,
    required Size size,
    bool dark = false,
    bool german = false,
    double textScale = 1,
  }) async {
    tester.platformDispatcher.platformBrightnessTestValue = dark
        ? Brightness.dark
        : Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = worker ? 'token-2' : 'token-1',
      locale: german ? const Locale('de') : null,
      size: size,
    );
  }

  const phone = Size(400, 800);
  const desktop = Size(1000, 800);

  for (final worker in [false, true]) {
    final who = worker ? 'worker' : 'owner';
    final screens = worker ? workerScreens : ownerScreens;

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';
      appTest("meets the accessibility guidelines on the $who's screens, $theme", (tester) async {
        final semantics = tester.ensureSemantics();
        for (final size in [phone, desktop]) {
          await start(tester, worker: worker, size: size, dark: dark);
          expect(await checkScreens(tester, screens), isEmpty, reason: '$size');
        }
        semantics.dispose();
      });
    }

    appTest("lays out the $who's screens in German with large text", (tester) async {
      final semantics = tester.ensureSemantics();
      for (final size in [phone, desktop]) {
        for (final textScale in [1.5, 2.0]) {
          await start(tester, worker: worker, size: size, german: true, textScale: textScale);
          // Tap targets only grow with the text; the layout is what large text can break.
          expect(
            await checkScreens(tester, screens, guidelines: false),
            isEmpty,
            reason: '$size, text ×$textScale',
          );
        }
      }
      semantics.dispose();
    });
  }

  appTest('meets the guidelines on the sign-in screen, also with large text', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final textScale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      await pumpApp(tester, server: server, tokens: MemoryTokenStore(), size: phone);
      expect(await check(tester), isEmpty, reason: 'text ×$textScale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    semantics.dispose();
  });

  appTest('lays out the material dialog in German with large text', (tester) async {
    await start(tester, worker: true, size: phone, german: true, textScale: 2);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/jobs/job-fuse');
    await tester.pumpAndSettle();
    final add = find.text('Material hinzufügen');
    await tester.scrollUntilVisible(add, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(await check(tester, guidelines: false), isEmpty);
  });
}
