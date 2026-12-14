//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// How an invoice deals with VAT. Standard: the line rates apply. Reverse charge (§ 13b UStG): the customer, a business, owes the VAT, so the invoice has none, says so and names both VAT IDs; common for building work for other building firms. Small business (§ 19 UStG): the company charges no VAT at all. 
enum VatTreatment {
  standard._(r'standard'),
  reverseCharge._(r'reverse_charge'),
  smallBusiness._(r'small_business'),
  ;

  /// Instantiate a new enum with the provided value.
  const VatTreatment._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [VatTreatment] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static VatTreatment? fromJson(dynamic value) => VatTreatmentTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [VatTreatment]
  /// that were successfully decoded from the passed [JSON][json].
  static List<VatTreatment> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VatTreatment>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VatTreatment.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [VatTreatment] to String,
/// and [decode] dynamic data back to [VatTreatment].
class VatTreatmentTypeTransformer {
  factory VatTreatmentTypeTransformer() => _instance ??= const VatTreatmentTypeTransformer._();

  const VatTreatmentTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(VatTreatment data) => data._value;

  /// Returns the instance of [VatTreatment] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  VatTreatment? decode(dynamic data, {bool allowNull = true}) {
    if (data is VatTreatment) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'standard': return VatTreatment.standard;
        case r'reverse_charge': return VatTreatment.reverseCharge;
        case r'small_business': return VatTreatment.smallBusiness;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static VatTreatmentTypeTransformer? _instance;
}

