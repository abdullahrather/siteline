//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class JobDictation200ResponseDataMaterialsInner {
  /// Returns a new [JobDictation200ResponseDataMaterialsInner] instance.
  JobDictation200ResponseDataMaterialsInner({
    required this.description,
    required this.quantity,
    required this.unit,
  });

  String description;

  num quantity;

  JobDictation200ResponseDataMaterialsInnerUnit unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JobDictation200ResponseDataMaterialsInner &&
    other.description == description &&
    other.quantity == quantity &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (description.hashCode) +
    (quantity.hashCode) +
    (unit.hashCode);

  @override
  String toString() => 'JobDictation200ResponseDataMaterialsInner[description=$description, quantity=$quantity, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'description'] = this.description;
      json[r'quantity'] = this.quantity;
      json[r'unit'] = this.unit;
    return json;
  }

  /// Returns a new [JobDictation200ResponseDataMaterialsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JobDictation200ResponseDataMaterialsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'description'), 'Required key "JobDictation200ResponseDataMaterialsInner[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "JobDictation200ResponseDataMaterialsInner[description]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "JobDictation200ResponseDataMaterialsInner[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "JobDictation200ResponseDataMaterialsInner[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "JobDictation200ResponseDataMaterialsInner[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "JobDictation200ResponseDataMaterialsInner[unit]" has a null value in JSON.');
        return true;
      }());

      return JobDictation200ResponseDataMaterialsInner(
        description: mapValueOfType<String>(json, r'description')!,
        quantity: num.parse('${json[r'quantity']}'),
        unit: JobDictation200ResponseDataMaterialsInnerUnit.fromJson(json[r'unit'])!,
      );
    }
    return null;
  }

  static List<JobDictation200ResponseDataMaterialsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JobDictation200ResponseDataMaterialsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JobDictation200ResponseDataMaterialsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JobDictation200ResponseDataMaterialsInner> mapFromJson(dynamic json) {
    final map = <String, JobDictation200ResponseDataMaterialsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JobDictation200ResponseDataMaterialsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JobDictation200ResponseDataMaterialsInner-objects as value to a dart map
  static Map<String, List<JobDictation200ResponseDataMaterialsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JobDictation200ResponseDataMaterialsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JobDictation200ResponseDataMaterialsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'description',
    'quantity',
    'unit',
  };
}

