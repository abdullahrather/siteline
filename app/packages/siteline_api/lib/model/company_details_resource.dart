//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CompanyDetailsResource {
  /// Returns a new [CompanyDetailsResource] instance.
  CompanyDetailsResource({
    required this.id,
    required this.name,
    required this.country,
    required this.currency,
    required this.timezone,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.email,
    required this.phone,
    required this.vatId,
    required this.taxNumber,
    required this.peppolId,
    required this.iban,
    required this.bic,
    required this.hourlyRate,
    required this.vatRate,
    required this.paymentDays,
    required this.smallBusiness,
  });

  String id;

  String name;

  String country;

  String currency;

  String timezone;

  String? street;

  String? postalCode;

  String? city;

  String? email;

  String? phone;

  String? vatId;

  String? taxNumber;

  String? peppolId;

  String? iban;

  String? bic;

  num? hourlyRate;

  num? vatRate;

  int? paymentDays;

  bool smallBusiness;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CompanyDetailsResource &&
    other.id == id &&
    other.name == name &&
    other.country == country &&
    other.currency == currency &&
    other.timezone == timezone &&
    other.street == street &&
    other.postalCode == postalCode &&
    other.city == city &&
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
    (id.hashCode) +
    (name.hashCode) +
    (country.hashCode) +
    (currency.hashCode) +
    (timezone.hashCode) +
    (street == null ? 0 : street!.hashCode) +
    (postalCode == null ? 0 : postalCode!.hashCode) +
    (city == null ? 0 : city!.hashCode) +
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
    (smallBusiness.hashCode);

  @override
  String toString() => 'CompanyDetailsResource[id=$id, name=$name, country=$country, currency=$currency, timezone=$timezone, street=$street, postalCode=$postalCode, city=$city, email=$email, phone=$phone, vatId=$vatId, taxNumber=$taxNumber, peppolId=$peppolId, iban=$iban, bic=$bic, hourlyRate=$hourlyRate, vatRate=$vatRate, paymentDays=$paymentDays, smallBusiness=$smallBusiness]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'country'] = this.country;
      json[r'currency'] = this.currency;
      json[r'timezone'] = this.timezone;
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
      json[r'small_business'] = this.smallBusiness;
    return json;
  }

  /// Returns a new [CompanyDetailsResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CompanyDetailsResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "CompanyDetailsResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CompanyDetailsResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CompanyDetailsResource[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CompanyDetailsResource[name]" has a null value in JSON.');
        assert(json.containsKey(r'country'), 'Required key "CompanyDetailsResource[country]" is missing from JSON.');
        assert(json[r'country'] != null, 'Required key "CompanyDetailsResource[country]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "CompanyDetailsResource[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "CompanyDetailsResource[currency]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "CompanyDetailsResource[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "CompanyDetailsResource[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'street'), 'Required key "CompanyDetailsResource[street]" is missing from JSON.');
        assert(json.containsKey(r'postal_code'), 'Required key "CompanyDetailsResource[postal_code]" is missing from JSON.');
        assert(json.containsKey(r'city'), 'Required key "CompanyDetailsResource[city]" is missing from JSON.');
        assert(json.containsKey(r'email'), 'Required key "CompanyDetailsResource[email]" is missing from JSON.');
        assert(json.containsKey(r'phone'), 'Required key "CompanyDetailsResource[phone]" is missing from JSON.');
        assert(json.containsKey(r'vat_id'), 'Required key "CompanyDetailsResource[vat_id]" is missing from JSON.');
        assert(json.containsKey(r'tax_number'), 'Required key "CompanyDetailsResource[tax_number]" is missing from JSON.');
        assert(json.containsKey(r'peppol_id'), 'Required key "CompanyDetailsResource[peppol_id]" is missing from JSON.');
        assert(json.containsKey(r'iban'), 'Required key "CompanyDetailsResource[iban]" is missing from JSON.');
        assert(json.containsKey(r'bic'), 'Required key "CompanyDetailsResource[bic]" is missing from JSON.');
        assert(json.containsKey(r'hourly_rate'), 'Required key "CompanyDetailsResource[hourly_rate]" is missing from JSON.');
        assert(json.containsKey(r'vat_rate'), 'Required key "CompanyDetailsResource[vat_rate]" is missing from JSON.');
        assert(json.containsKey(r'payment_days'), 'Required key "CompanyDetailsResource[payment_days]" is missing from JSON.');
        assert(json.containsKey(r'small_business'), 'Required key "CompanyDetailsResource[small_business]" is missing from JSON.');
        assert(json[r'small_business'] != null, 'Required key "CompanyDetailsResource[small_business]" has a null value in JSON.');
        return true;
      }());

      return CompanyDetailsResource(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        country: mapValueOfType<String>(json, r'country')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        street: mapValueOfType<String>(json, r'street'),
        postalCode: mapValueOfType<String>(json, r'postal_code'),
        city: mapValueOfType<String>(json, r'city'),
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
        smallBusiness: mapValueOfType<bool>(json, r'small_business')!,
      );
    }
    return null;
  }

  static List<CompanyDetailsResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CompanyDetailsResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CompanyDetailsResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CompanyDetailsResource> mapFromJson(dynamic json) {
    final map = <String, CompanyDetailsResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CompanyDetailsResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CompanyDetailsResource-objects as value to a dart map
  static Map<String, List<CompanyDetailsResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CompanyDetailsResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CompanyDetailsResource.listFromJson(entry.value, growable: growable,);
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
    'street',
    'postal_code',
    'city',
    'email',
    'phone',
    'vat_id',
    'tax_number',
    'peppol_id',
    'iban',
    'bic',
    'hourly_rate',
    'vat_rate',
    'payment_days',
    'small_business',
  };
}

