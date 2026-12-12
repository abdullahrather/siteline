//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomersIndex200ResponseLinks {
  /// Returns a new [CustomersIndex200ResponseLinks] instance.
  CustomersIndex200ResponseLinks({
    required this.first,
    required this.last,
    required this.prev,
    required this.next,
  });

  String? first;

  String? last;

  String? prev;

  String? next;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomersIndex200ResponseLinks &&
    other.first == first &&
    other.last == last &&
    other.prev == prev &&
    other.next == next;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (first == null ? 0 : first!.hashCode) +
    (last == null ? 0 : last!.hashCode) +
    (prev == null ? 0 : prev!.hashCode) +
    (next == null ? 0 : next!.hashCode);

  @override
  String toString() => 'CustomersIndex200ResponseLinks[first=$first, last=$last, prev=$prev, next=$next]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.first != null) {
      json[r'first'] = this.first;
    } else {
      json[r'first'] = null;
    }
    if (this.last != null) {
      json[r'last'] = this.last;
    } else {
      json[r'last'] = null;
    }
    if (this.prev != null) {
      json[r'prev'] = this.prev;
    } else {
      json[r'prev'] = null;
    }
    if (this.next != null) {
      json[r'next'] = this.next;
    } else {
      json[r'next'] = null;
    }
    return json;
  }

  /// Returns a new [CustomersIndex200ResponseLinks] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomersIndex200ResponseLinks? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'first'), 'Required key "CustomersIndex200ResponseLinks[first]" is missing from JSON.');
        assert(json.containsKey(r'last'), 'Required key "CustomersIndex200ResponseLinks[last]" is missing from JSON.');
        assert(json.containsKey(r'prev'), 'Required key "CustomersIndex200ResponseLinks[prev]" is missing from JSON.');
        assert(json.containsKey(r'next'), 'Required key "CustomersIndex200ResponseLinks[next]" is missing from JSON.');
        return true;
      }());

      return CustomersIndex200ResponseLinks(
        first: mapValueOfType<String>(json, r'first'),
        last: mapValueOfType<String>(json, r'last'),
        prev: mapValueOfType<String>(json, r'prev'),
        next: mapValueOfType<String>(json, r'next'),
      );
    }
    return null;
  }

  static List<CustomersIndex200ResponseLinks> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomersIndex200ResponseLinks>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomersIndex200ResponseLinks.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomersIndex200ResponseLinks> mapFromJson(dynamic json) {
    final map = <String, CustomersIndex200ResponseLinks>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomersIndex200ResponseLinks.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomersIndex200ResponseLinks-objects as value to a dart map
  static Map<String, List<CustomersIndex200ResponseLinks>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomersIndex200ResponseLinks>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomersIndex200ResponseLinks.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'first',
    'last',
    'prev',
    'next',
  };
}

