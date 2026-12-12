import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/api/api_client.dart';
import 'package:siteline/auth/auth_controller.dart';
import 'package:siteline/auth/token_store.dart';
import 'package:siteline/main.dart';

/// Keeps the token in memory instead of the platform's secure storage.
class MemoryTokenStore extends TokenStore {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

const mara = {'id': 1, 'name': 'Mara Lindqvist', 'email': 'owner@example.com'};

/// A stand-in for the Siteline server: one account, `owner@example.com` / `right-password`.
class FakeServer {
  final requests = <http.Request>[];
  int? forceStatus;
  bool offline = false;

  late final client = MockClient((request) async {
    requests.add(request);
    if (offline) throw http.ClientException('No route to host');
    if (forceStatus != null) return http.Response('{}', forceStatus!);

    switch (request.url.path) {
      case '/api/login':
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (body['email'] == 'owner@example.com' && body['password'] == 'right-password') {
          return http.Response(jsonEncode({'token': 'token-1', 'user': mara}), 200);
        }
        return http.Response('{"errors":{"email":["auth.failed"]}}', 422);
      case '/api/me':
        return request.headers['Authorization'] == 'Bearer token-1'
            ? http.Response(jsonEncode({'user': mara}), 200)
            : http.Response('{}', 401);
      case '/api/logout':
        return http.Response('', 204);
    }
    return http.Response('{}', 404);
  });
}

Future<void> pumpApp(
  WidgetTester tester, {
  required FakeServer server,
  required MemoryTokenStore tokens,
  Locale? locale,
}) async {
  if (locale != null) tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(
          ApiClient(baseUrl: 'http://server.test', httpClient: server.client),
        ),
        tokenStoreProvider.overrideWithValue(tokens),
      ],
      child: const SitelineApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> signIn(
  WidgetTester tester, {
  String email = 'owner@example.com',
  String password = 'right-password',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
}
