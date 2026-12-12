//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PushTokenStoreRequest {
  /// Returns a new [PushTokenStoreRequest] instance.
  PushTokenStoreRequest({
    required this.token,
    required this.platform,
    required this.locale,
  });

  String token;

  PushTokenStoreRequestPlatformEnum platform;

  PushTokenStoreRequestLocaleEnum locale;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PushTokenStoreRequest &&
    other.token == token &&
    other.platform == platform &&
    other.locale == locale;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (token.hashCode) +
    (platform.hashCode) +
    (locale.hashCode);

  @override
  String toString() => 'PushTokenStoreRequest[token=$token, platform=$platform, locale=$locale]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'token'] = this.token;
      json[r'platform'] = this.platform;
      json[r'locale'] = this.locale;
    return json;
  }

  /// Returns a new [PushTokenStoreRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PushTokenStoreRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'token'), 'Required key "PushTokenStoreRequest[token]" is missing from JSON.');
        assert(json[r'token'] != null, 'Required key "PushTokenStoreRequest[token]" has a null value in JSON.');
        assert(json.containsKey(r'platform'), 'Required key "PushTokenStoreRequest[platform]" is missing from JSON.');
        assert(json[r'platform'] != null, 'Required key "PushTokenStoreRequest[platform]" has a null value in JSON.');
        assert(json.containsKey(r'locale'), 'Required key "PushTokenStoreRequest[locale]" is missing from JSON.');
        assert(json[r'locale'] != null, 'Required key "PushTokenStoreRequest[locale]" has a null value in JSON.');
        return true;
      }());

      return PushTokenStoreRequest(
        token: mapValueOfType<String>(json, r'token')!,
        platform: PushTokenStoreRequestPlatformEnum.fromJson(json[r'platform'])!,
        locale: PushTokenStoreRequestLocaleEnum.fromJson(json[r'locale'])!,
      );
    }
    return null;
  }

  static List<PushTokenStoreRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PushTokenStoreRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PushTokenStoreRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PushTokenStoreRequest> mapFromJson(dynamic json) {
    final map = <String, PushTokenStoreRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PushTokenStoreRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PushTokenStoreRequest-objects as value to a dart map
  static Map<String, List<PushTokenStoreRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PushTokenStoreRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PushTokenStoreRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'token',
    'platform',
    'locale',
  };
}


enum PushTokenStoreRequestPlatformEnum {
  android._(r'android'),
  web._(r'web'),
  ;

  /// Instantiate a new enum with the provided value.
  const PushTokenStoreRequestPlatformEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [PushTokenStoreRequestPlatformEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static PushTokenStoreRequestPlatformEnum? fromJson(dynamic value) => PushTokenStoreRequestPlatformEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [PushTokenStoreRequestPlatformEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<PushTokenStoreRequestPlatformEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PushTokenStoreRequestPlatformEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PushTokenStoreRequestPlatformEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PushTokenStoreRequestPlatformEnum] to String,
/// and [decode] dynamic data back to [PushTokenStoreRequestPlatformEnum].
class PushTokenStoreRequestPlatformEnumTypeTransformer {
  factory PushTokenStoreRequestPlatformEnumTypeTransformer() => _instance ??= const PushTokenStoreRequestPlatformEnumTypeTransformer._();

  const PushTokenStoreRequestPlatformEnumTypeTransformer._();

  String encode(PushTokenStoreRequestPlatformEnum data) => data._value;

  /// Returns the instance of [PushTokenStoreRequestPlatformEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PushTokenStoreRequestPlatformEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is PushTokenStoreRequestPlatformEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'android': return PushTokenStoreRequestPlatformEnum.android;
        case r'web': return PushTokenStoreRequestPlatformEnum.web;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static PushTokenStoreRequestPlatformEnumTypeTransformer? _instance;
}



enum PushTokenStoreRequestLocaleEnum {
  en._(r'en'),
  de._(r'de'),
  ;

  /// Instantiate a new enum with the provided value.
  const PushTokenStoreRequestLocaleEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [PushTokenStoreRequestLocaleEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static PushTokenStoreRequestLocaleEnum? fromJson(dynamic value) => PushTokenStoreRequestLocaleEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [PushTokenStoreRequestLocaleEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<PushTokenStoreRequestLocaleEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PushTokenStoreRequestLocaleEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PushTokenStoreRequestLocaleEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [PushTokenStoreRequestLocaleEnum] to String,
/// and [decode] dynamic data back to [PushTokenStoreRequestLocaleEnum].
class PushTokenStoreRequestLocaleEnumTypeTransformer {
  factory PushTokenStoreRequestLocaleEnumTypeTransformer() => _instance ??= const PushTokenStoreRequestLocaleEnumTypeTransformer._();

  const PushTokenStoreRequestLocaleEnumTypeTransformer._();

  String encode(PushTokenStoreRequestLocaleEnum data) => data._value;

  /// Returns the instance of [PushTokenStoreRequestLocaleEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  PushTokenStoreRequestLocaleEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is PushTokenStoreRequestLocaleEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'en': return PushTokenStoreRequestLocaleEnum.en;
        case r'de': return PushTokenStoreRequestLocaleEnum.de;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static PushTokenStoreRequestLocaleEnumTypeTransformer? _instance;
}


