import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/local/database.dart';
import 'package:siteline/local/sync.dart';

import 'helpers.dart';

void main() {
  late FakeServer server;
  late AppDatabase database;

  setUp(() {
    server = FakeServer();
    database = memoryDatabase();
  });

  Future<void> openJob(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  /// Scrolls the job down until [finder] is built and on screen.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
  }

  Future<void> scrollToTop(WidgetTester tester) async {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
  }

  /// Taps [finder], scrolling it into view first.
  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await scrollTo(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillMaterial(
    WidgetTester tester, {
    String? description,
    required String quantity,
    String? unit,
  }) async {
    final dialog = find.byType(AlertDialog);
    if (description != null) {
      await tester.enterText(
        find.descendant(of: dialog, matching: find.byType(TextFormField)).at(0),
        description,
      );
    }
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextFormField)).at(1),
      quantity,
    );
    if (unit != null) {
      await tester.tap(find.descendant(of: dialog, matching: find.text('pcs')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(unit).last);
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.descendant(of: dialog, matching: find.widgetWithText(FilledButton, 'Save')),
    );
    await tester.pumpAndSettle();
  }

  Iterable<Object> sent(String method, String path) =>
      server.requests.where((request) => request.method == method && request.url.path == path);

  Map<String, Object?> material(String id, int userId, String name) => {
    'id': id,
    'user': {'id': userId, 'name': name},
    'description': 'Socket outlet',
    'quantity': 4,
    'unit': 'piece',
  };

  appTest('records material offline and sends it once back online', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    server.offline = true;
    await openJob(tester, 'Replace fuse board');
    await scrollTo(tester, find.text('Add material'));
    expect(find.text('No materials recorded yet.'), findsOneWidget);

    await tapVisible(tester, find.text('Add material'));
    await fillMaterial(tester, quantity: '0');
    expect(find.text('Say what was used.'), findsOneWidget);
    expect(find.text('Enter a number above 0, with up to three decimals.'), findsOneWidget);

    // Typed with a comma, as in German, it's still twelve and a half.
    await fillMaterial(tester, description: 'Installation cable', quantity: '12,5', unit: 'm');

    expect(find.text('Installation cable'), findsOneWidget);
    expect(find.text('12.5 m'), findsOneWidget);
    expect(server.jobs.first['materials'], isEmpty);
    await scrollToTop(tester);
    expect(find.text('Waiting to send'), findsOneWidget);

    server.offline = false;
    await tester.pump(SyncController.interval);
    await tester.pumpAndSettle();

    final put = server.requests.lastWhere(
      (request) => request.method == 'PUT' && request.url.path.startsWith('/api/materials/'),
    );
    expect(jsonDecode(put.body), {
      'job_id': 'job-fuse',
      'description': 'Installation cable',
      'quantity': 12.5,
      'unit': 'metre',
    });
    final saved = (server.jobs.first['materials']! as List).single as Map;
    expect(put.url.path, '/api/materials/${saved['id']}');
    expect(find.text('Waiting to send'), findsNothing);
    await scrollTo(tester, find.text('12.5 m'));
  });

  appTest('corrects and deletes own material, but not a colleague\'s', (tester) async {
    server.jobs.first['materials'] = [
      material('mine', 3, 'Leo Brandt'),
      {...material('theirs', 4, 'Aylin Kaya'), 'description': 'Junction box'},
    ];
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openJob(tester, 'Replace fuse board');
    await scrollTo(tester, find.text('Add material'));
    expect(find.byTooltip('Delete material'), findsOneWidget);

    await tapVisible(tester, find.text('Junction box')); // Not theirs to change: nothing opens.
    expect(find.byType(AlertDialog), findsNothing);

    await tapVisible(tester, find.text('Socket outlet'));
    expect(find.text('Edit material'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '4'), findsOneWidget);
    await fillMaterial(tester, quantity: '6');
    expect(find.text('6 pcs'), findsOneWidget);
    expect(((server.jobs.first['materials']! as List).first as Map)['quantity'], 6);

    await tapVisible(tester, find.byTooltip('Delete material'));
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Socket outlet'), findsNothing);
    expect(find.text('Junction box'), findsOneWidget);
    expect(sent('DELETE', '/api/materials/mine'), hasLength(1));
  });

  appTest('shows the office the materials, without changing them', (tester) async {
    server.jobs.first['materials'] = [
      {...material('one', 3, 'Leo Brandt'), 'quantity': 1250.5, 'unit': 'metre'},
    ];
    await pumpSignedIn(tester, server);
    await openJob(tester, 'Replace fuse board');
    await scrollTo(tester, find.text('Socket outlet'));

    expect(find.text('Socket outlet'), findsOneWidget);
    expect(find.text('1,250.5 m'), findsOneWidget);
    expect(find.text('Add material'), findsNothing);
    expect(find.byTooltip('Delete material'), findsNothing);
  });

  appTest('puts the cursor in the description when the dialog opens', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    await openJob(tester, 'Replace fuse board');
    await tapVisible(tester, find.text('Add material'));

    final field = tester.widget<EditableText>(
      find.descendant(of: find.byType(AlertDialog), matching: find.byType(EditableText)).first,
    );
    expect(field.focusNode.hasFocus, isTrue);
  });

  appTest('writes quantities and units in German', (tester) async {
    server.jobs.first['materials'] = [
      {...material('one', 3, 'Leo Brandt'), 'quantity': 12.5, 'unit': 'metre'},
      material('two', 3, 'Leo Brandt'),
    ];
    await pumpApp(
      tester,
      server: server,
      tokens: MemoryTokenStore()..token = 'token-2',
      locale: const Locale('de'),
      database: database,
    );
    await openJob(tester, 'Replace fuse board');
    await scrollTo(tester, find.text('Material hinzufügen'));

    expect(find.text('Verwendetes Material'), findsOneWidget);
    expect(find.text('12,5 m'), findsOneWidget);
    expect(find.text('4 Stk.'), findsOneWidget);
  });

  appTest('keeps a customer\'s billing address, whole or not at all', (tester) async {
    await pumpSignedIn(tester, server);
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Greta Wolf'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Street'), 'Oranienstraße 5');
    await tapSave(tester);
    expect(find.text('Fill in the whole address, or leave it empty.'), findsNWidgets(2));

    await tester.enterText(find.widgetWithText(TextFormField, 'Postal code'), '10999');
    await tester.enterText(find.widgetWithText(TextFormField, 'City'), 'Berlin');
    await tapSave(tester);

    final body = server.lastBody('PUT', '/api/customers/cust-wolf');
    expect(body['street'], 'Oranienstraße 5');
    expect(body['postal_code'], '10999');
    expect(body['city'], 'Berlin');
    expect(body['country'], 'DE'); // The company's country, filled in.
    expect(find.text('Billing address'), findsOneWidget);
    expect(find.text('Oranienstraße 5\n10999 Berlin, DE'), findsOneWidget);
  });

  appTest('lets the owner fill in the company details', (tester) async {
    await pumpSignedIn(tester, server, size: const Size(1000, 2000)); // The whole form at once.
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Company details'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'Lindqvist Electrical'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Lindqvist Electric');
    await tester.enterText(find.widgetWithText(TextFormField, 'IBAN'), 'DE89');
    await tester.enterText(find.widgetWithText(TextFormField, 'Hourly rate, net'), 'lots');
    await tapSave(tester);
    expect(find.text('Enter a number.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Hourly rate, net'), '68,50');
    await tester.enterText(find.widgetWithText(TextFormField, 'VAT rate in %'), '19');
    await tester.enterText(find.widgetWithText(TextFormField, 'Payment term in days'), '14');
    await tester.enterText(find.widgetWithText(TextFormField, 'Peppol ID'), 'DE999999999');
    await tapSave(tester);
    expect(
      find.text('Use a four-digit scheme, a colon and the ID, such as 9930:DE123456789.'),
      findsOneWidget,
    );

    await tester.enterText(find.widgetWithText(TextFormField, 'Peppol ID'), '9930:DE999999999');
    await tester.tap(find.text('Small business (§ 19 UStG)'));
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(find.text('The iban field format is invalid.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'IBAN'),
      'de89 3704 0044 0532 0130 00',
    );
    await tapSave(tester);

    final body = server.lastBody('PUT', '/api/company');
    expect(body['name'], 'Lindqvist Electric');
    expect(body['hourly_rate'], 68.5);
    expect(body['vat_rate'], 19);
    expect(body['payment_days'], 14);
    expect(body['country'], 'DE');
    expect(body['currency'], 'EUR');
    expect(body['peppol_id'], '9930:DE999999999');
    expect(body['small_business'], isTrue);
    expect(find.text('Saved.'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'DE89370400440532013000'), findsOneWidget);

    // The new name shows in the account menu without signing in again.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Lindqvist Electric'), findsWidgets);
  });

  appTest('keeps the company details from workers', (tester) async {
    await pumpSignedIn(tester, server, worker: true, database: database);
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Company details'), findsNothing);

    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/company');
    await tester.pumpAndSettle();
    expect(find.text('Company details'), findsNothing);
    expect(server.requests.where((request) => request.url.path == '/api/company'), isEmpty);
  });
}
