//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomersDestroy409Response {
  /// Returns a new [CustomersDestroy409Response] instance.
  CustomersDestroy409Response({
    required this.message,
  });

  /// Error overview.
  String message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomersDestroy409Response &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (message.hashCode);

  @override
  String toString() => 'CustomersDestroy409Response[message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'message'] = this.message;
    return json;
  }

  /// Returns a new [CustomersDestroy409Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomersDestroy409Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'message'), 'Required key "CustomersDestroy409Response[message]" is missing from JSON.');
        assert(json[r'message'] != null, 'Required key "CustomersDestroy409Response[message]" has a null value in JSON.');
        return true;
      }());

      return CustomersDestroy409Response(
        message: mapValueOfType<String>(json, r'message')!,
      );
    }
    return null;
  }

  static List<CustomersDestroy409Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomersDestroy409Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomersDestroy409Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomersDestroy409Response> mapFromJson(dynamic json) {
    final map = <String, CustomersDestroy409Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomersDestroy409Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomersDestroy409Response-objects as value to a dart map
  static Map<String, List<CustomersDestroy409Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomersDestroy409Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomersDestroy409Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'message',
  };
}

