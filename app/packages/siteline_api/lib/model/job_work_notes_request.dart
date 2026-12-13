//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JobWorkNotesRequest {
  /// Returns a new [JobWorkNotesRequest] instance.
  JobWorkNotesRequest({
    required this.workNotes,
    required this.changedAt,
  });

  String? workNotes;

  DateTime changedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JobWorkNotesRequest &&
    other.workNotes == workNotes &&
    other.changedAt == changedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (workNotes == null ? 0 : workNotes!.hashCode) +
    (changedAt.hashCode);

  @override
  String toString() => 'JobWorkNotesRequest[workNotes=$workNotes, changedAt=$changedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.workNotes != null) {
      json[r'work_notes'] = this.workNotes;
    } else {
      json[r'work_notes'] = null;
    }
      json[r'changed_at'] = this.changedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [JobWorkNotesRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JobWorkNotesRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'work_notes'), 'Required key "JobWorkNotesRequest[work_notes]" is missing from JSON.');
        assert(json.containsKey(r'changed_at'), 'Required key "JobWorkNotesRequest[changed_at]" is missing from JSON.');
        assert(json[r'changed_at'] != null, 'Required key "JobWorkNotesRequest[changed_at]" has a null value in JSON.');
        return true;
      }());

      return JobWorkNotesRequest(
        workNotes: mapValueOfType<String>(json, r'work_notes'),
        changedAt: mapDateTime(json, r'changed_at', r'')!,
      );
    }
    return null;
  }

  static List<JobWorkNotesRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobWorkNotesRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobWorkNotesRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JobWorkNotesRequest> mapFromJson(dynamic json) {
    final map = <String, JobWorkNotesRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JobWorkNotesRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JobWorkNotesRequest-objects as value to a dart map
  static Map<String, List<JobWorkNotesRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JobWorkNotesRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JobWorkNotesRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'work_notes',
    'changed_at',
  };
}

