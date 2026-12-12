import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api.dart';

part 'database.g.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.onDevice();
  ref.onDispose(database.close);
  return database;
});

/// A worker's jobs in the week from [monday], from the device.
final localWeekJobsProvider = StreamProvider.autoDispose.family<List<Job>, DateTime>(
  (ref, monday) => ref
      .watch(databaseProvider)
      .watchJobsBetween(monday, DateTime(monday.year, monday.month, monday.day + 7)),
);

final localJobProvider = StreamProvider.autoDispose.family<Job?, String>(
  (ref, id) => ref.watch(databaseProvider).watchJob(id),
);

/// The job of each change still waiting to be sent.
final pendingJobIdsProvider = StreamProvider.autoDispose<List<String>>(
  (ref) => ref.watch(databaseProvider).watchPendingJobIds(),
);

/// Jobs kept on the device, as the server describes them.
class LocalJobs extends Table {
  TextColumn get id => text()();
  TextColumn get json => text()();
  DateTimeColumn get startsAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What a change made on the device does.
enum ChangeKind {
  /// Sets the job's status: `{"status": "done"}`.
  status,

  /// Ticks a checklist item off or back on: `{"item_id": "…", "done": true}`.
  check,

  /// Saves a time entry: `{"id": "…", "user": {"id": 1, "name": "…"}, "started_at": "…", "ended_at": null}`.
  time,

  /// Deletes a time entry: `{"id": "…"}`.
  deleteTime,
}

/// Changes made on the device, waiting to be sent, oldest first.
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get jobId => text()();
  TextColumn get kind => textEnum<ChangeKind>()();

  /// What changed, as JSON; its shape depends on [kind].
  TextColumn get payload => text()();
  DateTimeColumn get changedAt => dateTime()();
}

/// Small values the sync keeps between runs, such as its cursor.
class SyncValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [LocalJobs, Outbox, SyncValues])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The database file on the device; IndexedDB or OPFS on the web.
  AppDatabase.onDevice()
    : super(
        driftDatabase(
          name: 'siteline',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // Version 1 only knew status changes; keep the ones still waiting to be sent.
      if (from < 2) {
        await m.alterTable(
          TableMigration(
            outbox,
            columnTransformer: {
              outbox.kind: Constant(ChangeKind.status.name),
              outbox.payload: const CustomExpression<String>("json_object('status', status)"),
            },
            newColumns: [outbox.kind, outbox.payload],
          ),
        );
      }
    },
  );

  static const _cursor = 'cursor';

  /// Jobs starting from [from] up to (not including) [to], by start time.
  Stream<List<Job>> watchJobsBetween(DateTime from, DateTime to) {
    final query = select(localJobs)
      ..where(
        (job) => job.startsAt.isBiggerOrEqualValue(from) & job.startsAt.isSmallerThanValue(to),
      )
      ..orderBy([(job) => OrderingTerm(expression: job.startsAt)]);
    return query.watch().map((rows) => rows.map(_job).toList());
  }

  Stream<Job?> watchJob(String id) => (select(localJobs)..where((job) => job.id.equals(id)))
      .watchSingleOrNull()
      .map((row) => row == null ? null : _job(row));

  /// The job of each change still waiting to be sent.
  Stream<List<String>> watchPendingJobIds() =>
      select(outbox).watch().map((rows) => [for (final change in rows) change.jobId]);

  Future<List<OutboxData>> pendingChanges() =>
      (select(outbox)..orderBy([(change) => OrderingTerm(expression: change.id)])).get();

  /// Records a change made on the device and shows it straight away.
  Future<void> addChange(
    String jobId,
    ChangeKind kind,
    Map<String, Object?> payload,
    DateTime changedAt,
  ) => transaction(() async {
    await into(outbox).insert(
      OutboxCompanion.insert(
        jobId: jobId,
        kind: kind,
        payload: jsonEncode(payload),
        changedAt: changedAt,
      ),
    );
    await _applyPending(jobId);
  });

  Future<void> removeChange(int id) =>
      (delete(outbox)..where((change) => change.id.equals(id))).go();

  /// Stores [job] from the server, keeping any change still waiting to be sent on top.
  Future<void> saveJob(Job job) => transaction(() async {
    await into(localJobs).insertOnConflictUpdate(_row(job));
    await _applyPending(job.id);
  });

  /// Stores what a sync brought: changed jobs in, jobs no longer kept out.
  Future<void> saveSync({
    required List<Job> jobs,
    required List<String> keep,
    required String cursor,
  }) => transaction(() async {
    for (final job in jobs) {
      await saveJob(job);
    }
    await (delete(localJobs)..where((job) => job.id.isNotIn(keep))).go();
    await into(syncValues).insertOnConflictUpdate(SyncValue(key: _cursor, value: cursor));
  });

  Future<String?> cursor() async => (await (select(
    syncValues,
  )..where((value) => value.key.equals(_cursor))).getSingleOrNull())?.value;

  /// Forgets everything, for signing out.
  Future<void> clear() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });

  /// Shows the changes waiting to be sent for [jobId] in the stored job, oldest first.
  Future<void> _applyPending(String jobId) async {
    final changes =
        await (select(outbox)
              ..where((change) => change.jobId.equals(jobId))
              ..orderBy([(change) => OrderingTerm(expression: change.id)]))
            .get();
    final row = await (select(localJobs)..where((job) => job.id.equals(jobId))).getSingleOrNull();
    if (changes.isEmpty || row == null) return;
    final job = _job(row);
    for (final change in changes) {
      final payload = jsonDecode(change.payload) as Map<String, Object?>;
      switch (change.kind) {
        case ChangeKind.status:
          job.status = JobStatus.fromJson(payload['status'])!;
        case ChangeKind.check:
          for (final item in job.checklist.where((item) => item.id == payload['item_id'])) {
            item.done = payload['done']! as bool;
          }
        case ChangeKind.time:
          final entry = TimeEntry.fromJson(payload)!;
          job.timeEntries = [
            for (final other in job.timeEntries)
              if (other.id != entry.id) other,
            entry,
          ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
        case ChangeKind.deleteTime:
          job.timeEntries = [
            for (final entry in job.timeEntries)
              if (entry.id != payload['id']) entry,
          ];
      }
    }
    await into(localJobs).insertOnConflictUpdate(_row(job));
  }

  static LocalJobsCompanion _row(Job job) => LocalJobsCompanion.insert(
    id: job.id,
    json: jsonEncode(job.toJson()),
    startsAt: Value(job.startsAt),
  );

  static Job _job(LocalJob row) => Job.fromJson(jsonDecode(row.json))!;
}
