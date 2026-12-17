import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> openCustomers(WidgetTester tester, FakeServer server) async {
  await pumpSignedIn(tester, server);
  await tester.tap(find.text('Customers'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  appTest('lists customers with their sites and searches them', (tester) async {
    await openCustomers(tester, server);

    expect(find.text('Greta Wolf'), findsOneWidget);
    expect(find.text('hallo@hoffmann.example · 1 site'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'wolf');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Greta Wolf'), findsOneWidget);
    expect(find.text('Hoffmann Bakery'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No customers match.'), findsOneWidget);
  });

  appTest('calls or emails a customer from their page', (tester) async {
    server.customers.first['phone'] = '030 1234 567';
    await openCustomers(tester, server);
    await tester.tap(find.text('Hoffmann Bakery'));
    await tester.pumpAndSettle();

    expect(find.text('HB'), findsWidgets); // Their initials.
    await tester.tap(find.byTooltip('Call'));
    await tester.tap(find.byTooltip('Send an email'));
    await tester.pumpAndSettle();
    expect(server.openedLinks, [
      Uri(scheme: 'tel', path: '0301234567'),
      Uri(scheme: 'mailto', path: 'hallo@hoffmann.example'),
    ]);

    server.canOpenLinks = false;
    await tester.tap(find.byTooltip('Call'));
    await tester.pumpAndSettle();
    expect(find.text('No app on this device can open that.'), findsOneWidget);
  });

  appTest('loads more customers a page at a time', (tester) async {
    server.customersPerPage = 1;
    await openCustomers(tester, server);

    expect(find.text('Greta Wolf'), findsOneWidget);
    expect(find.text('Hoffmann Bakery'), findsNothing);

    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Hoffmann Bakery'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
  });

  appTest('adds a customer, then opens it', (tester) async {
    await openCustomers(tester, server);
    await tester.tap(find.text('New customer'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'not-an-email');
    await tapSave(tester);
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Café Nordlicht');
    await tester.enterText(find.widgetWithText(TextFormField, 'not-an-email'), '');
    await tester.enterText(find.widgetWithText(TextFormField, 'Phone'), '+49 30 555');
    await tapSave(tester);

    final body = server.lastBody('POST', '/api/customers');
    expect(body, {
      'name': 'Café Nordlicht',
      'email': null,
      'phone': '+49 30 555',
      'notes': null,
      // No address: the country filled in from the company doesn't count on its own.
      'street': null,
      'postal_code': null,
      'city': null,
      'country': null,
      'vat_id': null,
      'buyer_reference': null,
      'peppol_id': null,
    });
    expect(find.text('Café Nordlicht'), findsOneWidget);
    expect(find.text('No sites yet.'), findsOneWidget);
  });

  appTest('adds, edits and deletes sites', (tester) async {
    await openCustomers(tester, server);
    await tester.tap(find.text('Greta Wolf'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add site'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'DE'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Street'), 'Gartenweg 3');
    await tester.enterText(find.widgetWithText(TextFormField, 'Postal code'), '14467');
    await tester.enterText(find.widgetWithText(TextFormField, 'City'), 'Potsdam');
    await tapSave(tester);

    expect(server.lastBody('POST', '/api/customers/cust-wolf/sites'), {
      'name': null,
      'street': 'Gartenweg 3',
      'postal_code': '14467',
      'city': 'Potsdam',
      'country': 'DE',
      'notes': null,
    });
    expect(find.text('14467 Potsdam'), findsOneWidget);

    await tester.tap(find.text('Gartenweg 3'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Potsdam'), 'Werder');
    await tapSave(tester);
    expect(find.text('14467 Werder'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete site').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Gartenweg 3'), findsNothing);
  });

  appTest('explains why a site or customer with jobs stays', (tester) async {
    await openCustomers(tester, server);
    await tester.tap(find.text('Greta Wolf'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete site'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text("This site has jobs, so it can't be deleted."), findsOneWidget);
    expect(find.text('Oranienstraße 5'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text("This customer has jobs, so it can't be deleted."), findsOneWidget);
  });

  appTest('edits a customer', (tester) async {
    await openCustomers(tester, server);
    await tester.tap(find.text('Greta Wolf'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Greta Wolf'), 'Greta Wolf-Berg');
    await tapSave(tester);

    expect(server.lastBody('PUT', '/api/customers/cust-wolf')['name'], 'Greta Wolf-Berg');
    expect(find.text('Greta Wolf-Berg'), findsWidgets);
  });

  appTest('keeps the details e-invoices to a business or public body need', (tester) async {
    await openCustomers(tester, server);
    await tester.tap(find.text('Greta Wolf'));
    await tester.pumpAndSettle();
    expect(find.text('E-invoices'), findsNothing);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'VAT ID'), 'DE123456789');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Buyer reference or Leitweg-ID'),
      '991-12345-67',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Peppol ID'), '991-12345-67');
    await tapSave(tester);
    expect(
      find.text('Use a four-digit scheme, a colon and the ID, such as 9930:DE123456789.'),
      findsOneWidget,
    );
    expect(server.requests.where((request) => request.method == 'PUT'), isEmpty);

    await tester.enterText(find.widgetWithText(TextFormField, 'Peppol ID'), '0204:991-12345-67');
    await tapSave(tester);
    final body = server.lastBody('PUT', '/api/customers/cust-wolf');
    expect(body['vat_id'], 'DE123456789');
    expect(body['buyer_reference'], '991-12345-67');
    expect(body['peppol_id'], '0204:991-12345-67');
    expect(
      find.text(
        'VAT ID: DE123456789\nBuyer reference or Leitweg-ID: 991-12345-67\n'
        'Peppol ID: 0204:991-12345-67',
      ),
      findsOneWidget,
    );
  });
}
