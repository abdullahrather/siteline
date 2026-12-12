//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SiteResource {
  /// Returns a new [SiteResource] instance.
  SiteResource({
    required this.id,
    required this.customerId,
    required this.name,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.country,
    required this.notes,
    required this.latitude,
    required this.longitude,
  });

  String id;

  String customerId;

  String? name;

  String street;

  String postalCode;

  String city;

  String country;

  String? notes;

  /// Where the address is on the map; null when it wasn't found.
  num? latitude;

  num? longitude;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SiteResource &&
    other.id == id &&
    other.customerId == customerId &&
    other.name == name &&
    other.street == street &&
    other.postalCode == postalCode &&
    other.city == city &&
    other.country == country &&
    other.notes == notes &&
    other.latitude == latitude &&
    other.longitude == longitude;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (customerId.hashCode) +
    (name == null ? 0 : name!.hashCode) +
    (street.hashCode) +
    (postalCode.hashCode) +
    (city.hashCode) +
    (country.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (latitude == null ? 0 : latitude!.hashCode) +
    (longitude == null ? 0 : longitude!.hashCode);

  @override
  String toString() => 'SiteResource[id=$id, customerId=$customerId, name=$name, street=$street, postalCode=$postalCode, city=$city, country=$country, notes=$notes, latitude=$latitude, longitude=$longitude]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'customer_id'] = this.customerId;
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
    if (this.latitude != null) {
      json[r'latitude'] = this.latitude;
    } else {
      json[r'latitude'] = null;
    }
    if (this.longitude != null) {
      json[r'longitude'] = this.longitude;
    } else {
      json[r'longitude'] = null;
    }
    return json;
  }

  /// Returns a new [SiteResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SiteResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "SiteResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "SiteResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'customer_id'), 'Required key "SiteResource[customer_id]" is missing from JSON.');
        assert(json[r'customer_id'] != null, 'Required key "SiteResource[customer_id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "SiteResource[name]" is missing from JSON.');
        assert(json.containsKey(r'street'), 'Required key "SiteResource[street]" is missing from JSON.');
        assert(json[r'street'] != null, 'Required key "SiteResource[street]" has a null value in JSON.');
        assert(json.containsKey(r'postal_code'), 'Required key "SiteResource[postal_code]" is missing from JSON.');
        assert(json[r'postal_code'] != null, 'Required key "SiteResource[postal_code]" has a null value in JSON.');
        assert(json.containsKey(r'city'), 'Required key "SiteResource[city]" is missing from JSON.');
        assert(json[r'city'] != null, 'Required key "SiteResource[city]" has a null value in JSON.');
        assert(json.containsKey(r'country'), 'Required key "SiteResource[country]" is missing from JSON.');
        assert(json[r'country'] != null, 'Required key "SiteResource[country]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "SiteResource[notes]" is missing from JSON.');
        assert(json.containsKey(r'latitude'), 'Required key "SiteResource[latitude]" is missing from JSON.');
        assert(json.containsKey(r'longitude'), 'Required key "SiteResource[longitude]" is missing from JSON.');
        return true;
      }());

      return SiteResource(
        id: mapValueOfType<String>(json, r'id')!,
        customerId: mapValueOfType<String>(json, r'customer_id')!,
        name: mapValueOfType<String>(json, r'name'),
        street: mapValueOfType<String>(json, r'street')!,
        postalCode: mapValueOfType<String>(json, r'postal_code')!,
        city: mapValueOfType<String>(json, r'city')!,
        country: mapValueOfType<String>(json, r'country')!,
        notes: mapValueOfType<String>(json, r'notes'),
        latitude: json[r'latitude'] == null
            ? null
            : num.parse('${json[r'latitude']}'),
        longitude: json[r'longitude'] == null
            ? null
            : num.parse('${json[r'longitude']}'),
      );
    }
    return null;
  }

  static List<SiteResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SiteResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SiteResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SiteResource> mapFromJson(dynamic json) {
    final map = <String, SiteResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SiteResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SiteResource-objects as value to a dart map
  static Map<String, List<SiteResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SiteResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SiteResource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'customer_id',
    'name',
    'street',
    'postal_code',
    'city',
    'country',
    'notes',
    'latitude',
    'longitude',
  };
}

