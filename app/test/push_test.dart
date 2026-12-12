import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<void> openNotifications(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
  }

  appTest('registers the device, in its language, when notifications are allowed', (tester) async {
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-2',
      locale: const Locale('de'),
      push: FakePush(permission: true),
    );

    expect(server.pushDevices, [
      {'token': 'fcm-token-1', 'platform': 'android', 'locale': 'de'},
    ]);
  });

  appTest('offers to turn notifications on, and registers the device once allowed', (tester) async {
    final push = FakePush();
    await pumpSignedIn(tester, server, worker: true, push: push);
    expect(server.pushDevices, isEmpty);

    await openNotifications(tester);
    expect(
      find.text('Get notifications on this device, even when Siteline is closed.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(push.asked, 1);
    expect(server.pushDevices.single['token'], 'fcm-token-1');
    expect(find.text('Turn on'), findsNothing);
  });

  appTest('says when notifications are blocked in the settings', (tester) async {
    final push = FakePush(permission: false);
    await pumpSignedIn(tester, server, worker: true, push: push);

    await openNotifications(tester);

    expect(find.textContaining('Notifications are blocked for Siteline'), findsOneWidget);
    expect(find.text('Turn on'), findsNothing);
    expect(server.pushDevices, isEmpty);
  });

  appTest('keeps offering when the person says no on Android, where they may be asked again', (
    tester,
  ) async {
    final push = FakePush(answer: false);
    await pumpSignedIn(tester, server, worker: true, push: push);
    await openNotifications(tester);

    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(find.text('Turn on'), findsOneWidget);
    expect(server.pushDevices, isEmpty);
  });

  appTest('registers a new token when Firebase hands one out', (tester) async {
    final push = FakePush(permission: true);
    await pumpSignedIn(tester, server, worker: true, push: push);

    push.refreshed.add('fcm-token-2');
    await tester.pumpAndSettle();

    expect(server.pushDevices.map((device) => device['token']), ['fcm-token-1', 'fcm-token-2']);
  });

  appTest('opens the job of a tapped notification', (tester) async {
    final push = FakePush(permission: true);
    await pumpSignedIn(tester, server, push: push);

    push.tapped.add('job-lights');
    await tester.pumpAndSettle();

    expect(find.byTooltip('Job report'), findsOneWidget); // The job's screen…
    expect(find.text('Outdoor lights'), findsOneWidget); // …of this job.
  });

  appTest('opens the job of the notification that started the app', (tester) async {
    await pumpSignedIn(tester, server, push: FakePush(permission: true, launchJobId: 'job-fuse'));

    expect(find.byTooltip('Job report'), findsOneWidget);
    expect(find.text('Replace fuse board'), findsOneWidget);
  });

  appTest('throws the device token away on sign-out', (tester) async {
    final push = FakePush(permission: true);
    await pumpSignedIn(tester, server, push: push);

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(push.forgotten, isTrue);
  });
}
