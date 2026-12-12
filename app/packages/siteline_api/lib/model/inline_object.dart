//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InlineObject {
  /// Returns a new [InlineObject] instance.
  InlineObject({
    required this.message,
    this.errors = const {},
  });

  /// Errors overview.
  String message;

  /// A detailed description of each field that failed validation.
  Map<String, List<String>> errors;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InlineObject &&
    other.message == message &&
    _deepEquality.equals(other.errors, errors);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (message.hashCode) +
    (errors.hashCode);

  @override
  String toString() => 'InlineObject[message=$message, errors=$errors]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'message'] = this.message;
      json[r'errors'] = this.errors;
    return json;
  }

  /// Returns a new [InlineObject] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InlineObject? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'message'), 'Required key "InlineObject[message]" is missing from JSON.');
        assert(json[r'message'] != null, 'Required key "InlineObject[message]" has a null value in JSON.');
        assert(json.containsKey(r'errors'), 'Required key "InlineObject[errors]" is missing from JSON.');
        assert(json[r'errors'] != null, 'Required key "InlineObject[errors]" has a null value in JSON.');
        return true;
      }());

      return InlineObject(
        message: mapValueOfType<String>(json, r'message')!,
        errors: json[r'errors'] == null
          ? const {}
            : (json[r'errors'] as Map<String, dynamic>).map((k, v) => MapEntry(k, v == null ? const <String>[] : (v as List).map((value) => value as String).toList(growable: false))),
      );
    }
    return null;
  }

  static List<InlineObject> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InlineObject>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InlineObject.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InlineObject> mapFromJson(dynamic json) {
    final map = <String, InlineObject>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InlineObject.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InlineObject-objects as value to a dart map
  static Map<String, List<InlineObject>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InlineObject>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InlineObject.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'message',
    'errors',
  };
}

