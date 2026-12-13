//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// A draft can still change. Sent, it has its number and waits for the customer's answer. 
enum QuoteStatus {
  draft._(r'draft'),
  sent._(r'sent'),
  accepted._(r'accepted'),
  declined._(r'declined'),
  ;

  /// Instantiate a new enum with the provided value.
  const QuoteStatus._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [QuoteStatus] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static QuoteStatus? fromJson(dynamic value) => QuoteStatusTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [QuoteStatus]
  /// that were successfully decoded from the passed [JSON][json].
  static List<QuoteStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuoteStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuoteStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [QuoteStatus] to String,
/// and [decode] dynamic data back to [QuoteStatus].
class QuoteStatusTypeTransformer {
  factory QuoteStatusTypeTransformer() => _instance ??= const QuoteStatusTypeTransformer._();

  const QuoteStatusTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(QuoteStatus data) => data._value;

  /// Returns the instance of [QuoteStatus] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  QuoteStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data is QuoteStatus) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'draft': return QuoteStatus.draft;
        case r'sent': return QuoteStatus.sent;
        case r'accepted': return QuoteStatus.accepted;
        case r'declined': return QuoteStatus.declined;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static QuoteStatusTypeTransformer? _instance;
}

