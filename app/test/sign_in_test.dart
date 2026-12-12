import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;
  late MemoryTokenStore tokens;

  setUp(() {
    server = FakeServer();
    tokens = MemoryTokenStore();
  });

  testWidgets('asks for an email and a password before calling the server', (tester) async {
    await pumpApp(tester, server: server, tokens: tokens);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('signs in, keeps the token and shows who is signed in', (tester) async {
    await pumpApp(tester, server: server, tokens: tokens);

    await signIn(tester);

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Mara Lindqvist'), findsOneWidget);
    expect(find.text('Signed in as owner@example.com'), findsOneWidget);
    expect(find.text('Lindqvist Electrical'), findsOneWidget);
    expect(tokens.token, 'token-1');
    final login = server.lastBody('POST', '/api/login');
    expect(login['device_name'], startsWith('Siteline on '));
  });

  testWidgets('explains a wrong password and stays on the sign-in screen', (tester) async {
    await pumpApp(tester, server: server, tokens: tokens);

    await signIn(tester, password: 'wrong-password');

    expect(find.text("That email and password don't match an account."), findsOneWidget);
    expect(tokens.token, isNull);
  });

  testWidgets('says when the server can not be reached', (tester) async {
    await pumpApp(tester, server: server, tokens: tokens);
    server.offline = true;

    await signIn(tester);

    expect(
      find.text("Can't reach the server. Check your connection and try again."),
      findsOneWidget,
    );
  });

  testWidgets('says when there were too many attempts', (tester) async {
    await pumpApp(tester, server: server, tokens: tokens);
    server.forceStatus = 429;

    await signIn(tester);

    expect(find.text('Too many attempts. Wait a minute, then try again.'), findsOneWidget);
  });

  testWidgets('signs out, forgets the token and tells the server', (tester) async {
    await pumpApp(tester, server: server, tokens: tokens);
    await signIn(tester);

    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(tokens.token, isNull);
    expect(server.requests.last.url.path, '/api/logout');
    expect(server.requests.last.headers['Authorization'], 'Bearer token-1');
  });

  testWidgets('opens straight to the signed-in screen with a saved token', (tester) async {
    tokens.token = 'token-1';

    await pumpApp(tester, server: server, tokens: tokens);

    expect(find.text('Replace fuse board'), findsOneWidget);
  });

  testWidgets('drops a saved token the server no longer accepts', (tester) async {
    tokens.token = 'revoked-token';

    await pumpApp(tester, server: server, tokens: tokens);

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(tokens.token, isNull);
  });

  testWidgets('keeps a saved token when the server is only unreachable', (tester) async {
    tokens.token = 'token-1';
    server.offline = true;

    await pumpApp(tester, server: server, tokens: tokens);

    expect(tokens.token, 'token-1');
  });

  testWidgets('speaks German on a German device', (tester) async {
    await pumpApp(tester, server: server, tokens: tokens, locale: const Locale('de'));

    expect(find.text('Anmelden'), findsWidgets);
    expect(find.text('Aufträge planen, vor Ort arbeiten, Rechnung senden.'), findsOneWidget);
  });
}
