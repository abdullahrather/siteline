//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JobDictation200ResponseData {
  /// Returns a new [JobDictation200ResponseData] instance.
  JobDictation200ResponseData({
    required this.transcript,
    required this.workNotes,
    this.materials = const [],
  });

  String transcript;

  String workNotes;

  List<JobDictation200ResponseDataMaterialsInner> materials;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JobDictation200ResponseData &&
    other.transcript == transcript &&
    other.workNotes == workNotes &&
    _deepEquality.equals(other.materials, materials);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (transcript.hashCode) +
    (workNotes.hashCode) +
    (materials.hashCode);

  @override
  String toString() => 'JobDictation200ResponseData[transcript=$transcript, workNotes=$workNotes, materials=$materials]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'transcript'] = this.transcript;
      json[r'work_notes'] = this.workNotes;
      json[r'materials'] = this.materials;
    return json;
  }

  /// Returns a new [JobDictation200ResponseData] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JobDictation200ResponseData? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'transcript'), 'Required key "JobDictation200ResponseData[transcript]" is missing from JSON.');
        assert(json[r'transcript'] != null, 'Required key "JobDictation200ResponseData[transcript]" has a null value in JSON.');
        assert(json.containsKey(r'work_notes'), 'Required key "JobDictation200ResponseData[work_notes]" is missing from JSON.');
        assert(json[r'work_notes'] != null, 'Required key "JobDictation200ResponseData[work_notes]" has a null value in JSON.');
        assert(json.containsKey(r'materials'), 'Required key "JobDictation200ResponseData[materials]" is missing from JSON.');
        assert(json[r'materials'] != null, 'Required key "JobDictation200ResponseData[materials]" has a null value in JSON.');
        return true;
      }());

      return JobDictation200ResponseData(
        transcript: mapValueOfType<String>(json, r'transcript')!,
        workNotes: mapValueOfType<String>(json, r'work_notes')!,
        materials: JobDictation200ResponseDataMaterialsInner.listFromJson(json[r'materials']),
      );
    }
    return null;
  }

  static List<JobDictation200ResponseData> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobDictation200ResponseData>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobDictation200ResponseData.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JobDictation200ResponseData> mapFromJson(dynamic json) {
    final map = <String, JobDictation200ResponseData>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JobDictation200ResponseData.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JobDictation200ResponseData-objects as value to a dart map
  static Map<String, List<JobDictation200ResponseData>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JobDictation200ResponseData>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JobDictation200ResponseData.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'transcript',
    'work_notes',
    'materials',
  };
}

