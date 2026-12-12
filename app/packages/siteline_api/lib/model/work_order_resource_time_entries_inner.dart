//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkOrderResourceTimeEntriesInner {
  /// Returns a new [WorkOrderResourceTimeEntriesInner] instance.
  WorkOrderResourceTimeEntriesInner({
    required this.id,
    required this.user,
    required this.startedAt,
    required this.endedAt,
  });

  String id;

  WorkOrderResourceAssigneesInner user;

  DateTime startedAt;

  DateTime? endedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkOrderResourceTimeEntriesInner &&
    other.id == id &&
    other.user == user &&
    other.startedAt == startedAt &&
    other.endedAt == endedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (user.hashCode) +
    (startedAt.hashCode) +
    (endedAt == null ? 0 : endedAt!.hashCode);

  @override
  String toString() => 'WorkOrderResourceTimeEntriesInner[id=$id, user=$user, startedAt=$startedAt, endedAt=$endedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'user'] = this.user;
      json[r'started_at'] = this.startedAt.toUtc().toIso8601String();
    if (this.endedAt != null) {
      json[r'ended_at'] = this.endedAt!.toUtc().toIso8601String();
    } else {
      json[r'ended_at'] = null;
    }
    return json;
  }

  /// Returns a new [WorkOrderResourceTimeEntriesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkOrderResourceTimeEntriesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "WorkOrderResourceTimeEntriesInner[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "WorkOrderResourceTimeEntriesInner[id]" has a null value in JSON.');
        assert(json.containsKey(r'user'), 'Required key "WorkOrderResourceTimeEntriesInner[user]" is missing from JSON.');
        assert(json[r'user'] != null, 'Required key "WorkOrderResourceTimeEntriesInner[user]" has a null value in JSON.');
        assert(json.containsKey(r'started_at'), 'Required key "WorkOrderResourceTimeEntriesInner[started_at]" is missing from JSON.');
        assert(json[r'started_at'] != null, 'Required key "WorkOrderResourceTimeEntriesInner[started_at]" has a null value in JSON.');
        assert(json.containsKey(r'ended_at'), 'Required key "WorkOrderResourceTimeEntriesInner[ended_at]" is missing from JSON.');
        return true;
      }());

      return WorkOrderResourceTimeEntriesInner(
        id: mapValueOfType<String>(json, r'id')!,
        user: WorkOrderResourceAssigneesInner.fromJson(json[r'user'])!,
        startedAt: mapDateTime(json, r'started_at', r'')!,
        endedAt: mapDateTime(json, r'ended_at', r''),
      );
    }
    return null;
  }

  static List<WorkOrderResourceTimeEntriesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkOrderResourceTimeEntriesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkOrderResourceTimeEntriesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkOrderResourceTimeEntriesInner> mapFromJson(dynamic json) {
    final map = <String, WorkOrderResourceTimeEntriesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkOrderResourceTimeEntriesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkOrderResourceTimeEntriesInner-objects as value to a dart map
  static Map<String, List<WorkOrderResourceTimeEntriesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkOrderResourceTimeEntriesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkOrderResourceTimeEntriesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'user',
    'started_at',
    'ended_at',
  };
}

