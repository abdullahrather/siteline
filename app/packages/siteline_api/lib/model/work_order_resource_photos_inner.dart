//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkOrderResourcePhotosInner {
  /// Returns a new [WorkOrderResourcePhotosInner] instance.
  WorkOrderResourcePhotosInner({
    required this.id,
    required this.user,
    required this.takenAt,
  });

  String id;

  WorkOrderResourceAssigneesInner user;

  DateTime takenAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkOrderResourcePhotosInner &&
    other.id == id &&
    other.user == user &&
    other.takenAt == takenAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (user.hashCode) +
    (takenAt.hashCode);

  @override
  String toString() => 'WorkOrderResourcePhotosInner[id=$id, user=$user, takenAt=$takenAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'user'] = this.user;
      json[r'taken_at'] = this.takenAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [WorkOrderResourcePhotosInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkOrderResourcePhotosInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "WorkOrderResourcePhotosInner[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "WorkOrderResourcePhotosInner[id]" has a null value in JSON.');
        assert(json.containsKey(r'user'), 'Required key "WorkOrderResourcePhotosInner[user]" is missing from JSON.');
        assert(json[r'user'] != null, 'Required key "WorkOrderResourcePhotosInner[user]" has a null value in JSON.');
        assert(json.containsKey(r'taken_at'), 'Required key "WorkOrderResourcePhotosInner[taken_at]" is missing from JSON.');
        assert(json[r'taken_at'] != null, 'Required key "WorkOrderResourcePhotosInner[taken_at]" has a null value in JSON.');
        return true;
      }());

      return WorkOrderResourcePhotosInner(
        id: mapValueOfType<String>(json, r'id')!,
        user: WorkOrderResourceAssigneesInner.fromJson(json[r'user'])!,
        takenAt: mapDateTime(json, r'taken_at', r'')!,
      );
    }
    return null;
  }

  static List<WorkOrderResourcePhotosInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkOrderResourcePhotosInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkOrderResourcePhotosInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkOrderResourcePhotosInner> mapFromJson(dynamic json) {
    final map = <String, WorkOrderResourcePhotosInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkOrderResourcePhotosInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkOrderResourcePhotosInner-objects as value to a dart map
  static Map<String, List<WorkOrderResourcePhotosInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkOrderResourcePhotosInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkOrderResourcePhotosInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'user',
    'taken_at',
  };
}

