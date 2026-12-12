import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../config.dart';
import '../local/database.dart';
import '../push/push.dart';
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

  /// Restores the saved session. A token the server no longer accepts is thrown away; without
  /// a connection the app carries on as the person saved last time, with the jobs on the device.
  @override
  Future<Session?> build() async {
    final token = await _tokens.read();
    if (token == null) return null;
    _api.token = token;
    try {
      final me = await Api.call(_api.auth.authMe);
      await _tokens.writeUser(jsonEncode(me.user.toJson()));
      return Session(token: token, user: me.user);
    } on ApiException catch (error) {
      final saved = await _tokens.readUser();
      if (error.failure != ApiFailure.unauthorized && saved != null) {
        return Session(token: token, user: Me.fromJson(jsonDecode(saved))!);
      }
      _api.token = null;
      if (error.failure == ApiFailure.unauthorized) await signOutLocally();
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
    await _tokens.writeUser(jsonEncode(result.user.toJson()));
    _api.token = result.token;
    state = AsyncData(Session(token: result.token, user: result.user));
  }

  /// Fetches the signed-in person again, such as after their company's details changed.
  Future<void> refresh() async {
    final session = state.value;
    if (session == null) return;
    final me = await Api.call(_api.auth.authMe);
    if (state.value?.token != session.token) return; // Signed out meanwhile.
    await _tokens.writeUser(jsonEncode(me.user.toJson()));
    state = AsyncData(Session(token: session.token, user: me.user));
  }

  /// Signs out this device. The token and the jobs kept offline go even if the server can't
  /// be reached; so do changes not sent yet, which is why the app asks first.
  Future<void> signOut() async {
    state = const AsyncData(null);
    await signOutLocally();
    try {
      // Even without the server, the device then stops getting this person's notifications.
      await ref.read(pushMessagingProvider)?.forget();
    } on Exception {
      // Push was never set up on this device.
    }
    try {
      await Api.send(_api.auth.authLogout);
    } on ApiException {
      // Signed out here. Without the server, its copy of the token stays valid until revoked.
    }
    _api.token = null;
  }

  /// Forgets the token, the profile and everything kept offline on this device.
  Future<void> signOutLocally() async {
    await _tokens.clear();
    await ref.read(databaseProvider).clear();
  }
}
