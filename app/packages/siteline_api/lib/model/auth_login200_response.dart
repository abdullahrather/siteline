//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AuthLogin200Response {
  /// Returns a new [AuthLogin200Response] instance.
  AuthLogin200Response({
    required this.token,
    required this.user,
  });

  String token;

  AuthLogin200ResponseUser user;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AuthLogin200Response &&
    other.token == token &&
    other.user == user;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (token.hashCode) +
    (user.hashCode);

  @override
  String toString() => 'AuthLogin200Response[token=$token, user=$user]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'token'] = this.token;
      json[r'user'] = this.user;
    return json;
  }

  /// Returns a new [AuthLogin200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AuthLogin200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'token'), 'Required key "AuthLogin200Response[token]" is missing from JSON.');
        assert(json[r'token'] != null, 'Required key "AuthLogin200Response[token]" has a null value in JSON.');
        assert(json.containsKey(r'user'), 'Required key "AuthLogin200Response[user]" is missing from JSON.');
        assert(json[r'user'] != null, 'Required key "AuthLogin200Response[user]" has a null value in JSON.');
        return true;
      }());

      return AuthLogin200Response(
        token: mapValueOfType<String>(json, r'token')!,
        user: AuthLogin200ResponseUser.fromJson(json[r'user'])!,
      );
    }
    return null;
  }

  static List<AuthLogin200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AuthLogin200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AuthLogin200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AuthLogin200Response> mapFromJson(dynamic json) {
    final map = <String, AuthLogin200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AuthLogin200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AuthLogin200Response-objects as value to a dart map
  static Map<String, List<AuthLogin200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AuthLogin200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AuthLogin200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'token',
    'user',
  };
}

