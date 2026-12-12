//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuoteRequest {
  /// Returns a new [QuoteRequest] instance.
  QuoteRequest({
    required this.customerId,
    required this.siteId,
    this.validUntil,
    required this.title,
    required this.currency,
    this.lines = const [],
  });

  String customerId;

  /// The site has to belong to the chosen customer.
  String siteId;

  DateTime? validUntil;

  String title;

  /// ISO 4217, such as EUR or GBP.
  String currency;

  List<InvoiceRequestLinesInner> lines;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuoteRequest &&
    other.customerId == customerId &&
    other.siteId == siteId &&
    other.validUntil == validUntil &&
    other.title == title &&
    other.currency == currency &&
    _deepEquality.equals(other.lines, lines);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (customerId.hashCode) +
    (siteId.hashCode) +
    (validUntil == null ? 0 : validUntil!.hashCode) +
    (title.hashCode) +
    (currency.hashCode) +
    (lines.hashCode);

  @override
  String toString() => 'QuoteRequest[customerId=$customerId, siteId=$siteId, validUntil=$validUntil, title=$title, currency=$currency, lines=$lines]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'customer_id'] = this.customerId;
      json[r'site_id'] = this.siteId;
    if (this.validUntil != null) {
      json[r'valid_until'] = _dateFormatter.format(this.validUntil!);
    } else {
      json[r'valid_until'] = null;
    }
      json[r'title'] = this.title;
      json[r'currency'] = this.currency;
      json[r'lines'] = this.lines;
    return json;
  }

  /// Returns a new [QuoteRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuoteRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'customer_id'), 'Required key "QuoteRequest[customer_id]" is missing from JSON.');
        assert(json[r'customer_id'] != null, 'Required key "QuoteRequest[customer_id]" has a null value in JSON.');
        assert(json.containsKey(r'site_id'), 'Required key "QuoteRequest[site_id]" is missing from JSON.');
        assert(json[r'site_id'] != null, 'Required key "QuoteRequest[site_id]" has a null value in JSON.');
        assert(json.containsKey(r'title'), 'Required key "QuoteRequest[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "QuoteRequest[title]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "QuoteRequest[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "QuoteRequest[currency]" has a null value in JSON.');
        assert(json.containsKey(r'lines'), 'Required key "QuoteRequest[lines]" is missing from JSON.');
        assert(json[r'lines'] != null, 'Required key "QuoteRequest[lines]" has a null value in JSON.');
        return true;
      }());

      return QuoteRequest(
        customerId: mapValueOfType<String>(json, r'customer_id')!,
        siteId: mapValueOfType<String>(json, r'site_id')!,
        validUntil: mapDateTime(json, r'valid_until', r''),
        title: mapValueOfType<String>(json, r'title')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        lines: InvoiceRequestLinesInner.listFromJson(json[r'lines']),
      );
    }
    return null;
  }

  static List<QuoteRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuoteRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuoteRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuoteRequest> mapFromJson(dynamic json) {
    final map = <String, QuoteRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuoteRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuoteRequest-objects as value to a dart map
  static Map<String, List<QuoteRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuoteRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuoteRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'customer_id',
    'site_id',
    'title',
    'currency',
    'lines',
  };
}

