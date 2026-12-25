import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  appTest('uses a side rail on wide screens and a bottom bar on phones', (tester) async {
    await pumpSignedIn(tester, server);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await pumpSignedIn(tester, server, size: const Size(400, 800));
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  appTest('shows the open item beside its list on large screens', (tester) async {
    await pumpSignedIn(tester, server, size: const Size(1280, 800));
    // Lists of ListTiles mark the open item as selected; job cards do so for screen readers.
    bool open(String title) {
      final tiles = tester.widgetList<ListTile>(
        find.ancestor(of: find.text(title), matching: find.byType(ListTile)),
      );
      if (tiles.isNotEmpty) return tiles.single.selected;
      return tester
          .widget<Semantics>(
            find
                .ancestor(
                  of: find.text(title),
                  matching: find.byWidgetPredicate(
                    (widget) => widget is Semantics && widget.properties.selected != null,
                  ),
                )
                .first,
          )
          .properties
          .selected!;
    }

    expect(find.text('Pick one from the list to see it here.'), findsOneWidget);

    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();
    expect(find.text('Pick one from the list to see it here.'), findsNothing);
    expect(find.text('Switch off mains'), findsOneWidget); // The job, beside the list.
    expect(open('Replace fuse board'), isTrue);
    expect(open('Outdoor lights'), isFalse);

    await tester.tap(find.text('Outdoor lights').first);
    await tester.pumpAndSettle();
    expect(find.text('Switch off mains'), findsNothing);
    expect(open('Outdoor lights'), isTrue);

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'Outdoor lights'), findsOneWidget);
    expect(find.text('Replace fuse board'), findsOneWidget); // The list stays.

    // Back closes the job; the one opened before it isn't stacked underneath.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Pick one from the list to see it here.'), findsOneWidget);

    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Greta Wolf'));
    await tester.pumpAndSettle();
    expect(find.text('Greta Wolf'), findsNWidgets(2));
    expect(open('Greta Wolf'), isTrue);
  });

  appTest('lists the team with their roles', (tester) async {
    await pumpSignedIn(tester, server);

    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();

    expect(find.text('Jonas Weber'), findsOneWidget);
    expect(find.text('Office'), findsOneWidget);
    expect(find.text('Worker'), findsOneWidget);
  });

  appTest('speaks German in the office screens', (tester) async {
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-1',
      locale: const Locale('de'),
    );

    expect(find.text('Aufträge'), findsWidgets);
    expect(find.text('Montag'), findsOneWidget);
    expect(find.text('14. Dezember'), findsOneWidget);
    expect(find.text('Geplant'), findsWidgets);
  });

  // Phones, and the list beside an open quote or invoice on a wide screen.
  for (final (language, size) in const [
    ('en', Size(360, 800)),
    ('de', Size(360, 800)),
    ('en', Size(1280, 800)),
    ('de', Size(1280, 800)),
  ]) {
    appTest('keeps each filter on one line: $language, ${size.width.toInt()} px', (tester) async {
      // The app's own font: the one tests use by default is far wider.
      final inter = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Inter-Medium.ttf'));
      await tester.runAsync(inter.load);
      await pumpApp(
        tester,
        server: server,
        tokens: MemoryTokenStore()..token = 'token-1',
        locale: Locale(language),
        size: size,
      );
      for (final path in ['/quotes', '/invoices']) {
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
        await tester.pumpAndSettle();
        final labels = find.descendant(
          of: find.byWidgetPredicate((widget) => widget is SegmentedButton),
          matching: find.byType(RichText),
        );
        expect(labels, findsNWidgets(4), reason: path);
        for (final label in tester.renderObjectList<RenderParagraph>(labels)) {
          final text = label.text.toPlainText();
          final boxes = label.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length),
          );
          expect(boxes.map((box) => box.top).toSet(), hasLength(1), reason: '$path: $text');
          // Shrunk a little at most, so it stays readable.
          final scale = label.getTransformTo(null).entry(0, 0);
          expect(scale, greaterThan(0.85), reason: '$path: $text');
        }
      }
    });
  }
}
