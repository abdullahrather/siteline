//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NotificationResource {
  /// Returns a new [NotificationResource] instance.
  NotificationResource({
    required this.id,
    required this.kind,
    required this.jobId,
    required this.jobTitle,
    required this.startsAt,
    required this.by,
    required this.readAt,
    required this.createdAt,
  });

  String id;

  NotificationResourceKindEnum kind;

  String jobId;

  String jobTitle;

  /// @format date-time
  String? startsAt;

  /// Who made the change, by name.
  String? by;

  DateTime? readAt;

  DateTime? createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NotificationResource &&
    other.id == id &&
    other.kind == kind &&
    other.jobId == jobId &&
    other.jobTitle == jobTitle &&
    other.startsAt == startsAt &&
    other.by == by &&
    other.readAt == readAt &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (jobId.hashCode) +
    (jobTitle.hashCode) +
    (startsAt == null ? 0 : startsAt!.hashCode) +
    (by == null ? 0 : by!.hashCode) +
    (readAt == null ? 0 : readAt!.hashCode) +
    (createdAt == null ? 0 : createdAt!.hashCode);

  @override
  String toString() => 'NotificationResource[id=$id, kind=$kind, jobId=$jobId, jobTitle=$jobTitle, startsAt=$startsAt, by=$by, readAt=$readAt, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'job_id'] = this.jobId;
      json[r'job_title'] = this.jobTitle;
    if (this.startsAt != null) {
      json[r'starts_at'] = this.startsAt;
    } else {
      json[r'starts_at'] = null;
    }
    if (this.by != null) {
      json[r'by'] = this.by;
    } else {
      json[r'by'] = null;
    }
    if (this.readAt != null) {
      json[r'read_at'] = this.readAt!.toUtc().toIso8601String();
    } else {
      json[r'read_at'] = null;
    }
    if (this.createdAt != null) {
      json[r'created_at'] = this.createdAt!.toUtc().toIso8601String();
    } else {
      json[r'created_at'] = null;
    }
    return json;
  }

  /// Returns a new [NotificationResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NotificationResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "NotificationResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "NotificationResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'kind'), 'Required key "NotificationResource[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "NotificationResource[kind]" has a null value in JSON.');
        assert(json.containsKey(r'job_id'), 'Required key "NotificationResource[job_id]" is missing from JSON.');
        assert(json[r'job_id'] != null, 'Required key "NotificationResource[job_id]" has a null value in JSON.');
        assert(json.containsKey(r'job_title'), 'Required key "NotificationResource[job_title]" is missing from JSON.');
        assert(json[r'job_title'] != null, 'Required key "NotificationResource[job_title]" has a null value in JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "NotificationResource[starts_at]" is missing from JSON.');
        assert(json.containsKey(r'by'), 'Required key "NotificationResource[by]" is missing from JSON.');
        assert(json.containsKey(r'read_at'), 'Required key "NotificationResource[read_at]" is missing from JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "NotificationResource[created_at]" is missing from JSON.');
        return true;
      }());

      return NotificationResource(
        id: mapValueOfType<String>(json, r'id')!,
        kind: NotificationResourceKindEnum.fromJson(json[r'kind'])!,
        jobId: mapValueOfType<String>(json, r'job_id')!,
        jobTitle: mapValueOfType<String>(json, r'job_title')!,
        startsAt: mapValueOfType<String>(json, r'starts_at'),
        by: mapValueOfType<String>(json, r'by'),
        readAt: mapDateTime(json, r'read_at', r''),
        createdAt: mapDateTime(json, r'created_at', r''),
      );
    }
    return null;
  }

  static List<NotificationResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NotificationResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NotificationResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NotificationResource> mapFromJson(dynamic json) {
    final map = <String, NotificationResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NotificationResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NotificationResource-objects as value to a dart map
  static Map<String, List<NotificationResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NotificationResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NotificationResource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'job_id',
    'job_title',
    'starts_at',
    'by',
    'read_at',
    'created_at',
  };
}


enum NotificationResourceKindEnum {
  assigned._(r'assigned'),
  unassigned._(r'unassigned'),
  cancelled._(r'cancelled'),
  finished._(r'finished'),
  ;

  /// Instantiate a new enum with the provided value.
  const NotificationResourceKindEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [NotificationResourceKindEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static NotificationResourceKindEnum? fromJson(dynamic value) => NotificationResourceKindEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [NotificationResourceKindEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<NotificationResourceKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NotificationResourceKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NotificationResourceKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [NotificationResourceKindEnum] to String,
/// and [decode] dynamic data back to [NotificationResourceKindEnum].
class NotificationResourceKindEnumTypeTransformer {
  factory NotificationResourceKindEnumTypeTransformer() => _instance ??= const NotificationResourceKindEnumTypeTransformer._();

  const NotificationResourceKindEnumTypeTransformer._();

  String encode(NotificationResourceKindEnum data) => data._value;

  /// Returns the instance of [NotificationResourceKindEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  NotificationResourceKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is NotificationResourceKindEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'assigned': return NotificationResourceKindEnum.assigned;
        case r'unassigned': return NotificationResourceKindEnum.unassigned;
        case r'cancelled': return NotificationResourceKindEnum.cancelled;
        case r'finished': return NotificationResourceKindEnum.finished;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static NotificationResourceKindEnumTypeTransformer? _instance;
}


