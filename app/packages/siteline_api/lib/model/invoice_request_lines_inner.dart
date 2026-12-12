//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceRequestLinesInner {
  /// Returns a new [InvoiceRequestLinesInner] instance.
  InvoiceRequestLinesInner({
    required this.description,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.vatRate,
  });

  String description;

  num quantity;

  Unit unit;

  /// Net; negative for a discount.
  num unitPrice;

  num vatRate;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceRequestLinesInner &&
    other.description == description &&
    other.quantity == quantity &&
    other.unit == unit &&
    other.unitPrice == unitPrice &&
    other.vatRate == vatRate;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (description.hashCode) +
    (quantity.hashCode) +
    (unit.hashCode) +
    (unitPrice.hashCode) +
    (vatRate.hashCode);

  @override
  String toString() => 'InvoiceRequestLinesInner[description=$description, quantity=$quantity, unit=$unit, unitPrice=$unitPrice, vatRate=$vatRate]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'description'] = this.description;
      json[r'quantity'] = this.quantity;
      json[r'unit'] = this.unit;
      json[r'unit_price'] = this.unitPrice;
      json[r'vat_rate'] = this.vatRate;
    return json;
  }

  /// Returns a new [InvoiceRequestLinesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceRequestLinesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'description'), 'Required key "InvoiceRequestLinesInner[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "InvoiceRequestLinesInner[description]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "InvoiceRequestLinesInner[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "InvoiceRequestLinesInner[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "InvoiceRequestLinesInner[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "InvoiceRequestLinesInner[unit]" has a null value in JSON.');
        assert(json.containsKey(r'unit_price'), 'Required key "InvoiceRequestLinesInner[unit_price]" is missing from JSON.');
        assert(json[r'unit_price'] != null, 'Required key "InvoiceRequestLinesInner[unit_price]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rate'), 'Required key "InvoiceRequestLinesInner[vat_rate]" is missing from JSON.');
        assert(json[r'vat_rate'] != null, 'Required key "InvoiceRequestLinesInner[vat_rate]" has a null value in JSON.');
        return true;
      }());

      return InvoiceRequestLinesInner(
        description: mapValueOfType<String>(json, r'description')!,
        quantity: num.parse('${json[r'quantity']}'),
        unit: Unit.fromJson(json[r'unit'])!,
        unitPrice: num.parse('${json[r'unit_price']}'),
        vatRate: num.parse('${json[r'vat_rate']}'),
      );
    }
    return null;
  }

  static List<InvoiceRequestLinesInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceRequestLinesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceRequestLinesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceRequestLinesInner> mapFromJson(dynamic json) {
    final map = <String, InvoiceRequestLinesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceRequestLinesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceRequestLinesInner-objects as value to a dart map
  static Map<String, List<InvoiceRequestLinesInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceRequestLinesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceRequestLinesInner.listFromJson(entry.value, growable: growable,);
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
  };
}

