import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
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

  Future<void> _save() async {
    _errors.clear(); // Earlier answers from the server no longer apply.
    if (_busy || !_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    if (_lines.isEmpty) {
      showMessage(context, t.issueNeedsLines);
      return;
    }
    final input = InvoiceInput(
      title: _title.text.trim(),
      currency: _currency.text.trim().toUpperCase(),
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

    return Form(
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
            const SizedBox(height: 24),
            DocumentLinesEditor(lines: _lines, errors: _errors),
            const SizedBox(height: 24),
            FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
          ],
        ),
      ),
    );
  }
}
