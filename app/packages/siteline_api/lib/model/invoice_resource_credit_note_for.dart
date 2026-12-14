//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class InvoiceResourceCreditNoteFor {
  /// Returns a new [InvoiceResourceCreditNoteFor] instance.
  InvoiceResourceCreditNoteFor({
    required this.id,
    required this.number,
    required this.issuedOn,
  });

  String id;

  String number;

  String? issuedOn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is InvoiceResourceCreditNoteFor &&
    other.id == id &&
    other.number == number &&
    other.issuedOn == issuedOn;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (number.hashCode) +
    (issuedOn == null ? 0 : issuedOn!.hashCode);

  @override
  String toString() => 'InvoiceResourceCreditNoteFor[id=$id, number=$number, issuedOn=$issuedOn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'number'] = this.number;
    if (this.issuedOn != null) {
      json[r'issued_on'] = this.issuedOn;
    } else {
      json[r'issued_on'] = null;
    }
    return json;
  }

  /// Returns a new [InvoiceResourceCreditNoteFor] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static InvoiceResourceCreditNoteFor? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "InvoiceResourceCreditNoteFor[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "InvoiceResourceCreditNoteFor[id]" has a null value in JSON.');
        assert(json.containsKey(r'number'), 'Required key "InvoiceResourceCreditNoteFor[number]" is missing from JSON.');
        assert(json[r'number'] != null, 'Required key "InvoiceResourceCreditNoteFor[number]" has a null value in JSON.');
        assert(json.containsKey(r'issued_on'), 'Required key "InvoiceResourceCreditNoteFor[issued_on]" is missing from JSON.');
        return true;
      }());

      return InvoiceResourceCreditNoteFor(
        id: mapValueOfType<String>(json, r'id')!,
        number: mapValueOfType<String>(json, r'number')!,
        issuedOn: mapValueOfType<String>(json, r'issued_on'),
      );
    }
    return null;
  }

  static List<InvoiceResourceCreditNoteFor> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <InvoiceResourceCreditNoteFor>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = InvoiceResourceCreditNoteFor.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, InvoiceResourceCreditNoteFor> mapFromJson(dynamic json) {
    final map = <String, InvoiceResourceCreditNoteFor>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = InvoiceResourceCreditNoteFor.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of InvoiceResourceCreditNoteFor-objects as value to a dart map
  static Map<String, List<InvoiceResourceCreditNoteFor>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<InvoiceResourceCreditNoteFor>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = InvoiceResourceCreditNoteFor.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'number',
    'issued_on',
  };
}

