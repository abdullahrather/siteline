import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../config.dart';
import 'token_store.dart';
import 'user.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(baseUrl: apiBaseUrl));
final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

/// A token and the person it belongs to.
class Session {
  const Session({required this.token, required this.user});

  final String token;
  final User user;
}

/// Who is signed in on this device. Null means nobody.
final authProvider = AsyncNotifierProvider<AuthController, Session?>(AuthController.new);

class AuthController extends AsyncNotifier<Session?> {
  ApiClient get _api => ref.read(apiClientProvider);
  TokenStore get _tokens => ref.read(tokenStoreProvider);

  /// Restores the saved session. A token the server no longer accepts is thrown away.
  @override
  Future<Session?> build() async {
    final token = await _tokens.read();
    if (token == null) return null;
    try {
      return Session(token: token, user: await _api.me(token));
    } on ApiException catch (error) {
      if (error.failure == ApiFailure.unauthorized) await _tokens.clear();
      return null;
    }
  }

  /// Signs in. Throws [ApiException] so the form can show why it failed.
  Future<void> signIn({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final result = await _api.login(email: email, password: password, deviceName: deviceName);
    await _tokens.write(result.token);
    state = AsyncData(Session(token: result.token, user: result.user));
  }

  /// Signs out this device. The local token goes even if the server can't be reached.
  Future<void> signOut() async {
    final token = state.value?.token;
    state = const AsyncData(null);
    await _tokens.clear();
    if (token != null) {
      try {
        await _api.logout(token);
      } on ApiException {
        // Signed out here. Without the server, its copy of the token stays valid until revoked.
      }
    }
  }
}
