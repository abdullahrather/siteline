//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkOrderResourceSignature {
  /// Returns a new [WorkOrderResourceSignature] instance.
  WorkOrderResourceSignature({
    required this.name,
    required this.signedAt,
  });

  String name;

  DateTime signedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkOrderResourceSignature &&
    other.name == name &&
    other.signedAt == signedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (signedAt.hashCode);

  @override
  String toString() => 'WorkOrderResourceSignature[name=$name, signedAt=$signedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
      json[r'signed_at'] = this.signedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [WorkOrderResourceSignature] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkOrderResourceSignature? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "WorkOrderResourceSignature[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "WorkOrderResourceSignature[name]" has a null value in JSON.');
        assert(json.containsKey(r'signed_at'), 'Required key "WorkOrderResourceSignature[signed_at]" is missing from JSON.');
        assert(json[r'signed_at'] != null, 'Required key "WorkOrderResourceSignature[signed_at]" has a null value in JSON.');
        return true;
      }());

      return WorkOrderResourceSignature(
        name: mapValueOfType<String>(json, r'name')!,
        signedAt: mapDateTime(json, r'signed_at', r'')!,
      );
    }
    return null;
  }

  static List<WorkOrderResourceSignature> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkOrderResourceSignature>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkOrderResourceSignature.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkOrderResourceSignature> mapFromJson(dynamic json) {
    final map = <String, WorkOrderResourceSignature>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkOrderResourceSignature.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkOrderResourceSignature-objects as value to a dart map
  static Map<String, List<WorkOrderResourceSignature>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkOrderResourceSignature>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkOrderResourceSignature.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'signed_at',
  };
}

