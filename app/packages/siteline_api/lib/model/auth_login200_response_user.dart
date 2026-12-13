//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class AuthLogin200ResponseUser {
  /// Returns a new [AuthLogin200ResponseUser] instance.
  AuthLogin200ResponseUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.company,
    this.canDictate,
  });

  int id;

  String name;

  String email;

  Role role;

  CompanyResource company;

  /// Whether the server can turn spoken words into work notes (see config/services.php). Only on the signed-in person's own profile, which is the one that carries the company.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? canDictate;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AuthLogin200ResponseUser &&
    other.id == id &&
    other.name == name &&
    other.email == email &&
    other.role == role &&
    other.company == company &&
    other.canDictate == canDictate;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (email.hashCode) +
    (role.hashCode) +
    (company.hashCode) +
    (canDictate == null ? 0 : canDictate!.hashCode);

  @override
  String toString() => 'AuthLogin200ResponseUser[id=$id, name=$name, email=$email, role=$role, company=$company, canDictate=$canDictate]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'email'] = this.email;
      json[r'role'] = this.role;
      json[r'company'] = this.company;
    if (this.canDictate != null) {
      json[r'can_dictate'] = this.canDictate;
    } else {
      json[r'can_dictate'] = null;
    }
    return json;
  }

  /// Returns a new [AuthLogin200ResponseUser] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AuthLogin200ResponseUser? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "AuthLogin200ResponseUser[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "AuthLogin200ResponseUser[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "AuthLogin200ResponseUser[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "AuthLogin200ResponseUser[name]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "AuthLogin200ResponseUser[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "AuthLogin200ResponseUser[email]" has a null value in JSON.');
        assert(json.containsKey(r'role'), 'Required key "AuthLogin200ResponseUser[role]" is missing from JSON.');
        assert(json[r'role'] != null, 'Required key "AuthLogin200ResponseUser[role]" has a null value in JSON.');
        assert(json.containsKey(r'company'), 'Required key "AuthLogin200ResponseUser[company]" is missing from JSON.');
        assert(json[r'company'] != null, 'Required key "AuthLogin200ResponseUser[company]" has a null value in JSON.');
        return true;
      }());

      return AuthLogin200ResponseUser(
        id: mapValueOfType<int>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        email: mapValueOfType<String>(json, r'email')!,
        role: Role.fromJson(json[r'role'])!,
        company: CompanyResource.fromJson(json[r'company'])!,
        canDictate: mapValueOfType<bool>(json, r'can_dictate'),
      );
    }
    return null;
  }

  static List<AuthLogin200ResponseUser> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AuthLogin200ResponseUser>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AuthLogin200ResponseUser.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AuthLogin200ResponseUser> mapFromJson(dynamic json) {
    final map = <String, AuthLogin200ResponseUser>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AuthLogin200ResponseUser.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AuthLogin200ResponseUser-objects as value to a dart map
  static Map<String, List<AuthLogin200ResponseUser>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AuthLogin200ResponseUser>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AuthLogin200ResponseUser.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'email',
    'role',
    'company',
  };
}

