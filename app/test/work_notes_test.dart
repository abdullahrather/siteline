import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/local/database.dart';
import 'package:siteline/local/sync.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;
  late AppDatabase database;

  setUp(() {
    server = FakeServer();
    database = memoryDatabase();
  });

  Future<void> openJob(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String notes) async {
    // "Write what was done" while there's no text yet, "Edit" after.
    final open = find.text('Write what was done').evaluate().isNotEmpty
        ? find.text('Write what was done')
        : find.widgetWithText(OutlinedButton, 'Edit');
    await tester.scrollUntilVisible(open, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(open);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, notes);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
  }

  Iterable<Map<String, dynamic>> sent(String path, {int from = 0}) => server.requests
      .skip(from)
      .where((request) => request.method == 'PUT' && request.url.path == path)
      .map((request) => jsonDecode(request.body) as Map<String, dynamic>);

  appTest('lets a worker write what was done offline, and sends it once back online', (
    tester,
  ) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    expect(find.text('Nothing written yet.'), findsOneWidget);

    await write(tester, '  Fitted the new board.\nTested every circuit.  ');

    expect(find.text('Fitted the new board.\nTested every circuit.'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000)); // to the top
    await tester.pumpAndSettle();
    expect(find.text('Waiting to send'), findsOneWidget);
    expect(server.jobs.first['work_notes'], isNull);

    final online = server.requests.length;
    server.offline = false;
    await tester.pump(SyncController.interval);
    await tester.pumpAndSettle();

    final body = sent('/api/jobs/job-fuse/work-notes', from: online).single;
    expect(body['work_notes'], 'Fitted the new board.\nTested every circuit.');
    expect(body['changed_at'], isNotNull);
    expect(find.text('Waiting to send'), findsNothing);
    expect(find.text('Fitted the new board.\nTested every circuit.'), findsOneWidget);
  });

  appTest('clears the text when it is emptied', (tester) async {
    server.jobs.first['work_notes'] = 'Fitted the new board.';
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openJob(tester, 'Replace fuse board');

    await write(tester, '   ');
    await tester.pump(SyncController.interval);
    await tester.pumpAndSettle();

    expect(sent('/api/jobs/job-fuse/work-notes').single['work_notes'], isNull);
    expect(find.text('Nothing written yet.'), findsOneWidget);
  });

  appTest('lets the office correct the text online', (tester) async {
    server.jobs.first['work_notes'] = 'Fitted the new bord.';
    await pumpSignedIn(tester, server);
    await openJob(tester, 'Replace fuse board');
    expect(find.text('Fitted the new bord.'), findsOneWidget);

    await write(tester, 'Fitted the new board.');

    expect(sent('/api/jobs/job-fuse/work-notes').single['work_notes'], 'Fitted the new board.');
    expect(find.text('Fitted the new board.'), findsOneWidget);
  });

  appTest('writes what was done in German', (tester) async {
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-2',
      locale: const Locale('de'),
      database: database,
    );
    await openJob(tester, 'Replace fuse board');

    expect(find.text('Ausgeführte Arbeiten'), findsOneWidget);
    expect(find.text('Noch nichts eingetragen.'), findsOneWidget);
    expect(find.text('Arbeiten eintragen'), findsOneWidget);
  });
}
