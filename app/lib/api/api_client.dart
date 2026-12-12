import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth/user.dart';

/// Why a request failed, in terms the screens can explain to people.
enum ApiFailure { invalidCredentials, tooManyAttempts, unauthorized, offline, server }

class ApiException implements Exception {
  const ApiException(this.failure);

  final ApiFailure failure;

  @override
  String toString() => 'ApiException($failure)';
}

/// Talks to the Siteline server's JSON API.
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  Future<({String token, User user})> login({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final body = await _send(
      'POST',
      '/api/login',
      body: {'email': email, 'password': password, 'device_name': deviceName},
    );
    return (
      token: body['token'] as String,
      user: User.fromJson(body['user'] as Map<String, dynamic>),
    );
  }

  Future<User> me(String token) async {
    final body = await _send('GET', '/api/me', token: token);
    return User.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> logout(String token) => _send('POST', '/api/logout', token: token);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    String? token,
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _http.send(request));
    } on http.ClientException {
      throw const ApiException(ApiFailure.offline);
    }

    switch (response.statusCode) {
      case >= 200 && < 300:
        return response.body.isEmpty ? {} : jsonDecode(response.body) as Map<String, dynamic>;
      case 401:
        throw const ApiException(ApiFailure.unauthorized);
      case 422 when path == '/api/login':
        throw const ApiException(ApiFailure.invalidCredentials);
      case 429:
        throw const ApiException(ApiFailure.tooManyAttempts);
      default:
        throw const ApiException(ApiFailure.server);
    }
  }
}
