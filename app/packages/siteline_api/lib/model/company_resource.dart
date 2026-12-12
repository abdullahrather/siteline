//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CompanyResource {
  /// Returns a new [CompanyResource] instance.
  CompanyResource({
    required this.id,
    required this.name,
    required this.country,
    required this.currency,
    required this.timezone,
  });

  String id;

  String name;

  String country;

  String currency;

  String timezone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CompanyResource &&
    other.id == id &&
    other.name == name &&
    other.country == country &&
    other.currency == currency &&
    other.timezone == timezone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (country.hashCode) +
    (currency.hashCode) +
    (timezone.hashCode);

  @override
  String toString() => 'CompanyResource[id=$id, name=$name, country=$country, currency=$currency, timezone=$timezone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'country'] = this.country;
      json[r'currency'] = this.currency;
      json[r'timezone'] = this.timezone;
    return json;
  }

  /// Returns a new [CompanyResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CompanyResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "CompanyResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CompanyResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CompanyResource[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CompanyResource[name]" has a null value in JSON.');
        assert(json.containsKey(r'country'), 'Required key "CompanyResource[country]" is missing from JSON.');
        assert(json[r'country'] != null, 'Required key "CompanyResource[country]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "CompanyResource[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "CompanyResource[currency]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "CompanyResource[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "CompanyResource[timezone]" has a null value in JSON.');
        return true;
      }());

      return CompanyResource(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        country: mapValueOfType<String>(json, r'country')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
      );
    }
    return null;
  }

  static List<CompanyResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CompanyResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CompanyResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CompanyResource> mapFromJson(dynamic json) {
    final map = <String, CompanyResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CompanyResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CompanyResource-objects as value to a dart map
  static Map<String, List<CompanyResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CompanyResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CompanyResource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'country',
    'currency',
    'timezone',
  };
}

