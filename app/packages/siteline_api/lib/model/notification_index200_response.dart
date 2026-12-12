//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class NotificationIndex200Response {
  /// Returns a new [NotificationIndex200Response] instance.
  NotificationIndex200Response({
    this.data = const [],
    required this.unreadCount,
  });

  List<NotificationResource> data;

  /// Minimum value: 0
  int unreadCount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NotificationIndex200Response &&
    _deepEquality.equals(other.data, data) &&
    other.unreadCount == unreadCount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (data.hashCode) +
    (unreadCount.hashCode);

  @override
  String toString() => 'NotificationIndex200Response[data=$data, unreadCount=$unreadCount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'data'] = this.data;
      json[r'unread_count'] = this.unreadCount;
    return json;
  }

  /// Returns a new [NotificationIndex200Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NotificationIndex200Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'data'), 'Required key "NotificationIndex200Response[data]" is missing from JSON.');
        assert(json[r'data'] != null, 'Required key "NotificationIndex200Response[data]" has a null value in JSON.');
        assert(json.containsKey(r'unread_count'), 'Required key "NotificationIndex200Response[unread_count]" is missing from JSON.');
        assert(json[r'unread_count'] != null, 'Required key "NotificationIndex200Response[unread_count]" has a null value in JSON.');
        return true;
      }());

      return NotificationIndex200Response(
        data: NotificationResource.listFromJson(json[r'data']),
        unreadCount: mapValueOfType<int>(json, r'unread_count')!,
      );
    }
    return null;
  }

  static List<NotificationIndex200Response> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NotificationIndex200Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NotificationIndex200Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NotificationIndex200Response> mapFromJson(dynamic json) {
    final map = <String, NotificationIndex200Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NotificationIndex200Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NotificationIndex200Response-objects as value to a dart map
  static Map<String, List<NotificationIndex200Response>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NotificationIndex200Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NotificationIndex200Response.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'data',
    'unread_count',
  };
}

