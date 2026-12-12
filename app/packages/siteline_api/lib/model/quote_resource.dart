//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class QuoteResource {
  /// Returns a new [QuoteResource] instance.
  QuoteResource({
    required this.id,
    required this.status,
    required this.number,
    required this.title,
    required this.currency,
    required this.customer,
    required this.site,
    required this.job,
    required this.validUntil,
    required this.sentOn,
    this.lines = const [],
    required this.net,
    required this.vat,
    required this.gross,
    this.vatRates = const [],
  });

  String id;

  QuoteStatus status;

  String? number;

  String title;

  String currency;

  InvoiceResourceCustomer customer;

  SiteResource site;

  QuoteResourceJob? job;

  String? validUntil;

  String? sentOn;

  List<InvoiceResourceLinesInner> lines;

  num net;

  num vat;

  num gross;

  List<InvoiceResourceVatRatesInner> vatRates;

  @override
  bool operator ==(Object other) => identical(this, other) || other is QuoteResource &&
    other.id == id &&
    other.status == status &&
    other.number == number &&
    other.title == title &&
    other.currency == currency &&
    other.customer == customer &&
    other.site == site &&
    other.job == job &&
    other.validUntil == validUntil &&
    other.sentOn == sentOn &&
    _deepEquality.equals(other.lines, lines) &&
    other.net == net &&
    other.vat == vat &&
    other.gross == gross &&
    _deepEquality.equals(other.vatRates, vatRates);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (status.hashCode) +
    (number == null ? 0 : number!.hashCode) +
    (title.hashCode) +
    (currency.hashCode) +
    (customer.hashCode) +
    (site.hashCode) +
    (job == null ? 0 : job!.hashCode) +
    (validUntil == null ? 0 : validUntil!.hashCode) +
    (sentOn == null ? 0 : sentOn!.hashCode) +
    (lines.hashCode) +
    (net.hashCode) +
    (vat.hashCode) +
    (gross.hashCode) +
    (vatRates.hashCode);

  @override
  String toString() => 'QuoteResource[id=$id, status=$status, number=$number, title=$title, currency=$currency, customer=$customer, site=$site, job=$job, validUntil=$validUntil, sentOn=$sentOn, lines=$lines, net=$net, vat=$vat, gross=$gross, vatRates=$vatRates]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'status'] = this.status;
    if (this.number != null) {
      json[r'number'] = this.number;
    } else {
      json[r'number'] = null;
    }
      json[r'title'] = this.title;
      json[r'currency'] = this.currency;
      json[r'customer'] = this.customer;
      json[r'site'] = this.site;
    if (this.job != null) {
      json[r'job'] = this.job;
    } else {
      json[r'job'] = null;
    }
    if (this.validUntil != null) {
      json[r'valid_until'] = this.validUntil;
    } else {
      json[r'valid_until'] = null;
    }
    if (this.sentOn != null) {
      json[r'sent_on'] = this.sentOn;
    } else {
      json[r'sent_on'] = null;
    }
      json[r'lines'] = this.lines;
      json[r'net'] = this.net;
      json[r'vat'] = this.vat;
      json[r'gross'] = this.gross;
      json[r'vat_rates'] = this.vatRates;
    return json;
  }

  /// Returns a new [QuoteResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static QuoteResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "QuoteResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "QuoteResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "QuoteResource[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "QuoteResource[status]" has a null value in JSON.');
        assert(json.containsKey(r'number'), 'Required key "QuoteResource[number]" is missing from JSON.');
        assert(json.containsKey(r'title'), 'Required key "QuoteResource[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "QuoteResource[title]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "QuoteResource[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "QuoteResource[currency]" has a null value in JSON.');
        assert(json.containsKey(r'customer'), 'Required key "QuoteResource[customer]" is missing from JSON.');
        assert(json[r'customer'] != null, 'Required key "QuoteResource[customer]" has a null value in JSON.');
        assert(json.containsKey(r'site'), 'Required key "QuoteResource[site]" is missing from JSON.');
        assert(json[r'site'] != null, 'Required key "QuoteResource[site]" has a null value in JSON.');
        assert(json.containsKey(r'job'), 'Required key "QuoteResource[job]" is missing from JSON.');
        assert(json.containsKey(r'valid_until'), 'Required key "QuoteResource[valid_until]" is missing from JSON.');
        assert(json.containsKey(r'sent_on'), 'Required key "QuoteResource[sent_on]" is missing from JSON.');
        assert(json.containsKey(r'lines'), 'Required key "QuoteResource[lines]" is missing from JSON.');
        assert(json[r'lines'] != null, 'Required key "QuoteResource[lines]" has a null value in JSON.');
        assert(json.containsKey(r'net'), 'Required key "QuoteResource[net]" is missing from JSON.');
        assert(json[r'net'] != null, 'Required key "QuoteResource[net]" has a null value in JSON.');
        assert(json.containsKey(r'vat'), 'Required key "QuoteResource[vat]" is missing from JSON.');
        assert(json[r'vat'] != null, 'Required key "QuoteResource[vat]" has a null value in JSON.');
        assert(json.containsKey(r'gross'), 'Required key "QuoteResource[gross]" is missing from JSON.');
        assert(json[r'gross'] != null, 'Required key "QuoteResource[gross]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rates'), 'Required key "QuoteResource[vat_rates]" is missing from JSON.');
        assert(json[r'vat_rates'] != null, 'Required key "QuoteResource[vat_rates]" has a null value in JSON.');
        return true;
      }());

      return QuoteResource(
        id: mapValueOfType<String>(json, r'id')!,
        status: QuoteStatus.fromJson(json[r'status'])!,
        number: mapValueOfType<String>(json, r'number'),
        title: mapValueOfType<String>(json, r'title')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        customer: InvoiceResourceCustomer.fromJson(json[r'customer'])!,
        site: SiteResource.fromJson(json[r'site'])!,
        job: QuoteResourceJob.fromJson(json[r'job']),
        validUntil: mapValueOfType<String>(json, r'valid_until'),
        sentOn: mapValueOfType<String>(json, r'sent_on'),
        lines: InvoiceResourceLinesInner.listFromJson(json[r'lines']),
        net: num.parse('${json[r'net']}'),
        vat: num.parse('${json[r'vat']}'),
        gross: num.parse('${json[r'gross']}'),
        vatRates: InvoiceResourceVatRatesInner.listFromJson(json[r'vat_rates']),
      );
    }
    return null;
  }

  static List<QuoteResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuoteResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuoteResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, QuoteResource> mapFromJson(dynamic json) {
    final map = <String, QuoteResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = QuoteResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of QuoteResource-objects as value to a dart map
  static Map<String, List<QuoteResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<QuoteResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = QuoteResource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'status',
    'number',
    'title',
    'currency',
    'customer',
    'site',
    'job',
    'valid_until',
    'sent_on',
    'lines',
    'net',
    'vat',
    'gross',
    'vat_rates',
  };
}

