import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DraggableScrollableSheet, Material;
import 'package:siteline/screens/map_screen.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<void> openMap(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Map of the day'));
    await tester.pumpAndSettle();
  }

  appTest('shows a worker the day\'s jobs on the map', (tester) async {
    await pumpSignedIn(tester, server, worker: true);
    await openMap(tester);

    expect(find.text('Mon, Dec 14, 2026'), findsOneWidget);
    expect(find.bySemanticsLabel('Replace fuse board'), findsOneWidget); // the pin
    expect(find.text('Replace fuse board'), findsOneWidget); // the list below
    expect(find.text('Socket check'), findsNothing); // next week
    expect(find.byType(PolylineLayer), findsNothing); // one stop: no route line
    // The map's credit stays clear of the stops sheet, as the licence asks.
    expect(
      tester.getBottomLeft(find.text('© OpenStreetMap contributors')).dy,
      lessThan(
        tester
            .getTopLeft(
              find
                  .descendant(
                    of: find.byType(DraggableScrollableSheet),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .dy,
      ),
    );

    await tester.tap(find.bySemanticsLabel('Replace fuse board'));
    await tester.pumpAndSettle();
    expect(find.text('Lindenstraße 12\n10969 Berlin'), findsOneWidget);
  });

  appTest('joins the day\'s stops with a route line, in the order they start', (tester) async {
    server
      ..addSite(
        'cust-hoffmann',
        id: 'site-bakery',
        street: 'Bergmannstraße 3',
        city: 'Berlin',
        latitude: 52.49,
        longitude: 13.39,
      )
      ..addJob('job-oven', 'Oven socket', site: 'site-bakery', start: DateTime(2026, 12, 14, 11));
    await pumpSignedIn(tester, server);
    await openMap(tester);

    final line = tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines.single;
    expect(line.points, hasLength(2));
    expect(find.bySemanticsLabel('Oven socket'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Replace fuse board')).dy,
      lessThan(tester.getTopLeft(find.text('Oven socket')).dy),
    );
  });

  appTest('moves through the days, and lists jobs without a location under the map', (
    tester,
  ) async {
    await pumpSignedIn(tester, server);
    await openMap(tester);

    await tester.tap(find.byTooltip('Next day'));
    await tester.pumpAndSettle();
    expect(find.text('Tue, Dec 15, 2026'), findsOneWidget);
    expect(find.text('No jobs on this day.'), findsOneWidget);

    await tester.tap(find.byTooltip('Next day'));
    await tester.pumpAndSettle();
    expect(find.text('Outdoor lights'), findsOneWidget);
    expect(find.textContaining('Not on the map'), findsOneWidget);
    expect(find.bySemanticsLabel('Outdoor lights'), findsNothing);
  });

  appTest('hands the job report to the platform, in the app\'s language', (tester) async {
    await pumpSignedIn(tester, server, worker: true);
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Job report'));
    await tester.pumpAndSettle();

    final request = server.requests.last;
    expect(request.url.path, '/api/jobs/job-fuse/report');
    expect(request.url.queryParameters['locale'], 'en');
    final (pdf, fileName) = server.sharedPdfs.single;
    expect(utf8.decode(pdf), '%PDF-1.7 report of job-fuse');
    expect(fileName, 'Job report Replace fuse board.pdf');
  });

  appTest('says when the report needs a connection', (tester) async {
    await pumpSignedIn(tester, server, worker: true);
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();
    server.offline = true;

    await tester.tap(find.byTooltip('Job report'));
    await tester.pumpAndSettle();

    expect(
      find.text("Can't reach the server. Check your connection and try again."),
      findsOneWidget,
    );
    expect(server.sharedPdfs, isEmpty);
  });

  test('gives each map its own tile layer, as a closing map closes its layer\'s downloads', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final tiles = container.read(mapTilesProvider);

    expect(identical(tiles(), tiles()), isFalse);
  });
}
