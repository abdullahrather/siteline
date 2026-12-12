//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceResourceVatRatesInner {
  /// Returns a new [InvoiceResourceVatRatesInner] instance.
  InvoiceResourceVatRatesInner({
    required this.rate,
    required this.net,
    required this.vat,
  });

  num rate;

  num net;

  num vat;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceResourceVatRatesInner &&
    other.rate == rate &&
    other.net == net &&
    other.vat == vat;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (rate.hashCode) +
    (net.hashCode) +
    (vat.hashCode);

  @override
  String toString() => 'InvoiceResourceVatRatesInner[rate=$rate, net=$net, vat=$vat]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'rate'] = this.rate;
      json[r'net'] = this.net;
      json[r'vat'] = this.vat;
    return json;
  }

  /// Returns a new [InvoiceResourceVatRatesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceResourceVatRatesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'rate'), 'Required key "InvoiceResourceVatRatesInner[rate]" is missing from JSON.');
        assert(json[r'rate'] != null, 'Required key "InvoiceResourceVatRatesInner[rate]" has a null value in JSON.');
        assert(json.containsKey(r'net'), 'Required key "InvoiceResourceVatRatesInner[net]" is missing from JSON.');
        assert(json[r'net'] != null, 'Required key "InvoiceResourceVatRatesInner[net]" has a null value in JSON.');
        assert(json.containsKey(r'vat'), 'Required key "InvoiceResourceVatRatesInner[vat]" is missing from JSON.');
        assert(json[r'vat'] != null, 'Required key "InvoiceResourceVatRatesInner[vat]" has a null value in JSON.');
        return true;
      }());

      return InvoiceResourceVatRatesInner(
        rate: num.parse('${json[r'rate']}'),
        net: num.parse('${json[r'net']}'),
        vat: num.parse('${json[r'vat']}'),
      );
    }
    return null;
  }

  static List<InvoiceResourceVatRatesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceResourceVatRatesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceResourceVatRatesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceResourceVatRatesInner> mapFromJson(dynamic json) {
    final map = <String, InvoiceResourceVatRatesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceResourceVatRatesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceResourceVatRatesInner-objects as value to a dart map
  static Map<String, List<InvoiceResourceVatRatesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceResourceVatRatesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceResourceVatRatesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'rate',
    'net',
    'vat',
  };
}

