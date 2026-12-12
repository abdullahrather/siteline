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

  Unit unit;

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
        unit: Unit.fromJson(json[r'unit'])!,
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

