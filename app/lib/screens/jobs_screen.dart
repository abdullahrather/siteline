import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/messages.dart';
import '../widgets/shell.dart';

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
    final jobs = ref.watch(weekJobsProvider(_monday));
    final sunday = DateTime(_monday.year, _monday.month, _monday.day + 6);
    final thisWeek = weekStart(ref.read(clockProvider)());

    return Scaffold(
      appBar: AppBar(
        title: Text(managesWork ? t.jobs : t.myJobs),
        actions: const [AccountButton()],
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
            Expanded(
              child: AsyncView(
                value: jobs,
                onRetry: () => ref.invalidate(weekJobsProvider(_monday)),
                builder: (jobs) => jobs.isEmpty
                    ? Center(child: Text(t.noJobsThisWeek))
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(weekJobsProvider(_monday).future),
                        child: _JobList(jobs: jobs, showAssignees: managesWork),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({required this.jobs, required this.showAssignees});

  final List<Job> jobs;
  final bool showAssignees;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final byDay = <DateTime, List<Job>>{};
    for (final job in jobs) {
      final start = job.startsAt!.toLocal();
      byDay.putIfAbsent(DateTime(start.year, start.month, start.day), () => []).add(job);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final MapEntry(key: day, value: jobs) in byDay.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              DateFormat.MMMMEEEEd(locale).format(day),
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          for (final job in jobs) JobTile(job: job, showAssignees: showAssignees),
        ],
      ],
    );
  }
}

class JobTile extends StatelessWidget {
  const JobTile({super.key, required this.job, required this.showAssignees});

  final Job job;
  final bool showAssignees;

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
      trailing: StatusChip(status: job.status, label: statusLabel(t, job.status)),
      onTap: () => context.push('/jobs/${job.id}'),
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
