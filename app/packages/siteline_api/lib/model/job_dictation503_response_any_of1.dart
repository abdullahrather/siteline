//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JobDictation503ResponseAnyOf1 {
  /// Returns a new [JobDictation503ResponseAnyOf1] instance.
  JobDictation503ResponseAnyOf1({
    required this.message,
  });

  JobDictation503ResponseAnyOf1MessageEnum message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JobDictation503ResponseAnyOf1 &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (message.hashCode);

  @override
  String toString() => 'JobDictation503ResponseAnyOf1[message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'message'] = this.message;
    return json;
  }

  /// Returns a new [JobDictation503ResponseAnyOf1] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JobDictation503ResponseAnyOf1? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'message'), 'Required key "JobDictation503ResponseAnyOf1[message]" is missing from JSON.');
        assert(json[r'message'] != null, 'Required key "JobDictation503ResponseAnyOf1[message]" has a null value in JSON.');
        return true;
      }());

      return JobDictation503ResponseAnyOf1(
        message: JobDictation503ResponseAnyOf1MessageEnum.fromJson(json[r'message'])!,
      );
    }
    return null;
  }

  static List<JobDictation503ResponseAnyOf1> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobDictation503ResponseAnyOf1>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobDictation503ResponseAnyOf1.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JobDictation503ResponseAnyOf1> mapFromJson(dynamic json) {
    final map = <String, JobDictation503ResponseAnyOf1>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JobDictation503ResponseAnyOf1.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JobDictation503ResponseAnyOf1-objects as value to a dart map
  static Map<String, List<JobDictation503ResponseAnyOf1>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JobDictation503ResponseAnyOf1>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JobDictation503ResponseAnyOf1.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'message',
  };
}


enum JobDictation503ResponseAnyOf1MessageEnum {
  dictationIsOffOnThisServerPeriod._(r'Dictation is off on this server.'),
  ;

  /// Instantiate a new enum with the provided value.
  const JobDictation503ResponseAnyOf1MessageEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [JobDictation503ResponseAnyOf1MessageEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static JobDictation503ResponseAnyOf1MessageEnum? fromJson(dynamic value) => JobDictation503ResponseAnyOf1MessageEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [JobDictation503ResponseAnyOf1MessageEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<JobDictation503ResponseAnyOf1MessageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobDictation503ResponseAnyOf1MessageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobDictation503ResponseAnyOf1MessageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [JobDictation503ResponseAnyOf1MessageEnum] to String,
/// and [decode] dynamic data back to [JobDictation503ResponseAnyOf1MessageEnum].
class JobDictation503ResponseAnyOf1MessageEnumTypeTransformer {
  factory JobDictation503ResponseAnyOf1MessageEnumTypeTransformer() => _instance ??= const JobDictation503ResponseAnyOf1MessageEnumTypeTransformer._();

  const JobDictation503ResponseAnyOf1MessageEnumTypeTransformer._();

  String encode(JobDictation503ResponseAnyOf1MessageEnum data) => data._value;

  /// Returns the instance of [JobDictation503ResponseAnyOf1MessageEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  JobDictation503ResponseAnyOf1MessageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is JobDictation503ResponseAnyOf1MessageEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'Dictation is off on this server.': return JobDictation503ResponseAnyOf1MessageEnum.dictationIsOffOnThisServerPeriod;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static JobDictation503ResponseAnyOf1MessageEnumTypeTransformer? _instance;
}


