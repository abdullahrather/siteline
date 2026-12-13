//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomerRequest {
  /// Returns a new [CustomerRequest] instance.
  CustomerRequest({
    required this.name,
    this.email,
    this.phone,
    this.notes,
    this.street,
    this.postalCode,
    this.city,
    this.country,
    this.vatId,
    this.buyerReference,
    this.peppolId,
  });

  String name;

  String? email;

  String? phone;

  String? notes;

  /// The billing address: all of it or none of it.
  String? street;

  String? postalCode;

  String? city;

  /// ISO 3166-1 alpha-2, such as DE or GB.
  String? country;

  /// VAT identification number with its country prefix, such as DE123456789.
  String? vatId;

  String? buyerReference;

  /// Peppol participant ID: an EAS scheme code and the identifier, such as 9930:DE123456789.
  String? peppolId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomerRequest &&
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
    other.peppolId == peppolId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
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
    (peppolId == null ? 0 : peppolId!.hashCode);

  @override
  String toString() => 'CustomerRequest[name=$name, email=$email, phone=$phone, notes=$notes, street=$street, postalCode=$postalCode, city=$city, country=$country, vatId=$vatId, buyerReference=$buyerReference, peppolId=$peppolId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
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
    return json;
  }

  /// Returns a new [CustomerRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomerRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "CustomerRequest[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CustomerRequest[name]" has a null value in JSON.');
        return true;
      }());

      return CustomerRequest(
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
      );
    }
    return null;
  }

  static List<CustomerRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomerRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomerRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomerRequest> mapFromJson(dynamic json) {
    final map = <String, CustomerRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomerRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomerRequest-objects as value to a dart map
  static Map<String, List<CustomerRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomerRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomerRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
  };
}

