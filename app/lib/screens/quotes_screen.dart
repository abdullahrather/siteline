import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../widgets/async_view.dart';
import '../widgets/shell.dart';
import 'invoices_screen.dart';
import 'notifications_screen.dart';

/// Draft, sent (until when it's valid), accepted or declined.
String quoteState(BuildContext context, Quote quote, DateTime today) {
  final t = AppLocalizations.of(context);
  return switch (quote.status) {
    QuoteStatus.draft => t.quoteDraft,
    QuoteStatus.sent => [
      t.sentOn(formatDay(context, quote.sentOn!)),
      if (quote.validUntil case final day?)
        quoteExpired(quote, today)
            ? t.expiredOn(formatDay(context, day))
            : t.validUntil(formatDay(context, day)),
    ].join(' · '),
    QuoteStatus.accepted => t.quoteAccepted,
    _ => t.quoteDeclined,
  };
}

/// Whether [quote] still waits for an answer after its last valid day, before [today].
bool quoteExpired(Quote quote, DateTime today) =>
    quote.status == QuoteStatus.sent &&
    quote.validUntil != null &&
    DateTime.parse(quote.validUntil!).isBefore(DateTime(today.year, today.month, today.day));

class QuoteStatusChip extends StatelessWidget {
  const QuoteStatusChip({super.key, required this.status, this.expired = false});

  final QuoteStatus status;

  /// Sent, and past its last valid day.
  final bool expired;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final (label, background, foreground) = switch (status) {
      QuoteStatus.draft => (t.quoteDraft, colors.surfaceContainerHighest, colors.onSurfaceVariant),
      QuoteStatus.sent when expired => (
        t.quoteExpired,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      QuoteStatus.sent => (t.quoteSent, colors.secondaryContainer, colors.onSecondaryContainer),
      QuoteStatus.accepted => (
        t.quoteAccepted,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      _ => (t.quoteDeclined, colors.errorContainer, colors.onErrorContainer),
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

/// The company's quotes, newest first, filtered by status.
class QuotesScreen extends ConsumerStatefulWidget {
  const QuotesScreen({super.key});

  @override
  ConsumerState<QuotesScreen> createState() => _QuotesScreenState();
}

class _QuotesScreenState extends ConsumerState<QuotesScreen> {
  QuoteStatus? _status;

  @override
  Widget build(BuildContext context) {
    final today = ref.read(clockProvider)();
    final t = AppLocalizations.of(context);
    final list = quoteListProvider(_status);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.quotes),
        actions: const [NotificationsButton(), AccountButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/quotes/new'),
        icon: const Icon(Icons.add),
        label: Text(t.newQuote),
      ),
      body: Readable(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<QuoteStatus?>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: null, label: Text(t.filterAll)),
                  ButtonSegment(value: QuoteStatus.draft, label: Text(t.filterDrafts)),
                  ButtonSegment(value: QuoteStatus.sent, label: Text(t.filterOpen)),
                  ButtonSegment(value: QuoteStatus.accepted, label: Text(t.filterAccepted)),
                ],
                selected: {_status},
                onSelectionChanged: (selected) => setState(() => _status = selected.first),
              ),
            ),
            Expanded(
              child: AsyncView(
                value: ref.watch(list),
                onRetry: () => ref.invalidate(list),
                builder: (page) => page.quotes.isEmpty
                    ? Center(child: Text(t.noQuotes, textAlign: TextAlign.center))
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(list.future),
                        child: ListView(
                          padding: const EdgeInsets.only(bottom: 88), // Clear of the button.
                          children: [
                            for (final quote in page.quotes)
                              ListTile(
                                title: Text(
                                  '${quote.number ?? t.quoteDraft} · ${quote.customer.name}',
                                ),
                                subtitle: Text(
                                  '${quote.title}\n${quoteState(context, quote, today)}',
                                ),
                                isThreeLine: true,
                                trailing: Text(
                                  formatMoney(context, quote.gross, quote.currency),
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                selected: OpenItem.idOf(context) == quote.id,
                                onTap: () => context.go('/quotes/${quote.id}'),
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
