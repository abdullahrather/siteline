import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/shell.dart';
import 'notifications_screen.dart';

/// [amount] in [currency], as the app's language writes it: "€1,234.50" or "1.234,50 €".
String formatMoney(BuildContext context, num amount, String currency) =>
    NumberFormat.simpleCurrency(
      locale: Localizations.localeOf(context).toString(),
      name: currency,
    ).format(amount);

/// A date the server sends as "2026-12-14", in the app's language.
String formatDay(BuildContext context, String day) =>
    DateFormat.yMd(Localizations.localeOf(context).toString()).format(DateTime.parse(day));

/// A credit note takes back the invoice it cancels, so its amounts count negative.
num invoiceSign(Invoice invoice) => invoice.creditNoteFor == null ? 1 : -1;

/// Draft, unpaid, overdue, paid or cancelled, with the date or document that matters.
String invoiceState(BuildContext context, Invoice invoice) {
  final t = AppLocalizations.of(context);
  return switch (invoice.status) {
    InvoiceStatus.draft => t.invoiceDraft,
    InvoiceStatus.cancelled => t.cancelledBy(invoice.cancelledBy?.number ?? ''),
    _ when invoice.creditNoteFor != null => t.cancelsInvoice(invoice.creditNoteFor!.number),
    InvoiceStatus.paid => t.paidOn(formatDay(context, invoice.paidOn!)),
    _ when invoice.overdue =>
      '${t.invoiceOverdue} · ${t.dueOn(formatDay(context, invoice.dueOn!))}',
    _ => t.dueOn(formatDay(context, invoice.dueOn!)),
  };
}

class InvoiceStatusChip extends StatelessWidget {
  const InvoiceStatusChip({super.key, required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final (label, background, foreground) = switch (invoice.status) {
      InvoiceStatus.draft => (
        t.invoiceDraft,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      InvoiceStatus.paid => (t.invoicePaid, colors.tertiaryContainer, colors.onTertiaryContainer),
      InvoiceStatus.cancelled => (
        t.invoiceCancelled,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      _ when invoice.creditNoteFor != null => (
        t.creditNote,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      _ when invoice.overdue => (t.invoiceOverdue, colors.errorContainer, colors.onErrorContainer),
      _ => (t.invoiceUnpaid, colors.secondaryContainer, colors.onSecondaryContainer),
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

/// The company's invoices, newest first, filtered by status.
class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key});

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  InvoiceStatus? _status;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = invoiceListProvider(_status);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.invoices),
        actions: const [NotificationsButton(), AccountButton()],
      ),
      body: Readable(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<InvoiceStatus?>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: null, label: Text(t.filterAll)),
                  ButtonSegment(value: InvoiceStatus.draft, label: Text(t.filterDrafts)),
                  ButtonSegment(value: InvoiceStatus.issued, label: Text(t.filterUnpaid)),
                  ButtonSegment(value: InvoiceStatus.paid, label: Text(t.filterPaid)),
                ],
                selected: {_status},
                onSelectionChanged: (selected) => setState(() => _status = selected.first),
              ),
            ),
            Expanded(
              child: AsyncView(
                value: ref.watch(list),
                onRetry: () => ref.invalidate(list),
                builder: (page) => page.invoices.isEmpty
                    ? Center(child: Text(t.noInvoices, textAlign: TextAlign.center))
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(list.future),
                        child: ListView(
                          children: [
                            for (final invoice in page.invoices)
                              ListTile(
                                title: Text(
                                  '${invoice.number ?? t.invoiceDraft} · ${invoice.customer.name}',
                                ),
                                subtitle: Text(
                                  '${invoice.title}\n${invoiceState(context, invoice)}',
                                ),
                                isThreeLine: true,
                                trailing: Text(
                                  formatMoney(
                                    context,
                                    invoiceSign(invoice) * invoice.gross,
                                    invoice.currency,
                                  ),
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                selected: OpenItem.idOf(context) == invoice.id,
                                onTap: () => context.go('/invoices/${invoice.id}'),
                              ),
                            if (page.hasMore)
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Center(
                                  child: OutlinedButton(
                                    onPressed: () => ref.read(list.notifier).loadMore(),
                                    child: Text(t.loadMore),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
