//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoicesIndex200Response {
  /// Returns a new [InvoicesIndex200Response] instance.
  InvoicesIndex200Response({
    this.data = const [],
    required this.links,
    required this.meta,
  });

  List<InvoiceResource> data;

  CustomersIndex200ResponseLinks links;

  CustomersIndex200ResponseMeta meta;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoicesIndex200Response &&
    _deepEquality.equals(other.data, data) &&
    other.links == links &&
    other.meta == meta;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (data.hashCode) +
    (links.hashCode) +
    (meta.hashCode);

  @override
  String toString() => 'InvoicesIndex200Response[data=$data, links=$links, meta=$meta]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'data'] = this.data;
      json[r'links'] = this.links;
      json[r'meta'] = this.meta;
    return json;
  }

  /// Returns a new [InvoicesIndex200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoicesIndex200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'data'), 'Required key "InvoicesIndex200Response[data]" is missing from JSON.');
        assert(json[r'data'] != null, 'Required key "InvoicesIndex200Response[data]" has a null value in JSON.');
        assert(json.containsKey(r'links'), 'Required key "InvoicesIndex200Response[links]" is missing from JSON.');
        assert(json[r'links'] != null, 'Required key "InvoicesIndex200Response[links]" has a null value in JSON.');
        assert(json.containsKey(r'meta'), 'Required key "InvoicesIndex200Response[meta]" is missing from JSON.');
        assert(json[r'meta'] != null, 'Required key "InvoicesIndex200Response[meta]" has a null value in JSON.');
        return true;
      }());

      return InvoicesIndex200Response(
        data: InvoiceResource.listFromJson(json[r'data']),
        links: CustomersIndex200ResponseLinks.fromJson(json[r'links'])!,
        meta: CustomersIndex200ResponseMeta.fromJson(json[r'meta'])!,
      );
    }
    return null;
  }

  static List<InvoicesIndex200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoicesIndex200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoicesIndex200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoicesIndex200Response> mapFromJson(dynamic json) {
    final map = <String, InvoicesIndex200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoicesIndex200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoicesIndex200Response-objects as value to a dart map
  static Map<String, List<InvoicesIndex200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoicesIndex200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoicesIndex200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'data',
    'links',
    'meta',
  };
}

