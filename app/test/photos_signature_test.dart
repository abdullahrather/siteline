import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/local/database.dart';
import 'package:siteline/local/sync.dart';

import 'helpers.dart';

Future<void> waitForSync(WidgetTester tester) async {
  await tester.pump(SyncController.interval);
  await tester.pumpAndSettle();
}

/// A photo's thumbnail on the job screen.
final photoTile = find.ancestor(of: find.byType(Image), matching: find.byType(InkWell)).first;

/// Tall enough to build the whole job screen.
const tall = Size(1280, 2000);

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

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Iterable<String> paths(String method, {int from = 0}) => server.requests
      .skip(from)
      .where((request) => request.method == method)
      .map((request) => request.url.path);

  appTest('takes a photo offline and uploads it once back online', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database, size: tall);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    expect(find.text('No photos yet.'), findsOneWidget);

    await tapVisible(tester, find.text('Choose photo'));

    expect(find.text('No photos yet.'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Icon && widget.semanticLabel == 'Waiting to send',
      ),
      findsOneWidget,
    );
    expect(server.files, isEmpty);

    final online = server.requests.length;
    server.offline = false;
    await waitForSync(tester);

    expect(paths('POST', from: online), contains('/api/jobs/job-fuse/photos'));
    final photo = (server.jobs.first['photos']! as List).single as Map;
    expect(photo['user'], {'id': 3, 'name': 'Leo Brandt'});
    expect(DateTime.parse(photo['taken_at'] as String).toLocal(), today);
    expect(server.files['photo-${photo['id']}'], onePixelPng);
    expect(await tester.runAsync(database.pendingChanges), isEmpty);
    // Now it comes from the server.
    expect(paths('GET', from: online), contains('/api/photos/${photo['id']}'));
  });

  appTest('deletes a photo not uploaded yet without telling the server', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database, size: tall);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    await tapVisible(tester, find.text('Choose photo'));

    await tapVisible(tester, photoTile);
    await tester.tap(find.byTooltip('Delete photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('No photos yet.'), findsOneWidget);
    expect(await tester.runAsync(database.pendingChanges), isEmpty);
    final online = server.requests.length;
    server.offline = false;
    await waitForSync(tester);
    expect(
      server.requests.skip(online).where((request) => request.url.path.contains('photos')),
      isEmpty,
    );
  });

  appTest('deletes an own photo that was uploaded', (tester) async {
    server.files['photo-photo-1'] = onePixelPng;
    server.jobs.first['photos'] = [
      {
        'id': 'photo-1',
        'user': {'id': 3, 'name': 'Leo Brandt'},
        'taken_at': '2026-12-14T07:30:00Z',
      },
    ];
    await pumpSignedIn(tester, server, worker: true, database: database, size: tall);
    await openJob(tester, 'Replace fuse board');

    await tapVisible(tester, photoTile);
    await tester.tap(find.byTooltip('Delete photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(paths('DELETE'), contains('/api/photos/photo-1'));
    expect(server.jobs.first['photos'], isEmpty);
  });

  appTest('shows the office the photos without letting it delete them', (tester) async {
    server.files['photo-photo-1'] = onePixelPng;
    server.jobs.first['photos'] = [
      {
        'id': 'photo-1',
        'user': {'id': 3, 'name': 'Leo Brandt'},
        'taken_at': '2026-12-14T07:30:00Z',
      },
    ];
    await pumpSignedIn(tester, server, size: tall);
    await openJob(tester, 'Replace fuse board');

    expect(paths('GET'), contains('/api/photos/photo-1'));
    expect(find.text('Choose photo'), findsNothing);
    expect(find.text('Get signature'), findsNothing);
    await tapVisible(tester, photoTile);
    expect(find.byTooltip('Delete photo'), findsNothing);
  });

  appTest('has the customer sign offline and uploads the signature later', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database, size: tall);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    expect(find.text('Not signed yet.'), findsOneWidget);

    await tapVisible(tester, find.text('Get signature'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Please sign first.'), findsOneWidget);
    expect(find.text('Enter a name.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), ' Ines Wolf ');
    await tester.drag(find.byKey(const Key('signature-pad')), const Offset(120, 30));
    await tester.pumpAndSettle();
    // Turning the strokes into a PNG runs on the engine, outside the test's fake time.
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(find.textContaining('Signed by Ines Wolf'), findsOneWidget);
    expect(find.text('Sign again'), findsOneWidget);

    server.offline = false;
    await waitForSync(tester);

    expect(server.jobs.first['signature'], containsPair('name', 'Ines Wolf'));
    final png = server.files['signature-job-fuse']!;
    expect(png.sublist(1, 4), ascii.encode('PNG'));
    // Cropped to the 120 × 30 stroke plus a margin of 8, at twice the size.
    final header = ByteData.sublistView(png, 16, 24);
    expect((header.getUint32(0), header.getUint32(4)), (272, 92));
    expect(await tester.runAsync(database.pendingChanges), isEmpty);
  });

  test('keeps changes waiting from before photos', () async {
    // A device database from version 2, with a time entry not sent yet.
    final upgraded = AppDatabase(
      NativeDatabase.memory(
        setup: (db) => db.execute('''
          CREATE TABLE local_jobs (id TEXT NOT NULL PRIMARY KEY, json TEXT NOT NULL, starts_at INTEGER);
          CREATE TABLE outbox (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, job_id TEXT NOT NULL,
            kind TEXT NOT NULL, payload TEXT NOT NULL, changed_at INTEGER NOT NULL);
          CREATE TABLE sync_values ("key" TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
          INSERT INTO outbox (job_id, kind, payload, changed_at)
            VALUES ('job-fuse', 'deleteTime', '{"id":"entry-1"}', 1797238800);
          PRAGMA user_version = 2;
        '''),
      ),
    );
    addTearDown(upgraded.close);

    final [change] = await upgraded.pendingChanges();
    expect(change.kind, ChangeKind.deleteTime);
    expect(change.file, isNull);
  });
}
