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
import 'job_materials.dart';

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

/// The fields of one line.
class _Line {
  _Line({String? description, String? quantity, this.unit = Unit.piece, String? price, String? vat})
    : description = TextEditingController(text: description),
      quantity = TextEditingController(text: quantity),
      price = TextEditingController(text: price),
      vat = TextEditingController(text: vat);

  final TextEditingController description;
  final TextEditingController quantity;
  final TextEditingController price;
  final TextEditingController vat;
  Unit unit;

  /// Tells lines apart while they're added and removed.
  final key = UniqueKey();

  void dispose() {
    for (final controller in [description, quantity, price, vat]) {
      controller.dispose();
    }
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
  final _lines = <_Line>[];
  final _errors = <String, String>{}; // Updated in place: the validators read it.
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lines.isNotEmpty) return;
    // Numbers as people write them in the app's language, without thousands separators.
    final locale = Localizations.localeOf(context).toString();
    final quantity = NumberFormat('0.###', locale);
    final price = NumberFormat('0.00', locale);
    final rate = NumberFormat('0.##', locale);
    for (final line in widget.invoice.lines) {
      _lines.add(
        _Line(
          description: line.description,
          quantity: quantity.format(line.quantity),
          unit: line.unit,
          price: price.format(line.unitPrice),
          vat: rate.format(line.vatRate),
        ),
      );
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

  /// A new line takes the VAT rate of the line before it.
  void _addLine() => setState(
    () => _lines.add(_Line(quantity: '1', vat: _lines.isEmpty ? null : _lines.last.vat.text)),
  );

  void _removeLine(_Line line) {
    setState(() => _lines.remove(line));
    line.dispose();
  }

  /// Checks a number with at most [decimals] decimals between [min] and [max].
  FormFieldValidator<String> _number(String error, {required int decimals, num? min, num? max}) =>
      (value) {
        final number = parseNumber(value ?? '');
        final fraction = (value ?? '').trim().split(RegExp('[.,]')).skip(1);
        if (number == null ||
            (min != null && number < min) ||
            (max != null && number > max) ||
            (fraction.isNotEmpty && fraction.first.length > decimals)) {
          return error;
        }
        return null;
      };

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
      lines: [
        for (final line in _lines)
          InvoiceLineInput(
            description: line.description.text.trim(),
            quantity: parseNumber(line.quantity.text)!,
            unit: line.unit,
            unitPrice: parseNumber(line.price.text)!,
            vatRate: parseNumber(line.vat.text)!,
          ),
      ],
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
    const decimal = TextInputType.numberWithOptions(decimal: true, signed: true);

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
            Text(t.invoiceLines, style: Theme.of(context).textTheme.titleSmall),
            for (final (index, line) in _lines.indexed)
              Card.outlined(
                key: line.key,
                margin: const EdgeInsets.only(top: 12),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: line.description,
                              decoration: InputDecoration(labelText: t.description),
                              validator: serverChecked(
                                _errors,
                                'lines.$index.description',
                                (value) => (value ?? '').trim().isEmpty
                                    ? t.materialDescriptionRequired
                                    : null,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: t.removeLine,
                            icon: const Icon(Icons.close),
                            onPressed: () => _removeLine(line),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: 110,
                              child: TextFormField(
                                controller: line.quantity,
                                decoration: InputDecoration(labelText: t.quantity),
                                keyboardType: decimal,
                                validator: serverChecked(
                                  _errors,
                                  'lines.$index.quantity',
                                  _number(t.quantityInvalid, decimals: 3, min: 0.001),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: DropdownButtonFormField<Unit>(
                                initialValue: line.unit,
                                decoration: InputDecoration(labelText: t.unit),
                                items: [
                                  for (final unit in Unit.values)
                                    DropdownMenuItem(value: unit, child: Text(unitLabel(t, unit))),
                                ],
                                onChanged: (unit) => line.unit = unit!,
                              ),
                            ),
                            SizedBox(
                              width: 150,
                              child: TextFormField(
                                controller: line.price,
                                decoration: InputDecoration(labelText: t.unitPrice),
                                keyboardType: decimal,
                                validator: serverChecked(
                                  _errors,
                                  'lines.$index.unit_price',
                                  _number(t.priceInvalid, decimals: 2),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: TextFormField(
                                controller: line.vat,
                                decoration: InputDecoration(labelText: t.vatPercent),
                                keyboardType: decimal,
                                validator: serverChecked(
                                  _errors,
                                  'lines.$index.vat_rate',
                                  _number(t.vatInvalid, decimals: 2, min: 0, max: 100),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _addLine,
                icon: const Icon(Icons.add),
                label: Text(t.addLine),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _busy ? null : _save, child: Text(t.save)),
          ],
        ),
      ),
    );
  }
}
