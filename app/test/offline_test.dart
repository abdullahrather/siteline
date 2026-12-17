import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/local/database.dart';
import 'package:siteline/local/sync.dart';

import 'helpers.dart';

/// Lets the background sync run once more.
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

  appTest('keeps a worker\'s jobs on the device and shows them without a connection', (
    tester,
  ) async {
    final tokens = MemoryTokenStore()..token = 'token-2';
    await pumpSignedIn(tester, server, worker: true, database: database, tokens: tokens);
    expect(find.text('Replace fuse board'), findsOneWidget);

    // The next morning, in a basement with no signal.
    server.offline = true;
    await pumpSignedIn(
      tester,
      server,
      worker: true,
      database: database,
      tokens: tokens,
      size: const Size(400, 800),
    );
    expect(find.text('My jobs'), findsOneWidget);

    expect(find.text('Replace fuse board'), findsOneWidget);
    expect(find.textContaining("You're offline."), findsOneWidget);
    await openJob(tester, 'Replace fuse board');
    expect(find.text('Lindenstraße 12\n10969 Berlin'), findsOneWidget);
  });

  appTest('starts a job with a swipe on the list, offline too', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;

    await tester.drag(find.text('Replace fuse board'), const Offset(500, 0));
    await tester.pumpAndSettle();

    // The card stays in the list, with its new status, waiting to be sent.
    expect(find.text('Replace fuse board'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget); // Waiting to send.
    expect(server.jobs.first['status'], 'planned');
  });

  appTest('starts a job offline and sends the change once back online', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');

    await tester.tap(find.text('Start job'));
    await tester.pumpAndSettle();

    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Waiting to send'), findsOneWidget);
    expect(find.text('Mark as done'), findsOneWidget);
    expect(server.jobs.first['status'], 'planned');

    await tester.tap(find.text('Mark as done'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('2 changes waiting to be sent'), findsOneWidget);

    server.offline = false;
    await waitForSync(tester);

    // Both changes arrive in the order they were made.
    final sent = server.requests.where(
      (request) => request.url.path == '/api/jobs/job-fuse/status',
    );
    expect(sent.toList().reversed.take(2).map((request) => jsonDecode(request.body)['status']), [
      'done',
      'in_progress',
    ]);
    expect(server.jobs.first['status'], 'done');
    expect(find.textContaining('waiting to be sent'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
  });

  appTest('drops a change for a job that was taken away, and says so', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    await tester.tap(find.text('Start job'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Meanwhile the office gave the job to someone else.
    (server.jobs.first['assignees']! as List).clear();
    server.offline = false;
    await waitForSync(tester);

    expect(
      find.text("A change couldn't be saved because the job was removed or reassigned."),
      findsOneWidget,
    );
    expect(find.text('Replace fuse board'), findsNothing);
    expect(await tester.runAsync(database.pendingChanges), isEmpty);
  });

  appTest('shows the server\'s status when a later change already won', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    await tester.tap(find.text('Start job'));
    await tester.pumpAndSettle();

    server.jobs.first['status'] = 'cancelled'; // The office cancelled it after the worker started.
    server.acceptStatusChanges = false;
    server.offline = false;
    await waitForSync(tester);

    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Waiting to send'), findsNothing);
    expect(find.text('Mark as done'), findsNothing);
  });

  appTest('asks for only what changed since the last sync', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    final first = server.requests.firstWhere((request) => request.url.path == '/api/sync');
    expect(first.url.queryParameters, isEmpty);

    await waitForSync(tester);

    final next = server.requests.lastWhere((request) => request.url.path == '/api/sync');
    expect(DateTime.parse(next.url.queryParameters['since']!), DateTime.parse(server.cursor));
  });

  appTest('asks before signing out with changes not sent yet, then forgets them', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    await tester.tap(find.text('Start job'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    Future<void> signOut() async {
      await tester.tap(find.byTooltip('Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
    }

    await signOut();
    expect(
      find.text("1 change hasn't reached the server yet. If you sign out now, it's lost."),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Replace fuse board'), findsOneWidget);

    await signOut();
    await tester.tap(find.text('Sign out anyway'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(await tester.runAsync(database.pendingChanges), isEmpty);
    expect(
      await tester.runAsync(() => database.watchJobsBetween(DateTime(2026), DateTime(2027)).first),
      isEmpty,
    );
  });

  appTest('keeps the office online, without the device copy', (tester) async {
    await pumpSignedIn(tester, server, database: database);

    expect(find.text('Outdoor lights'), findsOneWidget);
    expect(server.requests.where((request) => request.url.path == '/api/sync'), isEmpty);
  });

  appTest('leaves nothing behind when signing out during a sync', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.holdSync = Completer();
    await tester.pump(SyncController.interval); // A sync starts and waits for the server.

    // The sync indicator pulses while the sync waits, so the menu gets a fixed time to open.
    await tester.tap(find.byTooltip('Account'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    server.holdSync!.complete(); // Its answer arrives after signing out.
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(
      await tester.runAsync(() => database.watchJobsBetween(DateTime(2026), DateTime(2027)).first),
      isEmpty,
    );
    expect(await tester.runAsync(database.cursor), isNull);
  });

  appTest('shows the sync state in the app bar and what is still to send in a sheet', (
    tester,
  ) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    expect(find.byTooltip('Synced'), findsOneWidget);

    server.offline = true;
    await tester.drag(find.text('Replace fuse board'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Offline'), findsOneWidget);
    expect(find.descendant(of: find.byType(Badge), matching: find.text('1')), findsOneWidget);

    await tester.tap(find.byTooltip('Offline'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text('Offline')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.textContaining('Last synced')), findsOne);
    expect(find.text('1 change waiting to be sent'), findsWidgets);
    expect(find.descendant(of: sheet, matching: find.text('Status')), findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.textContaining('Replace fuse board · ')),
      findsOneWidget,
    );

    server.offline = false;
    await tester.tap(find.text('Sync now'));
    await tester.pumpAndSettle();
    expect(find.text('Everything is sent. Nothing is waiting on this device.'), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('Synced')), findsOneWidget);
    expect(server.jobs.first['status'], 'in_progress');
  });

  appTest('pulses the sync indicator while syncing, unless motion is reduced', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byIcon(Icons.cloud_sync_outlined),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    server.holdSync = Completer();
    await tester.pump(SyncController.interval);
    await tester.pump();
    expect(find.byTooltip('Syncing'), findsOneWidget);
    final first = opacity();
    await tester.pump(const Duration(milliseconds: 450));
    expect(opacity(), isNot(first));

    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    expect(opacity(), 1);
    await tester.pump(const Duration(milliseconds: 450));
    expect(opacity(), 1);

    server.holdSync!.complete();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Synced'), findsOneWidget);
  });
}
