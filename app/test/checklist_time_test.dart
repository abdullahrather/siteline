import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/local/database.dart';
import 'package:siteline/local/sync.dart';

import 'helpers.dart';

Future<void> waitForSync(WidgetTester tester) async {
  await tester.pump(SyncController.interval);
  await tester.pumpAndSettle();
}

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

  /// Scrolls the job down until [finder] is built and on screen.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }

  /// Taps [finder], scrolling it into view first.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Requests made since [from], leaving out the ones tried while offline.
  Iterable<Map<String, dynamic>> sent(String method, String path, {int from = 0}) => server.requests
      .skip(from)
      .where((request) => request.method == method && request.url.path == path)
      .map((request) => jsonDecode(request.body) as Map<String, dynamic>);

  appTest('ticks off checklist items offline and sends them once back online', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    expect(find.text('0 of 2 done'), findsOneWidget);

    await tester.tap(find.text('Switch off mains'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(find.text('Waiting to send'), findsOneWidget);
    final checklist = server.jobs.first['checklist']! as List;
    expect((checklist.first as Map)['done'], false);

    final online = server.requests.length;
    server.offline = false;
    await waitForSync(tester);

    final body = sent('POST', '/api/checklist-items/job-fuse-item-1/check', from: online).single;
    expect(body['done'], true);
    expect(body['changed_at'], isNotNull);
    expect((checklist.first as Map)['done'], true);
    expect(find.text('Waiting to send'), findsNothing);
    expect(find.text('1 of 2 done'), findsOneWidget);
  });

  appTest('starts and stops a timer offline, under one ID', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    await scrollTo(tester, find.text('No time recorded yet.'));
    expect(find.text('No time recorded yet.'), findsOneWidget);

    await tapVisible(tester, find.text('Start timer'));
    // The running entry, and the large clock counting up from the start.
    expect(find.textContaining('running'), findsWidgets);
    expect(find.text('00:00:00'), findsOneWidget);

    await tapVisible(tester, find.text('Stop timer'));
    await tester.ensureVisible(find.text('Start timer'));
    expect(find.textContaining('running'), findsNothing);

    final online = server.requests.length;
    server.offline = false;
    await waitForSync(tester);

    final puts = server.requests
        .skip(online)
        .where(
          (request) => request.method == 'PUT' && request.url.path.startsWith('/api/time-entries/'),
        );
    expect(puts, hasLength(2));
    expect(puts.map((request) => request.url.path).toSet(), hasLength(1));
    final [start, stop] = [for (final put in puts) jsonDecode(put.body) as Map<String, dynamic>];
    expect(start['job_id'], 'job-fuse');
    expect(start['ended_at'], isNull);
    expect(stop['started_at'], start['started_at']);
    expect(DateTime.parse(stop['ended_at'] as String).toLocal(), today);
    final entries = server.jobs.first['time_entries']! as List;
    expect(entries.single, containsPair('user', {'id': 3, 'name': 'Leo Brandt'}));
  });

  appTest('gives a haptic on ticking, the timer and starting the job', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openJob(tester, 'Replace fuse board');

    await tester.tap(find.text('Switch off mains'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Start timer'));
    await tapVisible(tester, find.text('Start timer'));
    await tapVisible(tester, find.text('Start job'));

    expect(haptics, [
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
    ]);
  });

  appTest('deletes an own time entry', (tester) async {
    (server.jobs.first['time_entries']! as List).add({
      'id': 'entry-1',
      'user': {'id': 3, 'name': 'Leo Brandt'},
      'started_at': '2026-12-14T07:00:00Z',
      'ended_at': '2026-12-14T08:30:00Z',
    });
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openJob(tester, 'Replace fuse board');
    await scrollTo(tester, find.byTooltip('Delete time entry'));
    expect(find.text('1 h 30 min'), findsWidgets);

    await tapVisible(tester, find.byTooltip('Delete time entry'));
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No time recorded yet.'), findsOneWidget);
    expect(
      server.requests.where(
        (request) => request.method == 'DELETE' && request.url.path == '/api/time-entries/entry-1',
      ),
      hasLength(1),
    );
    expect(server.jobs.first['time_entries'], isEmpty);
  });

  appTest('shows a running timer as a large clock, counting from when it started', (tester) async {
    (server.jobs.first['time_entries']! as List).add({
      'id': 'entry-1',
      'user': {'id': 3, 'name': 'Leo Brandt'},
      // 1 h 02 min 03 s before 09:00, the time in every test.
      'started_at': today
          .subtract(const Duration(hours: 1, minutes: 2, seconds: 3))
          .toUtc()
          .toIso8601String(),
      'ended_at': null,
    });
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openJob(tester, 'Replace fuse board');
    await scrollTo(tester, find.text('Stop timer'));

    expect(find.text('01:02:03'), findsOneWidget);
  });

  appTest('shows the office the ticks and everyone\'s time, without changing them', (tester) async {
    final job = server.jobs.first;
    ((job['checklist']! as List).first as Map)['done'] = true;
    job['time_entries'] = [
      {
        'id': 'entry-1',
        'user': {'id': 3, 'name': 'Leo Brandt'},
        'started_at': '2026-12-14T07:00:00Z',
        'ended_at': '2026-12-14T08:05:00Z',
      },
      {
        'id': 'entry-2',
        'user': {'id': 2, 'name': 'Jonas Weber'},
        'started_at': '2026-12-14T07:30:00Z',
        'ended_at': '2026-12-14T08:00:00Z',
      },
    ];
    await pumpSignedIn(tester, server);
    await openJob(tester, 'Replace fuse board');

    expect(find.text('1 of 2 done'), findsOneWidget);
    final tick = tester.widget<CheckboxListTile>(find.byType(CheckboxListTile).first);
    expect(tick.value, true);
    expect(tick.onChanged, isNull);
    await scrollTo(tester, find.text('1 h 35 min'));
    expect(find.text('1 h 05 min'), findsOneWidget);
    expect(find.text('0 h 30 min'), findsOneWidget);
    expect(find.text('1 h 35 min'), findsOneWidget); // the total
    expect(find.text('Start timer'), findsNothing);
    expect(find.byTooltip('Delete time entry'), findsNothing);
  });

  appTest('edits the checklist in the job form, keeping the items it had', (tester) async {
    await pumpSignedIn(tester, server);
    await openJob(tester, 'Replace fuse board');
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byTooltip('Remove item').first);
    // Two items may well read the same.
    for (final field in ['Item 2', 'Item 3']) {
      await tapVisible(tester, find.text('Add item'));
      await tester.enterText(find.widgetWithText(TextField, field), 'Test sockets');
    }
    await tapVisible(tester, find.text('Add item')); // left empty, so left out
    await tapSave(tester);

    final body = sent('PUT', '/api/jobs/job-fuse').single;
    expect(body['checklist'], [
      {'id': 'job-fuse-item-2', 'label': 'Fit new board'},
      {'id': null, 'label': 'Test sockets'},
      {'id': null, 'label': 'Test sockets'},
    ]);
  });

  test('keeps status changes waiting from before checklists', () async {
    // A device database from version 1, with a status change not sent yet.
    final upgraded = AppDatabase(
      NativeDatabase.memory(
        setup: (db) => db.execute('''
        CREATE TABLE local_jobs (id TEXT NOT NULL PRIMARY KEY, json TEXT NOT NULL, starts_at INTEGER);
        CREATE TABLE outbox (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, job_id TEXT NOT NULL,
          status TEXT NOT NULL, changed_at INTEGER NOT NULL);
        CREATE TABLE sync_values ("key" TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
        INSERT INTO outbox (job_id, status, changed_at) VALUES ('job-fuse', 'done', 1797238800);
        PRAGMA user_version = 1;
      '''),
      ),
    );
    addTearDown(upgraded.close);

    final [change] = await upgraded.pendingChanges();
    expect(change.jobId, 'job-fuse');
    expect(change.kind, ChangeKind.status);
    expect(jsonDecode(change.payload), {'status': 'done'});
    expect(change.changedAt, DateTime.fromMillisecondsSinceEpoch(1797238800 * 1000));
  });
}
