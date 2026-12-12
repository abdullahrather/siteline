import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the sign-in token, and who it belongs to, in the platform's secure storage
/// (Keychain, Keystore and so on). The profile lets the app start without a connection.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'siteline_token';
  static const _userKey = 'siteline_user';
  final FlutterSecureStorage _storage;

  Future<String?> read() => _storage.read(key: _key);

  Future<void> write(String token) => _storage.write(key: _key, value: token);

  /// The signed-in person as JSON, from the last time the server was reached.
  Future<String?> readUser() => _storage.read(key: _userKey);

  Future<void> writeUser(String json) => _storage.write(key: _userKey, value: json);

  Future<void> clear() async {
    await _storage.delete(key: _key);
    await _storage.delete(key: _userKey);
  }
}
