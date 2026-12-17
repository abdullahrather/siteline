import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../local/database.dart';
import '../local/sync.dart';
import '../widgets/async_view.dart';
import '../widgets/messages.dart';
import '../widgets/sync_indicator.dart';
import 'job_materials.dart';
import 'job_media.dart';
import 'job_work_notes.dart';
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
    ref.invalidate(unscheduledJobsProvider);
    if (context.mounted) context.pop();
  }

  /// Fetches the job report, a PDF in the app's language, and hands it to the platform.
  Future<void> _report(BuildContext context, WidgetRef ref, Job job) async {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    try {
      final pdf = await Api.bytes(
        () => ref.read(apiProvider).report.jobReportWithHttpInfo(job.id, locale: locale),
      );
      await ref.read(sharePdfProvider)(pdf, '${t.jobReport} ${job.title}.pdf');
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
    }
  }

  /// Opens the job's final invoice, starting a draft from its time and materials the first
  /// time; or, with [partial], starts a new down payment invoice.
  Future<void> _invoice(BuildContext context, WidgetRef ref, {bool partial = false}) async {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    try {
      final invoice = await Api.call(
        () => ref
            .read(apiProvider)
            .jobInvoice
            .jobInvoice(
              id,
              jobInvoiceRequest: sl.JobInvoiceRequest(
                locale: sl.JobInvoiceRequestLocaleEnum.fromJson(locale),
                partial: partial,
              ),
            ),
      );
      ref.invalidate(invoiceListProvider);
      if (context.mounted) await context.push('/invoices/${invoice.data.id}');
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
    }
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
          if (!managesWork) const SyncIndicator(),
          if (job.value != null)
            IconButton(
              tooltip: t.jobReport,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _report(context, ref, job.value!),
            ),
          if (managesWork && job.value != null) ...[
            MenuAnchor(
              builder: (context, controller, _) => IconButton(
                tooltip: t.invoice,
                icon: const Icon(Icons.receipt_long_outlined),
                onPressed: () => controller.isOpen ? controller.close() : controller.open(),
              ),
              menuChildren: [
                MenuItemButton(
                  onPressed: () => _invoice(context, ref),
                  child: Text(t.finalInvoice),
                ),
                MenuItemButton(
                  onPressed: () => _invoice(context, ref, partial: true),
                  child: Text(t.downPaymentInvoice),
                ),
              ],
            ),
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
          child: _Details(job: job, worker: !managesWork, waiting: waiting),
        ),
      ),
      bottomNavigationBar: switch (job.value) {
        final job? when !managesWork => _StatusAction(job: job),
        _ => null,
      },
    );
  }
}

/// The job's details. Workers also tick off the checklist and record their time here.
class _Details extends ConsumerWidget {
  const _Details({required this.job, required this.worker, this.waiting = false});

