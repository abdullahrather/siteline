//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JobInvoiceRequest {
  /// Returns a new [JobInvoiceRequest] instance.
  JobInvoiceRequest({
    this.locale,
    this.partial,
  });

  /// The language of the line texts; the app sends its own.
  JobInvoiceRequestLocaleEnum? locale;

  /// A new down payment invoice, instead of the job's final invoice.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? partial;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JobInvoiceRequest &&
    other.locale == locale &&
    other.partial == partial;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (locale == null ? 0 : locale!.hashCode) +
    (partial == null ? 0 : partial!.hashCode);

  @override
  String toString() => 'JobInvoiceRequest[locale=$locale, partial=$partial]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.locale != null) {
      json[r'locale'] = this.locale;
    } else {
      json[r'locale'] = null;
    }
    if (this.partial != null) {
      json[r'partial'] = this.partial;
    } else {
      json[r'partial'] = null;
    }
    return json;
  }

  /// Returns a new [JobInvoiceRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JobInvoiceRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return JobInvoiceRequest(
        locale: JobInvoiceRequestLocaleEnum.fromJson(json[r'locale']),
        partial: mapValueOfType<bool>(json, r'partial'),
      );
    }
    return null;
  }

  static List<JobInvoiceRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobInvoiceRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobInvoiceRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JobInvoiceRequest> mapFromJson(dynamic json) {
    final map = <String, JobInvoiceRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JobInvoiceRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JobInvoiceRequest-objects as value to a dart map
  static Map<String, List<JobInvoiceRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JobInvoiceRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JobInvoiceRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

/// The language of the line texts; the app sends its own.
enum JobInvoiceRequestLocaleEnum {
  en._(r'en'),
  de._(r'de'),
  ;

  /// Instantiate a new enum with the provided value.
  const JobInvoiceRequestLocaleEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [JobInvoiceRequestLocaleEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static JobInvoiceRequestLocaleEnum? fromJson(dynamic value) => JobInvoiceRequestLocaleEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [JobInvoiceRequestLocaleEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<JobInvoiceRequestLocaleEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobInvoiceRequestLocaleEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobInvoiceRequestLocaleEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [JobInvoiceRequestLocaleEnum] to String,
/// and [decode] dynamic data back to [JobInvoiceRequestLocaleEnum].
class JobInvoiceRequestLocaleEnumTypeTransformer {
  factory JobInvoiceRequestLocaleEnumTypeTransformer() => _instance ??= const JobInvoiceRequestLocaleEnumTypeTransformer._();

  const JobInvoiceRequestLocaleEnumTypeTransformer._();

  String encode(JobInvoiceRequestLocaleEnum data) => data._value;

  /// Returns the instance of [JobInvoiceRequestLocaleEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  JobInvoiceRequestLocaleEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is JobInvoiceRequestLocaleEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'en': return JobInvoiceRequestLocaleEnum.en;
        case r'de': return JobInvoiceRequestLocaleEnum.de;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static JobInvoiceRequestLocaleEnumTypeTransformer? _instance;
}


