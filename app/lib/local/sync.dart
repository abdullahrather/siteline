import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import 'database.dart';

enum SyncStatus { idle, syncing, offline, failed }

class SyncState {
  const SyncState(this.status, {this.lastSynced, this.rejected = 0});

  final SyncStatus status;
  final DateTime? lastSynced;

  /// How many changes the server turned down so far, because the job was deleted or reassigned.
  final int rejected;

  SyncState copyWith({SyncStatus? status, DateTime? lastSynced, int? rejected}) => SyncState(
    status ?? this.status,
    lastSynced: lastSynced ?? this.lastSynced,
    rejected: rejected ?? this.rejected,
  );
}

/// Keeps the device's jobs in step with the server.
///
/// First the outbox goes out, oldest change first; then the jobs changed since the last sync
/// come in. Without a connection everything stays on the device and is tried again later.
final syncProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);

class SyncController extends Notifier<SyncState> {
  static const interval = Duration(seconds: 30);

  AppDatabase get _db => ref.read(databaseProvider);
  Api get _api => ref.read(apiProvider);
  Future<void>? _running;
  bool _again = false;

  @override
  SyncState build() {
    final timer = Timer.periodic(interval, (_) => sync());
    ref.onDispose(timer.cancel);
    Future.microtask(sync);
    return const SyncState(SyncStatus.idle);
  }

