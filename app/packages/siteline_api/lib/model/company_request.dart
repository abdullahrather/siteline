//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CompanyRequest {
  /// Returns a new [CompanyRequest] instance.
  CompanyRequest({
    required this.name,
    this.street,
    this.postalCode,
    this.city,
    required this.country,
    required this.currency,
    this.email,
    this.phone,
    this.vatId,
    this.taxNumber,
    this.peppolId,
    this.iban,
    this.bic,
    this.hourlyRate,
    this.vatRate,
    this.paymentDays,
    this.smallBusiness,
  });

  String name;

  String? street;

  String? postalCode;

  String? city;

  /// ISO 3166-1 alpha-2, such as DE or GB.
  String country;

  /// ISO 4217, such as EUR or GBP.
  String currency;

  String? email;

  String? phone;

  /// VAT identification number with its country prefix, such as DE123456789.
  String? vatId;

  String? taxNumber;

  /// Peppol participant ID: an EAS scheme code and the identifier, such as 9930:DE123456789.
  String? peppolId;

  String? iban;

  String? bic;

  num? hourlyRate;

  num? vatRate;

  /// Minimum value: 0
  /// Maximum value: 365
  int? paymentDays;

  /// Charges no VAT under § 19 UStG.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? smallBusiness;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CompanyRequest &&
    other.name == name &&
    other.street == street &&
    other.postalCode == postalCode &&
    other.city == city &&
    other.country == country &&
    other.currency == currency &&
    other.email == email &&
    other.phone == phone &&
    other.vatId == vatId &&
    other.taxNumber == taxNumber &&
    other.peppolId == peppolId &&
    other.iban == iban &&
    other.bic == bic &&
    other.hourlyRate == hourlyRate &&
    other.vatRate == vatRate &&
    other.paymentDays == paymentDays &&
    other.smallBusiness == smallBusiness;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (street == null ? 0 : street!.hashCode) +
    (postalCode == null ? 0 : postalCode!.hashCode) +
    (city == null ? 0 : city!.hashCode) +
    (country.hashCode) +
    (currency.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (phone == null ? 0 : phone!.hashCode) +
    (vatId == null ? 0 : vatId!.hashCode) +
    (taxNumber == null ? 0 : taxNumber!.hashCode) +
    (peppolId == null ? 0 : peppolId!.hashCode) +
    (iban == null ? 0 : iban!.hashCode) +
    (bic == null ? 0 : bic!.hashCode) +
    (hourlyRate == null ? 0 : hourlyRate!.hashCode) +
    (vatRate == null ? 0 : vatRate!.hashCode) +
    (paymentDays == null ? 0 : paymentDays!.hashCode) +
    (smallBusiness == null ? 0 : smallBusiness!.hashCode);

  @override
  String toString() => 'CompanyRequest[name=$name, street=$street, postalCode=$postalCode, city=$city, country=$country, currency=$currency, email=$email, phone=$phone, vatId=$vatId, taxNumber=$taxNumber, peppolId=$peppolId, iban=$iban, bic=$bic, hourlyRate=$hourlyRate, vatRate=$vatRate, paymentDays=$paymentDays, smallBusiness=$smallBusiness]';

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
      json[r'country'] = this.country;
      json[r'currency'] = this.currency;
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
    if (this.peppolId != null) {
      json[r'peppol_id'] = this.peppolId;
    } else {
      json[r'peppol_id'] = null;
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
    if (this.hourlyRate != null) {
      json[r'hourly_rate'] = this.hourlyRate;
    } else {
      json[r'hourly_rate'] = null;
    }
    if (this.vatRate != null) {
      json[r'vat_rate'] = this.vatRate;
    } else {
      json[r'vat_rate'] = null;
    }
    if (this.paymentDays != null) {
      json[r'payment_days'] = this.paymentDays;
    } else {
      json[r'payment_days'] = null;
    }
    if (this.smallBusiness != null) {
      json[r'small_business'] = this.smallBusiness;
    } else {
      json[r'small_business'] = null;
    }
    return json;
  }

  /// Returns a new [CompanyRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CompanyRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "CompanyRequest[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CompanyRequest[name]" has a null value in JSON.');
        assert(json.containsKey(r'country'), 'Required key "CompanyRequest[country]" is missing from JSON.');
        assert(json[r'country'] != null, 'Required key "CompanyRequest[country]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "CompanyRequest[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "CompanyRequest[currency]" has a null value in JSON.');
        return true;
      }());

      return CompanyRequest(
        name: mapValueOfType<String>(json, r'name')!,
        street: mapValueOfType<String>(json, r'street'),
        postalCode: mapValueOfType<String>(json, r'postal_code'),
        city: mapValueOfType<String>(json, r'city'),
        country: mapValueOfType<String>(json, r'country')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        email: mapValueOfType<String>(json, r'email'),
        phone: mapValueOfType<String>(json, r'phone'),
        vatId: mapValueOfType<String>(json, r'vat_id'),
        taxNumber: mapValueOfType<String>(json, r'tax_number'),
        peppolId: mapValueOfType<String>(json, r'peppol_id'),
        iban: mapValueOfType<String>(json, r'iban'),
        bic: mapValueOfType<String>(json, r'bic'),
        hourlyRate: json[r'hourly_rate'] == null
            ? null
            : num.parse('${json[r'hourly_rate']}'),
        vatRate: json[r'vat_rate'] == null
            ? null
            : num.parse('${json[r'vat_rate']}'),
        paymentDays: mapValueOfType<int>(json, r'payment_days'),
        smallBusiness: mapValueOfType<bool>(json, r'small_business'),
      );
    }
    return null;
  }

  static List<CompanyRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CompanyRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CompanyRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CompanyRequest> mapFromJson(dynamic json) {
    final map = <String, CompanyRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CompanyRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CompanyRequest-objects as value to a dart map
  static Map<String, List<CompanyRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CompanyRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CompanyRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'country',
    'currency',
  };
}

