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
import 'jobs_screen.dart';

/// One job: when, where, for whom and who does it.
class JobScreen extends ConsumerWidget {
  const JobScreen({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref, Job job) async {
    final t = AppLocalizations.of(context);
    if (!await confirmDelete(context, title: t.deleteJob, name: job.title)) return;
    try {
      await Api.send(() => ref.read(apiProvider).jobs.jobsDestroy(job.id));
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
      return;
    }
    ref.invalidate(weekJobsProvider);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final managesWork = ref.watch(authProvider).value?.managesWork ?? false;
    // Workers see the copy on their device, so a job opens and changes without a connection.
    final job = managesWork
        ? ref.watch(jobProvider(id))
        : switch (ref.watch(localJobProvider(id))) {
            AsyncData(value: null) => const AsyncError<Job>(
              ApiException(ApiFailure.notFound),
              StackTrace.empty,
            ),
            AsyncData(:final value?) => AsyncData(value),
            AsyncError(:final error, :final stackTrace) => AsyncError<Job>(error, stackTrace),
            _ => const AsyncLoading<Job>(),
          };
    final waiting = !managesWork && (ref.watch(pendingJobIdsProvider).value ?? []).contains(id);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (managesWork && job.value != null) ...[
            IconButton(
              tooltip: t.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/jobs/$id/edit'),
            ),
            IconButton(
              tooltip: t.deleteJob,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, job.value!),
            ),
          ],
        ],
      ),
      body: AsyncView(
        value: job,
        onRetry: () => ref.invalidate(managesWork ? jobProvider(id) : localJobProvider(id)),
        builder: (job) => Readable(
          child: _Details(job: job, linkCustomer: managesWork, waiting: waiting),
        ),
      ),
      bottomNavigationBar: switch (job.value) {
        final job? when !managesWork => _StatusAction(job: job),
        _ => null,
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.job, required this.linkCustomer, this.waiting = false});

  final Job job;
  final bool linkCustomer;
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final site = job.site;
    final when = job.startsAt == null
        ? t.notScheduled
        : '${DateFormat.yMMMMEEEEd(locale).format(job.startsAt!.toLocal())}\n'
              '${timeRange(context, job).replaceAll('\n', ' – ')}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(job.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            StatusChip(status: job.status, label: statusLabel(t, job.status)),
            if (waiting) ...[
              const SizedBox(width: 12),
              const Icon(Icons.cloud_upload_outlined, size: 18),
              const SizedBox(width: 4),
              Text(t.waitingToSend, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
        const SizedBox(height: 8),
        ListTile(leading: const Icon(Icons.schedule), title: Text(when)),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(job.customer.name),
          onTap: linkCustomer ? () => context.push('/customers/${job.customer.id}') : null,
        ),
        ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(site.name ?? site.street),
          subtitle: Text(
            [if (site.name != null) site.street, '${site.postalCode} ${site.city}'].join('\n'),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.group_outlined),
          title: Text(t.assignees),
          subtitle: Text(
            job.assignees.isEmpty
                ? t.nobodyAssigned
                : job.assignees.map((person) => person.name).join(', '),
          ),
        ),
        if (job.description case final description? when description.isNotEmpty)
          Padding(padding: const EdgeInsets.all(16), child: Text(description)),
      ],
    );
  }
}

/// The next step for a worker: start a planned job, finish one in progress. Works offline.
class _StatusAction extends ConsumerWidget {
  const _StatusAction({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final (next, label, icon) = switch (job.status) {
      JobStatus.planned => (JobStatus.inProgress, t.startJob, Icons.play_arrow),
      JobStatus.inProgress => (JobStatus.done, t.finishJob, Icons.check),
      _ => (null, '', null),
    };
    if (next == null) return const SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: () => ref.read(syncProvider.notifier).changeStatus(job, next),
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }
}
