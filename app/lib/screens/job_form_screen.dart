import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/messages.dart';
import 'customers_screen.dart';

/// Creates a job, or edits the job with [id].
class JobFormScreen extends ConsumerWidget {
  const JobFormScreen({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final team = ref.watch(teamProvider);
    final job = id == null ? const AsyncData<Job?>(null) : ref.watch(jobProvider(id!));

    return Scaffold(
      appBar: AppBar(title: Text(id == null ? t.newJob : t.editJob)),
      body: AsyncView<(Job?, List<Member>)>(
        value: switch ((job, team)) {
          (AsyncError(:final error, :final stackTrace), _) ||
          (
            _,
            AsyncError(:final error, :final stackTrace),
          ) => AsyncError<(Job?, List<Member>)>(error, stackTrace),
          (AsyncData(value: final job), AsyncData(value: final team)) => AsyncData((job, team)),
          _ => const AsyncLoading(),
        },
        onRetry: () {
          ref.invalidate(teamProvider);
          if (id != null) ref.invalidate(jobProvider(id!));
        },
        builder: (data) => _JobForm(job: data.$1, team: data.$2),
      ),
    );
  }
}

class _JobForm extends ConsumerStatefulWidget {
  const _JobForm({required this.job, required this.team});

  final Job? job;
  final List<Member> team;

