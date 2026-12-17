import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show HapticFeedback;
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
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/messages.dart';
import '../widgets/shell.dart';
import '../widgets/skeleton.dart';
import '../widgets/status_pill.dart';
import '../widgets/sync_indicator.dart';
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
          if (!managesWork) const SyncIndicator(),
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
                    const Skeleton(),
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

class _JobList extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final byDay = <DateTime, List<Job>>{};
    for (final job in jobs) {
      final start = job.startsAt!.toLocal();
      byDay.putIfAbsent(DateTime(start.year, start.month, start.day), () => []).add(job);
    }
    // Workers move their own jobs on with a swipe; the office opens them.
    final swipe = !showAssignees;

    Widget section(Widget header, List<Widget> children) => SliverMainAxisGroup(
      slivers: [
        PinnedHeaderSliver(child: header),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          sliver: SliverList.list(children: children),
        ),
      ],
    );

    return CustomScrollView(
      // Pull to refresh works even when the list is short.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (unscheduled.isNotEmpty)
          section(_DayHeader(title: t.notScheduledYet, count: unscheduled.length), [
            for (final job in unscheduled)
              JobTile(job: job, showAssignees: showAssignees, swipe: swipe),
            if (jobs.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text(t.noJobsThisWeek)),
          ]),
        for (final MapEntry(key: day, value: jobs) in byDay.entries)
          section(_DayHeader(day: day, today: day == today, count: jobs.length), [
            for (final job in jobs)
              JobTile(
                job: job,
                showAssignees: showAssignees,
                swipe: swipe,
                waiting: pending.contains(job.id),
              ),
          ]),
        const SliverPadding(padding: EdgeInsets.only(bottom: 88)),
      ],
    );
  }
}

/// A day's heading, pinned while its jobs scroll past: weekday, date and how many jobs.
class _DayHeader extends StatelessWidget {
  const _DayHeader({this.day, this.title, this.today = false, required this.count});

  final DateTime? day;
  final String? title;
  final bool today;
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final colors = theme.colorScheme;

    return Container(
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          // With large text, the date and the today mark move to a second line.
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  day == null ? title! : DateFormat.EEEE(locale).format(day!),
                  style: theme.textTheme.titleSmall,
                ),
                if (day != null)
                  Text(
                    DateFormat.MMMMd(locale).format(day!),
                    style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                if (today)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Text(
                        t.today,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            t.jobCount(count),
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// A job as a card: time, title, customer and place, who does it, and its status.
class JobTile extends ConsumerWidget {
  const JobTile({
    super.key,
    required this.job,
    required this.showAssignees,
    this.swipe = false,
    this.waiting = false,
  });

  final Job job;
  final bool showAssignees;

  /// Swiping the card starts a planned job or finishes one in progress.
  final bool swipe;

  /// A change to this job is still waiting to be sent.
  final bool waiting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tone = statusTone(job.status);
    final edge = theme.extension<StatusColors>()!.foreground(tone);
    final where = [job.customer.name, job.site.city].join(' · ');
    final who = job.assignees.map((person) => person.name).join(', ');
    final times = timeRange(context, job).split('\n');
    final selected = OpenItem.idOf(context) == job.id;
    final figures = const [FontFeature.tabularFigures()];

    final card = Semantics(
      selected: selected,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        clipBehavior: Clip.antiAlias,
        color: selected ? colors.secondaryContainer : null,
        child: InkWell(
          onTap: () => context.go('/jobs/${job.id}'),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The status at a glance, down the card's edge.
                ColoredBox(color: edge, child: const SizedBox(width: 4)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          // Fits "08:00" at any text size.
                          width: MediaQuery.textScalerOf(context).scale(48),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (times.first.isNotEmpty)
                                Text(
                                  times.first,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontFeatures: figures,
                                  ),
                                ),
                              if (times.length > 1)
                                Text(
                                  times[1],
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontFeatures: figures,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(job.title, style: theme.textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                where,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              if (showAssignees && who.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.group_outlined,
                                      size: 16,
                                      color: colors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        who,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            StatusChip(status: job.status, label: statusLabel(t, job.status)),
                            if (waiting)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 18,
                                  color: colors.onSurfaceVariant,
                                  semanticLabel: t.waitingToSend,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final next = nextStatus(job.status);
    if (!swipe || next == null) return card;
    final label = next == JobStatus.inProgress ? t.startJob : t.finishJob;
    final nextColors = theme.extension<StatusColors>()!;
    final nextTone = statusTone(next);
    return Dismissible(
      key: ValueKey('swipe-${job.id}-${job.status.name}'),
      direction: DismissDirection.startToEnd,
      // The card stays: the swipe only moves the job on, offline too.
      confirmDismiss: (_) async {
        HapticFeedback.mediumImpact();
        await ref.read(syncProvider.notifier).changeStatus(job, next);
        return false;
      },
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: nextColors.background(nextTone),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              next == JobStatus.inProgress ? Icons.play_arrow : Icons.check,
              color: nextColors.foreground(nextTone),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(color: nextColors.foreground(nextTone)),
            ),
          ],
        ),
      ),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: label): () =>
              ref.read(syncProvider.notifier).changeStatus(job, next),
        },
        child: card,
      ),
    );
  }
}

/// What a job's status means, for its colour.
StatusTone statusTone(JobStatus status) => switch (status) {
  JobStatus.planned => StatusTone.open,
  JobStatus.inProgress => StatusTone.active,
  JobStatus.done => StatusTone.success,
  JobStatus.cancelled => StatusTone.neutral,
};

/// The status a worker moves a job on to: planned to in progress, in progress to done.
JobStatus? nextStatus(JobStatus status) => switch (status) {
  JobStatus.planned => JobStatus.inProgress,
  JobStatus.inProgress => JobStatus.done,
  _ => null,
};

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
    return StatusPill(label: label, tone: statusTone(status));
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
