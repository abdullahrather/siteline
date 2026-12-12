//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceResourceLinesInner {
  /// Returns a new [InvoiceResourceLinesInner] instance.
  InvoiceResourceLinesInner({
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.vatRate,
    required this.net,
  });

  String description;

  num quantity;

  Unit unit;

  num unitPrice;

  num vatRate;

  num net;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceResourceLinesInner &&
    other.description == description &&
    other.quantity == quantity &&
    other.unit == unit &&
    other.unitPrice == unitPrice &&
    other.vatRate == vatRate &&
    other.net == net;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (description.hashCode) +
    (quantity.hashCode) +
    (unit.hashCode) +
    (unitPrice.hashCode) +
    (vatRate.hashCode) +
    (net.hashCode);

  @override
  String toString() => 'InvoiceResourceLinesInner[description=$description, quantity=$quantity, unit=$unit, unitPrice=$unitPrice, vatRate=$vatRate, net=$net]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'description'] = this.description;
      json[r'quantity'] = this.quantity;
      json[r'unit'] = this.unit;
      json[r'unit_price'] = this.unitPrice;
      json[r'vat_rate'] = this.vatRate;
      json[r'net'] = this.net;
    return json;
  }

  /// Returns a new [InvoiceResourceLinesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceResourceLinesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'description'), 'Required key "InvoiceResourceLinesInner[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "InvoiceResourceLinesInner[description]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "InvoiceResourceLinesInner[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "InvoiceResourceLinesInner[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "InvoiceResourceLinesInner[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "InvoiceResourceLinesInner[unit]" has a null value in JSON.');
        assert(json.containsKey(r'unit_price'), 'Required key "InvoiceResourceLinesInner[unit_price]" is missing from JSON.');
        assert(json[r'unit_price'] != null, 'Required key "InvoiceResourceLinesInner[unit_price]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate'), 'Required key "InvoiceResourceLinesInner[vat_rate]" is missing from JSON.');
        assert(json[r'vat_rate'] != null, 'Required key "InvoiceResourceLinesInner[vat_rate]" has a null value in JSON.');
        assert(json.containsKey(r'net'), 'Required key "InvoiceResourceLinesInner[net]" is missing from JSON.');
        assert(json[r'net'] != null, 'Required key "InvoiceResourceLinesInner[net]" has a null value in JSON.');
        return true;
      }());

      return InvoiceResourceLinesInner(
        description: mapValueOfType<String>(json, r'description')!,
        quantity: num.parse('${json[r'quantity']}'),
        unit: Unit.fromJson(json[r'unit'])!,
        unitPrice: num.parse('${json[r'unit_price']}'),
        vatRate: num.parse('${json[r'vat_rate']}'),
        net: num.parse('${json[r'net']}'),
      );
    }
    return null;
  }

  static List<InvoiceResourceLinesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceResourceLinesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceResourceLinesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceResourceLinesInner> mapFromJson(dynamic json) {
    final map = <String, InvoiceResourceLinesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceResourceLinesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceResourceLinesInner-objects as value to a dart map
  static Map<String, List<InvoiceResourceLinesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceResourceLinesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceResourceLinesInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'description',
    'quantity',
    'unit',
    'unit_price',
    'vat_rate',
    'net',
  };
}

