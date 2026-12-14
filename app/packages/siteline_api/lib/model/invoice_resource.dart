//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceResource {
  /// Returns a new [InvoiceResource] instance.
  InvoiceResource({
    required this.id,
    required this.status,
    required this.overdue,
    required this.number,
    required this.title,
    required this.currency,
    required this.customer,
    required this.job,
    required this.issuedOn,
    required this.dueOn,
    required this.paidOn,
    required this.serviceFrom,
    required this.serviceUntil,
    required this.vatTreatment,
    required this.partial,
    this.prepayments = const [],
    required this.prepaid,
    required this.amountDue,
    required this.creditNoteFor,
    required this.cancelledBy,
    required this.seller,
    required this.buyer,
    this.lines = const [],
    required this.net,
    required this.vat,
    required this.gross,
    this.vatRates = const [],
  });

  String id;

  InvoiceStatus status;

  /// Issued, not paid, and past the due date in the company's time zone.
  bool overdue;

  String? number;

  String title;

  String currency;

  InvoiceResourceCustomer customer;

  InvoiceResourceJob? job;

  String? issuedOn;

  String? dueOn;

  String? paidOn;

  String? serviceFrom;

  String? serviceUntil;

  VatTreatment vatTreatment;

  /// A down payment invoice (Abschlagsrechnung).
  bool partial;

  /// On a final invoice: the down payments it deducts, and what's left to pay.
  List<InvoiceResourcePrepaymentsInner> prepayments;

  num prepaid;

  num amountDue;

  InvoiceResourceCreditNoteFor? creditNoteFor;

  InvoiceResourceCancelledBy? cancelledBy;

  InvoiceResourceSeller seller;

  InvoiceResourceBuyer buyer;

  List<InvoiceResourceLinesInner> lines;

  num net;

  num vat;

  num gross;

  List<InvoiceResourceVatRatesInner> vatRates;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceResource &&
    other.id == id &&
    other.status == status &&
    other.overdue == overdue &&
    other.number == number &&
    other.title == title &&
    other.currency == currency &&
    other.customer == customer &&
    other.job == job &&
    other.issuedOn == issuedOn &&
    other.dueOn == dueOn &&
    other.paidOn == paidOn &&
    other.serviceFrom == serviceFrom &&
    other.serviceUntil == serviceUntil &&
    other.vatTreatment == vatTreatment &&
    other.partial == partial &&
    _deepEquality.equals(other.prepayments, prepayments) &&
    other.prepaid == prepaid &&
    other.amountDue == amountDue &&
    other.creditNoteFor == creditNoteFor &&
    other.cancelledBy == cancelledBy &&
    other.seller == seller &&
    other.buyer == buyer &&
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
    (overdue.hashCode) +
    (number == null ? 0 : number!.hashCode) +
    (title.hashCode) +
    (currency.hashCode) +
    (customer.hashCode) +
    (job == null ? 0 : job!.hashCode) +
    (issuedOn == null ? 0 : issuedOn!.hashCode) +
    (dueOn == null ? 0 : dueOn!.hashCode) +
    (paidOn == null ? 0 : paidOn!.hashCode) +
    (serviceFrom == null ? 0 : serviceFrom!.hashCode) +
    (serviceUntil == null ? 0 : serviceUntil!.hashCode) +
    (vatTreatment.hashCode) +
    (partial.hashCode) +
    (prepayments.hashCode) +
    (prepaid.hashCode) +
    (amountDue.hashCode) +
    (creditNoteFor == null ? 0 : creditNoteFor!.hashCode) +
    (cancelledBy == null ? 0 : cancelledBy!.hashCode) +
    (seller.hashCode) +
    (buyer.hashCode) +
    (lines.hashCode) +
    (net.hashCode) +
    (vat.hashCode) +
    (gross.hashCode) +
    (vatRates.hashCode);

  @override
  String toString() => 'InvoiceResource[id=$id, status=$status, overdue=$overdue, number=$number, title=$title, currency=$currency, customer=$customer, job=$job, issuedOn=$issuedOn, dueOn=$dueOn, paidOn=$paidOn, serviceFrom=$serviceFrom, serviceUntil=$serviceUntil, vatTreatment=$vatTreatment, partial=$partial, prepayments=$prepayments, prepaid=$prepaid, amountDue=$amountDue, creditNoteFor=$creditNoteFor, cancelledBy=$cancelledBy, seller=$seller, buyer=$buyer, lines=$lines, net=$net, vat=$vat, gross=$gross, vatRates=$vatRates]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'status'] = this.status;
      json[r'overdue'] = this.overdue;
    if (this.number != null) {
      json[r'number'] = this.number;
    } else {
      json[r'number'] = null;
    }
      json[r'title'] = this.title;
      json[r'currency'] = this.currency;
      json[r'customer'] = this.customer;
    if (this.job != null) {
      json[r'job'] = this.job;
    } else {
      json[r'job'] = null;
    }
    if (this.issuedOn != null) {
      json[r'issued_on'] = this.issuedOn;
    } else {
      json[r'issued_on'] = null;
    }
    if (this.dueOn != null) {
      json[r'due_on'] = this.dueOn;
    } else {
      json[r'due_on'] = null;
    }
    if (this.paidOn != null) {
      json[r'paid_on'] = this.paidOn;
    } else {
      json[r'paid_on'] = null;
    }
    if (this.serviceFrom != null) {
      json[r'service_from'] = this.serviceFrom;
    } else {
      json[r'service_from'] = null;
    }
    if (this.serviceUntil != null) {
      json[r'service_until'] = this.serviceUntil;
    } else {
      json[r'service_until'] = null;
    }
      json[r'vat_treatment'] = this.vatTreatment;
      json[r'partial'] = this.partial;
      json[r'prepayments'] = this.prepayments;
      json[r'prepaid'] = this.prepaid;
      json[r'amount_due'] = this.amountDue;
    if (this.creditNoteFor != null) {
      json[r'credit_note_for'] = this.creditNoteFor;
    } else {
      json[r'credit_note_for'] = null;
    }
    if (this.cancelledBy != null) {
      json[r'cancelled_by'] = this.cancelledBy;
    } else {
      json[r'cancelled_by'] = null;
    }
      json[r'seller'] = this.seller;
      json[r'buyer'] = this.buyer;
      json[r'lines'] = this.lines;
      json[r'net'] = this.net;
      json[r'vat'] = this.vat;
      json[r'gross'] = this.gross;
      json[r'vat_rates'] = this.vatRates;
    return json;
  }

  /// Returns a new [InvoiceResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "InvoiceResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "InvoiceResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "InvoiceResource[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "InvoiceResource[status]" has a null value in JSON.');
        assert(json.containsKey(r'overdue'), 'Required key "InvoiceResource[overdue]" is missing from JSON.');
        assert(json[r'overdue'] != null, 'Required key "InvoiceResource[overdue]" has a null value in JSON.');
        assert(json.containsKey(r'number'), 'Required key "InvoiceResource[number]" is missing from JSON.');
        assert(json.containsKey(r'title'), 'Required key "InvoiceResource[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "InvoiceResource[title]" has a null value in JSON.');
        assert(json.containsKey(r'currency'), 'Required key "InvoiceResource[currency]" is missing from JSON.');
        assert(json[r'currency'] != null, 'Required key "InvoiceResource[currency]" has a null value in JSON.');
        assert(json.containsKey(r'customer'), 'Required key "InvoiceResource[customer]" is missing from JSON.');
        assert(json[r'customer'] != null, 'Required key "InvoiceResource[customer]" has a null value in JSON.');
        assert(json.containsKey(r'job'), 'Required key "InvoiceResource[job]" is missing from JSON.');
        assert(json.containsKey(r'issued_on'), 'Required key "InvoiceResource[issued_on]" is missing from JSON.');
        assert(json.containsKey(r'due_on'), 'Required key "InvoiceResource[due_on]" is missing from JSON.');
        assert(json.containsKey(r'paid_on'), 'Required key "InvoiceResource[paid_on]" is missing from JSON.');
        assert(json.containsKey(r'service_from'), 'Required key "InvoiceResource[service_from]" is missing from JSON.');
        assert(json.containsKey(r'service_until'), 'Required key "InvoiceResource[service_until]" is missing from JSON.');
        assert(json.containsKey(r'vat_treatment'), 'Required key "InvoiceResource[vat_treatment]" is missing from JSON.');
        assert(json[r'vat_treatment'] != null, 'Required key "InvoiceResource[vat_treatment]" has a null value in JSON.');
        assert(json.containsKey(r'partial'), 'Required key "InvoiceResource[partial]" is missing from JSON.');
        assert(json[r'partial'] != null, 'Required key "InvoiceResource[partial]" has a null value in JSON.');
        assert(json.containsKey(r'prepayments'), 'Required key "InvoiceResource[prepayments]" is missing from JSON.');
        assert(json[r'prepayments'] != null, 'Required key "InvoiceResource[prepayments]" has a null value in JSON.');
        assert(json.containsKey(r'prepaid'), 'Required key "InvoiceResource[prepaid]" is missing from JSON.');
        assert(json[r'prepaid'] != null, 'Required key "InvoiceResource[prepaid]" has a null value in JSON.');
        assert(json.containsKey(r'amount_due'), 'Required key "InvoiceResource[amount_due]" is missing from JSON.');
        assert(json[r'amount_due'] != null, 'Required key "InvoiceResource[amount_due]" has a null value in JSON.');
        assert(json.containsKey(r'credit_note_for'), 'Required key "InvoiceResource[credit_note_for]" is missing from JSON.');
        assert(json.containsKey(r'cancelled_by'), 'Required key "InvoiceResource[cancelled_by]" is missing from JSON.');
        assert(json.containsKey(r'seller'), 'Required key "InvoiceResource[seller]" is missing from JSON.');
        assert(json[r'seller'] != null, 'Required key "InvoiceResource[seller]" has a null value in JSON.');
        assert(json.containsKey(r'buyer'), 'Required key "InvoiceResource[buyer]" is missing from JSON.');
        assert(json[r'buyer'] != null, 'Required key "InvoiceResource[buyer]" has a null value in JSON.');
        assert(json.containsKey(r'lines'), 'Required key "InvoiceResource[lines]" is missing from JSON.');
        assert(json[r'lines'] != null, 'Required key "InvoiceResource[lines]" has a null value in JSON.');
        assert(json.containsKey(r'net'), 'Required key "InvoiceResource[net]" is missing from JSON.');
        assert(json[r'net'] != null, 'Required key "InvoiceResource[net]" has a null value in JSON.');
        assert(json.containsKey(r'vat'), 'Required key "InvoiceResource[vat]" is missing from JSON.');
        assert(json[r'vat'] != null, 'Required key "InvoiceResource[vat]" has a null value in JSON.');
        assert(json.containsKey(r'gross'), 'Required key "InvoiceResource[gross]" is missing from JSON.');
        assert(json[r'gross'] != null, 'Required key "InvoiceResource[gross]" has a null value in JSON.');
        assert(json.containsKey(r'vat_rates'), 'Required key "InvoiceResource[vat_rates]" is missing from JSON.');
        assert(json[r'vat_rates'] != null, 'Required key "InvoiceResource[vat_rates]" has a null value in JSON.');
        return true;
      }());

      return InvoiceResource(
        id: mapValueOfType<String>(json, r'id')!,
        status: InvoiceStatus.fromJson(json[r'status'])!,
        overdue: mapValueOfType<bool>(json, r'overdue')!,
        number: mapValueOfType<String>(json, r'number'),
        title: mapValueOfType<String>(json, r'title')!,
        currency: mapValueOfType<String>(json, r'currency')!,
        customer: InvoiceResourceCustomer.fromJson(json[r'customer'])!,
        job: InvoiceResourceJob.fromJson(json[r'job']),
        issuedOn: mapValueOfType<String>(json, r'issued_on'),
        dueOn: mapValueOfType<String>(json, r'due_on'),
        paidOn: mapValueOfType<String>(json, r'paid_on'),
        serviceFrom: mapValueOfType<String>(json, r'service_from'),
        serviceUntil: mapValueOfType<String>(json, r'service_until'),
        vatTreatment: VatTreatment.fromJson(json[r'vat_treatment'])!,
        partial: mapValueOfType<bool>(json, r'partial')!,
        prepayments: InvoiceResourcePrepaymentsInner.listFromJson(json[r'prepayments']),
        prepaid: num.parse('${json[r'prepaid']}'),
        amountDue: num.parse('${json[r'amount_due']}'),
        creditNoteFor: InvoiceResourceCreditNoteFor.fromJson(json[r'credit_note_for']),
        cancelledBy: InvoiceResourceCancelledBy.fromJson(json[r'cancelled_by']),
        seller: InvoiceResourceSeller.fromJson(json[r'seller'])!,
        buyer: InvoiceResourceBuyer.fromJson(json[r'buyer'])!,
        lines: InvoiceResourceLinesInner.listFromJson(json[r'lines']),
        net: num.parse('${json[r'net']}'),
        vat: num.parse('${json[r'vat']}'),
        gross: num.parse('${json[r'gross']}'),
        vatRates: InvoiceResourceVatRatesInner.listFromJson(json[r'vat_rates']),
      );
    }
    return null;
  }

  static List<InvoiceResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceResource> mapFromJson(dynamic json) {
    final map = <String, InvoiceResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceResource-objects as value to a dart map
  static Map<String, List<InvoiceResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceResource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'status',
    'overdue',
    'number',
    'title',
    'currency',
    'customer',
    'job',
    'issued_on',
    'due_on',
    'paid_on',
    'service_from',
    'service_until',
    'vat_treatment',
    'partial',
    'prepayments',
    'prepaid',
    'amount_due',
    'credit_note_for',
    'cancelled_by',
    'seller',
    'buyer',
    'lines',
    'net',
    'vat',
    'gross',
    'vat_rates',
  };
}

