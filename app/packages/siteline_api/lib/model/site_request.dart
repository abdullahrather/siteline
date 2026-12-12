//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SiteRequest {
  /// Returns a new [SiteRequest] instance.
  SiteRequest({
    this.name,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.country,
    this.notes,
  });

  String? name;

  String street;

  String postalCode;

  String city;

  /// ISO 3166-1 alpha-2, such as DE or GB.
  String country;

  String? notes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SiteRequest &&
    other.name == name &&
    other.street == street &&
    other.postalCode == postalCode &&
    other.city == city &&
    other.country == country &&
    other.notes == notes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name == null ? 0 : name!.hashCode) +
    (street.hashCode) +
    (postalCode.hashCode) +
    (city.hashCode) +
    (country.hashCode) +
    (notes == null ? 0 : notes!.hashCode);

  @override
  String toString() => 'SiteRequest[name=$name, street=$street, postalCode=$postalCode, city=$city, country=$country, notes=$notes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.name != null) {
      json[r'name'] = this.name;
    } else {
      json[r'name'] = null;
    }
      json[r'street'] = this.street;
      json[r'postal_code'] = this.postalCode;
      json[r'city'] = this.city;
      json[r'country'] = this.country;
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
    return json;
  }

  /// Returns a new [SiteRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SiteRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'street'), 'Required key "SiteRequest[street]" is missing from JSON.');
        assert(json[r'street'] != null, 'Required key "SiteRequest[street]" has a null value in JSON.');
        assert(json.containsKey(r'postal_code'), 'Required key "SiteRequest[postal_code]" is missing from JSON.');
        assert(json[r'postal_code'] != null, 'Required key "SiteRequest[postal_code]" has a null value in JSON.');
        assert(json.containsKey(r'city'), 'Required key "SiteRequest[city]" is missing from JSON.');
        assert(json[r'city'] != null, 'Required key "SiteRequest[city]" has a null value in JSON.');
        assert(json.containsKey(r'country'), 'Required key "SiteRequest[country]" is missing from JSON.');
        assert(json[r'country'] != null, 'Required key "SiteRequest[country]" has a null value in JSON.');
        return true;
      }());

      return SiteRequest(
        name: mapValueOfType<String>(json, r'name'),
        street: mapValueOfType<String>(json, r'street')!,
        postalCode: mapValueOfType<String>(json, r'postal_code')!,
        city: mapValueOfType<String>(json, r'city')!,
        country: mapValueOfType<String>(json, r'country')!,
        notes: mapValueOfType<String>(json, r'notes'),
      );
    }
    return null;
  }

  static List<SiteRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SiteRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SiteRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SiteRequest> mapFromJson(dynamic json) {
    final map = <String, SiteRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SiteRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SiteRequest-objects as value to a dart map
  static Map<String, List<SiteRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SiteRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SiteRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'street',
    'postal_code',
    'city',
    'country',
  };
}

