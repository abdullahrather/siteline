//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoicePaymentRequest {
  /// Returns a new [InvoicePaymentRequest] instance.
  InvoicePaymentRequest({
    this.paidOn,
  });

  DateTime? paidOn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoicePaymentRequest &&
    other.paidOn == paidOn;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (paidOn == null ? 0 : paidOn!.hashCode);

  @override
  String toString() => 'InvoicePaymentRequest[paidOn=$paidOn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.paidOn != null) {
      json[r'paid_on'] = _dateFormatter.format(this.paidOn!);
    } else {
      json[r'paid_on'] = null;
    }
    return json;
  }

  /// Returns a new [InvoicePaymentRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoicePaymentRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return InvoicePaymentRequest(
        paidOn: mapDateTime(json, r'paid_on', r''),
      );
    }
    return null;
  }

  static List<InvoicePaymentRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoicePaymentRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoicePaymentRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoicePaymentRequest> mapFromJson(dynamic json) {
    final map = <String, InvoicePaymentRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoicePaymentRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoicePaymentRequest-objects as value to a dart map
  static Map<String, List<InvoicePaymentRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoicePaymentRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoicePaymentRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

