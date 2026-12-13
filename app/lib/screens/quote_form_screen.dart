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
import 'document_lines.dart';
import 'job_form_screen.dart';

/// Starts a quote, or edits a draft: who it's for, where, its title, currency, how long it's
/// valid and its lines.
class QuoteFormScreen extends ConsumerWidget {
  const QuoteFormScreen({super.key, this.id});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final id = this.id;
    return Scaffold(
      appBar: AppBar(title: Text(id == null ? t.newQuote : t.editQuote)),
      // A new quote starts with the company's currency and VAT rate.
      body: id == null
          ? AsyncView(
              value: ref.watch(companyProvider),
              onRetry: () => ref.invalidate(companyProvider),
              builder: (company) => _QuoteForm(company: company),
            )
          : AsyncView(
              value: ref.watch(quoteProvider(id)),
              onRetry: () => ref.invalidate(quoteProvider(id)),
              builder: (quote) => _QuoteForm(quote: quote),
            ),
    );
  }
}

class _QuoteForm extends ConsumerStatefulWidget {
  const _QuoteForm({this.quote, this.company});

  final Quote? quote;
  final CompanyDetails? company;

  @override
  ConsumerState<_QuoteForm> createState() => _QuoteFormState();
}

class _QuoteFormState extends ConsumerState<_QuoteForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.quote?.title);
  late final _currency = TextEditingController(
    text: widget.quote?.currency ?? widget.company?.currency,
  );
  late ({String id, String name})? _customer = switch (widget.quote?.customer) {
    final customer? => (id: customer.id, name: customer.name),
    null => null,
  };
  late String? _siteId = widget.quote?.site.id;
  late DateTime? _validUntil = switch (widget.quote?.validUntil) {
    final day? => DateTime.parse(day),
    null => null,
  };
  final _lines = <DocumentLine>[];
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lines.isNotEmpty) return;
    if (widget.quote case final quote?) {
      _lines.addAll(documentLines(context, quote.lines));
    } else {
      final rate = NumberFormat('0.##', Localizations.localeOf(context).toString());
      final vat = widget.company!.vatRate;
      _lines.add(DocumentLine(quantity: '1', vat: vat == null ? null : rate.format(vat)));
    }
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

  Future<void> _chooseValidUntil() async {
    final today = ref.read(clockProvider)();
    final day = await showDatePicker(
      context: context,
      initialDate: _validUntil ?? DateTime(today.year, today.month, today.day + 30),
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 5),
    );
    if (day != null) setState(() => _validUntil = day);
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
        }),
    );
    if (!_form.currentState!.validate() || _errors.isNotEmpty || _busy) return;
    if (_lines.isEmpty) {
      showMessage(context, t.issueNeedsLines);
      return;
    }
    final input = QuoteInput(
      customerId: _customer!.id,
      siteId: _siteId!,
      validUntil: _validUntil,
      title: _title.text.trim(),
      currency: _currency.text.trim().toUpperCase(),
      lines: [for (final line in _lines) line.toInput()],
    );
    final quotes = ref.read(apiProvider).quotes;
    final quote = widget.quote;
    setState(() => _busy = true);
    try {
      final saved = await Api.call(
        () => quote == null ? quotes.quotesStore(input) : quotes.quotesUpdate(quote.id, input),
      );
      ref.invalidate(quoteProvider(saved.data.id));
      ref.invalidate(quoteListProvider);
      if (!mounted) return;
      if (quote == null) {
        context.pushReplacement('/quotes/${saved.data.id}');
      } else {
        context.pop();
      }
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
                title: Text(
                  _validUntil == null
                      ? t.noValidUntil
                      : DateFormat.yMd(Localizations.localeOf(context).toString())
                            .format(_validUntil!),
                ),
                subtitle: _errors['valid_until'] == null
                    ? Text(t.validUntilLabel)
                    : Text(_errors['valid_until']!, style: error),
                trailing: _validUntil == null
                    ? null
                    : IconButton(
                        tooltip: t.noValidUntil,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _validUntil = null),
                      ),
                onTap: _chooseValidUntil,
              ),
              const SizedBox(height: 16),
              DocumentLinesEditor(lines: _lines, errors: _errors),
              const SizedBox(height: 24),
              FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}
