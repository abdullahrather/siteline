//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceResourcePrepaymentsInner {
  /// Returns a new [InvoiceResourcePrepaymentsInner] instance.
  InvoiceResourcePrepaymentsInner({
    required this.number,
    required this.issuedOn,
    required this.net,
    required this.vat,
    required this.gross,
  });

  String number;

  String issuedOn;

  num net;

  num vat;

  num gross;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceResourcePrepaymentsInner &&
    other.number == number &&
    other.issuedOn == issuedOn &&
    other.net == net &&
    other.vat == vat &&
    other.gross == gross;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (number.hashCode) +
    (issuedOn.hashCode) +
    (net.hashCode) +
    (vat.hashCode) +
    (gross.hashCode);

  @override
  String toString() => 'InvoiceResourcePrepaymentsInner[number=$number, issuedOn=$issuedOn, net=$net, vat=$vat, gross=$gross]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'number'] = this.number;
      json[r'issued_on'] = this.issuedOn;
      json[r'net'] = this.net;
      json[r'vat'] = this.vat;
      json[r'gross'] = this.gross;
    return json;
  }

  /// Returns a new [InvoiceResourcePrepaymentsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceResourcePrepaymentsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'number'), 'Required key "InvoiceResourcePrepaymentsInner[number]" is missing from JSON.');
        assert(json[r'number'] != null, 'Required key "InvoiceResourcePrepaymentsInner[number]" has a null value in JSON.');
        assert(json.containsKey(r'issued_on'), 'Required key "InvoiceResourcePrepaymentsInner[issued_on]" is missing from JSON.');
        assert(json[r'issued_on'] != null, 'Required key "InvoiceResourcePrepaymentsInner[issued_on]" has a null value in JSON.');
        assert(json.containsKey(r'net'), 'Required key "InvoiceResourcePrepaymentsInner[net]" is missing from JSON.');
        assert(json[r'net'] != null, 'Required key "InvoiceResourcePrepaymentsInner[net]" has a null value in JSON.');
        assert(json.containsKey(r'vat'), 'Required key "InvoiceResourcePrepaymentsInner[vat]" is missing from JSON.');
        assert(json[r'vat'] != null, 'Required key "InvoiceResourcePrepaymentsInner[vat]" has a null value in JSON.');
        assert(json.containsKey(r'gross'), 'Required key "InvoiceResourcePrepaymentsInner[gross]" is missing from JSON.');
        assert(json[r'gross'] != null, 'Required key "InvoiceResourcePrepaymentsInner[gross]" has a null value in JSON.');
        return true;
      }());

      return InvoiceResourcePrepaymentsInner(
        number: mapValueOfType<String>(json, r'number')!,
        issuedOn: mapValueOfType<String>(json, r'issued_on')!,
        net: num.parse('${json[r'net']}'),
        vat: num.parse('${json[r'vat']}'),
        gross: num.parse('${json[r'gross']}'),
      );
    }
    return null;
  }

  static List<InvoiceResourcePrepaymentsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceResourcePrepaymentsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceResourcePrepaymentsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceResourcePrepaymentsInner> mapFromJson(dynamic json) {
    final map = <String, InvoiceResourcePrepaymentsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceResourcePrepaymentsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceResourcePrepaymentsInner-objects as value to a dart map
  static Map<String, List<InvoiceResourcePrepaymentsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceResourcePrepaymentsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceResourcePrepaymentsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'number',
    'issued_on',
    'net',
    'vat',
    'gross',
  };
}

