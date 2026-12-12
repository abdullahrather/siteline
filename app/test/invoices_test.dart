import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    final job = server.jobs.first;
    job['time_entries'] = [
      {
        'id': 'entry-1',
        'user': {'id': 3, 'name': 'Leo Brandt'},
        'started_at': '2026-12-14T07:00:00Z',
        'ended_at': '2026-12-14T08:30:00Z',
      },
    ];
    job['materials'] = [
      {
        'id': 'material-1',
        'user': {'id': 3, 'name': 'Leo Brandt'},
        'description': 'Socket outlet',
        'quantity': 4,
        'unit': 'piece',
      },
    ];
  });

  /// Fills in what issuing needs: the company's address and VAT ID, the customer's address.
  void readyToIssue() {
    server.companyDetails.addAll({
      'street': 'Gneisenaustraße 44',
      'postal_code': '10961',
      'city': 'Berlin',
      'vat_id': 'DE999999999',
    });
    server.customers.first.addAll({
      'street': 'Lindenstraße 12',
      'postal_code': '10969',
      'city': 'Berlin',
      'country': 'DE',
    });
  }

  Future<void> openInvoice(WidgetTester tester, String id) async {
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/invoices/$id');
    await tester.pumpAndSettle();
  }

  appTest('starts the invoice from the job\'s time and materials', (tester) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Invoice'));
    await tester.pumpAndSettle();

    expect(find.text('Invoice Draft'), findsOneWidget);
    expect(find.text('Labour: Replace fuse board'), findsOneWidget);
    expect(find.text('1.5 h × €68.00 · VAT 19 %'), findsOneWidget);
    expect(find.text('€102.00'), findsWidgets);
    expect(find.text('4 pcs × €0.00 · VAT 19 %'), findsOneWidget);
    expect(find.text('€121.38'), findsOneWidget); // 102.00 + 19 % VAT
    expect(find.text('Issue invoice'), findsOneWidget);

    // Asked again, it's the same invoice.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Invoice'));
    await tester.pumpAndSettle();
    expect(server.invoices, hasLength(1));
    expect(find.text('Labour: Replace fuse board'), findsOneWidget);
  });

  appTest('edits a draft\'s lines', (tester) async {
    server.addInvoice(
      'invoice-1',
      jobId: 'job-fuse',
      lines: [('Labour', 1.5, 'hour', 68), ('Socket outlet', 4, 'piece', 0)],
    );
    await pumpSignedIn(tester, server, size: const Size(1280, 1400));
    await openInvoice(tester, 'invoice-1');
    await tester.tap(find.byTooltip('Edit invoice'));
    await tester.pumpAndSettle();

    final prices = find.widgetWithText(TextFormField, 'Unit price, net');
    expect(find.widgetWithText(TextFormField, '68.00'), findsOneWidget);
    await tester.enterText(
      find.descendant(of: prices.at(1), matching: find.byType(EditableText)),
      '8,9',
    );
    await tester.tap(find.text('Add line'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Description').last, 'Discount');
    await tester.enterText(
      find.descendant(of: prices.last, matching: find.byType(EditableText)),
      '-5.555',
    );
    await tapSave(tester);
    expect(find.text('Enter an amount with up to two decimals.'), findsOneWidget);

    await tester.enterText(
      find.descendant(of: prices.last, matching: find.byType(EditableText)),
      '-5.50',
    );
    await tester.tap(find.byTooltip('Remove line').first);
    await tester.pumpAndSettle();
    await tapSave(tester);

    final body = server.lastBody('PUT', '/api/invoices/invoice-1');
    expect(body['currency'], 'EUR');
    expect(body['lines'], [
      {
        'description': 'Socket outlet',
        'quantity': 4,
        'unit': 'piece',
        'unit_price': 8.9,
        'vat_rate': 19,
      },
      {
        'description': 'Discount',
        'quantity': 1,
        'unit': 'piece',
        'unit_price': -5.5,
        'vat_rate': 19,
      },
    ]);
    expect(find.text('Socket outlet'), findsOneWidget);
    expect(find.text('Labour'), findsNothing);
    expect(find.text('€35.60'), findsOneWidget);
    expect(find.text('€35.82'), findsOneWidget); // (35.60 - 5.50) + 19 % VAT
  });

  appTest('says what is missing, then issues the invoice and records the payment', (tester) async {
    server.addInvoice('invoice-1', jobId: 'job-fuse');
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'invoice-1');

    await tester.tap(find.text('Issue invoice'));
    await tester.pumpAndSettle();
    expect(find.text('Issue this invoice?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Issue'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Add the company\'s address and its VAT ID or tax number first, in the company details.\n'
        'Add the customer\'s billing address first.',
      ),
      findsOneWidget,
    );
    expect(server.invoices.single['status'], 'draft');

    await tester.pump(const Duration(seconds: 5)); // The message goes, uncovering the button.
    await tester.pumpAndSettle();
    readyToIssue();
    (server.invoices.single['buyer']! as Map)['street'] = 'Lindenstraße 12';
    await tester.tap(find.text('Issue invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Issue'));
    await tester.pumpAndSettle();

    expect(find.text('Invoice 2026-0001'), findsOneWidget);
    expect(find.text('Due 12/28/2026'), findsOneWidget);
    expect(find.byTooltip('Edit invoice'), findsNothing);
    expect(find.byTooltip('Delete draft'), findsNothing);

    await tester.tap(find.text('Mark as paid'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(server.lastBody('PUT', '/api/invoices/invoice-1/payment'), {'paid_on': '2026-12-14'});
    expect(find.text('Paid 12/14/2026'), findsOneWidget);

    await tester.tap(find.text('Mark as unpaid'));
    await tester.pumpAndSettle();
    expect(server.lastBody('PUT', '/api/invoices/invoice-1/payment'), {'paid_on': null});
    expect(find.text('Mark as paid'), findsOneWidget);
  });

  appTest('lists invoices by status, with overdue ones marked', (tester) async {
    server.addInvoice('draft', jobId: 'job-fuse');
    server.addInvoice(
      'late',
      jobId: 'job-lights',
      status: 'issued',
      number: '2026-0001',
      overdue: true,
    );
    server.addInvoice('paid', jobId: 'job-next', status: 'paid', number: '2026-0002');
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Invoices'));
    await tester.pumpAndSettle();

    expect(find.text('Draft · Hoffmann Bakery'), findsOneWidget);
    expect(find.text('2026-0001 · Greta Wolf'), findsOneWidget);
    expect(find.text('Outdoor lights\nOverdue · Due 12/24/2026'), findsOneWidget);
    expect(find.text('Socket check\nPaid 12/12/2026'), findsOneWidget);
    expect(find.text('€161.84'), findsNWidgets(3)); // 2 h at €68 + 19 % VAT

    await tester.tap(find.text('Unpaid'));
    await tester.pumpAndSettle();
    expect(find.text('2026-0001 · Greta Wolf'), findsOneWidget);
    expect(find.text('Draft · Hoffmann Bakery'), findsNothing);
    expect(server.requests.last.url.queryParameters['status'], 'issued');
  });

  appTest('writes amounts in German, in the invoice\'s currency', (tester) async {
    server.addInvoice('invoice-1', jobId: 'job-fuse', lines: [('Arbeitszeit', 10, 'hour', 103.73)]);
    server.addInvoice('invoice-2', jobId: 'job-lights', currency: 'CHF');
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-1',
      locale: const Locale('de'),
    );
    await tester.tap(find.text('Rechnungen'));
    await tester.pumpAndSettle();

    expect(find.text('1.234,39\u00a0€'), findsOneWidget);
    expect(find.text('161,84\u00a0CHF'), findsOneWidget);
  });

  appTest('hands the PDF to the platform, and deletes a draft', (tester) async {
    server.addInvoice('invoice-1', jobId: 'job-fuse');
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'invoice-1');

    await tester.tap(find.byTooltip('PDF'));
    await tester.pumpAndSettle();
    expect(server.sharedPdfs.single.$2, 'Invoice Draft.pdf');
    expect(server.requests.last.url.queryParameters['locale'], 'en');

    await tester.tap(find.byTooltip('Delete draft'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(server.invoices, isEmpty);
  });

  appTest('keeps invoices from workers', (tester) async {
    await pumpSignedIn(tester, server, worker: true);
    expect(find.text('Invoices'), findsNothing);
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Invoice'), findsNothing);

    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/invoices');
    await tester.pumpAndSettle();
    expect(find.text('Invoices'), findsNothing);
    expect(
      server.requests.where((request) => request.url.path.startsWith('/api/invoices')),
      isEmpty,
    );
  });
}