  @override
  ConsumerState<_JobForm> createState() => _JobFormState();
}

class _JobFormState extends ConsumerState<_JobForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.job?.title);
  late final _description = TextEditingController(text: widget.job?.description);
  late ({String id, String name})? _customer = switch (widget.job?.customer) {
    final customer? => (id: customer.id, name: customer.name),
    null => null,
  };
  late String? _siteId = widget.job?.site.id;
  late JobStatus _status = widget.job?.status ?? JobStatus.planned;
  late DateTime _start;
  late DateTime _end;
  late final Set<int> _assignees = {...?widget.job?.assignees.map((person) => person.id)};
  // Items keep their ID, so ticks made on site stay with them.
  late final List<({String? id, TextEditingController label})> _checklist = [
    for (final item in widget.job?.checklist ?? <ChecklistItem>[])
      (id: item.id, label: TextEditingController(text: item.label)),
  ];
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _start = widget.job?.startsAt?.toLocal() ?? DateTime(now.year, now.month, now.day + 1, 8);
    _end = widget.job?.endsAt?.toLocal() ?? _start.add(const Duration(hours: 2));
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    for (final item in _checklist) {
      item.label.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseCustomer() async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (_) => const CustomerPicker(),
    );
    if (customer == null || customer.id == _customer?.id) return;
    setState(() {
      _customer = (id: customer.id, name: customer.name);
      _siteId = null;
      _errors.remove('customer_id');
    });
  }

  Future<DateTime?> _pick(DateTime current) async {
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(current.year - 1),
      lastDate: DateTime(current.year + 5),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    // Earlier answers from the server no longer apply.
    setState(
      () => _errors
        ..clear()
        ..addAll({
          if (_customer == null) 'customer_id': t.customerRequired,
          if (_customer != null && _siteId == null) 'site_id': t.siteRequired,
          if (_end.isBefore(_start)) 'ends_at': t.endsBeforeStart,
        }),
    );
    if (!_form.currentState!.validate() || _errors.isNotEmpty || _busy) return;

    final input = JobInput(
      customerId: _customer!.id,
      siteId: _siteId!,
      title: _title.text.trim(),
      description: _description.text.trim().isEmpty ? null : _description.text.trim(),
      status: _status,
      startsAt: _start,
      endsAt: _end,
      assigneeIds: _assignees,
      checklist: [
        for (final item in _checklist)
          if (item.label.text.trim().isNotEmpty)
            ChecklistItemInput(id: item.id, label: item.label.text.trim()),
      ],
    );
    final jobs = ref.read(apiProvider).jobs;
    setState(() => _busy = true);
    try {
      final saved = await Api.call(
        () => widget.job == null ? jobs.jobsStore(input) : jobs.jobsUpdate(widget.job!.id, input),
      );
      ref.invalidate(weekJobsProvider);
      ref.invalidate(unscheduledJobsProvider);
      ref.invalidate(jobProvider(saved.data.id));
      if (mounted) context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(
        () => _errors
          ..clear()
          ..addAll(error.fieldErrors),
      );
      _form.currentState!.validate();
      showMessage(context, failureMessage(t, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final format = DateFormat.yMMMEd(locale).add_Hm();
    final error = TextStyle(color: Theme.of(context).colorScheme.error);

    return SaveShortcut(
      onSave: _busy ? null : _save,
      child: Form(
        key: _form,
        child: Readable(
          maxWidth: 640,
          // Not a ListView: fields scrolled far out of view would be dropped, with their errors.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  decoration: InputDecoration(labelText: t.title),
                  validator: serverChecked(
                    _errors,
                    'title',
                    (value) => (value ?? '').trim().isEmpty ? t.titleRequired : null,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: Text(_customer?.name ?? t.chooseCustomer),
                  subtitle: _errors['customer_id'] == null
                      ? Text(t.customer)
                      : Text(_errors['customer_id']!, style: error),
                  trailing: const Icon(Icons.search),
                  onTap: _chooseCustomer,
                ),
                if (_customer case final customer?)
                  SitePicker(
                    customerId: customer.id,
                    siteId: _siteId,
                    error: _errors['site_id'],
                    onChanged: (id) => setState(() => _siteId = id),
                  ),
                const SizedBox(height: 16),
                DropdownButtonFormField<JobStatus>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: t.status),
                  items: [
                    for (final status in JobStatus.values)
                      DropdownMenuItem(
                        value: status,
                        child: Text(statusLabel(t, status), overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (status) => setState(() => _status = status!),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.play_arrow_outlined),
                  title: Text(format.format(_start)),
                  subtitle: Text(t.starts),
                  onTap: () async {
                    final picked = await _pick(_start);
                    if (picked == null) return;
                    setState(() {
                      _end = picked.add(_end.difference(_start));
                      _start = picked;
                    });
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.stop_outlined),
                  title: Text(format.format(_end)),
                  subtitle: _errors['ends_at'] == null
                      ? Text(t.ends)
                      : Text(_errors['ends_at']!, style: error),
                  onTap: () async {
                    final picked = await _pick(_end);
                    if (picked != null) setState(() => _end = picked);
                  },
                ),
                const SizedBox(height: 8),
                Text(t.assignees, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final member in widget.team)
                      FilterChip(
                        label: Text(member.name),
                        selected: _assignees.contains(member.id),
                        onSelected: (on) => setState(
                          () => on ? _assignees.add(member.id) : _assignees.remove(member.id),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(t.checklist, style: Theme.of(context).textTheme.titleSmall),
                for (final (index, item) in _checklist.indexed)
                  Padding(
                    key: ObjectKey(item),
                    // Room for each field's floating label.
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: item.label,
                            maxLength: 255,
                            decoration: InputDecoration(
                              labelText: '${t.checklistItem} ${index + 1}',
                              counterText: '',
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: t.removeChecklistItem,
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() => _checklist.remove(item));
                            // The field still uses it until the next frame is built.
                            WidgetsBinding.instance.addPostFrameCallback(
                              (_) => item.label.dispose(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _checklist.add((id: null, label: TextEditingController()))),
                    icon: const Icon(Icons.add),
                    label: Text(t.addChecklistItem),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  decoration: InputDecoration(labelText: t.description, alignLabelWithHint: true),
                  minLines: 3,
                  maxLines: 8,
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The sites of one customer, to choose where the work is.
class SitePicker extends ConsumerWidget {
  const SitePicker({
    super.key,
    required this.customerId,
    required this.siteId,
    required this.error,
    required this.onChanged,
  });

  final String customerId;
  final String? siteId;
  final String? error;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: AsyncView(
        value: ref.watch(customerProvider(customerId)),
        onRetry: () => ref.invalidate(customerProvider(customerId)),
        builder: (customer) => customer.sites.isEmpty
            ? Text(
                t.noSitesForCustomer,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              )
            : DropdownButtonFormField<String>(
                key: ValueKey(customerId),
                initialValue: siteId,
                // Long addresses end in "…" on phones instead of running off the screen.
                isExpanded: true,
                decoration: InputDecoration(labelText: t.site, errorText: error),
                items: [
                  for (final site in customer.sites)
                    DropdownMenuItem(
                      value: site.id,
                      child: Text(siteLabel(site), overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: onChanged,
              ),
      ),
    );
  }
}

/// "Shop, Lindenstraße 12, Berlin" or without the name when there is none.
String siteLabel(Site site) => [site.name, site.street, site.city].nonNulls.join(', ');
