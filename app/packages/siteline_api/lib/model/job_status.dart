//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


enum JobStatus {
  planned._(r'planned'),
  inProgress._(r'in_progress'),
  done._(r'done'),
  cancelled._(r'cancelled'),
  ;

  /// Instantiate a new enum with the provided value.
  const JobStatus._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [JobStatus] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static JobStatus? fromJson(dynamic value) => JobStatusTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [JobStatus]
  /// that were successfully decoded from the passed [JSON][json].
  static List<JobStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [JobStatus] to String,
/// and [decode] dynamic data back to [JobStatus].
class JobStatusTypeTransformer {
  factory JobStatusTypeTransformer() => _instance ??= const JobStatusTypeTransformer._();

  const JobStatusTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(JobStatus data) => data._value;

  /// Returns the instance of [JobStatus] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  JobStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data is JobStatus) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'planned': return JobStatus.planned;
        case r'in_progress': return JobStatus.inProgress;
        case r'done': return JobStatus.done;
        case r'cancelled': return JobStatus.cancelled;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static JobStatusTypeTransformer? _instance;
}

