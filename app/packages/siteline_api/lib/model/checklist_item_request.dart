//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ChecklistItemRequest {
  /// Returns a new [ChecklistItemRequest] instance.
  ChecklistItemRequest({
    required this.done,
    required this.changedAt,
  });

  bool done;

  DateTime changedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChecklistItemRequest &&
    other.done == done &&
    other.changedAt == changedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (done.hashCode) +
    (changedAt.hashCode);

  @override
  String toString() => 'ChecklistItemRequest[done=$done, changedAt=$changedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'done'] = this.done;
      json[r'changed_at'] = this.changedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ChecklistItemRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ChecklistItemRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'done'), 'Required key "ChecklistItemRequest[done]" is missing from JSON.');
        assert(json[r'done'] != null, 'Required key "ChecklistItemRequest[done]" has a null value in JSON.');
        assert(json.containsKey(r'changed_at'), 'Required key "ChecklistItemRequest[changed_at]" is missing from JSON.');
        assert(json[r'changed_at'] != null, 'Required key "ChecklistItemRequest[changed_at]" has a null value in JSON.');
        return true;
      }());

      return ChecklistItemRequest(
        done: mapValueOfType<bool>(json, r'done')!,
        changedAt: mapDateTime(json, r'changed_at', r'')!,
      );
    }
    return null;
  }

  static List<ChecklistItemRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChecklistItemRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChecklistItemRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChecklistItemRequest> mapFromJson(dynamic json) {
    final map = <String, ChecklistItemRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ChecklistItemRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChecklistItemRequest-objects as value to a dart map
  static Map<String, List<ChecklistItemRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChecklistItemRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChecklistItemRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'done',
    'changed_at',
  };
}

