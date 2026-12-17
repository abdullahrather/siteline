import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<void> openQuote(WidgetTester tester, String id) async {
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/quotes/$id');
    await tester.pumpAndSettle();
  }

  appTest('writes a new quote for a customer\'s site', (tester) async {
    server.companyDetails['vat_rate'] = 19;
    await pumpSignedIn(tester, server, size: const Size(1000, 1400));
    await tester.tap(find.text('Quotes'));
    await tester.pumpAndSettle();
    expect(find.text('No quotes here. Start one with New quote.'), findsOneWidget);
    await tester.tap(find.text('New quote'));
    await tester.pumpAndSettle();

    await tapSave(tester);
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Choose a customer.'), findsOneWidget);
    expect(
      server.requests.where(
        (request) => request.method == 'POST' && request.url.path == '/api/quotes',
      ),
      isEmpty,
    );

    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'New sockets');
    await tester.tap(find.text('Choose a customer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'hoff');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoffmann Bakery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Site'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop, Lindenstraße 12, Berlin').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No end date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('1/13/2027'), findsOneWidget); // 30 days from today
    await tester.enterText(find.widgetWithText(TextFormField, 'Description'), 'Socket outlet');
    await tester.enterText(find.widgetWithText(TextFormField, 'Quantity'), '6');
    await tester.enterText(find.widgetWithText(TextFormField, 'Unit price, net'), '24,50');
    await tapSave(tester);

    expect(server.lastBody('POST', '/api/quotes'), {
      'customer_id': 'cust-hoffmann',
      'site_id': 'site-shop',
      'valid_until': '2027-01-13',
      'title': 'New sockets',
      'currency': 'EUR',
      'lines': [
        {
          'description': 'Socket outlet',
          'quantity': 6,
          'unit': 'piece',
          'unit_price': 24.5,
          'vat_rate': 19,
        },
      ],
    });
    expect(find.text('Quote Draft'), findsOneWidget);
    expect(find.text('Valid until 1/13/2027'), findsOneWidget);
    expect(find.text('€174.93'), findsOneWidget); // 147.00 + 19 % VAT

    // Back goes to the list, not to the form.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Draft · Hoffmann Bakery'), findsOneWidget);
  });

  appTest('edits a draft, then sends it and can\'t change it any more', (tester) async {
    server.addQuote('quote-1', site: 'site-flat', validUntil: '2027-01-31');
    await pumpSignedIn(tester, server, size: const Size(1000, 1400));
    await openQuote(tester, 'quote-1');
    expect(find.text('Greta Wolf'), findsOneWidget);
    expect(find.text('Oranienstraße 5, Berlin'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit quote'));
    await tester.pumpAndSettle();
    expect(find.text('1/31/2027'), findsOneWidget);
    await tester.tap(find.byTooltip('No end date'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Quantity'), '3');
    await tapSave(tester);
    final body = server.lastBody('PUT', '/api/quotes/quote-1');
    expect(body['valid_until'], isNull);
    expect(body['site_id'], 'site-flat');
    expect((body['lines'] as List).single['quantity'], 3);
    expect(find.text('€856.80'), findsOneWidget); // 3 × 240 + 19 % VAT

    await tester.tap(find.text('Mark as sent'));
    await tester.pumpAndSettle();
    expect(find.text('Mark this quote as sent?'), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quote 2026-0001'), findsOneWidget);
    expect(find.text('Sent 12/14/2026'), findsOneWidget);
    expect(find.byTooltip('Edit quote'), findsNothing);
    expect(find.byTooltip('Delete draft'), findsNothing);
  });

  appTest('accepting a sent quote makes the job and opens it', (tester) async {
    server.addQuote('quote-1', site: 'site-flat', status: 'sent', number: '2026-0001');
    await pumpSignedIn(tester, server);
    await openQuote(tester, 'quote-1');
    expect(find.text('Sent 12/10/2026'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Accepted'));
    await tester.pumpAndSettle();
    expect(server.requests.last.url.path, isNot('/api/quotes/quote-1/decline'));
    expect(server.quotes.single['status'], 'accepted');
    expect(find.byTooltip('Invoice'), findsOneWidget); // The job's screen.
    expect(find.text('Garden lighting'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Accepted'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Accepted'), findsNothing);
    await tester.tap(find.widgetWithText(ListTile, 'Garden lighting'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Invoice'), findsOneWidget);
  });

  appTest('declines a sent quote after asking, and reopens it', (tester) async {
    server.addQuote('quote-1', site: 'site-flat', status: 'sent', number: '2026-0001');
    await pumpSignedIn(tester, server);
    await openQuote(tester, 'quote-1');

    await tester.tap(find.widgetWithText(FilledButton, 'Declined'));
    await tester.pumpAndSettle();
    expect(find.text('Mark this quote as declined?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.quotes.single['status'], 'sent');

    await tester.tap(find.widgetWithText(FilledButton, 'Declined'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mark declined'));
    await tester.pumpAndSettle();
    expect(server.quotes.single['status'], 'declined');
    expect(server.jobs.where((job) => job['title'] == 'Garden lighting'), isEmpty);
    expect(find.widgetWithText(FilledButton, 'Accepted'), findsNothing);

    // The customer changed their mind.
    await tester.tap(find.widgetWithText(FilledButton, 'Reopen'));
    await tester.pumpAndSettle();
    expect(server.quotes.single['status'], 'sent');
    expect(find.widgetWithText(FilledButton, 'Accepted'), findsOneWidget);
  });

  appTest('shows when a sent quote has expired, and asks before accepting it', (tester) async {
    server.addQuote(
      'quote-1',
      site: 'site-flat',
      status: 'sent',
      number: '2026-0001',
      validUntil: '2026-12-13',
    );
    await pumpSignedIn(tester, server);
    await openQuote(tester, 'quote-1');
    expect(find.text('Expired'), findsOneWidget);
    expect(find.text('Sent 12/10/2026 · Expired 12/13/2026'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Accepted'));
    await tester.pumpAndSettle();
    expect(find.text('This quote expired on 12/13/2026. Accept it anyway?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Accept anyway'));
    await tester.pumpAndSettle();
    expect(server.quotes.single['status'], 'accepted');
  });

  appTest('keeps a quote valid through its last day', (tester) async {
    server.addQuote(
      'quote-1',
      site: 'site-flat',
      status: 'sent',
      number: '2026-0001',
      validUntil: '2026-12-14',
    );
    await pumpSignedIn(tester, server);
    await openQuote(tester, 'quote-1');
    expect(find.text('Expired'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Accepted'));
    await tester.pumpAndSettle();
    expect(server.quotes.single['status'], 'accepted');
  });

  appTest('lists quotes by status', (tester) async {
    server.addQuote('draft', site: 'site-shop', title: 'New sockets');
    server.addQuote(
      'sent',
      site: 'site-flat',
      status: 'sent',
      number: '2026-0001',
      validUntil: '2027-01-09',
    );
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Quotes'));
    await tester.pumpAndSettle();

    expect(find.text('Draft · Hoffmann Bakery'), findsOneWidget);
    expect(find.text('2026-0001 · Greta Wolf'), findsOneWidget);
    expect(find.text('Garden lighting'), findsOneWidget);
    expect(find.text('Sent 12/10/2026 · Valid until 1/9/2027'), findsOneWidget);
    expect(find.text('€571.20'), findsNWidgets(2)); // 2 × 240 + 19 % VAT

    // The filter, not a quote's status.
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate((widget) => widget is SegmentedButton),
        matching: find.text('Sent'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Draft · Hoffmann Bakery'), findsNothing);
    expect(server.requests.last.url.queryParameters['status'], 'sent');
  });

  appTest('hands the PDF to the platform in German, and deletes a draft', (tester) async {
    server.addQuote('quote-1', site: 'site-flat');
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-1',
      locale: const Locale('de'),
    );
    await openQuote(tester, 'quote-1');
    expect(find.text('571,20 €'), findsOneWidget);

    await tester.tap(find.byTooltip('PDF'));
    await tester.pumpAndSettle();
    expect(server.sharedPdfs.single.$2, 'Angebot Entwurf.pdf');
    expect(server.requests.last.url.queryParameters['locale'], 'de');

    await tester.tap(find.byTooltip('Entwurf löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Löschen'));
    await tester.pumpAndSettle();
    expect(server.quotes, isEmpty);
  });

  appTest('keeps quotes from workers', (tester) async {
    await pumpSignedIn(tester, server, worker: true);
    expect(find.text('Quotes'), findsNothing);

    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/quotes');
    await tester.pumpAndSettle();
    expect(find.text('Quotes'), findsNothing);
    expect(server.requests.where((request) => request.url.path.startsWith('/api/quotes')), isEmpty);
  });
}
