import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../config.dart';
import 'token_store.dart';

final apiProvider = Provider<Api>((ref) => Api(baseUrl: apiBaseUrl));
final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

/// A token and the person it belongs to.
class Session {
  const Session({required this.token, required this.user});

  final String token;
  final Me user;

  /// Owners and the office plan the work; workers see their own jobs.
  bool get managesWork => user.role != Role.worker;
}

/// Who is signed in on this device. Null means nobody.
final authProvider = AsyncNotifierProvider<AuthController, Session?>(AuthController.new);

class AuthController extends AsyncNotifier<Session?> {
  Api get _api => ref.read(apiProvider);
  TokenStore get _tokens => ref.read(tokenStoreProvider);

  /// Restores the saved session. A token the server no longer accepts is thrown away.
  @override
  Future<Session?> build() async {
    final token = await _tokens.read();
    if (token == null) return null;
    _api.token = token;
    try {
      final me = await Api.call(_api.auth.authMe);
      return Session(token: token, user: me.user);
    } on ApiException catch (error) {
      _api.token = null;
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
    final sl.AuthLogin200Response result;
    try {
      result = await Api.call(
        () => _api.auth.authLogin(
          sl.AuthLoginRequest(email: email, password: password, deviceName: deviceName),
        ),
      );
    } on ApiException catch (error) {
      if (error.failure == ApiFailure.invalid) {
        throw const ApiException(ApiFailure.invalidCredentials);
      }
      rethrow;
    }
    await _tokens.write(result.token);
    _api.token = result.token;
    state = AsyncData(Session(token: result.token, user: result.user));
  }

  /// Signs out this device. The local token goes even if the server can't be reached.
  Future<void> signOut() async {
    state = const AsyncData(null);
    await _tokens.clear();
    try {
      await Api.send(_api.auth.authLogout);
    } on ApiException {
      // Signed out here. Without the server, its copy of the token stays valid until revoked.
    }
    _api.token = null;
  }
}
