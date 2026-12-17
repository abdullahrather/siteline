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
import '../widgets/messages.dart';
import 'invoices_screen.dart';
import 'job_materials.dart';
import 'job_media.dart';

/// One invoice: who it's to, its lines and totals. A draft is edited and issued here; an issued
/// one is marked paid, or cancelled with a credit note.
class InvoiceScreen extends ConsumerWidget {
  const InvoiceScreen({super.key, required this.id});

  final String id;

  /// Runs [request], then shows the invoice as the server has it now.
  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    Future<sl.InvoicesShow200Response?> Function(Api api) request,
  ) async {
    final t = AppLocalizations.of(context);
    try {
      await Api.call(() => request(ref.read(apiProvider)));
    } on ApiException catch (error) {
      if (!context.mounted) return;
      final missing = [
        if (error.fieldErrors.containsKey('company')) t.issueNeedsCompany,
        if (error.fieldErrors.containsKey('customer')) t.issueNeedsCustomer,
        if (error.fieldErrors.containsKey('lines')) t.issueNeedsLines,
        if (error.fieldErrors.containsKey('service_from')) t.issueNeedsServiceDate,
        if (error.fieldErrors.containsKey('vat_treatment')) t.issueNeedsVatIds,
      ];
      showMessage(context, missing.isEmpty ? failureMessage(t, error) : missing.join('\n'));
      return;
    }
    ref.invalidate(invoiceProvider(id));
    ref.invalidate(invoiceListProvider);
  }

  Future<void> _issue(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.issueConfirmTitle),
        content: Text(t.issueConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.issue)),
        ],
      ),
    );
    if ((confirmed ?? false) && context.mounted) {
      await _change(context, ref, (api) => api.invoices.invoiceIssue(id));
    }
  }

  /// Cancels the invoice with a credit note, after asking, then opens the credit note.
  Future<void> _cancel(BuildContext context, WidgetRef ref, Invoice invoice) async {
    final t = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.cancelInvoiceTitle(invoice.number!)),
        content: Text(t.cancelInvoiceBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.keepInvoice)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.cancelInvoice)),
        ],
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) return;
    final Invoice credit;
    try {
      credit = (await Api.call(() => ref.read(apiProvider).invoices.invoiceCancel(id))).data;
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
      return;
    }
    ref.invalidate(invoiceProvider(id));
    ref.invalidate(invoiceListProvider);
    if (context.mounted) context.go('/invoices/${credit.id}');
  }

  /// Asks for the day the money came in, from the invoice date up to today.
  Future<void> _markPaid(BuildContext context, WidgetRef ref, Invoice invoice) async {
    final today = ref.read(clockProvider)();
    final issued = DateTime.parse(invoice.issuedOn!);
    final day = await showDatePicker(
      context: context,
      initialDate: today.isBefore(issued) ? issued : today,
      firstDate: issued,
      lastDate: today.isBefore(issued) ? issued : today,
    );
    if (day == null || !context.mounted) return;
    await _change(
      context,
      ref,
      (api) => api.invoices.invoicePayment(
        id,
        invoicePaymentRequest: sl.InvoicePaymentRequest(paidOn: day),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Invoice invoice) async {
    final t = AppLocalizations.of(context);
    if (!await confirmDelete(context, title: t.deleteInvoice, name: invoice.title)) return;
    try {
      await Api.send(() => ref.read(apiProvider).invoices.invoicesDestroy(id));
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
      return;
    }
    ref.invalidate(invoiceListProvider);
    if (context.mounted) context.pop();
  }

  /// Fetches the invoice as a PDF in the app's language and hands it to the platform.
  Future<void> _pdf(BuildContext context, WidgetRef ref, Invoice invoice) async {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    try {
      final pdf = await Api.bytes(
        () => ref.read(apiProvider).invoicePdf.invoicePdfWithHttpInfo(id, locale: locale),
      );
      await ref.read(sharePdfProvider)(pdf, '${t.invoice} ${invoice.number ?? t.invoiceDraft}.pdf');
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
    }
  }

  /// Fetches the invoice as XRechnung or Peppol XML and saves it, or says what it lacked.
  Future<void> _eInvoice(
    BuildContext context,
    WidgetRef ref,
    Invoice invoice,
    String format,
  ) async {
    final t = AppLocalizations.of(context);
    try {
      final xml = await Api.bytes(
        () => ref.read(apiProvider).invoiceEInvoice.invoiceEInvoiceWithHttpInfo(id, format),
      );
      await ref.read(saveXmlProvider)(xml, '${invoice.number}-$format');
    } on ApiException catch (error) {
      if (!context.mounted) return;
      final missing = [
        if (error.fieldErrors.containsKey('company')) t.eInvoiceNeedsCompany,
        if (error.fieldErrors.containsKey('customer')) t.eInvoiceNeedsCustomer,
        if (error.fieldErrors.containsKey('peppol_id')) t.eInvoiceNeedsPeppolIds,
      ];
      showMessage(context, missing.isEmpty ? failureMessage(t, error) : missing.join('\n'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final invoice = ref.watch(invoiceProvider(id));
    final loaded = invoice.value;
    final draft = loaded?.status == InvoiceStatus.draft;
    final creditNote = loaded?.creditNoteFor != null;
    final cancellable =
        !creditNote &&
        (loaded?.status == InvoiceStatus.issued || loaded?.status == InvoiceStatus.paid);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loaded == null
              ? ''
              : '${switch (loaded) {
                  _ when creditNote => t.creditNote,
                  Invoice(partial: true) => t.downPaymentInvoice,
                  _ => t.invoice,
                }} ${loaded.number ?? t.invoiceDraft}',
        ),
        actions: [
          if (loaded != null)
            IconButton(
              tooltip: 'PDF',
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _pdf(context, ref, loaded),
            ),
          if (loaded != null && !draft)
            MenuAnchor(
              builder: (context, controller, _) => IconButton(
                tooltip: t.eInvoice,
                icon: const Icon(Icons.code),
                onPressed: () => controller.isOpen ? controller.close() : controller.open(),
              ),
              menuChildren: [
                MenuItemButton(
                  onPressed: () => _eInvoice(context, ref, loaded, 'xrechnung'),
                  child: Text(t.xrechnung),
                ),
                MenuItemButton(
                  onPressed: () => _eInvoice(context, ref, loaded, 'peppol'),
                  child: Text(t.peppol),
                ),
              ],
            ),
          if (cancellable)
            IconButton(
              tooltip: t.cancelInvoice,
              icon: const Icon(Icons.block),
              onPressed: () => _cancel(context, ref, loaded!),
            ),
          if (loaded != null && draft) ...[
            IconButton(
              tooltip: t.editInvoice,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/invoices/$id/edit'),
            ),
            IconButton(
              tooltip: t.deleteInvoice,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, loaded),
            ),
          ],
        ],
      ),
      body: AsyncView(
        value: invoice,
        onRetry: () => ref.invalidate(invoiceProvider(id)),
        builder: (invoice) => Readable(child: _Details(invoice: invoice)),
      ),
      bottomNavigationBar: switch (loaded?.status) {
        null || InvoiceStatus.cancelled => null,
        _ when creditNote => null,
        InvoiceStatus.draft => BottomAction(
          label: t.issueInvoice,
          icon: Icons.send_outlined,
          onPressed: () => _issue(context, ref),
        ),
        InvoiceStatus.paid => BottomAction(
          label: t.markUnpaid,
          icon: Icons.undo,
          tonal: true,
          onPressed: () => _change(
            context,
            ref,
            (api) => api.invoices.invoicePayment(
              id,
              invoicePaymentRequest: sl.InvoicePaymentRequest(paidOn: null),
            ),
          ),
        ),
        _ => BottomAction(
          label: t.markPaid,
          icon: Icons.check,
          onPressed: () => _markPaid(context, ref, loaded!),
        ),
      },
    );
  }
}

