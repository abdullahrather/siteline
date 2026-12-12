import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  const leoChannel = 'private-App.Models.User.3';
  const maraChannel = 'private-App.Models.User.1';
  final companyChannel = 'private-company.${company['id']}';

  int syncs() => server.requests.where((request) => request.url.path == '/api/sync').length;

  appTest('connects the office to its own and the company\'s channel, signed by the API', (
    tester,
  ) async {
    await pumpSignedIn(tester, server);

    expect(
      server.live.urls.single.toString(),
      'ws://server.test:8180/app/test-key?protocol=7&client=siteline&version=1',
    );
    expect(server.live.subscriptions, {
      maraChannel: 'test-key:signed-$maraChannel',
      companyChannel: 'test-key:signed-$companyChannel',
    });
  });

  appTest('shows the office a job someone else planned, without reloading', (tester) async {
    await pumpSignedIn(tester, server);
    expect(find.text('Outdoor lights'), findsOneWidget);

    server.addJob(
      'job-new',
      'Doorbell repair',
      site: 'site-flat',
      start: DateTime(2026, 12, 15, 9),
    );
    server.live.send(companyChannel, 'jobs.changed', {'job_id': 'job-new'});
    await tester.pumpAndSettle();

    expect(find.text('Doorbell repair'), findsOneWidget);
  });

  appTest('only listens to a worker\'s own channel', (tester) async {
    await pumpSignedIn(tester, server, worker: true);

    expect(server.live.subscriptions.keys, [leoChannel]);
  });

  appTest('tells a worker about a new job, which is on the device at once', (tester) async {
    await pumpSignedIn(tester, server, worker: true, size: const Size(400, 800));
    expect(find.text('Outdoor lights'), findsNothing);
    expect(find.text('1'), findsNothing);

    (server.jobs.firstWhere((job) => job['id'] == 'job-lights')['assignees']! as List).add({
      'id': 3,
      'name': 'Leo Brandt',
    });
    server.notify(3, 'assigned', 'job-lights');
    server.live.send(leoChannel, 'notification', {'kind': 'assigned', 'job_id': 'job-lights'});
    await tester.pumpAndSettle();

    expect(find.text('Outdoor lights'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // On the bell.

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Assigned to you: Outdoor lights'), findsOneWidget);
    expect(find.text('Starts Wed, Dec 16 13:00 · Mara Lindqvist'), findsOneWidget);

    await tester.tap(find.text('Assigned to you: Outdoor lights'));
    await tester.pumpAndSettle();
    expect(find.text('Oranienstraße 5'), findsOneWidget); // The job's address.
    expect(server.notifications.single['read_at'], isNotNull);

    await tester.pageBack();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  appTest('takes a job off a worker\'s device when they are taken off it', (tester) async {
    await pumpSignedIn(tester, server, worker: true);
    expect(find.text('Replace fuse board'), findsOneWidget);

    // The job's channel no longer reaches Leo; the notification does.
    server.jobs.firstWhere((job) => job['id'] == 'job-fuse')['assignees'] = <Object>[];
    server.notify(3, 'unassigned', 'job-fuse');
    server.live.send(leoChannel, 'notification', {'kind': 'unassigned', 'job_id': 'job-fuse'});
    await tester.pumpAndSettle();

    expect(find.text('Replace fuse board'), findsNothing);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    // Not theirs to open any more: it's only marked read.
    await tester.tap(find.text('No longer assigned to you: Replace fuse board'));
    await tester.pumpAndSettle();
    expect(find.text('No longer assigned to you: Replace fuse board'), findsOneWidget);
    expect(server.notifications.single['read_at'], isNotNull);
  });

  appTest('marks every notification read, in German too', (tester) async {
    server
      ..notify(1, 'finished', 'job-fuse', by: 'Leo Brandt')
      ..notify(1, 'cancelled', 'job-lights');
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-1',
      locale: const Locale('de'),
    );
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byTooltip('Benachrichtigungen'));
    await tester.pumpAndSettle();
    expect(find.text('Erledigt: Replace fuse board'), findsOneWidget);
    expect(find.text('Abgesagt: Outdoor lights'), findsOneWidget);

    await tester.tap(find.text('Alle als gelesen markieren'));
    await tester.pumpAndSettle();
    expect(server.notifications.every((notice) => notice['read_at'] != null), isTrue);
    expect(find.text('Alle als gelesen markieren'), findsNothing);
  });

  appTest('syncs once more when news arrives during a sync', (tester) async {
    await pumpSignedIn(tester, server, worker: true);
    final before = syncs();

    server.holdSync = Completer();
    server.live.send(leoChannel, 'jobs.changed', {'job_id': 'job-fuse'});
    await tester.pump();
    server.live.send(leoChannel, 'jobs.changed', {'job_id': 'job-fuse'});
    await tester.pump();
    server.holdSync!.complete();
    server.holdSync = null;
    await tester.pumpAndSettle();

    expect(syncs(), before + 2);
  });

  appTest('answers pings, and connects again after losing the server, catching up', (tester) async {
    await pumpSignedIn(tester, server);

    server.live.ping();
    await tester.pump();
    expect(server.live.sent.last['event'], 'pusher:pong');

    server.live.down = true;
    await server.live.drop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2)); // First try: fails.
    expect(server.live.urls, hasLength(2));

    // A job is planned while the connection is down; nobody hears of it.
    server.addJob(
      'job-new',
      'Doorbell repair',
      site: 'site-flat',
      start: DateTime(2026, 12, 15, 9),
    );
    server.live.down = false;
    await tester.pump(const Duration(seconds: 4)); // Second try, after a longer pause.
    await tester.pumpAndSettle();

    expect(server.live.urls, hasLength(3));
    expect(server.live.subscriptions, hasLength(2));
    expect(find.text('Doorbell repair'), findsOneWidget);
  });
}
