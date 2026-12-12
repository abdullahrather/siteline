//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Live200Response {
  /// Returns a new [Live200Response] instance.
  Live200Response({
    required this.key,
    required this.port,
    required this.scheme,
  });

  String key;

  int port;

  Live200ResponseSchemeEnum scheme;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Live200Response &&
    other.key == key &&
    other.port == port &&
    other.scheme == scheme;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (port.hashCode) +
    (scheme.hashCode);

  @override
  String toString() => 'Live200Response[key=$key, port=$port, scheme=$scheme]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'port'] = this.port;
      json[r'scheme'] = this.scheme;
    return json;
  }

  /// Returns a new [Live200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Live200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'key'), 'Required key "Live200Response[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "Live200Response[key]" has a null value in JSON.');
        assert(json.containsKey(r'port'), 'Required key "Live200Response[port]" is missing from JSON.');
        assert(json[r'port'] != null, 'Required key "Live200Response[port]" has a null value in JSON.');
        assert(json.containsKey(r'scheme'), 'Required key "Live200Response[scheme]" is missing from JSON.');
        assert(json[r'scheme'] != null, 'Required key "Live200Response[scheme]" has a null value in JSON.');
        return true;
      }());

      return Live200Response(
        key: mapValueOfType<String>(json, r'key')!,
        port: mapValueOfType<int>(json, r'port')!,
        scheme: Live200ResponseSchemeEnum.fromJson(json[r'scheme'])!,
      );
    }
    return null;
  }

  static List<Live200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Live200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Live200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Live200Response> mapFromJson(dynamic json) {
    final map = <String, Live200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Live200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Live200Response-objects as value to a dart map
  static Map<String, List<Live200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Live200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Live200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'port',
    'scheme',
  };
}


enum Live200ResponseSchemeEnum {
  http._(r'http'),
  https._(r'https'),
  ;

  /// Instantiate a new enum with the provided value.
  const Live200ResponseSchemeEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [Live200ResponseSchemeEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static Live200ResponseSchemeEnum? fromJson(dynamic value) => Live200ResponseSchemeEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [Live200ResponseSchemeEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<Live200ResponseSchemeEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Live200ResponseSchemeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Live200ResponseSchemeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [Live200ResponseSchemeEnum] to String,
/// and [decode] dynamic data back to [Live200ResponseSchemeEnum].
class Live200ResponseSchemeEnumTypeTransformer {
  factory Live200ResponseSchemeEnumTypeTransformer() => _instance ??= const Live200ResponseSchemeEnumTypeTransformer._();

  const Live200ResponseSchemeEnumTypeTransformer._();

  String encode(Live200ResponseSchemeEnum data) => data._value;

  /// Returns the instance of [Live200ResponseSchemeEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  Live200ResponseSchemeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is Live200ResponseSchemeEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'http': return Live200ResponseSchemeEnum.http;
        case r'https': return Live200ResponseSchemeEnum.https;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static Live200ResponseSchemeEnumTypeTransformer? _instance;
}


