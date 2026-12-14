import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../l10n/app_localizations.dart';
import '../widgets/messages.dart';
import 'job_materials.dart';

/// The fields of one line of a quote or invoice.
class DocumentLine {
  DocumentLine({
    String? description,
    String? quantity,
    this.unit = Unit.piece,
    String? price,
    String? vat,
  }) : description = TextEditingController(text: description),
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

  /// The line as the server takes it; call after the form has validated.
  InvoiceLineInput toInput() => InvoiceLineInput(
    description: description.text.trim(),
    quantity: parseNumber(quantity.text)!,
    unit: unit,
    unitPrice: parseNumber(price.text)!,
    vatRate: parseNumber(vat.text)!,
  );

  void dispose() {
    for (final controller in [description, quantity, price, vat]) {
      controller.dispose();
    }
  }
}

/// Saved [lines] as fields, with numbers as people write them in the app's language, without
/// thousands separators.
List<DocumentLine> documentLines(BuildContext context, List<InvoiceLine> lines) {
  final locale = Localizations.localeOf(context).toString();
  final quantity = NumberFormat('0.###', locale);
  final price = NumberFormat('0.00', locale);
  final rate = NumberFormat('0.##', locale);
  return [
    for (final line in lines)
      DocumentLine(
        description: line.description,
        quantity: quantity.format(line.quantity),
        unit: line.unit,
        price: price.format(line.unitPrice),
        vat: rate.format(line.vatRate),
      ),
  ];
}

/// Edits [lines] in place: add, change and remove them. The form that owns the lines disposes
/// them; [errors] holds the server's answers by field, such as "lines.0.quantity".
class DocumentLinesEditor extends StatefulWidget {
  const DocumentLinesEditor({
    super.key,
    required this.lines,
    required this.errors,
    this.vatLocked = false,
  });

  final List<DocumentLine> lines;
  final Map<String, String> errors;

  /// The invoice has no VAT (reverse charge or small business), so every rate stays 0.
  final bool vatLocked;

  @override
  State<DocumentLinesEditor> createState() => _DocumentLinesEditorState();
}

class _DocumentLinesEditorState extends State<DocumentLinesEditor> {
  List<DocumentLine> get _lines => widget.lines;

  /// A new line takes the VAT rate of the line before it.
  void _addLine() => setState(
    () =>
        _lines.add(DocumentLine(quantity: '1', vat: _lines.isEmpty ? null : _lines.last.vat.text)),
  );

  void _removeLine(DocumentLine line) {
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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final errors = widget.errors;
    const decimal = TextInputType.numberWithOptions(decimal: true, signed: true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                            errors,
                            'lines.$index.description',
                            (value) =>
                                (value ?? '').trim().isEmpty ? t.materialDescriptionRequired : null,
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
                              errors,
                              'lines.$index.quantity',
                              _number(t.quantityInvalid, decimals: 3, min: 0.001),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: DropdownButtonFormField<Unit>(
                            initialValue: line.unit,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: t.unit),
                            items: [
                              for (final unit in Unit.values)
                                DropdownMenuItem(
                                  value: unit,
                                  child: Text(unitLabel(t, unit), overflow: TextOverflow.ellipsis),
                                ),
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
                              errors,
                              'lines.$index.unit_price',
                              _number(t.priceInvalid, decimals: 2),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 90,
                          child: TextFormField(
                            controller: line.vat,
                            enabled: !widget.vatLocked,
                            decoration: InputDecoration(labelText: t.vatPercent),
                            keyboardType: decimal,
                            validator: serverChecked(
                              errors,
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
      ],
    );
  }
}
