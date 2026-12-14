import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:siteline_api/api.dart' as sl;

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/save_shortcut.dart';
import '../widgets/messages.dart';
import 'document_lines.dart';

/// Edits a draft invoice: its title, currency and lines.
class InvoiceFormScreen extends ConsumerWidget {
  const InvoiceFormScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.editInvoice)),
      body: AsyncView(
        value: ref.watch(invoiceProvider(id)),
        onRetry: () => ref.invalidate(invoiceProvider(id)),
        builder: (invoice) => _InvoiceForm(invoice: invoice),
      ),
    );
  }
}

class _InvoiceForm extends ConsumerStatefulWidget {
  const _InvoiceForm({required this.invoice});

  final Invoice invoice;

  @override
  ConsumerState<_InvoiceForm> createState() => _InvoiceFormState();
}

class _InvoiceFormState extends ConsumerState<_InvoiceForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.invoice.title);
  late final _currency = TextEditingController(text: widget.invoice.currency);
  late DateTime? _serviceFrom = _day(widget.invoice.serviceFrom);
  late DateTime? _serviceUntil = _day(widget.invoice.serviceUntil);
  late sl.VatTreatment _vatTreatment = widget.invoice.vatTreatment;
  final _lines = <DocumentLine>[];
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lines.isEmpty) _lines.addAll(documentLines(context, widget.invoice.lines));
  }

  @override
  void dispose() {
    _title.dispose();
    _currency.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  static DateTime? _day(String? day) => day == null ? null : DateTime.parse(day);

  /// Asks for a day of the work, from the start of last year to the start of
  /// next year, or further to reach the day already set.
  Future<DateTime?> _pickDay(DateTime? current) {
    final today = ref.read(clockProvider)();
    final initial = current ?? today;
    final first = DateTime(today.year - 1);
    final last = DateTime(today.year + 1);
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(first) ? initial : first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    // Earlier answers from the server no longer apply.
    setState(
      () => _errors
        ..clear()
        ..addAll({
          if (_serviceUntil case final until? when !until.isAfter(_serviceFrom!))
            'service_until': t.servicePeriodInvalid,
        }),
    );
    if (_busy || !_form.currentState!.validate() || _errors.isNotEmpty) return;
    if (_lines.isEmpty) {
      showMessage(context, t.issueNeedsLines);
      return;
    }
    final input = InvoiceInput(
      title: _title.text.trim(),
      currency: _currency.text.trim().toUpperCase(),
      serviceFrom: _serviceFrom,
      serviceUntil: _serviceUntil,
      vatTreatment: _vatTreatment,
      lines: [for (final line in _lines) line.toInput()],
    );
    setState(() => _busy = true);
    try {
      await Api.call(() => ref.read(apiProvider).invoices.invoicesUpdate(widget.invoice.id, input));
      ref.invalidate(invoiceProvider(widget.invoice.id));
      ref.invalidate(invoiceListProvider);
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
    final day = DateFormat.yMd(Localizations.localeOf(context).toString());
    final error = TextStyle(color: Theme.of(context).colorScheme.error);

    return SaveShortcut(
      onSave: _busy ? null : _save,
      child: Form(
        key: _form,
        child: Readable(
          maxWidth: 760,
          child: ListView(
            padding: const EdgeInsets.all(16),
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
              TextFormField(
                controller: _currency,
                decoration: InputDecoration(labelText: t.currency),
                validator: serverChecked(
                  _errors,
                  'currency',
                  (value) => RegExp(r'^[A-Za-z]{3}$').hasMatch((value ?? '').trim())
                      ? null
                      : t.currencyInvalid,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(_serviceFrom == null ? t.noServiceDate : day.format(_serviceFrom!)),
                subtitle: _errors['service_from'] == null
                    ? Text(t.serviceDate)
                    : Text(_errors['service_from']!, style: error),
                onTap: () async {
                  final picked = await _pickDay(_serviceFrom);
                  if (picked == null) return;
                  setState(() {
                    _serviceFrom = picked;
                    // A period still has to end after it starts.
                    if (_serviceUntil case final until? when !until.isAfter(picked)) {
                      _serviceUntil = null;
                    }
                  });
                },
              ),
              if (_serviceFrom != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.date_range_outlined),
                  title: Text(_serviceUntil == null ? t.sameDay : day.format(_serviceUntil!)),
                  subtitle: _errors['service_until'] == null
                      ? Text(t.serviceUntil)
                      : Text(_errors['service_until']!, style: error),
                  trailing: _serviceUntil == null
                      ? null
                      : IconButton(
                          tooltip: t.sameDay,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _serviceUntil = null),
                        ),
                  onTap: () async {
                    final picked = await _pickDay(_serviceUntil ?? _serviceFrom);
                    if (picked != null) setState(() => _serviceUntil = picked);
                  },
                ),
              const SizedBox(height: 8),
              DropdownButtonFormField<sl.VatTreatment>(
                initialValue: _vatTreatment,
                isExpanded: true,
                decoration: InputDecoration(labelText: t.vatTreatment),
                items: [
                  for (final (value, label) in [
                    (sl.VatTreatment.standard, t.vatStandard),
                    (sl.VatTreatment.reverseCharge, t.vatReverseCharge),
                    (sl.VatTreatment.smallBusiness, t.vatSmallBusiness),
                  ])
                    DropdownMenuItem(
                      value: value,
                      child: Text(label, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() {
                  _vatTreatment = value!;
                  // Without VAT, every line's rate is 0.
                  if (value != sl.VatTreatment.standard) {
                    for (final line in _lines) {
                      line.vat.text = '0';
                    }
                  }
                }),
              ),
              const SizedBox(height: 24),
              DocumentLinesEditor(
                lines: _lines,
                errors: _errors,
                vatLocked: _vatTreatment != sl.VatTreatment.standard,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}
