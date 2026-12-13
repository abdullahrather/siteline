//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JobDictation503ResponseAnyOf {
  /// Returns a new [JobDictation503ResponseAnyOf] instance.
  JobDictation503ResponseAnyOf({
    required this.message,
  });

  JobDictation503ResponseAnyOfMessageEnum message;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JobDictation503ResponseAnyOf &&
    other.message == message;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (message.hashCode);

  @override
  String toString() => 'JobDictation503ResponseAnyOf[message=$message]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'message'] = this.message;
    return json;
  }

  /// Returns a new [JobDictation503ResponseAnyOf] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JobDictation503ResponseAnyOf? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'message'), 'Required key "JobDictation503ResponseAnyOf[message]" is missing from JSON.');
        assert(json[r'message'] != null, 'Required key "JobDictation503ResponseAnyOf[message]" has a null value in JSON.');
        return true;
      }());

      return JobDictation503ResponseAnyOf(
        message: JobDictation503ResponseAnyOfMessageEnum.fromJson(json[r'message'])!,
      );
    }
    return null;
  }

  static List<JobDictation503ResponseAnyOf> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobDictation503ResponseAnyOf>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobDictation503ResponseAnyOf.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JobDictation503ResponseAnyOf> mapFromJson(dynamic json) {
    final map = <String, JobDictation503ResponseAnyOf>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JobDictation503ResponseAnyOf.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JobDictation503ResponseAnyOf-objects as value to a dart map
  static Map<String, List<JobDictation503ResponseAnyOf>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JobDictation503ResponseAnyOf>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JobDictation503ResponseAnyOf.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'message',
  };
}


enum JobDictation503ResponseAnyOfMessageEnum {
  dictationIsNotAvailableRightNowPeriod._(r'Dictation is not available right now.'),
  ;

  /// Instantiate a new enum with the provided value.
  const JobDictation503ResponseAnyOfMessageEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [JobDictation503ResponseAnyOfMessageEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static JobDictation503ResponseAnyOfMessageEnum? fromJson(dynamic value) => JobDictation503ResponseAnyOfMessageEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [JobDictation503ResponseAnyOfMessageEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<JobDictation503ResponseAnyOfMessageEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobDictation503ResponseAnyOfMessageEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobDictation503ResponseAnyOfMessageEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [JobDictation503ResponseAnyOfMessageEnum] to String,
/// and [decode] dynamic data back to [JobDictation503ResponseAnyOfMessageEnum].
class JobDictation503ResponseAnyOfMessageEnumTypeTransformer {
  factory JobDictation503ResponseAnyOfMessageEnumTypeTransformer() => _instance ??= const JobDictation503ResponseAnyOfMessageEnumTypeTransformer._();

  const JobDictation503ResponseAnyOfMessageEnumTypeTransformer._();

  String encode(JobDictation503ResponseAnyOfMessageEnum data) => data._value;

  /// Returns the instance of [JobDictation503ResponseAnyOfMessageEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  JobDictation503ResponseAnyOfMessageEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is JobDictation503ResponseAnyOfMessageEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'Dictation is not available right now.': return JobDictation503ResponseAnyOfMessageEnum.dictationIsNotAvailableRightNowPeriod;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static JobDictation503ResponseAnyOfMessageEnumTypeTransformer? _instance;
}