  final Job job;
  final bool worker;
  final bool waiting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        const SizedBox(height: 16),
        // When, for whom, where and who: the facts a worker checks before setting off.
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(leading: const Icon(Icons.schedule), title: Text(when)),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(job.customer.name),
                  onTap: worker ? null : () => context.push('/customers/${job.customer.id}'),
                ),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(site.name ?? site.street),
                  subtitle: Text(
                    [
                      if (site.name != null) site.street,
                      '${site.postalCode} ${site.city}',
                    ].join('\n'),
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
              ],
            ),
          ),
        ),
        if (job.description case final description? when description.isNotEmpty)
          Padding(padding: const EdgeInsets.all(16), child: Text(description)),
        _Section(
          child: JobWorkNotes(job: job, worker: worker),
        ),
        if (job.checklist.isNotEmpty)
          _Section(
            child: Column(
              children: [
                SectionHeading(
                  title: t.checklist,
                  trailing: t.checklistProgress(
                    job.checklist.where((item) => item.done).length,
                    job.checklist.length,
                  ),
                ),
                for (final item in job.checklist)
                  CheckboxListTile(
                    value: item.done,
                    title: Text(item.label),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: worker
                        ? (done) {
                            HapticFeedback.selectionClick();
                            ref.read(syncProvider.notifier).check(job, item, done!);
                          }
                        : null,
                  ),
              ],
            ),
          ),
        _Section(
          child: _TimeEntries(job: job, worker: worker),
        ),
        _Section(
          child: JobMaterials(job: job, worker: worker),
        ),
        _Section(
          child: JobPhotos(job: job, worker: worker),
        ),
        _Section(
          child: JobSignature(job: job, worker: worker),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// One part of the job (notes, checklist, time, materials, photos, signature) as a card.
class _Section extends StatelessWidget {
  const _Section({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 12),
    child: Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
  );
}

/// A running timer as a large clock, counting up every second.
class _LiveClock extends ConsumerStatefulWidget {
  const _LiveClock({required this.since});

  final DateTime since;

  @override
  ConsumerState<_LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends ConsumerState<_LiveClock> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    var elapsed = ref.read(clockProvider)().difference(widget.since);
    if (elapsed.isNegative) elapsed = Duration.zero;
    String two(int value) => '$value'.padLeft(2, '0');
    final clock =
        '${two(elapsed.inHours)}:${two(elapsed.inMinutes % 60)}:${two(elapsed.inSeconds % 60)}';

    return Semantics(
      label: t.timerRunning,
      value: duration(t, elapsed),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Column(
          children: [
            Text(
              clock,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              t.timerRunning,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Everyone's time on the job and the total. Workers start and stop their own timer here.
class _TimeEntries extends ConsumerWidget {
  const _TimeEntries({required this.job, required this.worker});

  final Job job;
  final bool worker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat.MMMEd(locale);
    final time = DateFormat.Hm(locale);
    final me = ref.watch(authProvider).value?.user.id;
    final sync = ref.read(syncProvider.notifier);
    final finished = job.timeEntries.where((entry) => entry.endedAt != null);
    final total = finished.fold(
      Duration.zero,
      (sum, entry) => sum + entry.endedAt!.difference(entry.startedAt),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(title: t.timeWorked, trailing: duration(t, total)),
        if (job.timeEntries.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(t.noTimeYet)),
        for (final entry in job.timeEntries)
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: Text(entry.user.name),
            subtitle: Text(
              '${day.format(entry.startedAt.toLocal())}, '
              '${time.format(entry.startedAt.toLocal())} – '
              '${entry.endedAt == null ? t.timerRunning : time.format(entry.endedAt!.toLocal())}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (entry.endedAt case final end?)
                  Text(duration(t, end.difference(entry.startedAt))),
                if (worker && entry.user.id == me && entry.endedAt != null)
                  IconButton(
                    tooltip: t.deleteTimeEntry,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final name =
                          '${day.format(entry.startedAt.toLocal())}, '
                          '${time.format(entry.startedAt.toLocal())}';
                      if (await confirmDelete(context, title: t.deleteTimeEntry, name: name)) {
                        await sync.deleteTimeEntry(job, entry);
                      }
                    },
                  ),
              ],
            ),
          ),
        if (worker && me != null)
          if (runningEntry(job, me) case final running?) _LiveClock(since: running.startedAt),
        if (worker && me != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: runningEntry(job, me) == null
                ? OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      sync.startOrStopTimer(job);
                    },
                    icon: const Icon(Icons.timer_outlined),
                    label: Text(t.startTimer),
                  )
                : FilledButton.tonalIcon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      sync.startOrStopTimer(job);
                    },
                    icon: const Icon(Icons.stop),
                    label: Text(t.stopTimer),
                  ),
          ),
      ],
    );
  }
}

/// "1 h 05 min", rounded down to the minute.
String duration(AppLocalizations t, Duration duration) =>
    t.hoursMinutes(duration.inHours, '${duration.inMinutes % 60}'.padLeft(2, '0'));

/// The next step for a worker: start a planned job, finish one in progress. Works offline.
class _StatusAction extends ConsumerWidget {
  const _StatusAction({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final next = nextStatus(job.status);
    if (next == null) return const SizedBox.shrink();
    final (label, icon) = next == JobStatus.inProgress
        ? (t.startJob, Icons.play_arrow)
        : (t.finishJob, Icons.check);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            ref.read(syncProvider.notifier).changeStatus(job, next);
          },
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }
}
