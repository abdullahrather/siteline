//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkOrderResourceMaterialsInner {
  /// Returns a new [WorkOrderResourceMaterialsInner] instance.
  WorkOrderResourceMaterialsInner({
    required this.id,
    required this.user,
    required this.description,
    required this.quantity,
    required this.unit,
  });

  String id;

  WorkOrderResourceAssigneesInner user;

  String description;

  num quantity;

  Unit unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkOrderResourceMaterialsInner &&
    other.id == id &&
    other.user == user &&
    other.description == description &&
    other.quantity == quantity &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (user.hashCode) +
    (description.hashCode) +
    (quantity.hashCode) +
    (unit.hashCode);

  @override
  String toString() => 'WorkOrderResourceMaterialsInner[id=$id, user=$user, description=$description, quantity=$quantity, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'user'] = this.user;
      json[r'description'] = this.description;
      json[r'quantity'] = this.quantity;
      json[r'unit'] = this.unit;
    return json;
  }

  /// Returns a new [WorkOrderResourceMaterialsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkOrderResourceMaterialsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "WorkOrderResourceMaterialsInner[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "WorkOrderResourceMaterialsInner[id]" has a null value in JSON.');
        assert(json.containsKey(r'user'), 'Required key "WorkOrderResourceMaterialsInner[user]" is missing from JSON.');
        assert(json[r'user'] != null, 'Required key "WorkOrderResourceMaterialsInner[user]" has a null value in JSON.');
        assert(json.containsKey(r'description'), 'Required key "WorkOrderResourceMaterialsInner[description]" is missing from JSON.');
        assert(json[r'description'] != null, 'Required key "WorkOrderResourceMaterialsInner[description]" has a null value in JSON.');
        assert(json.containsKey(r'quantity'), 'Required key "WorkOrderResourceMaterialsInner[quantity]" is missing from JSON.');
        assert(json[r'quantity'] != null, 'Required key "WorkOrderResourceMaterialsInner[quantity]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "WorkOrderResourceMaterialsInner[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "WorkOrderResourceMaterialsInner[unit]" has a null value in JSON.');
        return true;
      }());

      return WorkOrderResourceMaterialsInner(
        id: mapValueOfType<String>(json, r'id')!,
        user: WorkOrderResourceAssigneesInner.fromJson(json[r'user'])!,
        description: mapValueOfType<String>(json, r'description')!,
        quantity: num.parse('${json[r'quantity']}'),
        unit: Unit.fromJson(json[r'unit'])!,
      );
    }
    return null;
  }

  static List<WorkOrderResourceMaterialsInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkOrderResourceMaterialsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkOrderResourceMaterialsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkOrderResourceMaterialsInner> mapFromJson(dynamic json) {
    final map = <String, WorkOrderResourceMaterialsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkOrderResourceMaterialsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkOrderResourceMaterialsInner-objects as value to a dart map
  static Map<String, List<WorkOrderResourceMaterialsInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkOrderResourceMaterialsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkOrderResourceMaterialsInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'user',
    'description',
    'quantity',
    'unit',
  };
}

