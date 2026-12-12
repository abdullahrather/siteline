//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceResourceSeller {
  /// Returns a new [InvoiceResourceSeller] instance.
  InvoiceResourceSeller({
    required this.name,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.country,
    required this.vatId,
    required this.taxNumber,
    required this.iban,
    required this.bic,
  });

  String name;

  String? street;

  String? postalCode;

  String? city;

  String? country;

  String? vatId;

  String? taxNumber;

  String? iban;

  String? bic;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceResourceSeller &&
    other.name == name &&
    other.street == street &&
    other.postalCode == postalCode &&
    other.city == city &&
    other.country == country &&
    other.vatId == vatId &&
    other.taxNumber == taxNumber &&
    other.iban == iban &&
    other.bic == bic;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (street == null ? 0 : street!.hashCode) +
    (postalCode == null ? 0 : postalCode!.hashCode) +
    (city == null ? 0 : city!.hashCode) +
    (country == null ? 0 : country!.hashCode) +
    (vatId == null ? 0 : vatId!.hashCode) +
    (taxNumber == null ? 0 : taxNumber!.hashCode) +
    (iban == null ? 0 : iban!.hashCode) +
    (bic == null ? 0 : bic!.hashCode);

  @override
  String toString() => 'InvoiceResourceSeller[name=$name, street=$street, postalCode=$postalCode, city=$city, country=$country, vatId=$vatId, taxNumber=$taxNumber, iban=$iban, bic=$bic]';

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
    if (this.taxNumber != null) {
      json[r'tax_number'] = this.taxNumber;
    } else {
      json[r'tax_number'] = null;
    }
    if (this.iban != null) {
      json[r'iban'] = this.iban;
    } else {
      json[r'iban'] = null;
    }
    if (this.bic != null) {
      json[r'bic'] = this.bic;
    } else {
      json[r'bic'] = null;
    }
    return json;
  }

  /// Returns a new [InvoiceResourceSeller] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceResourceSeller? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "InvoiceResourceSeller[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "InvoiceResourceSeller[name]" has a null value in JSON.');
        assert(json.containsKey(r'street'), 'Required key "InvoiceResourceSeller[street]" is missing from JSON.');
        assert(json.containsKey(r'postal_code'), 'Required key "InvoiceResourceSeller[postal_code]" is missing from JSON.');
        assert(json.containsKey(r'city'), 'Required key "InvoiceResourceSeller[city]" is missing from JSON.');
        assert(json.containsKey(r'country'), 'Required key "InvoiceResourceSeller[country]" is missing from JSON.');
        assert(json.containsKey(r'vat_id'), 'Required key "InvoiceResourceSeller[vat_id]" is missing from JSON.');
        assert(json.containsKey(r'tax_number'), 'Required key "InvoiceResourceSeller[tax_number]" is missing from JSON.');
        assert(json.containsKey(r'iban'), 'Required key "InvoiceResourceSeller[iban]" is missing from JSON.');
        assert(json.containsKey(r'bic'), 'Required key "InvoiceResourceSeller[bic]" is missing from JSON.');
        return true;
      }());

      return InvoiceResourceSeller(
        name: mapValueOfType<String>(json, r'name')!,
        street: mapValueOfType<String>(json, r'street'),
        postalCode: mapValueOfType<String>(json, r'postal_code'),
        city: mapValueOfType<String>(json, r'city'),
        country: mapValueOfType<String>(json, r'country'),
        vatId: mapValueOfType<String>(json, r'vat_id'),
        taxNumber: mapValueOfType<String>(json, r'tax_number'),
        iban: mapValueOfType<String>(json, r'iban'),
        bic: mapValueOfType<String>(json, r'bic'),
      );
    }
    return null;
  }

  static List<InvoiceResourceSeller> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceResourceSeller>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceResourceSeller.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceResourceSeller> mapFromJson(dynamic json) {
    final map = <String, InvoiceResourceSeller>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceResourceSeller.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceResourceSeller-objects as value to a dart map
  static Map<String, List<InvoiceResourceSeller>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceResourceSeller>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceResourceSeller.listFromJson(entry.value, growable: growable,);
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
    'tax_number',
    'iban',
    'bic',
  };
}

