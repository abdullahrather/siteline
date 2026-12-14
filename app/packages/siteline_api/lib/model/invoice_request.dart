//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceRequest {
  /// Returns a new [InvoiceRequest] instance.
  InvoiceRequest({
    required this.title,
    required this.currency,
    this.serviceFrom,
    this.serviceUntil,
    this.vatTreatment,
    this.lines = const [],
  });

  String title;

  /// ISO 4217, such as EUR or GBP.
  String currency;

  /// When the work was done: a day, or a period with an end date.
  DateTime? serviceFrom;

  DateTime? serviceUntil;

  /// Without it, the invoice keeps what it has.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  VatTreatment? vatTreatment;

  List<InvoiceRequestLinesInner> lines;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceRequest &&
    other.title == title &&
    other.currency == currency &&
    other.serviceFrom == serviceFrom &&
    other.serviceUntil == serviceUntil &&
    other.vatTreatment == vatTreatment &&
    _deepEquality.equals(other.lines, lines);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (title.hashCode) +
    (currency.hashCode) +
    (serviceFrom == null ? 0 : serviceFrom!.hashCode) +
    (serviceUntil == null ? 0 : serviceUntil!.hashCode) +
    (vatTreatment == null ? 0 : vatTreatment!.hashCode) +
    (lines.hashCode);

  @override
  String toString() => 'InvoiceRequest[title=$title, currency=$currency, serviceFrom=$serviceFrom, serviceUntil=$serviceUntil, vatTreatment=$vatTreatment, lines=$lines]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'title'] = this.title;
      json[r'currency'] = this.currency;
    if (this.serviceFrom != null) {
      json[r'service_from'] = _dateFormatter.format(this.serviceFrom!);
    } else {
      json[r'service_from'] = null;
    }
    if (this.serviceUntil != null) {
      json[r'service_until'] = _dateFormatter.format(this.serviceUntil!);
    } else {
      json[r'service_until'] = null;
    }
    if (this.vatTreatment != null) {
      json[r'vat_treatment'] = this.vatTreatment;
    } else {
      json[r'vat_treatment'] = null;
    }
      json[r'lines'] = this.lines;
    return json;
  }

  /// Returns a new [InvoiceRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'title'), 'Required key "InvoiceRequest[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "InvoiceRequest[title]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "InvoiceRequest[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "InvoiceRequest[currency]" has a null value in JSON.');
        assert(json.containsKey(r'lines'), 'Required key "InvoiceRequest[lines]" is missing from JSON.');
        assert(json[r'lines'] != null, 'Required key "InvoiceRequest[lines]" has a null value in JSON.');
        return true;
      }());

      return InvoiceRequest(
        title: mapValueOfType<String>(json, r'title')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        serviceFrom: mapDateTime(json, r'service_from', r''),
        serviceUntil: mapDateTime(json, r'service_until', r''),
        vatTreatment: VatTreatment.fromJson(json[r'vat_treatment']),
        lines: InvoiceRequestLinesInner.listFromJson(json[r'lines']),
      );
    }
    return null;
  }

  static List<InvoiceRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceRequest> mapFromJson(dynamic json) {
    final map = <String, InvoiceRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceRequest-objects as value to a dart map
  static Map<String, List<InvoiceRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'title',
    'currency',
    'lines',
  };
}