/// The main action at the bottom of a document screen.
class BottomAction extends StatelessWidget {
  const BottomAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tonal = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool tonal;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: tonal
          ? FilledButton.tonalIcon(onPressed: onPressed, icon: Icon(icon), label: Text(label))
          : FilledButton.icon(onPressed: onPressed, icon: Icon(icon), label: Text(label)),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final quantity = quantityFormat(context);
    final rate = NumberFormat('0.##', locale);
    String money(num amount) =>
        formatMoney(context, invoiceSign(invoice) * amount, invoice.currency);
    final buyer = invoice.buyer;
    final total = Theme.of(context).textTheme.titleMedium;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(invoice.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            InvoiceStatusChip(invoice: invoice),
            const SizedBox(width: 12),
            // A credit note and a cancelled invoice name each other in a link below instead.
            if (invoice.creditNoteFor == null && invoice.cancelledBy == null)
              Expanded(child: Text(invoiceState(context, invoice))),
          ],
        ),
        if (invoice.issuedOn case final issued?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(t.issuedOn(formatDay(context, issued))),
          ),
        if (invoice.serviceFrom case final from?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(switch (invoice.serviceUntil) {
              final until? => t.servicePeriod(formatDay(context, from), formatDay(context, until)),
              null => t.serviceOn(formatDay(context, from)),
            }),
          ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(t.billTo),
          subtitle: Text(
            [
              buyer.name,
              ?buyer.street,
              if (buyer.postalCode != null) '${buyer.postalCode} ${buyer.city}',
            ].join('\n'),
          ),
          onTap: () => context.push('/customers/${invoice.customer.id}'),
        ),
        if (invoice.job case final job?)
          ListTile(
            leading: const Icon(Icons.event_note_outlined),
            title: Text(job.title),
            onTap: () => context.push('/jobs/${job.id}'),
          ),
        if (invoice.creditNoteFor case final original?)
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(t.cancelsInvoice(original.number)),
            onTap: () => context.go('/invoices/${original.id}'),
          ),
        if (invoice.cancelledBy case final credit?)
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(t.cancelledBy(credit.number)),
            onTap: () => context.go('/invoices/${credit.id}'),
          ),
        SectionHeading(title: t.invoiceLines),
        for (final line in invoice.lines)
          ListTile(
            title: Text(line.description),
            subtitle: Text(
              '${quantity.format(line.quantity)} ${unitLabel(t, line.unit)}'
              ' × ${money(line.unitPrice)} · ${t.vat} ${rate.format(line.vatRate)} %',
            ),
            trailing: LineAmount(money(line.net)),
          ),
        const Divider(),
        TotalRow(label: t.netTotal, amount: money(invoice.net)),
        for (final vat in invoice.vatRates)
          TotalRow(label: t.vatAt(rate.format(vat.rate)), amount: money(vat.vat)),
        TotalRow(label: t.grossTotal, amount: money(invoice.gross), style: total),
        // A final invoice deducts the down payments invoiced before.
        if (invoice.prepayments.isNotEmpty) ...[
          for (final payment in invoice.prepayments)
            TotalRow(label: t.lessDownPayment(payment.number), amount: money(-payment.gross)),
          TotalRow(label: t.stillToPay, amount: money(invoice.amountDue), style: total),
        ],
        if (switch (invoice.vatTreatment) {
              sl.VatTreatment.reverseCharge => t.reverseChargeNote,
              sl.VatTreatment.smallBusiness => t.smallBusinessNote,
              _ => null,
            }
            case final note?)
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: Text(note)),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Digits of equal width, so amounts line up.
const _figures = [FontFeature.tabularFigures()];

/// A line's amount, as large as its description and in figures that line up.
/// (A list tile's trailing text would otherwise be its smallest label.)
class LineAmount extends StatelessWidget {
  const LineAmount(this.amount, {super.key});

  final String amount;

  @override
  Widget build(BuildContext context) =>
      Text(amount, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontFeatures: _figures));
}

/// One amount under the lines: net, VAT or the total.
class TotalRow extends StatelessWidget {
  const TotalRow({super.key, required this.label, required this.amount, this.style});

  final String label;
  final String amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label, style: style)),
        // Figures of equal width, so the amounts line up.
        Text(amount, style: (style ?? const TextStyle()).copyWith(fontFeatures: _figures)),
      ],
    ),
  );
}
