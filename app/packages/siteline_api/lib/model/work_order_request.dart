//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkOrderRequest {
  /// Returns a new [WorkOrderRequest] instance.
  WorkOrderRequest({
    required this.customerId,
    required this.siteId,
    required this.title,
    this.description,
    required this.status,
    this.startsAt,
    this.endsAt,
    this.assigneeIds = const {},
    this.checklist = const [],
  });

  String customerId;

  /// The site has to belong to the chosen customer.
  String siteId;

  String title;

  String? description;

  JobStatus status;

  DateTime? startsAt;

  DateTime? endsAt;

  Set<int> assigneeIds;

  /// Left out, the checklist stays as it is (apps from before checklists don't send it).
  List<WorkOrderRequestChecklistInner> checklist;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkOrderRequest &&
    other.customerId == customerId &&
    other.siteId == siteId &&
    other.title == title &&
    other.description == description &&
    other.status == status &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    _deepEquality.equals(other.assigneeIds, assigneeIds) &&
    _deepEquality.equals(other.checklist, checklist);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (customerId.hashCode) +
    (siteId.hashCode) +
    (title.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (status.hashCode) +
    (startsAt == null ? 0 : startsAt!.hashCode) +
    (endsAt == null ? 0 : endsAt!.hashCode) +
    (assigneeIds.hashCode) +
    (checklist.hashCode);

  @override
  String toString() => 'WorkOrderRequest[customerId=$customerId, siteId=$siteId, title=$title, description=$description, status=$status, startsAt=$startsAt, endsAt=$endsAt, assigneeIds=$assigneeIds, checklist=$checklist]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'customer_id'] = this.customerId;
      json[r'site_id'] = this.siteId;
      json[r'title'] = this.title;
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
      json[r'status'] = this.status;
    if (this.startsAt != null) {
      json[r'starts_at'] = this.startsAt!.toUtc().toIso8601String();
    } else {
      json[r'starts_at'] = null;
    }
    if (this.endsAt != null) {
      json[r'ends_at'] = this.endsAt!.toUtc().toIso8601String();
    } else {
      json[r'ends_at'] = null;
    }
      json[r'assignee_ids'] = this.assigneeIds.toList(growable: false);
      json[r'checklist'] = this.checklist;
    return json;
  }

  /// Returns a new [WorkOrderRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkOrderRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'customer_id'), 'Required key "WorkOrderRequest[customer_id]" is missing from JSON.');
        assert(json[r'customer_id'] != null, 'Required key "WorkOrderRequest[customer_id]" has a null value in JSON.');
        assert(json.containsKey(r'site_id'), 'Required key "WorkOrderRequest[site_id]" is missing from JSON.');
        assert(json[r'site_id'] != null, 'Required key "WorkOrderRequest[site_id]" has a null value in JSON.');
        assert(json.containsKey(r'title'), 'Required key "WorkOrderRequest[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "WorkOrderRequest[title]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "WorkOrderRequest[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "WorkOrderRequest[status]" has a null value in JSON.');
        assert(json.containsKey(r'assignee_ids'), 'Required key "WorkOrderRequest[assignee_ids]" is missing from JSON.');
        assert(json[r'assignee_ids'] != null, 'Required key "WorkOrderRequest[assignee_ids]" has a null value in JSON.');
        return true;
      }());

      return WorkOrderRequest(
        customerId: mapValueOfType<String>(json, r'customer_id')!,
        siteId: mapValueOfType<String>(json, r'site_id')!,
        title: mapValueOfType<String>(json, r'title')!,
        description: mapValueOfType<String>(json, r'description'),
        status: JobStatus.fromJson(json[r'status'])!,
        startsAt: mapDateTime(json, r'starts_at', r''),
        endsAt: mapDateTime(json, r'ends_at', r''),
        assigneeIds: json[r'assignee_ids'] is Iterable
            ? (json[r'assignee_ids'] as Iterable).cast<int>().toSet()
            : const {},
        checklist: WorkOrderRequestChecklistInner.listFromJson(json[r'checklist']),
      );
    }
    return null;
  }

  static List<WorkOrderRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkOrderRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkOrderRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkOrderRequest> mapFromJson(dynamic json) {
    final map = <String, WorkOrderRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkOrderRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkOrderRequest-objects as value to a dart map
  static Map<String, List<WorkOrderRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkOrderRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkOrderRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'customer_id',
    'site_id',
    'title',
    'status',
    'assignee_ids',
  };
}

