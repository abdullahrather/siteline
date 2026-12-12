import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  testWidgets('uses a side rail on wide screens and a bottom bar on phones', (tester) async {
    await pumpSignedIn(tester, server);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await pumpSignedIn(tester, server, size: const Size(400, 800));
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('lists the team with their roles', (tester) async {
    await pumpSignedIn(tester, server);

    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();

    expect(find.text('Jonas Weber'), findsOneWidget);
    expect(find.text('Office'), findsOneWidget);
    expect(find.text('Worker'), findsOneWidget);
  });

  testWidgets('speaks German in the office screens', (tester) async {
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-1',
      locale: const Locale('de'),
    );

    expect(find.text('Aufträge'), findsWidgets);
    expect(find.text('Montag, 14. Dezember'), findsOneWidget);
    expect(find.text('Geplant'), findsWidgets);
  });
}
