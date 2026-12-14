//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceResourceBuyer {
  /// Returns a new [InvoiceResourceBuyer] instance.
  InvoiceResourceBuyer({
    required this.name,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.country,
    required this.vatId,
  });

  String name;

  String? street;

  String? postalCode;

  String? city;

  String? country;

  String? vatId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceResourceBuyer &&
    other.name == name &&
    other.street == street &&
    other.postalCode == postalCode &&
    other.city == city &&
    other.country == country &&
    other.vatId == vatId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (street == null ? 0 : street!.hashCode) +
    (postalCode == null ? 0 : postalCode!.hashCode) +
    (city == null ? 0 : city!.hashCode) +
    (country == null ? 0 : country!.hashCode) +
    (vatId == null ? 0 : vatId!.hashCode);

  @override
  String toString() => 'InvoiceResourceBuyer[name=$name, street=$street, postalCode=$postalCode, city=$city, country=$country, vatId=$vatId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
    if (this.street != null) {
      json[r'street'] = this.street;
    } else {
      json[r'street'] = null;
    }
    if (this.postalCode != null) {
      json[r'postal_code'] = this.postalCode;
    } else {
      json[r'postal_code'] = null;
    }
    if (this.city != null) {
      json[r'city'] = this.city;
    } else {
      json[r'city'] = null;
    }
    if (this.country != null) {
      json[r'country'] = this.country;
    } else {
      json[r'country'] = null;
    }
    if (this.vatId != null) {
      json[r'vat_id'] = this.vatId;
    } else {
      json[r'vat_id'] = null;
    }
    return json;
  }

  /// Returns a new [InvoiceResourceBuyer] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceResourceBuyer? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "InvoiceResourceBuyer[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "InvoiceResourceBuyer[name]" has a null value in JSON.');
        assert(json.containsKey(r'street'), 'Required key "InvoiceResourceBuyer[street]" is missing from JSON.');
        assert(json.containsKey(r'postal_code'), 'Required key "InvoiceResourceBuyer[postal_code]" is missing from JSON.');
        assert(json.containsKey(r'city'), 'Required key "InvoiceResourceBuyer[city]" is missing from JSON.');
        assert(json.containsKey(r'country'), 'Required key "InvoiceResourceBuyer[country]" is missing from JSON.');
        assert(json.containsKey(r'vat_id'), 'Required key "InvoiceResourceBuyer[vat_id]" is missing from JSON.');
        return true;
      }());

      return InvoiceResourceBuyer(
        name: mapValueOfType<String>(json, r'name')!,
        street: mapValueOfType<String>(json, r'street'),
        postalCode: mapValueOfType<String>(json, r'postal_code'),
        city: mapValueOfType<String>(json, r'city'),
        country: mapValueOfType<String>(json, r'country'),
        vatId: mapValueOfType<String>(json, r'vat_id'),
      );
    }
    return null;
  }

  static List<InvoiceResourceBuyer> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceResourceBuyer>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceResourceBuyer.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceResourceBuyer> mapFromJson(dynamic json) {
    final map = <String, InvoiceResourceBuyer>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceResourceBuyer.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceResourceBuyer-objects as value to a dart map
  static Map<String, List<InvoiceResourceBuyer>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceResourceBuyer>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceResourceBuyer.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'street',
    'postal_code',
    'city',
    'country',
    'vat_id',
  };
}

