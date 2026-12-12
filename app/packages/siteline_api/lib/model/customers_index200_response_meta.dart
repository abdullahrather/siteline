//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CustomersIndex200ResponseMeta {
  /// Returns a new [CustomersIndex200ResponseMeta] instance.
  CustomersIndex200ResponseMeta({
    required this.currentPage,
    required this.from,
    required this.lastPage,
    this.links = const [],
    required this.path,
    required this.perPage,
    required this.to,
    required this.total,
  });

  /// Minimum value: 1
  int currentPage;

  /// Minimum value: 1
  int? from;

  /// Minimum value: 1
  int lastPage;

  /// Generated paginator links.
  List<CustomersIndex200ResponseMetaLinksInner> links;

  /// Base path for paginator generated URLs.
  String? path;

  /// Number of items shown per page.
  ///
  /// Minimum value: 0
  int perPage;

  /// Number of the last item in the slice.
  ///
  /// Minimum value: 1
  int? to;

  /// Total number of items being paginated.
  ///
  /// Minimum value: 0
  int total;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CustomersIndex200ResponseMeta &&
    other.currentPage == currentPage &&
    other.from == from &&
    other.lastPage == lastPage &&
    _deepEquality.equals(other.links, links) &&
    other.path == path &&
    other.perPage == perPage &&
    other.to == to &&
    other.total == total;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (currentPage.hashCode) +
    (from == null ? 0 : from!.hashCode) +
    (lastPage.hashCode) +
    (links.hashCode) +
    (path == null ? 0 : path!.hashCode) +
    (perPage.hashCode) +
    (to == null ? 0 : to!.hashCode) +
    (total.hashCode);

  @override
  String toString() => 'CustomersIndex200ResponseMeta[currentPage=$currentPage, from=$from, lastPage=$lastPage, links=$links, path=$path, perPage=$perPage, to=$to, total=$total]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'current_page'] = this.currentPage;
    if (this.from != null) {
      json[r'from'] = this.from;
    } else {
      json[r'from'] = null;
    }
      json[r'last_page'] = this.lastPage;
      json[r'links'] = this.links;
    if (this.path != null) {
      json[r'path'] = this.path;
    } else {
      json[r'path'] = null;
    }
      json[r'per_page'] = this.perPage;
    if (this.to != null) {
      json[r'to'] = this.to;
    } else {
      json[r'to'] = null;
    }
      json[r'total'] = this.total;
    return json;
  }

  /// Returns a new [CustomersIndex200ResponseMeta] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CustomersIndex200ResponseMeta? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'current_page'), 'Required key "CustomersIndex200ResponseMeta[current_page]" is missing from JSON.');
        assert(json[r'current_page'] != null, 'Required key "CustomersIndex200ResponseMeta[current_page]" has a null value in JSON.');
        assert(json.containsKey(r'from'), 'Required key "CustomersIndex200ResponseMeta[from]" is missing from JSON.');
        assert(json.containsKey(r'last_page'), 'Required key "CustomersIndex200ResponseMeta[last_page]" is missing from JSON.');
        assert(json[r'last_page'] != null, 'Required key "CustomersIndex200ResponseMeta[last_page]" has a null value in JSON.');
        assert(json.containsKey(r'links'), 'Required key "CustomersIndex200ResponseMeta[links]" is missing from JSON.');
        assert(json[r'links'] != null, 'Required key "CustomersIndex200ResponseMeta[links]" has a null value in JSON.');
        assert(json.containsKey(r'path'), 'Required key "CustomersIndex200ResponseMeta[path]" is missing from JSON.');
        assert(json.containsKey(r'per_page'), 'Required key "CustomersIndex200ResponseMeta[per_page]" is missing from JSON.');
        assert(json[r'per_page'] != null, 'Required key "CustomersIndex200ResponseMeta[per_page]" has a null value in JSON.');
        assert(json.containsKey(r'to'), 'Required key "CustomersIndex200ResponseMeta[to]" is missing from JSON.');
        assert(json.containsKey(r'total'), 'Required key "CustomersIndex200ResponseMeta[total]" is missing from JSON.');
        assert(json[r'total'] != null, 'Required key "CustomersIndex200ResponseMeta[total]" has a null value in JSON.');
        return true;
      }());

      return CustomersIndex200ResponseMeta(
        currentPage: mapValueOfType<int>(json, r'current_page')!,
        from: mapValueOfType<int>(json, r'from'),
        lastPage: mapValueOfType<int>(json, r'last_page')!,
        links: CustomersIndex200ResponseMetaLinksInner.listFromJson(json[r'links']),
        path: mapValueOfType<String>(json, r'path'),
        perPage: mapValueOfType<int>(json, r'per_page')!,
        to: mapValueOfType<int>(json, r'to'),
        total: mapValueOfType<int>(json, r'total')!,
      );
    }
    return null;
  }

  static List<CustomersIndex200ResponseMeta> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CustomersIndex200ResponseMeta>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CustomersIndex200ResponseMeta.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CustomersIndex200ResponseMeta> mapFromJson(dynamic json) {
    final map = <String, CustomersIndex200ResponseMeta>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CustomersIndex200ResponseMeta.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CustomersIndex200ResponseMeta-objects as value to a dart map
  static Map<String, List<CustomersIndex200ResponseMeta>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CustomersIndex200ResponseMeta>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CustomersIndex200ResponseMeta.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'current_page',
    'from',
    'last_page',
    'links',
    'path',
    'per_page',
    'to',
    'total',
  };
}

