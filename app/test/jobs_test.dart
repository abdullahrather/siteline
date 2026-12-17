import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  appTest('shows this week\'s jobs by day, with customer, place and team', (tester) async {
    await pumpSignedIn(tester, server);

    expect(find.text('Dec 14 – Dec 20, 2026'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);
    expect(find.text('December 14'), findsOneWidget);
    expect(find.text('Wednesday'), findsOneWidget);
    expect(find.text('December 16'), findsOneWidget);
    expect(find.text('Replace fuse board'), findsOneWidget);
    expect(find.text('Hoffmann Bakery · Berlin'), findsOneWidget);
    expect(find.text('Leo Brandt'), findsOneWidget);
    expect(find.text('Outdoor lights'), findsOneWidget);
    expect(find.text('Socket check'), findsNothing);
    final query = server.requests
        .lastWhere((r) => r.url.path == '/api/jobs' && r.url.queryParameters.containsKey('from'))
        .url
        .queryParameters;
    expect(DateTime.parse(query['from']!).toLocal(), DateTime(2026, 12, 14));
    expect(DateTime.parse(query['to']!).toLocal(), DateTime(2026, 12, 21));
  });

  appTest('marks today and counts each day\'s jobs', (tester) async {
    await pumpSignedIn(tester, server);

    // Today is Monday 14 December in every test.
    expect(find.text('Today'), findsOneWidget);
    // On the same line as the weekday.
    expect(
      (tester.getCenter(find.text('Today')).dy - tester.getCenter(find.text('Monday')).dy).abs(),
      lessThan(4),
    );
    expect(find.text('1 job'), findsWidgets);
  });

  appTest('moves between weeks and back to this one', (tester) async {
    await pumpSignedIn(tester, server);

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    expect(find.text('Socket check'), findsOneWidget);
    expect(find.text('Replace fuse board'), findsNothing);

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    expect(find.text('No jobs this week.'), findsOneWidget);

    await tester.tap(find.text('This week'));
    await tester.pumpAndSettle();
    expect(find.text('Replace fuse board'), findsOneWidget);
  });

  appTest('shows the office open jobs without a date above every week', (tester) async {
    server.jobs.first
      ..['starts_at'] = null
      ..['ends_at'] = null;
    await pumpSignedIn(tester, server);

    expect(find.text('Not scheduled yet'), findsOneWidget);
    expect(find.text('Replace fuse board'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Not scheduled yet')).dy,
      lessThan(tester.getTopLeft(find.text('Outdoor lights')).dy),
    );

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    expect(find.text('Replace fuse board'), findsOneWidget);
    expect(find.text('No jobs this week.'), findsOneWidget);

    await tester.tap(find.text('This week'));
    await tester.pumpAndSettle();
    server.jobs.first['status'] = 'done';
    await tester.fling(find.text('Outdoor lights'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Not scheduled yet'), findsNothing);
    expect(find.text('Replace fuse board'), findsNothing);
  });

  appTest('shows workers only their jobs, without office screens', (tester) async {
    await pumpSignedIn(tester, server, worker: true);

    expect(find.text('My jobs'), findsOneWidget);
    expect(find.text('Replace fuse board'), findsOneWidget);
    expect(find.text('Outdoor lights'), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('New job'), findsNothing);

    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.byTooltip('Delete job'), findsNothing);
  });

  appTest('opens a job with its time, place and team', (tester) async {
    await pumpSignedIn(tester, server);

    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();

    expect(find.text('Monday, December 14, 2026\n08:00 – 10:00'), findsOneWidget);
    expect(find.text('Hoffmann Bakery'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Lindenstraße 12\n10969 Berlin'), findsOneWidget);
    expect(find.text('Leo Brandt'), findsOneWidget);
  });

  appTest('deletes a job after asking', (tester) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Outdoor lights'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete job'));
    await tester.pumpAndSettle();
    expect(find.text('Delete "Outdoor lights"? This can\'t be undone.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      server.requests.where((r) => r.method == 'DELETE').single.url.path,
      '/api/jobs/job-lights',
    );
    expect(find.text('Outdoor lights'), findsNothing);
    expect(find.text('Replace fuse board'), findsOneWidget);
  });

  appTest('plans a new job for a customer\'s site and the team', (tester) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('New job'));
    await tester.pumpAndSettle();

    await tapSave(tester);
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Choose a customer.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Install wallbox');
    await tester.tap(find.text('Choose a customer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'hoff');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoffmann Bakery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Site'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop, Lindenstraße 12, Berlin').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Leo Brandt'));
    await tester.pumpAndSettle();
    await tapSave(tester);

    final body = server.lastBody('POST', '/api/jobs');
    expect(body['title'], 'Install wallbox');
    expect(body['customer_id'], 'cust-hoffmann');
    expect(body['site_id'], 'site-shop');
    expect(body['status'], 'planned');
    expect(DateTime.parse(body['starts_at'] as String).toLocal(), DateTime(2026, 12, 15, 8));
    expect(DateTime.parse(body['ends_at'] as String).toLocal(), DateTime(2026, 12, 15, 10));
    expect(body['assignee_ids'], [3]);
    expect(server.requests.where((r) => r.url.queryParameters['q'] == 'hoff'), isNotEmpty);
    expect(find.text('Install wallbox'), findsOneWidget);
  });

  appTest('edits a job and shows what the server rejected', (tester) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Outdoor lights'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'Outdoor lights'), findsOneWidget);
    server.answers['PUT /api/jobs/job-lights'] = FakeServer.validationError({
      'title': 'The title has already been taken.',
    });
    await tapSave(tester);
    expect(find.text('The title has already been taken.'), findsOneWidget);
    expect(find.text('Some fields need another look.'), findsOneWidget);

    server.answers.clear();
    await tester.pump(const Duration(seconds: 5)); // the message at the bottom closes
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Outdoor lights'), 'Garden lights');
    await tapSave(tester);

    expect(server.lastBody('PUT', '/api/jobs/job-lights')['title'], 'Garden lights');
    expect(find.text('Garden lights'), findsWidgets);
  });

  appTest('saves a form with Ctrl+S, or Cmd+S on a Mac', (tester) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Outdoor lights'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    // Straight away, before any field is chosen.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(server.lastBody('PUT', '/api/jobs/job-lights')['title'], 'Outdoor lights');

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Outdoor lights'), 'Garden lights');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(server.lastBody('PUT', '/api/jobs/job-lights')['title'], 'Garden lights');
    expect(find.byTooltip('Edit'), findsOneWidget); // Back on the job, as after Save.
  });

  appTest('leaves room for the label above each checklist item', (tester) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    final heading = tester.getRect(find.text('Checklist'));
    final first = tester.getRect(find.text('Item 1'));
    final second = tester.getRect(find.text('Item 2'));
    final firstField = tester.getRect(find.widgetWithText(TextField, 'Switch off mains'));
    expect(first.top, greaterThanOrEqualTo(heading.bottom));
    expect(second.top, greaterThanOrEqualTo(firstField.bottom));
  });

  appTest('says when the jobs can not be loaded, and tries again', (tester) async {
    server.answers['GET /api/jobs'] = FakeServer.serverError();
    await pumpSignedIn(tester, server);
    // A failed load is retried a few times, with placeholder cards showing, before it gives up.
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong on the server. Try again in a moment.'), findsOneWidget);

    server.answers.clear();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Replace fuse board'), findsOneWidget);
  });
}
