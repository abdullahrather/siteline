//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// How material and work are counted. | | |---| | `piece` <br/>  | | `metre` <br/>  | | `square_metre` <br/>  | | `cubic_metre` <br/>  | | `kilogram` <br/>  | | `litre` <br/>  | | `hour` <br/> For work on invoices, not for material. |
enum Unit {
  piece._(r'piece'),
  metre._(r'metre'),
  squareMetre._(r'square_metre'),
  cubicMetre._(r'cubic_metre'),
  kilogram._(r'kilogram'),
  litre._(r'litre'),
  hour._(r'hour'),
  ;

  /// Instantiate a new enum with the provided value.
  const Unit._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [Unit] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static Unit? fromJson(dynamic value) => UnitTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [Unit]
  /// that were successfully decoded from the passed [JSON][json].
  static List<Unit> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Unit>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Unit.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [Unit] to String,
/// and [decode] dynamic data back to [Unit].
class UnitTypeTransformer {
  factory UnitTypeTransformer() => _instance ??= const UnitTypeTransformer._();

  const UnitTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(Unit data) => data._value;

  /// Returns the instance of [Unit] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  Unit? decode(dynamic data, {bool allowNull = true}) {
    if (data is Unit) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'piece': return Unit.piece;
        case r'metre': return Unit.metre;
        case r'square_metre': return Unit.squareMetre;
        case r'cubic_metre': return Unit.cubicMetre;
        case r'kilogram': return Unit.kilogram;
        case r'litre': return Unit.litre;
        case r'hour': return Unit.hour;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static UnitTypeTransformer? _instance;
}

