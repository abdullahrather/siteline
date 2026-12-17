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
import 'invoice_screen.dart';
import 'invoices_screen.dart';
import 'job_form_screen.dart';
import 'job_materials.dart';
import 'job_media.dart';
import 'quotes_screen.dart';

/// One quote: who it's for, where, its lines and totals. A draft is edited and marked as sent
/// here; once the customer answers, it's marked accepted, which makes the job, or declined.
class QuoteScreen extends ConsumerWidget {
  const QuoteScreen({super.key, required this.id});

  final String id;

  /// Runs [request], then shows the quote as the server has it now.
  Future<Quote?> _change(
    BuildContext context,
    WidgetRef ref,
    Future<sl.QuotesStore201Response?> Function(Api api) request,
  ) async {
    final t = AppLocalizations.of(context);
    final Quote quote;
    try {
      quote = (await Api.call(() => request(ref.read(apiProvider)))).data;
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
      return null;
    }
    ref.invalidate(quoteProvider(id));
    ref.invalidate(quoteListProvider);
    return quote;
  }

  /// Asks before a change that can't simply be taken back. True if confirmed.
  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    String? body,
    required String action,
  }) async {
    final t = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    );
    return (confirmed ?? false) && context.mounted;
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    if (await _confirm(
      context,
      title: t.sendQuoteConfirmTitle,
      body: t.sendQuoteConfirmBody,
      action: t.sendQuote,
    )) {
      if (!context.mounted) return;
      await _change(context, ref, (api) => api.quotes.quoteSend(id));
    }
  }

  Future<void> _decline(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    if (await _confirm(
      context,
      title: t.declineQuoteConfirmTitle,
      body: t.declineQuoteConfirmBody,
      action: t.markDeclined,
    )) {
      if (!context.mounted) return;
      await _change(context, ref, (api) => api.quotes.quoteDecline(id));
    }
  }

  /// Marks the quote accepted, then opens the job it made. Asks first if it has expired.
  Future<void> _accept(BuildContext context, WidgetRef ref, Quote loaded) async {
    final t = AppLocalizations.of(context);
    if (quoteExpired(loaded, ref.read(clockProvider)()) &&
        !await _confirm(
          context,
          title: t.acceptExpiredQuote(formatDay(context, loaded.validUntil!)),
          action: t.acceptAnyway,
        )) {
      return;
    }
    if (!context.mounted) return;
    final quote = await _change(context, ref, (api) => api.quotes.quoteAccept(id));
    if (quote?.job == null) return;
    ref.invalidate(weekJobsProvider);
    ref.invalidate(unscheduledJobsProvider);
    if (context.mounted) await context.push('/jobs/${quote!.job!.id}');
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Quote quote) async {
    final t = AppLocalizations.of(context);
    if (!await confirmDelete(context, title: t.deleteQuote, name: quote.title)) return;
    try {
      await Api.send(() => ref.read(apiProvider).quotes.quotesDestroy(id));
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
      return;
    }
    ref.invalidate(quoteListProvider);
    if (context.mounted) context.pop();
  }

  /// Fetches the quote as a PDF in the app's language and hands it to the platform.
  Future<void> _pdf(BuildContext context, WidgetRef ref, Quote quote) async {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    try {
      final pdf = await Api.bytes(
        () => ref.read(apiProvider).quotePdf.quotePdfWithHttpInfo(id, locale: locale),
      );
      await ref.read(sharePdfProvider)(pdf, '${t.quote} ${quote.number ?? t.quoteDraft}.pdf');
    } on ApiException catch (error) {
      if (context.mounted) showMessage(context, failureMessage(t, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final quote = ref.watch(quoteProvider(id));
    final loaded = quote.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(loaded == null ? '' : '${t.quote} ${loaded.number ?? t.quoteDraft}'),
        actions: [
          if (loaded != null)
            IconButton(
              tooltip: 'PDF',
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => _pdf(context, ref, loaded),
            ),
          if (loaded?.status == QuoteStatus.draft) ...[
            IconButton(
              tooltip: t.editQuote,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/quotes/$id/edit'),
            ),
            IconButton(
              tooltip: t.deleteQuote,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, loaded!),
            ),
          ],
        ],
      ),
      body: AsyncView(
        value: quote,
        onRetry: () => ref.invalidate(quoteProvider(id)),
        builder: (quote) => Readable(
          child: _Details(quote: quote, today: ref.read(clockProvider)()),
        ),
      ),
      bottomNavigationBar: switch (loaded?.status) {
        QuoteStatus.draft => BottomAction(
          label: t.sendQuote,
          icon: Icons.send_outlined,
          onPressed: () => _send(context, ref),
        ),
        QuoteStatus.sent => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _decline(context, ref),
                    icon: const Icon(Icons.close),
                    label: Text(t.declineQuote),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _accept(context, ref, loaded!),
                    icon: const Icon(Icons.check),
                    label: Text(t.acceptQuote),
                  ),
                ),
              ],
            ),
          ),
        ),
        QuoteStatus.declined => BottomAction(
          label: t.reopenQuote,
          icon: Icons.undo,
          onPressed: () => _change(context, ref, (api) => api.quotes.quoteReopen(id)),
        ),
        _ => null,
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.quote, required this.today});

  final Quote quote;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final quantity = quantityFormat(context);
    final rate = NumberFormat('0.##', locale);
    String money(num amount) => formatMoney(context, amount, quote.currency);
    final total = Theme.of(context).textTheme.titleMedium;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(quote.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            QuoteStatusChip(status: quote.status, expired: quoteExpired(quote, today)),
            const SizedBox(width: 12),
            Expanded(child: Text(quoteState(context, quote, today))),
          ],
        ),
        if (quote.status == QuoteStatus.draft && quote.validUntil != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(t.validUntil(formatDay(context, quote.validUntil!))),
          ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(quote.customer.name),
          subtitle: Text(siteLabel(quote.site)),
          onTap: () => context.push('/customers/${quote.customer.id}'),
        ),
        if (quote.job case final job?)
          ListTile(
            leading: const Icon(Icons.event_note_outlined),
            title: Text(job.title),
            onTap: () => context.push('/jobs/${job.id}'),
          ),
        SectionHeading(title: t.invoiceLines),
        for (final line in quote.lines)
          ListTile(
            title: Text(line.description),
            subtitle: Text(
              '${quantity.format(line.quantity)} ${unitLabel(t, line.unit)}'
              ' × ${money(line.unitPrice)} · ${t.vat} ${rate.format(line.vatRate)} %',
            ),
            trailing: LineAmount(money(line.net)),
          ),
        const Divider(),
        TotalRow(label: t.netTotal, amount: money(quote.net)),
        for (final vat in quote.vatRates)
          TotalRow(label: t.vatAt(rate.format(vat.rate)), amount: money(vat.vat)),
        TotalRow(label: t.quoteGrossTotal, amount: money(quote.gross), style: total),
        const SizedBox(height: 16),
      ],
    );
  }
}
