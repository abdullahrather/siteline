import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../auth/auth_controller.dart';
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

  @override
  SyncState build() {
    final timer = Timer.periodic(interval, (_) => sync());
    ref.onDispose(timer.cancel);
    Future.microtask(sync);
    return const SyncState(SyncStatus.idle);
  }

  /// Sends waiting changes, then fetches what changed. Runs once at a time.
  Future<void> sync() => _running ??= _sync().whenComplete(() => _running = null);

  /// Changes a job's status on the device now, and on the server as soon as it can be reached.
  Future<void> changeStatus(Job job, JobStatus status) async {
    await _db.changeStatus(job.id, status, DateTime.now());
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
        final result = await Api.call(
          () => _api.jobStatus.jobStatus(
            change.jobId,
            sl.JobStatusRequest(
              status: JobStatus.fromJson(change.status)!,
              changedAt: change.changedAt,
            ),
          ),
        );
        if (!signedIn()) return;
        await _db.removeChange(change.id);
        await _db.saveJob(result.data);
      } on ApiException catch (error) {
        // Deleted, reassigned or no longer allowed: the change can't ever go through.
        if (!signedIn()) return;
        if (const [
          ApiFailure.notFound,
          ApiFailure.forbidden,
          ApiFailure.invalid,
        ].contains(error.failure)) {
          await _db.removeChange(change.id);
          state = state.copyWith(rejected: state.rejected + 1);
        } else {
          rethrow; // Offline or a server problem: keep it and the ones after it for later.
        }
      }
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
