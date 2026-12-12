//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomerResource {
  /// Returns a new [CustomerResource] instance.
  CustomerResource({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.notes,
    this.sitesCount,
    this.sites = const [],
  });

  String id;

  String name;

  String? email;

  String? phone;

  String? notes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? sitesCount;

  List<SiteResource> sites;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomerResource &&
    other.id == id &&
    other.name == name &&
    other.email == email &&
    other.phone == phone &&
    other.notes == notes &&
    other.sitesCount == sitesCount &&
    _deepEquality.equals(other.sites, sites);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (email == null ? 0 : email!.hashCode) +
    (phone == null ? 0 : phone!.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (sitesCount == null ? 0 : sitesCount!.hashCode) +
    (sites.hashCode);

  @override
  String toString() => 'CustomerResource[id=$id, name=$name, email=$email, phone=$phone, notes=$notes, sitesCount=$sitesCount, sites=$sites]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
    if (this.email != null) {
      json[r'email'] = this.email;
    } else {
      json[r'email'] = null;
    }
    if (this.phone != null) {
      json[r'phone'] = this.phone;
    } else {
      json[r'phone'] = null;
    }
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
    if (this.sitesCount != null) {
      json[r'sites_count'] = this.sitesCount;
    } else {
      json[r'sites_count'] = null;
    }
      json[r'sites'] = this.sites;
    return json;
  }

  /// Returns a new [CustomerResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomerResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "CustomerResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "CustomerResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CustomerResource[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CustomerResource[name]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "CustomerResource[email]" is missing from JSON.');
        assert(json.containsKey(r'phone'), 'Required key "CustomerResource[phone]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "CustomerResource[notes]" is missing from JSON.');
        return true;
      }());

      return CustomerResource(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        email: mapValueOfType<String>(json, r'email'),
        phone: mapValueOfType<String>(json, r'phone'),
        notes: mapValueOfType<String>(json, r'notes'),
        sitesCount: mapValueOfType<int>(json, r'sites_count'),
        sites: SiteResource.listFromJson(json[r'sites']),
      );
    }
    return null;
  }

  static List<CustomerResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomerResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomerResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomerResource> mapFromJson(dynamic json) {
    final map = <String, CustomerResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomerResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomerResource-objects as value to a dart map
  static Map<String, List<CustomerResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomerResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomerResource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'email',
    'phone',
    'notes',
  };
}

