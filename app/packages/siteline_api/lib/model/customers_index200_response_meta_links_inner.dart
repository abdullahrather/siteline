//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomersIndex200ResponseMetaLinksInner {
  /// Returns a new [CustomersIndex200ResponseMetaLinksInner] instance.
  CustomersIndex200ResponseMetaLinksInner({
    required this.url,
    required this.label,
    required this.active,
  });

  String? url;

  String label;

  bool active;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomersIndex200ResponseMetaLinksInner &&
    other.url == url &&
    other.label == label &&
    other.active == active;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (url == null ? 0 : url!.hashCode) +
    (label.hashCode) +
    (active.hashCode);

  @override
  String toString() => 'CustomersIndex200ResponseMetaLinksInner[url=$url, label=$label, active=$active]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.url != null) {
      json[r'url'] = this.url;
    } else {
      json[r'url'] = null;
    }
      json[r'label'] = this.label;
      json[r'active'] = this.active;
    return json;
  }

  /// Returns a new [CustomersIndex200ResponseMetaLinksInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomersIndex200ResponseMetaLinksInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'url'), 'Required key "CustomersIndex200ResponseMetaLinksInner[url]" is missing from JSON.');
        assert(json.containsKey(r'label'), 'Required key "CustomersIndex200ResponseMetaLinksInner[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "CustomersIndex200ResponseMetaLinksInner[label]" has a null value in JSON.');
        assert(json.containsKey(r'active'), 'Required key "CustomersIndex200ResponseMetaLinksInner[active]" is missing from JSON.');
        assert(json[r'active'] != null, 'Required key "CustomersIndex200ResponseMetaLinksInner[active]" has a null value in JSON.');
        return true;
      }());

      return CustomersIndex200ResponseMetaLinksInner(
        url: mapValueOfType<String>(json, r'url'),
        label: mapValueOfType<String>(json, r'label')!,
        active: mapValueOfType<bool>(json, r'active')!,
      );
    }
    return null;
  }

  static List<CustomersIndex200ResponseMetaLinksInner> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomersIndex200ResponseMetaLinksInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomersIndex200ResponseMetaLinksInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomersIndex200ResponseMetaLinksInner> mapFromJson(dynamic json) {
    final map = <String, CustomersIndex200ResponseMetaLinksInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomersIndex200ResponseMetaLinksInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomersIndex200ResponseMetaLinksInner-objects as value to a dart map
  static Map<String, List<CustomersIndex200ResponseMetaLinksInner>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomersIndex200ResponseMetaLinksInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomersIndex200ResponseMetaLinksInner.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'url',
    'label',
    'active',
  };
}

