import 'dart:convert';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:siteline/widgets/status_pill.dart';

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
    await tester.tap(find.text('Final invoice'));
    await tester.pumpAndSettle();

    expect(find.text('Invoice Draft'), findsOneWidget);
    expect(find.text('Labour: Replace fuse board'), findsOneWidget);
    expect(find.text('1.5 h × €68.00 · VAT 19 %'), findsOneWidget);
    expect(find.text('€102.00'), findsWidgets);
    expect(find.text('4 pcs × €0.00 · VAT 19 %'), findsOneWidget);
    expect(find.text('€121.38'), findsOneWidget); // 102.00 + 19 % VAT
    expect(find.text('Issue invoice'), findsOneWidget);
    // A line's amount is as large as its description, in figures of equal width.
    final line = find.descendant(of: find.byType(ListTile), matching: find.text('€102.00'));
    final amount = tester.renderObject<RenderParagraph>(line).text.style;
    expect(amount?.fontSize, Theme.of(tester.element(line)).textTheme.bodyLarge?.fontSize);
    expect(amount?.fontFeatures, contains(const FontFeature.tabularFigures()));

    // Asked again, it's the same invoice.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Final invoice'));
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
    await pumpSignedIn(tester, server, size: const Size(1000, 1400));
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

  appTest('records when the work was done: a day, or a period', (tester) async {
    server.addInvoice('invoice-1', jobId: 'job-fuse');
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'invoice-1');
    expect(find.text('Service date 12/9/2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit invoice'));
    await tester.pumpAndSettle();

    expect(find.text('12/9/2026'), findsOneWidget);
    await tester.tap(find.text('On one day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK')); // The service date itself: not after it.
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(find.text('Pick a day after the service date.'), findsOneWidget);
    expect(server.requests.where((request) => request.method == 'PUT'), isEmpty);

    await tester.tap(find.text('12/9/2026').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('11'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapSave(tester);
    final body = server.lastBody('PUT', '/api/invoices/invoice-1');
    expect(body['service_from'], '2026-12-09');
    expect(body['service_until'], '2026-12-11');
    expect(find.text('Service period 12/9/2026 – 12/11/2026'), findsOneWidget);
  });

  appTest('opens the date picker on a service date long ago', (tester) async {
    server.addInvoice('invoice-1', jobId: 'job-fuse')['service_from'] = '2024-03-05';
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'invoice-1');
    await tester.tap(find.byTooltip('Edit invoice'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('3/5/2024'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(server.lastBody('PUT', '/api/invoices/invoice-1')['service_from'], '2024-03-05');
  });

  appTest('says what is missing, then issues the invoice and records the payment', (tester) async {
    server.addInvoice('invoice-1', jobId: 'job-fuse')['service_from'] = null;
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'invoice-1');

    await tester.tap(find.text('Issue invoice'));
    await tester.pumpAndSettle();
    expect(find.text('Issue this invoice?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Issue'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Add the company\'s address, VAT ID or tax number, email, phone and IBAN first, in the '
        'company details.\n'
        'Add the customer\'s billing address first.\n'
        'Add the date of the work first.',
      ),
      findsOneWidget,
    );
    expect(server.invoices.single['status'], 'draft');

    await tester.pump(const Duration(seconds: 5)); // The message goes, uncovering the button.
    await tester.pumpAndSettle();
    readyToIssue();
    (server.invoices.single['buyer']! as Map)['street'] = 'Lindenstraße 12';
    server.invoices.single['service_from'] = '2026-12-14';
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

  appTest('cancels an issued invoice with a credit note, and links the two', (tester) async {
    server.addInvoice('invoice-1', jobId: 'job-fuse', status: 'issued', number: '2026-0001');
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'invoice-1');

    await tester.tap(find.byTooltip('Cancel invoice'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel invoice 2026-0001?'), findsOneWidget);
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(server.invoices.single['status'], 'issued');

    await tester.tap(find.byTooltip('Cancel invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel invoice'));
    await tester.pumpAndSettle();
    expect(server.invoices.first['status'], 'cancelled');

    // The credit note opens: its amounts go the other way, and it can't be paid or cancelled.
    expect(find.text('Credit note 2026-0002'), findsOneWidget);
    expect(find.text('Cancels invoice 2026-0001'), findsOneWidget);
    expect(find.text('-€161.84'), findsOneWidget);
    expect(find.text('Mark as paid'), findsNothing);
    expect(find.byTooltip('Cancel invoice'), findsNothing);

    await tester.tap(find.text('Cancels invoice 2026-0001'));
    await tester.pumpAndSettle();
    expect(find.text('Invoice 2026-0001'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Cancelled by credit note 2026-0002'), findsOneWidget);
    expect(find.text('Mark as paid'), findsNothing);
    expect(find.byTooltip('Cancel invoice'), findsNothing);

    await tester.tap(find.text('Invoices'));
    await tester.pumpAndSettle();
    expect(find.text('Replace fuse board'), findsNWidgets(2));
    expect(find.text('Cancelled by credit note 2026-0002'), findsOneWidget);
    expect(find.text('Cancels invoice 2026-0001'), findsOneWidget);
    expect(find.text('-€161.84'), findsOneWidget);
    expect(find.text('€161.84'), findsOneWidget);
  });

  appTest('switches a draft to reverse charge, which takes the VAT off and says why', (
    tester,
  ) async {
    readyToIssue();
    server.addInvoice('invoice-1', jobId: 'job-fuse');
    (server.invoices.single['buyer']! as Map)['street'] = 'Lindenstraße 12';
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'invoice-1');
    await tester.tap(find.byTooltip('Edit invoice'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Standard rates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reverse charge (§ 13b UStG)').last);
    await tester.pumpAndSettle();
    final vat = tester.widget<TextField>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'VAT %'),
        matching: find.byType(TextField),
      ),
    );
    expect(vat.controller!.text, '0');
    expect(vat.enabled, isFalse);
    await tapSave(tester);

    final body = server.lastBody('PUT', '/api/invoices/invoice-1');
    expect(body['vat_treatment'], 'reverse_charge');
    expect((body['lines'] as List).single['vat_rate'], 0);
    expect(find.text('Reverse charge: the customer owes the VAT (§ 13b UStG).'), findsOneWidget);

    await tester.tap(find.text('Issue invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Issue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Reverse charge needs the VAT ID of the company and of the customer.'),
      findsOneWidget,
    );
  });

  appTest('starts a down payment invoice, and shows what the final invoice deducts', (
    tester,
  ) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Replace fuse board'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Down payment invoice'));
    await tester.pumpAndSettle();

    expect(server.lastBody('POST', '/api/jobs/job-fuse/invoice')['partial'], isTrue);
    expect(find.text('Down payment invoice Draft'), findsOneWidget);
    expect(find.text('Down payment: Replace fuse board'), findsOneWidget);

    final last = server.addInvoice(
      'final',
      jobId: 'job-lights',
      status: 'issued',
      number: '2026-0002',
      lines: [('Labour', 20, 'hour', 68)],
    );
    last['prepayments'] = [
      {'number': '2026-0001', 'issued_on': '2026-12-10', 'net': 500, 'vat': 95, 'gross': 595},
    ];
    last['prepaid'] = 595;
    last['amount_due'] = 1023.4;
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openInvoice(tester, 'final');
    expect(find.text('Less down payment 2026-0001'), findsOneWidget);
    expect(find.text('-€595.00'), findsOneWidget);
    expect(find.text('Still to pay'), findsOneWidget);
    expect(find.text('€1,023.40'), findsOneWidget);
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
    expect(find.text('Outdoor lights'), findsOneWidget);
    expect(find.text('Overdue · Due 12/24/2026'), findsOneWidget);
    expect(find.text('Socket check'), findsOneWidget);
    expect(find.text('Paid 12/12/2026'), findsOneWidget);
    expect(find.text('€161.84'), findsNWidgets(3)); // 2 h at €68 + 19 % VAT
    // Each card shows its status as a pill, and amounts in figures of equal width.
    expect(
      find.descendant(of: find.byType(StatusPill), matching: find.text('Overdue')),
      findsOneWidget,
    );
    expect(
      tester.widget<Text>(find.text('€161.84').first).style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );

    // The filter, not an invoice's status.
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate((widget) => widget is SegmentedButton),
        matching: find.text('Unpaid'),
      ),
    );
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

  appTest('saves an issued invoice as XRechnung or Peppol, or says what it lacked', (tester) async {
    server.addInvoice('draft', jobId: 'job-lights');
    server.addInvoice('invoice-1', jobId: 'job-fuse', status: 'issued', number: '2026-0001');
    await pumpSignedIn(tester, server);
    await openInvoice(tester, 'draft');
    expect(find.byTooltip('E-invoice'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openInvoice(tester, 'invoice-1');

    await tester.tap(find.byTooltip('E-invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('XRechnung (Germany)'));
    await tester.pumpAndSettle();
    expect(server.savedXml.single, (
      '<Invoice format="xrechnung">invoice-1</Invoice>',
      '2026-0001-xrechnung',
    ));

    server.answers['GET /api/invoices/invoice-1/e-invoice'] = http.Response(
      jsonEncode({
        'message': 'Invalid.',
        'errors': {
          'peppol_id': ['Peppol needs the Peppol ID of both.'],
        },
      }),
      422,
      headers: {'content-type': 'application/json'},
    );
    await tester.tap(find.byTooltip('E-invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Peppol BIS Billing'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Peppol needs the Peppol ID of the company and of the customer. Invoices issued after '
        'both are added can go by Peppol.',
      ),
      findsOneWidget,
    );
    expect(server.savedXml, hasLength(1));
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
