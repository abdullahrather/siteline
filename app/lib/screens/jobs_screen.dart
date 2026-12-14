import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../local/database.dart';
import '../local/sync.dart';
import '../widgets/async_view.dart';
import '../widgets/messages.dart';
import '../widgets/shell.dart';
import 'notifications_screen.dart';

/// A week of jobs, by day. The office sees everyone's; workers see their own.
class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({super.key});

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  late DateTime _monday = weekStart(ref.read(clockProvider)());

  void _moveWeeks(int weeks) =>
      setState(() => _monday = DateTime(_monday.year, _monday.month, _monday.day + 7 * weeks));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final managesWork = ref.watch(authProvider).value?.managesWork ?? false;
    // The office works online; workers from the device, which syncs in the background.
    final jobs = managesWork
        ? ref.watch(weekJobsProvider(_monday))
        : ref.watch(localWeekJobsProvider(_monday));
    // Jobs without a date belong to no week, so the office sees them above every week.
    final unscheduled = managesWork ? ref.watch(unscheduledJobsProvider).value ?? [] : <Job>[];
    final sync = managesWork ? null : ref.watch(syncProvider);
    final pending = managesWork ? const <String>[] : ref.watch(pendingJobIdsProvider).value ?? [];
    Future<void> refresh() {
      if (!managesWork) return ref.read(syncProvider.notifier).sync();
      ref.invalidate(unscheduledJobsProvider);
      return ref.refresh(weekJobsProvider(_monday).future);
    }

    if (!managesWork) {
      ref.listen(syncProvider.select((state) => state.rejected), (before, after) {
        if (after > (before ?? 0)) showMessage(context, t.changeRejected);
      });
    }
    final sunday = DateTime(_monday.year, _monday.month, _monday.day + 6);
    final thisWeek = weekStart(ref.read(clockProvider)());

    return Scaffold(
      appBar: AppBar(
        title: Text(managesWork ? t.jobs : t.myJobs),
        actions: [
          IconButton(
            tooltip: t.mapOfTheDay,
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.push('/map'),
          ),
          const NotificationsButton(),
          const AccountButton(),
        ],
      ),
      floatingActionButton: managesWork
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/jobs/new'),
              icon: const Icon(Icons.add),
              label: Text(t.newJob),
            )
          : null,
      body: Readable(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: t.previousWeek,
                    onPressed: () => _moveWeeks(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      t.weekOf(
                        DateFormat.MMMd(locale).format(_monday),
                        DateFormat.yMMMd(locale).format(sunday),
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: t.nextWeek,
                    onPressed: () => _moveWeeks(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  if (_monday != thisWeek)
                    TextButton(
                      onPressed: () => setState(() => _monday = thisWeek),
                      child: Text(t.thisWeek),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (sync != null) SyncBanner(sync: sync, pending: pending.length),
            Expanded(
              child: AsyncView(
                value: jobs,
                onRetry: () => ref.invalidate(weekJobsProvider(_monday)),
                builder: (jobs) => switch (jobs) {
                  // A worker's first sync on this device is still on its way.
                  [] when sync?.lastSynced == null && sync?.status == SyncStatus.syncing =>
                    const Center(child: CircularProgressIndicator()),
                  [] when unscheduled.isEmpty => Center(child: Text(t.noJobsThisWeek)),
                  _ => RefreshIndicator(
                    onRefresh: refresh,
                    child: _JobList(
                      jobs: jobs,
                      unscheduled: unscheduled,
                      showAssignees: managesWork,
                      pending: pending,
                    ),
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({
    required this.jobs,
    required this.unscheduled,
    required this.showAssignees,
    required this.pending,
  });

  final List<Job> jobs;
  final List<Job> unscheduled;
  final bool showAssignees;
  final List<String> pending;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final heading = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: Theme.of(context).colorScheme.primary);
    final byDay = <DateTime, List<Job>>{};
    for (final job in jobs) {
      final start = job.startsAt!.toLocal();
      byDay.putIfAbsent(DateTime(start.year, start.month, start.day), () => []).add(job);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        if (unscheduled.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(t.notScheduledYet, style: heading),
          ),
          for (final job in unscheduled) JobTile(job: job, showAssignees: showAssignees),
          if (jobs.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text(t.noJobsThisWeek)),
        ],
        for (final MapEntry(key: day, value: jobs) in byDay.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(DateFormat.MMMMEEEEd(locale).format(day), style: heading),
          ),
          for (final job in jobs)
            JobTile(job: job, showAssignees: showAssignees, waiting: pending.contains(job.id)),
        ],
      ],
    );
  }
}

class JobTile extends StatelessWidget {
  const JobTile({super.key, required this.job, required this.showAssignees, this.waiting = false});

  final Job job;
  final bool showAssignees;

  /// A change to this job is still waiting to be sent.
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final where = [job.customer.name, job.site.city].join(' · ');
    final who = job.assignees.map((person) => person.name).join(', ');

    return ListTile(
      leading: SizedBox(
        width: 56,
        child: Text(timeRange(context, job), style: Theme.of(context).textTheme.labelLarge),
      ),
      title: Text(job.title),
      subtitle: Text(showAssignees && who.isNotEmpty ? '$where\n$who' : where),
      isThreeLine: showAssignees && who.isNotEmpty,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (waiting)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(Icons.cloud_upload_outlined, size: 18, semanticLabel: t.waitingToSend),
            ),
          StatusChip(status: job.status, label: statusLabel(t, job.status)),
        ],
      ),
      selected: OpenItem.idOf(context) == job.id,
      onTap: () => context.go('/jobs/${job.id}'),
    );
  }
}

/// "08:00\n10:00" style start and end in local time.
String timeRange(BuildContext context, Job job) {
  final format = DateFormat.Hm(Localizations.localeOf(context).toString());
  return [
    job.startsAt,
    job.endsAt,
  ].nonNulls.map((time) => format.format(time.toLocal())).join('\n');
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, required this.label});

  final JobStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      JobStatus.planned => (colors.secondaryContainer, colors.onSecondaryContainer),
      JobStatus.inProgress => (colors.primaryContainer, colors.onPrimaryContainer),
      JobStatus.done => (colors.tertiaryContainer, colors.onTertiaryContainer),
      JobStatus.cancelled => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(label, style: TextStyle(color: foreground, fontSize: 12)),
      ),
    );
  }
}

/// Tells a worker when they're offline, when syncing failed, and what's still to be sent.
class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key, required this.sync, required this.pending});

  final SyncState sync;
  final int pending;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final message = [
      if (sync.status == SyncStatus.offline) t.offlineBanner,
      if (sync.status == SyncStatus.failed) t.syncFailed,
      if (pending > 0) t.pendingChanges(pending),
    ].join(' ');
    if (message.isEmpty) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(
              sync.status == SyncStatus.offline
                  ? Icons.cloud_off_outlined
                  : Icons.sync_problem_outlined,
              color: colors.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: TextStyle(color: colors.onSecondaryContainer)),
            ),
          ],
        ),
      ),
    );
  }
}