  /// Sends waiting changes, then fetches what changed. Runs once at a time; asked again while
  /// it runs, it goes once more afterwards, so news that came in meanwhile isn't missed.
  Future<void> sync() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _syncUntilDone().whenComplete(() => _running = null);
  }

  Future<void> _syncUntilDone() async {
    do {
      _again = false;
      await _sync();
    } while (_again);
  }

  /// Changes a job's status on the device now, and on the server as soon as it can be reached.
  Future<void> changeStatus(Job job, JobStatus status) =>
      _change(job, ChangeKind.status, {'status': status.toJson()});

  /// Writes what was done on the job; empty text clears it.
  Future<void> writeWorkNotes(Job job, String notes) => _change(job, ChangeKind.workNotes, {
    'work_notes': notes.trim().isEmpty ? null : notes.trim(),
  });

  /// Ticks a checklist item off or back on.
  Future<void> check(Job job, ChecklistItem item, bool done) =>
      _change(job, ChangeKind.check, {'item_id': item.id, 'done': done});

  /// Starts a timer for the signed-in person, or stops their running one.
  Future<void> startOrStopTimer(Job job) async {
    final me = ref.read(authProvider).value!.user;
    final running = runningEntry(job, me.id);
    final now = ref.read(clockProvider)();
    final entry =
        running ??
        TimeEntry(
          id: _uuid(),
          user: sl.WorkOrderResourceAssigneesInner(id: me.id, name: me.name),
          startedAt: now,
          endedAt: null,
        );
    if (running != null) entry.endedAt = now.isBefore(running.startedAt) ? running.startedAt : now;
    await _change(job, ChangeKind.time, entry.toJson());
  }

  Future<void> deleteTimeEntry(Job job, TimeEntry entry) =>
      _change(job, ChangeKind.deleteTime, {'id': entry.id});

  /// Records material used on [job], or corrects [material] the signed-in person recorded.
  Future<void> saveMaterial(
    Job job, {
    JobMaterial? material,
    required String description,
    required num quantity,
    required Unit unit,
  }) {
    final me = ref.read(authProvider).value!.user;
    final saved = JobMaterial(
      id: material?.id ?? _uuid(),
      user: sl.WorkOrderResourceAssigneesInner(id: me.id, name: me.name),
      description: description,
      quantity: quantity,
      unit: unit,
    );
    return _change(job, ChangeKind.material, saved.toJson());
  }

  Future<void> deleteMaterial(Job job, JobMaterial material) =>
      _change(job, ChangeKind.deleteMaterial, {'id': material.id});

  /// Adds a photo now; it's uploaded from the outbox as soon as the server can be reached.
  Future<void> addPhoto(Job job, Uint8List bytes, String fileName) {
    final me = ref.read(authProvider).value!.user;
    final photo = Photo(
      id: _uuid(),
      user: sl.WorkOrderResourceAssigneesInner(id: me.id, name: me.name),
      takenAt: ref.read(clockProvider)(),
    );
    return _change(job, ChangeKind.photo, {...photo.toJson(), 'file_name': fileName}, file: bytes);
  }

  Future<void> deletePhoto(Job job, Photo photo) =>
      _change(job, ChangeKind.deletePhoto, {'id': photo.id});

  /// Keeps the customer's signature, a PNG, and uploads it like a photo.
  Future<void> sign(Job job, String name, Uint8List png) => _change(
    job,
    ChangeKind.signature,
    Signature(name: name, signedAt: ref.read(clockProvider)()).toJson(),
    file: png,
  );

  Future<void> _change(
    Job job,
    ChangeKind kind,
    Map<String, Object?> payload, {
    Uint8List? file,
  }) async {
    await _db.addChange(job.id, kind, jsonDecode(jsonEncode(payload)), DateTime.now(), file: file);
    unawaited(sync());
  }

  Future<void> _sync() async {
    final token = ref.read(authProvider).value?.token;
    if (token == null) return;
    // Signing out clears the device while a request may still be on its way: whatever it brings
    // back afterwards belongs to nobody, so each write first checks the same session is still in.
    bool signedIn() => ref.read(authProvider).value?.token == token;
    state = state.copyWith(status: SyncStatus.syncing);
    try {
      await _sendOutbox(signedIn);
      await _fetchChanges(signedIn);
      state = state.copyWith(status: SyncStatus.idle, lastSynced: DateTime.now());
    } on ApiException catch (error) {
      state = state.copyWith(
        status: error.failure == ApiFailure.offline ? SyncStatus.offline : SyncStatus.failed,
      );
    }
  }

  Future<void> _sendOutbox(bool Function() signedIn) async {
    for (final change in await _db.pendingChanges()) {
      try {
        final job = await _send(change);
        if (!signedIn()) return;
        await _db.removeChange(change.id);
        if (job != null) await _db.saveJob(job);
      } on ApiException catch (error) {
        // Deleted, reassigned or no longer allowed: the change can't ever go through.
        if (!signedIn()) return;
        if (const [
          ApiFailure.notFound,
          ApiFailure.forbidden,
          ApiFailure.invalid,
          ApiFailure.conflict,
        ].contains(error.failure)) {
          await _db.removeChange(change.id);
          state = state.copyWith(rejected: state.rejected + 1);
        } else {
          rethrow; // Offline or a server problem: keep it and the ones after it for later.
        }
      }
    }
  }

  /// Sends one change; returns the job as the server has it now, if it says.
  Future<Job?> _send(OutboxData change) async {
    final payload = jsonDecode(change.payload) as Map<String, Object?>;
    switch (change.kind) {
      case ChangeKind.status:
        final request = sl.JobStatusRequest(
          status: JobStatus.fromJson(payload['status'])!,
          changedAt: change.changedAt,
        );
        return (await Api.call(() => _api.jobStatus.jobStatus(change.jobId, request))).data;
      case ChangeKind.check:
        final request = sl.ChecklistItemRequest(
          done: payload['done']! as bool,
          changedAt: change.changedAt,
        );
        final itemId = payload['item_id']! as String;
        return (await Api.call(() => _api.checklist.checklistItem(itemId, request))).data;
      case ChangeKind.time:
        final entry = TimeEntry.fromJson(payload)!;
        final request = sl.TimeEntriesUpdateRequest(
          jobId: change.jobId,
          startedAt: entry.startedAt,
          endedAt: entry.endedAt,
        );
        return (await Api.call(() => _api.timeEntries.timeEntriesUpdate(entry.id, request))).data;
      case ChangeKind.deleteTime:
        final id = payload['id']! as String;
        await Api.send(() => _api.timeEntries.timeEntriesDestroy(id));
        return null;
      case ChangeKind.photo:
        final photo = Photo.fromJson(payload)!;
        final file = http.MultipartFile.fromBytes(
          'photo',
          change.file!,
          filename: payload['file_name']! as String,
        );
        return _api.uploadToJob('/jobs/${change.jobId}/photos', {
          'id': photo.id,
          'taken_at': photo.takenAt.toUtc().toIso8601String(),
        }, file);
      case ChangeKind.deletePhoto:
        final id = payload['id']! as String;
        await Api.send(() => _api.photos.photosDestroy(id));
        return null;
      case ChangeKind.material:
        final material = JobMaterial.fromJson(payload)!;
        final request = sl.MaterialsUpdateRequest(
          jobId: change.jobId,
          description: material.description,
          quantity: material.quantity,
          unit: sl.MaterialsUpdateRequestUnitEnum.fromJson(material.unit.toJson())!,
        );
        return (await Api.call(() => _api.materials.materialsUpdate(material.id, request))).data;
      case ChangeKind.deleteMaterial:
        final id = payload['id']! as String;
        await Api.send(() => _api.materials.materialsDestroy(id));
        return null;
      case ChangeKind.workNotes:
        final request = sl.JobWorkNotesRequest(
          workNotes: payload['work_notes'] as String?,
          changedAt: change.changedAt,
        );
        return (await Api.call(() => _api.jobWorkNotes.jobWorkNotes(change.jobId, request))).data;
      case ChangeKind.signature:
        final signature = Signature.fromJson(payload)!;
        final file = http.MultipartFile.fromBytes(
          'signature',
          change.file!,
          filename: 'signature.png',
        );
        return _api.uploadToJob('/jobs/${change.jobId}/signature', {
          'name': signature.name,
          'signed_at': signature.signedAt.toUtc().toIso8601String(),
        }, file);
    }
  }

  Future<void> _fetchChanges(bool Function() signedIn) async {
    final since = await _db.cursor();
    final result = await Api.call(
      () => _api.sync.callSync(since: since == null ? null : DateTime.parse(since)),
    );
    if (!signedIn()) return;
    await _db.saveSync(jobs: result.jobs, keep: result.jobIds, cursor: result.cursor);
  }
}

/// [userId]'s timer on [job] that is still running, if any.
TimeEntry? runningEntry(Job job, int userId) =>
    job.timeEntries.where((entry) => entry.user.id == userId && entry.endedAt == null).firstOrNull;

/// A random (version 4) UUID, so entries made offline already have their final ID.
String _uuid() {
  final random = Random.secure();
  final bytes = [for (var i = 0; i < 16; i++) random.nextInt(256)];
  bytes[6] = bytes[6] & 0x0f | 0x40;
  bytes[8] = bytes[8] & 0x3f | 0x80;
  final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}
