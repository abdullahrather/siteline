//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomersStore201ResponseData {
  /// Returns a new [CustomersStore201ResponseData] instance.
  CustomersStore201ResponseData({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.notes,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.country,
    required this.vatId,
    required this.buyerReference,
    required this.peppolId,
    this.sitesCount,
    this.sites = const [],
  });

  String id;

  String name;

  String? email;

  String? phone;

  String? notes;

  String? street;

  String? postalCode;

  String? city;

  String? country;

  String? vatId;

  String? buyerReference;

  String? peppolId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? sitesCount;

  List<SiteResource> sites;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomersStore201ResponseData &&
    other.id == id &&
    other.name == name &&
    other.email == email &&
    other.phone == phone &&
    other.notes == notes &&
    other.street == street &&
    other.postalCode == postalCode &&
    other.city == city &&
    other.country == country &&
    other.vatId == vatId &&
    other.buyerReference == buyerReference &&
    other.peppolId == peppolId &&
    other.sitesCount == sitesCount &&
    _deepEquality.equals(other.sites, sites);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (phone == null ? 0 : phone!.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (street == null ? 0 : street!.hashCode) +
    (postalCode == null ? 0 : postalCode!.hashCode) +
    (city == null ? 0 : city!.hashCode) +
    (country == null ? 0 : country!.hashCode) +
    (vatId == null ? 0 : vatId!.hashCode) +
    (buyerReference == null ? 0 : buyerReference!.hashCode) +
    (peppolId == null ? 0 : peppolId!.hashCode) +
    (sitesCount == null ? 0 : sitesCount!.hashCode) +
    (sites.hashCode);

  @override
  String toString() => 'CustomersStore201ResponseData[id=$id, name=$name, email=$email, phone=$phone, notes=$notes, street=$street, postalCode=$postalCode, city=$city, country=$country, vatId=$vatId, buyerReference=$buyerReference, peppolId=$peppolId, sitesCount=$sitesCount, sites=$sites]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
    if (this.phone != null) {
      json[r'phone'] = this.phone;
    } else {
      json[r'phone'] = null;
    }
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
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
    if (this.buyerReference != null) {
      json[r'buyer_reference'] = this.buyerReference;
    } else {
      json[r'buyer_reference'] = null;
    }
    if (this.peppolId != null) {
      json[r'peppol_id'] = this.peppolId;
    } else {
      json[r'peppol_id'] = null;
    }
    if (this.sitesCount != null) {
      json[r'sites_count'] = this.sitesCount;
    } else {
      json[r'sites_count'] = null;
    }
      json[r'sites'] = this.sites;
    return json;
  }

  /// Returns a new [CustomersStore201ResponseData] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomersStore201ResponseData? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "CustomersStore201ResponseData[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CustomersStore201ResponseData[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CustomersStore201ResponseData[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CustomersStore201ResponseData[name]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "CustomersStore201ResponseData[email]" is missing from JSON.');
        assert(json.containsKey(r'phone'), 'Required key "CustomersStore201ResponseData[phone]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "CustomersStore201ResponseData[notes]" is missing from JSON.');
        assert(json.containsKey(r'street'), 'Required key "CustomersStore201ResponseData[street]" is missing from JSON.');
        assert(json.containsKey(r'postal_code'), 'Required key "CustomersStore201ResponseData[postal_code]" is missing from JSON.');
        assert(json.containsKey(r'city'), 'Required key "CustomersStore201ResponseData[city]" is missing from JSON.');
        assert(json.containsKey(r'country'), 'Required key "CustomersStore201ResponseData[country]" is missing from JSON.');
        assert(json.containsKey(r'vat_id'), 'Required key "CustomersStore201ResponseData[vat_id]" is missing from JSON.');
        assert(json.containsKey(r'buyer_reference'), 'Required key "CustomersStore201ResponseData[buyer_reference]" is missing from JSON.');
        assert(json.containsKey(r'peppol_id'), 'Required key "CustomersStore201ResponseData[peppol_id]" is missing from JSON.');
        assert(json.containsKey(r'sites'), 'Required key "CustomersStore201ResponseData[sites]" is missing from JSON.');
        assert(json[r'sites'] != null, 'Required key "CustomersStore201ResponseData[sites]" has a null value in JSON.');
        return true;
      }());

      return CustomersStore201ResponseData(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        email: mapValueOfType<String>(json, r'email'),
        phone: mapValueOfType<String>(json, r'phone'),
        notes: mapValueOfType<String>(json, r'notes'),
        street: mapValueOfType<String>(json, r'street'),
        postalCode: mapValueOfType<String>(json, r'postal_code'),
        city: mapValueOfType<String>(json, r'city'),
        country: mapValueOfType<String>(json, r'country'),
        vatId: mapValueOfType<String>(json, r'vat_id'),
        buyerReference: mapValueOfType<String>(json, r'buyer_reference'),
        peppolId: mapValueOfType<String>(json, r'peppol_id'),
        sitesCount: mapValueOfType<int>(json, r'sites_count'),
        sites: SiteResource.listFromJson(json[r'sites']),
      );
    }
    return null;
  }

  static List<CustomersStore201ResponseData> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomersStore201ResponseData>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomersStore201ResponseData.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomersStore201ResponseData> mapFromJson(dynamic json) {
    final map = <String, CustomersStore201ResponseData>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomersStore201ResponseData.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomersStore201ResponseData-objects as value to a dart map
  static Map<String, List<CustomersStore201ResponseData>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomersStore201ResponseData>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomersStore201ResponseData.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'email',
    'phone',
    'notes',
    'street',
    'postal_code',
    'city',
    'country',
    'vat_id',
    'buyer_reference',
    'peppol_id',
    'sites',
  };
}

