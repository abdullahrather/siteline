//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class WorkOrderResource {
  /// Returns a new [WorkOrderResource] instance.
  WorkOrderResource({
    required this.id,
    required this.title,
    required this.description,
    required this.workNotes,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.customer,
    required this.site,
    this.assignees = const [],
    this.checklist = const [],
    this.timeEntries = const [],
    this.materials = const [],
    this.photos = const [],
    required this.signature,
  });

  String id;

  String title;

  String? description;

  /// What the team did, written on site.
  String? workNotes;

  JobStatus status;

  DateTime? startsAt;

  DateTime? endsAt;

  InvoiceResourceCustomer customer;

  SiteResource site;

  List<WorkOrderResourceAssigneesInner> assignees;

  List<WorkOrderResourceChecklistInner> checklist;

  List<WorkOrderResourceTimeEntriesInner> timeEntries;

  List<WorkOrderResourceMaterialsInner> materials;

  /// Fetch the images from GET /api/photos/{id} and GET /api/jobs/{id}/signature.
  List<WorkOrderResourcePhotosInner> photos;

  WorkOrderResourceSignature? signature;

  @override
  bool operator ==(Object other) => identical(this, other) || other is WorkOrderResource &&
    other.id == id &&
    other.title == title &&
    other.description == description &&
    other.workNotes == workNotes &&
    other.status == status &&
    other.startsAt == startsAt &&
    other.endsAt == endsAt &&
    other.customer == customer &&
    other.site == site &&
    _deepEquality.equals(other.assignees, assignees) &&
    _deepEquality.equals(other.checklist, checklist) &&
    _deepEquality.equals(other.timeEntries, timeEntries) &&
    _deepEquality.equals(other.materials, materials) &&
    _deepEquality.equals(other.photos, photos) &&
    other.signature == signature;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (workNotes == null ? 0 : workNotes!.hashCode) +
    (status.hashCode) +
    (startsAt == null ? 0 : startsAt!.hashCode) +
    (endsAt == null ? 0 : endsAt!.hashCode) +
    (customer.hashCode) +
    (site.hashCode) +
    (assignees.hashCode) +
    (checklist.hashCode) +
    (timeEntries.hashCode) +
    (materials.hashCode) +
    (photos.hashCode) +
    (signature == null ? 0 : signature!.hashCode);

  @override
  String toString() => 'WorkOrderResource[id=$id, title=$title, description=$description, workNotes=$workNotes, status=$status, startsAt=$startsAt, endsAt=$endsAt, customer=$customer, site=$site, assignees=$assignees, checklist=$checklist, timeEntries=$timeEntries, materials=$materials, photos=$photos, signature=$signature]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
    if (this.workNotes != null) {
      json[r'work_notes'] = this.workNotes;
    } else {
      json[r'work_notes'] = null;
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
      json[r'customer'] = this.customer;
      json[r'site'] = this.site;
      json[r'assignees'] = this.assignees;
      json[r'checklist'] = this.checklist;
      json[r'time_entries'] = this.timeEntries;
      json[r'materials'] = this.materials;
      json[r'photos'] = this.photos;
    if (this.signature != null) {
      json[r'signature'] = this.signature;
    } else {
      json[r'signature'] = null;
    }
    return json;
  }

  /// Returns a new [WorkOrderResource] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static WorkOrderResource? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "WorkOrderResource[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "WorkOrderResource[id]" has a null value in JSON.');
        assert(json.containsKey(r'title'), 'Required key "WorkOrderResource[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "WorkOrderResource[title]" has a null value in JSON.');
        assert(json.containsKey(r'description'), 'Required key "WorkOrderResource[description]" is missing from JSON.');
        assert(json.containsKey(r'work_notes'), 'Required key "WorkOrderResource[work_notes]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "WorkOrderResource[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "WorkOrderResource[status]" has a null value in JSON.');
        assert(json.containsKey(r'starts_at'), 'Required key "WorkOrderResource[starts_at]" is missing from JSON.');
        assert(json.containsKey(r'ends_at'), 'Required key "WorkOrderResource[ends_at]" is missing from JSON.');
        assert(json.containsKey(r'customer'), 'Required key "WorkOrderResource[customer]" is missing from JSON.');
        assert(json[r'customer'] != null, 'Required key "WorkOrderResource[customer]" has a null value in JSON.');
        assert(json.containsKey(r'site'), 'Required key "WorkOrderResource[site]" is missing from JSON.');
        assert(json[r'site'] != null, 'Required key "WorkOrderResource[site]" has a null value in JSON.');
        assert(json.containsKey(r'assignees'), 'Required key "WorkOrderResource[assignees]" is missing from JSON.');
        assert(json[r'assignees'] != null, 'Required key "WorkOrderResource[assignees]" has a null value in JSON.');
        assert(json.containsKey(r'checklist'), 'Required key "WorkOrderResource[checklist]" is missing from JSON.');
        assert(json[r'checklist'] != null, 'Required key "WorkOrderResource[checklist]" has a null value in JSON.');
        assert(json.containsKey(r'time_entries'), 'Required key "WorkOrderResource[time_entries]" is missing from JSON.');
        assert(json[r'time_entries'] != null, 'Required key "WorkOrderResource[time_entries]" has a null value in JSON.');
        assert(json.containsKey(r'materials'), 'Required key "WorkOrderResource[materials]" is missing from JSON.');
        assert(json[r'materials'] != null, 'Required key "WorkOrderResource[materials]" has a null value in JSON.');
        assert(json.containsKey(r'photos'), 'Required key "WorkOrderResource[photos]" is missing from JSON.');
        assert(json[r'photos'] != null, 'Required key "WorkOrderResource[photos]" has a null value in JSON.');
        assert(json.containsKey(r'signature'), 'Required key "WorkOrderResource[signature]" is missing from JSON.');
        return true;
      }());

      return WorkOrderResource(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        description: mapValueOfType<String>(json, r'description'),
        workNotes: mapValueOfType<String>(json, r'work_notes'),
        status: JobStatus.fromJson(json[r'status'])!,
        startsAt: mapDateTime(json, r'starts_at', r''),
        endsAt: mapDateTime(json, r'ends_at', r''),
        customer: InvoiceResourceCustomer.fromJson(json[r'customer'])!,
        site: SiteResource.fromJson(json[r'site'])!,
        assignees: WorkOrderResourceAssigneesInner.listFromJson(json[r'assignees']),
        checklist: WorkOrderResourceChecklistInner.listFromJson(json[r'checklist']),
        timeEntries: WorkOrderResourceTimeEntriesInner.listFromJson(json[r'time_entries']),
        materials: WorkOrderResourceMaterialsInner.listFromJson(json[r'materials']),
        photos: WorkOrderResourcePhotosInner.listFromJson(json[r'photos']),
        signature: WorkOrderResourceSignature.fromJson(json[r'signature']),
      );
    }
    return null;
  }

  static List<WorkOrderResource> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <WorkOrderResource>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = WorkOrderResource.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, WorkOrderResource> mapFromJson(dynamic json) {
    final map = <String, WorkOrderResource>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = WorkOrderResource.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of WorkOrderResource-objects as value to a dart map
  static Map<String, List<WorkOrderResource>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<WorkOrderResource>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = WorkOrderResource.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'title',
    'description',
    'work_notes',
    'status',
    'starts_at',
    'ends_at',
    'customer',
    'site',
    'assignees',
    'checklist',
    'time_entries',
    'materials',
    'photos',
    'signature',
  };
}

