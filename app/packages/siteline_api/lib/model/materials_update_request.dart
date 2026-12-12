//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class MaterialsUpdateRequest {
  /// Returns a new [MaterialsUpdateRequest] instance.
  MaterialsUpdateRequest({
    required this.jobId,
    required this.description,
    required this.quantity,
    required this.unit,
  });

  String jobId;

  String description;

  num quantity;

  /// How material and work are counted. 
  MaterialsUpdateRequestUnitEnum unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MaterialsUpdateRequest &&
    other.jobId == jobId &&
    other.description == description &&
    other.quantity == quantity &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (jobId.hashCode) +
    (description.hashCode) +
    (quantity.hashCode) +
    (unit.hashCode);

  @override
  String toString() => 'MaterialsUpdateRequest[jobId=$jobId, description=$description, quantity=$quantity, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'job_id'] = this.jobId;
      json[r'description'] = this.description;
      json[r'quantity'] = this.quantity;
      json[r'unit'] = this.unit;
    return json;
  }

  /// Returns a new [MaterialsUpdateRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MaterialsUpdateRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'job_id'), 'Required key "MaterialsUpdateRequest[job_id]" is missing from JSON.');
        assert(json[r'job_id'] != null, 'Required key "MaterialsUpdateRequest[job_id]" has a null value in JSON.');
        assert(json.containsKey(r'description'), 'Required key "MaterialsUpdateRequest[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "MaterialsUpdateRequest[description]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "MaterialsUpdateRequest[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "MaterialsUpdateRequest[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "MaterialsUpdateRequest[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "MaterialsUpdateRequest[unit]" has a null value in JSON.');
        return true;
      }());

      return MaterialsUpdateRequest(
        jobId: mapValueOfType<String>(json, r'job_id')!,
        description: mapValueOfType<String>(json, r'description')!,
        quantity: num.parse('${json[r'quantity']}'),
        unit: MaterialsUpdateRequestUnitEnum.fromJson(json[r'unit'])!,
      );
    }
    return null;
  }

  static List<MaterialsUpdateRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MaterialsUpdateRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MaterialsUpdateRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MaterialsUpdateRequest> mapFromJson(dynamic json) {
    final map = <String, MaterialsUpdateRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MaterialsUpdateRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MaterialsUpdateRequest-objects as value to a dart map
  static Map<String, List<MaterialsUpdateRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MaterialsUpdateRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MaterialsUpdateRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'job_id',
    'description',
    'quantity',
    'unit',
  };
}

/// How material and work are counted. 
enum MaterialsUpdateRequestUnitEnum {
  piece._(r'piece'),
  metre._(r'metre'),
  squareMetre._(r'square_metre'),
  cubicMetre._(r'cubic_metre'),
  kilogram._(r'kilogram'),
  litre._(r'litre'),
  ;

  /// Instantiate a new enum with the provided value.
  const MaterialsUpdateRequestUnitEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [MaterialsUpdateRequestUnitEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static MaterialsUpdateRequestUnitEnum? fromJson(dynamic value) => MaterialsUpdateRequestUnitEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [MaterialsUpdateRequestUnitEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<MaterialsUpdateRequestUnitEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MaterialsUpdateRequestUnitEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MaterialsUpdateRequestUnitEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [MaterialsUpdateRequestUnitEnum] to String,
/// and [decode] dynamic data back to [MaterialsUpdateRequestUnitEnum].
class MaterialsUpdateRequestUnitEnumTypeTransformer {
  factory MaterialsUpdateRequestUnitEnumTypeTransformer() => _instance ??= const MaterialsUpdateRequestUnitEnumTypeTransformer._();

  const MaterialsUpdateRequestUnitEnumTypeTransformer._();

  String encode(MaterialsUpdateRequestUnitEnum data) => data._value;

  /// Returns the instance of [MaterialsUpdateRequestUnitEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  MaterialsUpdateRequestUnitEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is MaterialsUpdateRequestUnitEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'piece': return MaterialsUpdateRequestUnitEnum.piece;
        case r'metre': return MaterialsUpdateRequestUnitEnum.metre;
        case r'square_metre': return MaterialsUpdateRequestUnitEnum.squareMetre;
        case r'cubic_metre': return MaterialsUpdateRequestUnitEnum.cubicMetre;
        case r'kilogram': return MaterialsUpdateRequestUnitEnum.kilogram;
        case r'litre': return MaterialsUpdateRequestUnitEnum.litre;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static MaterialsUpdateRequestUnitEnumTypeTransformer? _instance;
}


