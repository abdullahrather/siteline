//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TimeEntriesUpdateRequest {
  /// Returns a new [TimeEntriesUpdateRequest] instance.
  TimeEntriesUpdateRequest({
    required this.jobId,
    required this.startedAt,
    this.endedAt,
  });

  String jobId;

  DateTime startedAt;

  DateTime? endedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TimeEntriesUpdateRequest &&
    other.jobId == jobId &&
    other.startedAt == startedAt &&
    other.endedAt == endedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (jobId.hashCode) +
    (startedAt.hashCode) +
    (endedAt == null ? 0 : endedAt!.hashCode);

  @override
  String toString() => 'TimeEntriesUpdateRequest[jobId=$jobId, startedAt=$startedAt, endedAt=$endedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'job_id'] = this.jobId;
      json[r'started_at'] = this.startedAt.toUtc().toIso8601String();
    if (this.endedAt != null) {
      json[r'ended_at'] = this.endedAt!.toUtc().toIso8601String();
    } else {
      json[r'ended_at'] = null;
    }
    return json;
  }

  /// Returns a new [TimeEntriesUpdateRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TimeEntriesUpdateRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'job_id'), 'Required key "TimeEntriesUpdateRequest[job_id]" is missing from JSON.');
        assert(json[r'job_id'] != null, 'Required key "TimeEntriesUpdateRequest[job_id]" has a null value in JSON.');
        assert(json.containsKey(r'started_at'), 'Required key "TimeEntriesUpdateRequest[started_at]" is missing from JSON.');
        assert(json[r'started_at'] != null, 'Required key "TimeEntriesUpdateRequest[started_at]" has a null value in JSON.');
        return true;
      }());

      return TimeEntriesUpdateRequest(
        jobId: mapValueOfType<String>(json, r'job_id')!,
        startedAt: mapDateTime(json, r'started_at', r'')!,
        endedAt: mapDateTime(json, r'ended_at', r''),
      );
    }
    return null;
  }

  static List<TimeEntriesUpdateRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TimeEntriesUpdateRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TimeEntriesUpdateRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TimeEntriesUpdateRequest> mapFromJson(dynamic json) {
    final map = <String, TimeEntriesUpdateRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TimeEntriesUpdateRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TimeEntriesUpdateRequest-objects as value to a dart map
  static Map<String, List<TimeEntriesUpdateRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TimeEntriesUpdateRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TimeEntriesUpdateRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'job_id',
    'started_at',
  };
}

