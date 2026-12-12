//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkOrderResourceChecklistInner {
  /// Returns a new [WorkOrderResourceChecklistInner] instance.
  WorkOrderResourceChecklistInner({
    required this.id,
    required this.label,
    required this.done,
  });

  String id;

  String label;

  bool done;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkOrderResourceChecklistInner &&
    other.id == id &&
    other.label == label &&
    other.done == done;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (label.hashCode) +
    (done.hashCode);

  @override
  String toString() => 'WorkOrderResourceChecklistInner[id=$id, label=$label, done=$done]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'label'] = this.label;
      json[r'done'] = this.done;
    return json;
  }

  /// Returns a new [WorkOrderResourceChecklistInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkOrderResourceChecklistInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "WorkOrderResourceChecklistInner[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "WorkOrderResourceChecklistInner[id]" has a null value in JSON.');
        assert(json.containsKey(r'label'), 'Required key "WorkOrderResourceChecklistInner[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "WorkOrderResourceChecklistInner[label]" has a null value in JSON.');
        assert(json.containsKey(r'done'), 'Required key "WorkOrderResourceChecklistInner[done]" is missing from JSON.');
        assert(json[r'done'] != null, 'Required key "WorkOrderResourceChecklistInner[done]" has a null value in JSON.');
        return true;
      }());

      return WorkOrderResourceChecklistInner(
        id: mapValueOfType<String>(json, r'id')!,
        label: mapValueOfType<String>(json, r'label')!,
        done: mapValueOfType<bool>(json, r'done')!,
      );
    }
    return null;
  }

  static List<WorkOrderResourceChecklistInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkOrderResourceChecklistInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkOrderResourceChecklistInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkOrderResourceChecklistInner> mapFromJson(dynamic json) {
    final map = <String, WorkOrderResourceChecklistInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkOrderResourceChecklistInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkOrderResourceChecklistInner-objects as value to a dart map
  static Map<String, List<WorkOrderResourceChecklistInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkOrderResourceChecklistInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkOrderResourceChecklistInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'label',
    'done',
  };
}

