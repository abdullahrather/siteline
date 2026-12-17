import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siteline/api/api.dart';
import 'package:siteline/auth/auth_controller.dart';
import 'package:siteline/auth/token_store.dart';
import 'package:siteline/data/providers.dart';
import 'package:siteline/live/live.dart';
import 'package:siteline/push/push.dart';
import 'package:siteline/local/database.dart';
import 'package:siteline/main.dart';
import 'package:siteline/screens/job_dictation.dart';
import 'package:siteline/screens/map_screen.dart';
import 'package:siteline_api/api.dart' as sl;
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Keeps the token in memory instead of the platform's secure storage.
class MemoryTokenStore extends TokenStore {
  String? token;
  String? user;

  @override
  Future<String?> readUser() async => user;

  @override
  Future<void> writeUser(String json) async => user = json;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = user = null;
}

/// Monday 14 December 2026, 09:00 local time: "today" in every test.
final today = DateTime(2026, 12, 14, 9);

const company = {
  'id': 'c0000000-0000-7000-8000-000000000001',
  'name': 'Lindqvist Electrical',
  'country': 'DE',
  'currency': 'EUR',
  'timezone': 'Europe/Berlin',
};
const mara = {'id': 1, 'name': 'Mara Lindqvist', 'email': 'owner@example.com', 'role': 'owner'};
const leo = {'id': 3, 'name': 'Leo Brandt', 'email': 'worker@example.com', 'role': 'worker'};

/// A stand-in for the Siteline server, answering in the same JSON shapes.
///
/// Accounts (password `right-password`): `owner@example.com` (token-1) and
/// `worker@example.com` (token-2).
class FakeServer {
  FakeServer() {
    addCustomer('Hoffmann Bakery', id: 'cust-hoffmann', email: 'hallo@hoffmann.example');
    addCustomer('Greta Wolf', id: 'cust-wolf');
    addSite(
      'cust-hoffmann',
      id: 'site-shop',
      name: 'Shop',
      street: 'Lindenstraße 12',
      city: 'Berlin',
      latitude: 52.5045,
      longitude: 13.398,
    );
    addSite('cust-wolf', id: 'site-flat', street: 'Oranienstraße 5', city: 'Berlin');
    addJob(
      'job-fuse',
      'Replace fuse board',
      site: 'site-shop',
      start: DateTime(2026, 12, 14, 8),
      assignees: [3],
      checklist: ['Switch off mains', 'Fit new board'],
    );
    addJob('job-lights', 'Outdoor lights', site: 'site-flat', start: DateTime(2026, 12, 16, 13));
    addJob(
      'job-next',
      'Socket check',
      site: 'site-flat',
      start: DateTime(2026, 12, 22, 10),
      assignees: [3],
    );
  }

  final requests = <http.Request>[];

  /// What POST /api/jobs/{id}/dictation answers as its `data`; null when dictation is off.
  Map<String, Object?>? dictation;

  /// The device's microphone (kept here with the other stand-ins for the outside world).
  final recorder = FakeRecorder();
  int? forceStatus;
  bool offline = false;
  int customersPerPage = 50;

  /// Answers for a method and path, such as `POST /api/jobs`, used instead of the default.
  final answers = <String, http.Response>{};

  final team = <Map<String, Object?>>[
    mara,
    {'id': 2, 'name': 'Jonas Weber', 'email': 'office@example.com', 'role': 'office'},
    leo,
  ];
  final customers = <Map<String, Object?>>[];

  /// The company with its billing details, as GET /api/company shows it.
  final companyDetails = <String, Object?>{
    ...company,
    for (final field in [
      'street',
      'postal_code',
      'city',
      'email',
      'phone',
      'vat_id',
      'tax_number',
      'iban',
      'bic',
      'peppol_id',
      'hourly_rate',
      'vat_rate',
      'payment_days',
    ])
      field: null,
    'small_business': false,
  };

  /// The company as /me shows it, without the billing details.
  Map<String, Object?> get _company => {
    for (final field in company.keys) field: companyDetails[field],
  };

  final sites = <Map<String, Object?>>[];
  final jobs = <Map<String, Object?>>[];
  final invoices = <Map<String, Object?>>[];
  final quotes = <Map<String, Object?>>[];

  /// Adds a quote for work at [site] with [lines] of `(description, quantity, unit, price)` at
  /// 19 % VAT.
  Map<String, Object?> addQuote(
    String id, {
    required String site,
    String title = 'Garden lighting',
    String status = 'draft',
    String? number,
    String? validUntil,
    List<(String, num, String, num)> lines = const [('Light post', 2, 'piece', 240)],
  }) {
    final place = sites.firstWhere((each) => each['id'] == site);
    final customer = customers.firstWhere((each) => each['id'] == place['customer_id']);
    final quote = <String, Object?>{
      'id': id,
      'status': status,
      'number': number,
      'title': title,
      'currency': 'EUR',
      'customer': {'id': customer['id'], 'name': customer['name']},
      'site': place,
      'job': null,
      'valid_until': validUntil,
      'sent_on': status == 'draft' ? null : '2026-12-10',
    };
    _setLines(quote, [
      for (final (description, quantity, unit, price) in lines)
        {
          'description': description,
          'quantity': quantity,
          'unit': unit,
          'unit_price': price,
          'vat_rate': 19,
        },
    ]);
    quotes.add(quote);
    return quote;
  }

  /// Adds an invoice for [jobId] with [lines] of `(description, quantity, unit, price)` at 19 % VAT.
  Map<String, Object?> addInvoice(
    String id, {
    required String jobId,
    String status = 'draft',
    String? number,
    bool overdue = false,
    String currency = 'EUR',
    List<(String, num, String, num)> lines = const [('Labour', 2, 'hour', 68)],
  }) {
    final job = jobs.firstWhere((each) => each['id'] == jobId);
    final invoice = <String, Object?>{
      'id': id,
      'status': status,
      'overdue': overdue,
      'number': number,
      'title': job['title'],
      'currency': currency,
      'customer': job['customer'],
      'job': {'id': job['id'], 'title': job['title']},
      'issued_on': status == 'draft' ? null : '2026-12-10',
      'due_on': status == 'draft' ? null : '2026-12-24',
      'paid_on': status == 'paid' ? '2026-12-12' : null,
      'service_from': '2026-12-09',
      'service_until': null,
      'vat_treatment': 'standard',
      'partial': false,
      'prepayments': <Object>[],
      'prepaid': 0,
      'credit_note_for': null,
      'cancelled_by': null,
      'seller': {
        for (final field in ['street', 'postal_code', 'city', 'country', 'vat_id', 'tax_number'])
          field: companyDetails[field],
        'name': companyDetails['name'],
        'iban': companyDetails['iban'],
        'bic': companyDetails['bic'],
      },
      'buyer': {
        'name': (job['customer']! as Map)['name'],
        'vat_id': null,
        ..._billingAddress(jobId),
      },
    };
    _setLines(invoice, [
      for (final (description, quantity, unit, price) in lines)
        {
          'description': description,
          'quantity': quantity,
          'unit': unit,
          'unit_price': price,
          'vat_rate': 19,
        },
    ]);
    invoices.add(invoice);
    return invoice;
  }

  Map<String, Object?> _billingAddress(String jobId) {
    final job = jobs.firstWhere((each) => each['id'] == jobId);
    final customer = customers.firstWhere((each) => each['id'] == (job['customer']! as Map)['id']);
    return {
      for (final field in ['street', 'postal_code', 'city', 'country']) field: customer[field],
    };
  }

  /// Stores [lines] on [invoice] with their amounts and the totals, like the server.
  void _setLines(Map<String, Object?> invoice, List<Map<String, dynamic>> lines) {
    int cents(num amount) => (amount * 100).round();
    final byRate = <num, int>{};
    invoice['lines'] = [
      for (final line in lines)
        () {
          final net = cents(line['quantity'] as num) * cents(line['unit_price'] as num) / 10000;
          final rounded = cents(net);
          byRate[line['vat_rate'] as num] = (byRate[line['vat_rate'] as num] ?? 0) + rounded;
          return {...line, 'net': rounded / 100};
        }(),
    ];
    final rates = [
      for (final MapEntry(key: rate, value: net) in byRate.entries)
        {'rate': rate, 'net': net / 100, 'vat': (net * rate / 100).round() / 100},
    ];
    final net = byRate.values.fold(0, (sum, each) => sum + each) / 100;
    final vat = rates.fold<num>(0, (sum, each) => sum + each['vat']!);
    invoice['vat_rates'] = rates;
    invoice['net'] = net;
    invoice['vat'] = (vat * 100).round() / 100;
    invoice['gross'] = ((net + vat) * 100).round() / 100;
    invoice['amount_due'] =
        (((invoice['gross']! as num) - ((invoice['prepaid'] as num?) ?? 0)) * 100).round() / 100;
  }

  static const _tokens = {'token-1': mara, 'token-2': leo};

  void addCustomer(String name, {required String id, String? email}) => customers.add({
    'id': id,
    'name': name,
    'email': email,
    'phone': null,
    'notes': null,
    'street': null,
    'postal_code': null,
    'city': null,
    'country': null,
    'vat_id': null,
    'buyer_reference': null,
    'peppol_id': null,
  });

  void addSite(
    String customerId, {
    required String id,
    String? name,
    required String street,
    required String city,
    double? latitude,
    double? longitude,
  }) => sites.add({
    'id': id,
    'customer_id': customerId,
    'name': name,
    'street': street,
    'postal_code': '10969',
    'city': city,
    'country': 'DE',
    'notes': null,
    'latitude': latitude,
    'longitude': longitude,
  });

  void addJob(
    String id,
    String title, {
    required String site,
    required DateTime start,
    List<int> assignees = const [],
    List<String> checklist = const [],
  }) {
    final place = sites.firstWhere((each) => each['id'] == site);
    final customer = customers.firstWhere((each) => each['id'] == place['customer_id']);
    jobs.add({
      'id': id,
      'title': title,
      'description': null,
      'work_notes': null,
      'status': 'planned',
      'starts_at': start.toUtc().toIso8601String(),
      'ends_at': start.add(const Duration(hours: 2)).toUtc().toIso8601String(),
      'customer': {'id': customer['id'], 'name': customer['name']},
      'site': place,
      'assignees': [
        for (final person in team)
          if (assignees.contains(person['id'])) {'id': person['id'], 'name': person['name']},
      ],
      'checklist': [
        for (final (index, label) in checklist.indexed)
          {'id': '$id-item-${index + 1}', 'label': label, 'done': false},
      ],
      'time_entries': <Object>[],
      'materials': <Object>[],
      'photos': <Object>[],
      'signature': null,
    });
  }

  /// The JSON body of the last request to [method] [path].
  Map<String, dynamic> lastBody(String method, String path) => jsonDecode(
    requests.lastWhere((request) => request.method == method && request.url.path == path).body,
  ) as Map<String, dynamic>;

  late final client = MockClient((request) async {
    requests.add(request);
    if (offline) throw http.ClientException('No route to host');
    if (forceStatus != null) return http.Response('{}', forceStatus!);
    if (answers['${request.method} ${request.url.path}'] case final answer?) return answer;
    if (request.url.path == '/api/sync') await holdSync?.future;
    return _route(request);
  });

  http.Response _route(http.Request request) {
    final path = request.url.path;
    final user = _tokens[request.headers['Authorization']?.replaceFirst('Bearer ', '')];
    if (path == '/api/login') return _login(request);
    if (user == null) return _json({'message': 'Unauthenticated.'}, 401);
    final multipart = request.headers['content-type']?.startsWith('multipart/') ?? false;
    final body = multipart
        ? _formFields(request)
        : request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final segments = request.url.pathSegments.skip(1).toList();

    return switch ((request.method, segments)) {
      ('GET', ['me']) => _json({
        'user': {...user, 'company': _company, 'can_dictate': dictation != null},
      }),
      ('POST', ['logout']) => http.Response('', 204),
      ('GET', ['team']) => _json({'data': team}),
      ('GET', ['jobs']) => _jobs(request.url.queryParameters, user),
      ('GET', ['jobs', final id]) => _one(jobs, id),
      ('POST', ['jobs']) => _saveJob(body),
      ('PUT', ['jobs', final id]) => _saveJob(body, id: id),
      ('DELETE', ['jobs', final id]) => _delete(jobs, id),
      ('POST', ['jobs', final id, 'status']) => _status(id, body, user),
      ('PUT', ['jobs', final id, 'work-notes']) => _workNotes(id, body, user),
      ('POST', ['jobs', final id, 'dictation']) => _dictation(id, body, user),
      ('POST', ['checklist-items', final id, 'check']) => _check(id, body, user),
      ('PUT', ['time-entries', final id]) => _saveTime(id, body, user),
      ('DELETE', ['time-entries', final id]) => _deleteTime(id),
      ('PUT', ['materials', final id]) => _saveMaterial(id, body, user),
      ('DELETE', ['materials', final id]) => _deleteMaterial(id),
      ('GET', ['company']) when user['role'] != 'worker' => _json({'data': companyDetails}),
      ('PUT', ['company']) when user['role'] == 'owner' => _saveCompany(body),
      ('POST', ['jobs', final id, 'photos']) => _savePhoto(id, body, user),
      ('GET', ['photos', final id]) => _file(files['photo-$id']),
      ('DELETE', ['photos', final id]) => _deletePhoto(id),
      ('POST', ['jobs', final id, 'signature']) => _sign(id, body),
      ('GET', ['jobs', final id, 'signature']) => _file(files['signature-$id']),
      ('GET', ['jobs', final id, 'report']) => http.Response.bytes(
        utf8.encode('%PDF-1.7 report of $id'),
        200,
        headers: {'content-type': 'application/pdf'},
      ),
      ('GET', ['sync']) => _sync(user),
      ('POST', ['jobs', final id, 'invoice']) when user['role'] != 'worker' => _jobInvoice(
        id,
        partial: body['partial'] == true,
      ),
      ('GET', ['invoices', final id, 'e-invoice']) => http.Response.bytes(
        utf8.encode('<Invoice format="${request.url.queryParameters['format']}">$id</Invoice>'),
        200,
        headers: {'content-type': 'application/xml'},
      ),
      ('GET', ['quotes']) when user['role'] != 'worker' => _json(
        _page(
          [
            for (final quote in quotes.reversed)
              if (request.url.queryParameters['status'] case final status
                  when status == null || quote['status'] == status)
                quote,
          ],
          1,
          50,
        ),
      ),
      ('POST', ['quotes']) when user['role'] != 'worker' => _saveQuote(body),
      ('GET', ['quotes', final id]) => _one(quotes, id),
      ('PUT', ['quotes', final id]) => _saveQuote(body, id: id),
      ('DELETE', ['quotes', final id]) => _delete(quotes, id),
      ('POST', ['quotes', final id, final action]) => _quoteAction(id, action),
      ('GET', ['quotes', final id, 'pdf']) => http.Response.bytes(
        utf8.encode('%PDF-1.7 quote $id'),
        200,
        headers: {'content-type': 'application/pdf'},
      ),
      ('GET', ['invoices']) when user['role'] != 'worker' => _invoices(request.url.queryParameters),
      ('GET', ['invoices', final id]) => _one(invoices, id),
      ('PUT', ['invoices', final id]) => _saveInvoice(id, body),
      ('DELETE', ['invoices', final id]) => _delete(invoices, id),
      ('POST', ['invoices', final id, 'issue']) => _issue(id),
      ('PUT', ['invoices', final id, 'payment']) => _payment(id, body),
      ('POST', ['invoices', final id, 'cancel']) => _cancel(id),
      ('GET', ['invoices', final id, 'pdf']) => http.Response.bytes(
        utf8.encode('%PDF-1.7 invoice $id'),
        200,
        headers: {'content-type': 'application/pdf'},
      ),
      ('POST', ['push-tokens']) => _registerDevice(body),
      ('GET', ['live']) => _json({'key': 'test-key', 'port': 8180, 'scheme': 'http'}),
      ('POST', ['broadcasting', 'auth']) => _authorize(body, user),
      ('GET', ['notifications']) => _notifications(user),
      ('POST', ['notifications', 'read']) => _read(user),
      ('POST', ['notifications', final id, 'read']) => _read(user, id: id),
      ('GET', ['customers']) => _customers(request.url.queryParameters),
      ('GET', ['customers', final id]) => _customer(id),
      ('POST', ['customers']) => _saveCustomer(body),
      ('PUT', ['customers', final id]) => _saveCustomer(body, id: id),
      ('DELETE', ['customers', final id]) => _inUse('customer', id) ?? _delete(customers, id),
      ('POST', ['customers', final id, 'sites']) => _saveSite(body, customerId: id),
      ('PUT', ['sites', final id]) => _saveSite(body, id: id),
      ('DELETE', ['sites', final id]) => _inUse('site', id) ?? _delete(sites, id),
      _ => _json({'message': 'Not found.'}, 404),
    };
  }

  http.Response _login(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final token = switch (body['email']) {
      'owner@example.com' => 'token-1',
      'worker@example.com' => 'token-2',
      _ => null,
    };
    if (token == null || body['password'] != 'right-password') {
      return _json({
        'message': 'auth.failed',
        'errors': {
          'email': ['auth.failed'],
        },
      }, 422);
    }
    return _json({
      'token': token,
      'user': {..._tokens[token]!, 'company': _company, 'can_dictate': dictation != null},
    });
  }

  /// The live connection the app opened, as Reverb would see it.
  final live = FakeLive();

  /// The devices registered for push notifications, as they were sent.
  final pushDevices = <Map<String, dynamic>>[];

  http.Response _registerDevice(Map<String, dynamic> body) {
    pushDevices.add(body);
    return http.Response('', 204);
  }

  /// Notifications, each with the `user_id` it is for.
  final notifications = <Map<String, Object?>>[];

  /// Gives [userId] a notification about [jobId], as the server does when something happens.
  void notify(int userId, String kind, String jobId, {String by = 'Mara Lindqvist'}) {
    final job = jobs.firstWhere((each) => each['id'] == jobId);
    notifications.insert(0, {
      'id': 'notice-${notifications.length + 1}',
      'user_id': userId,
      'kind': kind,
      'job_id': jobId,
      'job_title': job['title'],
      'starts_at': job['starts_at'],
      'by': by,
      'read_at': null,
      'created_at': today.toUtc().toIso8601String(),
    });
  }

  http.Response _notifications(Map<String, Object?> user) {
    final mine = notifications.where((each) => each['user_id'] == user['id']).toList();
    return _json({
      'data': [
        for (final notice in mine) {...notice}..remove('user_id'),
      ],
      'unread_count': mine.where((each) => each['read_at'] == null).length,
    });
  }

  http.Response _read(Map<String, Object?> user, {String? id}) {
    for (final notice in notifications) {
      if (notice['user_id'] == user['id'] && (id == null || notice['id'] == id)) {
        notice['read_at'] ??= today.toUtc().toIso8601String();
      }
    }
    return http.Response('', 204);
  }

  /// Signs a private channel for the people allowed on it, as `routes/channels.php` does.
  http.Response _authorize(Map<String, dynamic> body, Map<String, Object?> user) {
    final channel = body['channel_name'] as String;
    final allowed =
        channel == 'private-App.Models.User.${user['id']}' ||
        (channel == 'private-company.${company['id']}' && user['role'] != 'worker');
    if (body['socket_id'] != FakeLive.socketId || !allowed) return _json({'message': ''}, 403);
    return _json({'auth': 'test-key:signed-$channel'});
  }

  /// Status changes the server keeps; when false it answers that a later change already won.
  bool acceptStatusChanges = true;

  /// While set, `GET /api/sync` waits for it before answering.
  Completer<void>? holdSync;

  /// What `GET /api/sync` hands out as its cursor.
  String cursor = '2026-12-14T08:00:00.000000Z';

  bool _visibleTo(Map<String, Object?> job, Map<String, Object?> user) =>
      user['role'] != 'worker' ||
      (job['assignees']! as List).any((person) => (person as Map)['id'] == user['id']);

  http.Response _sync(Map<String, Object?> user) {
    final visible = jobs.where((job) => _visibleTo(job, user)).toList();
    return _json({
      'cursor': cursor,
      'jobs': visible,
      'job_ids': [for (final job in visible) job['id']],
    });
  }

  http.Response _status(String id, Map<String, dynamic> body, Map<String, Object?> user) {
    final job = jobs.where((each) => each['id'] == id).firstOrNull;
    if (job == null || !_visibleTo(job, user)) return _json({'message': 'Not found.'}, 404);
    if (acceptStatusChanges) job['status'] = body['status'];
    return _json({'applied': acceptStatusChanges, 'data': job});
  }

  http.Response _workNotes(String id, Map<String, dynamic> body, Map<String, Object?> user) {
    final job = jobs.where((each) => each['id'] == id).firstOrNull;
    if (job == null || !_visibleTo(job, user)) return _json({'message': 'Not found.'}, 404);
    job['work_notes'] = body['work_notes'];
    return _json({'applied': true, 'data': job});
  }

  http.Response _dictation(String id, Map<String, dynamic> body, Map<String, Object?> user) {
    final job = jobs.where((each) => each['id'] == id).firstOrNull;
    if (job == null || !_visibleTo(job, user)) return _json({'message': 'Not found.'}, 404);
    if (dictation == null) return _json({'message': 'Dictation is off on this server.'}, 503);
    if (body['audio'] is! Uint8List) {
      return validationError({'audio': 'The audio field is required.'});
    }
    return _json({'data': dictation});
  }

  http.Response _check(String id, Map<String, dynamic> body, Map<String, Object?> user) {
    final job = jobs
        .where((each) => (each['checklist']! as List).any((item) => (item as Map)['id'] == id))
        .firstOrNull;
    if (job == null || !_visibleTo(job, user)) return _json({'message': 'Not found.'}, 404);
    final item = (job['checklist']! as List).cast<Map>().firstWhere((item) => item['id'] == id);
    item['done'] = body['done'];
    return _json({'applied': true, 'data': job});
  }

  http.Response _saveTime(String id, Map<String, dynamic> body, Map<String, Object?> user) {
    final job = jobs.where((each) => each['id'] == body['job_id']).firstOrNull;
    if (job == null || !_visibleTo(job, user)) return _json({'message': 'Not found.'}, 404);
    final entries = (job['time_entries']! as List).cast<Map>()
      ..removeWhere((entry) => entry['id'] == id)
      ..add({
        'id': id,
        'user': {'id': user['id'], 'name': user['name']},
        'started_at': body['started_at'],
        'ended_at': body['ended_at'],
      });
    job['time_entries'] = entries;
    return _json({'data': job});
  }

  http.Response _deleteTime(String id) {
    for (final job in jobs) {
      (job['time_entries']! as List).removeWhere((entry) => (entry as Map)['id'] == id);
    }
    return http.Response('', 204);
  }

  http.Response _saveMaterial(String id, Map<String, dynamic> body, Map<String, Object?> user) {
    final job = jobs.where((each) => each['id'] == body['job_id']).firstOrNull;
    if (job == null || !_visibleTo(job, user)) return _json({'message': 'Not found.'}, 404);
    final materials = (job['materials']! as List).cast<Map>();
    final material = {
      'id': id,
      'user': {'id': user['id'], 'name': user['name']},
      'description': body['description'],
      'quantity': body['quantity'],
      'unit': body['unit'],
    };
    final index = materials.indexWhere((each) => each['id'] == id);
    index < 0 ? materials.add(material) : materials[index] = material;
    job['materials'] = materials;
    return _json({'data': job});
  }

  http.Response _deleteMaterial(String id) {
    for (final job in jobs) {
      (job['materials']! as List).removeWhere((material) => (material as Map)['id'] == id);
    }
    return http.Response('', 204);
  }

  /// The job's invoice: the one it has, or a new draft from its time and materials.
  http.Response _jobInvoice(String jobId, {bool partial = false}) {
    if (partial) {
      final job = jobs.firstWhere((each) => each['id'] == jobId);
      final invoice = addInvoice(
        'invoice-${invoices.length + 1}',
        jobId: jobId,
        lines: [('Down payment: ${job['title']}', 1, 'piece', 0)],
      )..['partial'] = true;
      return _json({'data': invoice}, 201);
    }
    if (invoices
            .where((each) => (each['job'] as Map?)?['id'] == jobId && each['partial'] != true)
            .firstOrNull
        case final existing?) {
      return _json({'data': existing});
    }
    final job = jobs.firstWhere((each) => each['id'] == jobId);
    final minutes = (job['time_entries']! as List).cast<Map>().fold<int>(
      0,
      (sum, entry) => entry['ended_at'] == null
          ? sum
          : sum +
                DateTime.parse(entry['ended_at'] as String)
                    .difference(DateTime.parse(entry['started_at'] as String))
                    .inMinutes,
    );
    final invoice = addInvoice(
      'invoice-${invoices.length + 1}',
      jobId: jobId,
      lines: [
        if (minutes > 0)
          ('Labour: ${job['title']}', (minutes / 60 * 100).round() / 100, 'hour', 68),
        for (final material in (job['materials']! as List).cast<Map>())
          (
            material['description'] as String,
            material['quantity'] as num,
            material['unit'] as String,
            0,
          ),
      ],
    );
    return _json({'data': invoice}, 201);
  }

  http.Response _invoices(Map<String, String> query) => _json(
    _page(
      [
        for (final invoice in invoices.reversed)
          if (query['status'] == null || invoice['status'] == query['status']) invoice,
      ],
      1,
      50,
    ),
  );

  Map<String, Object?>? _invoice(String id) =>
      invoices.where((each) => each['id'] == id).firstOrNull;

  http.Response _saveInvoice(String id, Map<String, dynamic> body) {
    final invoice = _invoice(id);
    if (invoice == null) return _json({'message': 'Not found.'}, 404);
    if (invoice['status'] != 'draft') return _json({'message': 'Issued.'}, 409);
    invoice['title'] = body['title'];
    invoice['currency'] = body['currency'];
    invoice['service_from'] = body['service_from'];
    invoice['service_until'] = body['service_until'];
    invoice['vat_treatment'] = body['vat_treatment'] ?? invoice['vat_treatment'];
    final standard = invoice['vat_treatment'] == 'standard';
    _setLines(invoice, [
      for (final line in (body['lines'] as List).cast<Map<String, dynamic>>())
        {...line, if (!standard) 'vat_rate': 0},
    ]);
    return _json({'data': invoice});
  }

  /// Saves a draft quote like the server: a new one, or changes to one not sent yet.
  http.Response _saveQuote(Map<String, dynamic> body, {String? id}) {
    final before = quotes.where((each) => each['id'] == id).firstOrNull;
    if (before != null && before['status'] != 'draft') return _json({'message': 'Sent.'}, 409);
    final site = sites.firstWhere((each) => each['id'] == body['site_id']);
    final customer = customers.firstWhere((each) => each['id'] == body['customer_id']);
    final quote = before ?? {'id': 'quote-${quotes.length + 1}', 'status': 'draft', 'number': null};
    quote.addAll({
      'title': body['title'],
      'currency': body['currency'],
      'customer': {'id': customer['id'], 'name': customer['name']},
      'site': site,
      'job': null,
      'valid_until': body['valid_until'],
      'sent_on': null,
    });
    _setLines(quote, (body['lines'] as List).cast<Map<String, dynamic>>());
    if (before == null) quotes.add(quote);
    return _json({'data': quote}, before == null ? 201 : 200);
  }

  /// Sends, accepts or declines like the server; accepting makes the job.
  http.Response _quoteAction(String id, String action) {
    final quote = quotes.firstWhere((each) => each['id'] == id);
    final from = switch (action) {
      'send' => 'draft',
      'reopen' => 'declined',
      _ => 'sent',
    };
    if (quote['status'] != from) return _json({'message': 'Wrong state.'}, 409);
    switch (action) {
      case 'send':
        final sent = quotes.where((each) => each['number'] != null).length;
        quote.addAll({
          'status': 'sent',
          'number': '2026-${'${sent + 1}'.padLeft(4, '0')}',
          'sent_on': '2026-12-14',
        });
      case 'accept':
        final jobId = 'job-${jobs.length + 1}';
        jobs.add({
          'id': jobId,
          'title': quote['title'],
          'description': null,
          'work_notes': null,
          'status': 'planned',
          'starts_at': null,
          'ends_at': null,
          'customer': quote['customer'],
          'site': quote['site'],
          'assignees': <Object>[],
          'checklist': <Object>[],
          'time_entries': <Object>[],
          'materials': <Object>[],
          'photos': <Object>[],
          'signature': null,
        });
        quote.addAll({
          'status': 'accepted',
          'job': {'id': jobId, 'title': quote['title']},
        });
      case 'reopen':
        quote['status'] = 'sent';
      default:
        quote['status'] = 'declined';
    }
    return _json({'data': quote});
  }

  /// Issues like the server: the next number, or what's missing.
  http.Response _issue(String id) {
    final invoice = _invoice(id)!;
    final missing = {
      if (companyDetails['street'] == null || companyDetails['vat_id'] == null)
        'company': ['The company needs its address and a VAT ID or tax number.'],
      if ((invoice['buyer']! as Map)['street'] == null)
        'customer': ['The customer needs a billing address.'],
      if (invoice['service_from'] == null)
        'service_from': ['The invoice needs the date of the work.'],
      if (invoice['vat_treatment'] == 'reverse_charge' &&
          (invoice['buyer']! as Map)['vat_id'] == null)
        'vat_treatment': ['Reverse charge needs both VAT IDs.'],
    };
    if (missing.isNotEmpty) return _json({'message': 'Invalid.', 'errors': missing}, 422);
    final issued = invoices.where((each) => each['number'] != null).length;
    invoice.addAll({
      'status': 'issued',
      'number': '2026-${'${issued + 1}'.padLeft(4, '0')}',
      'issued_on': '2026-12-14',
      'due_on': '2026-12-28',
    });
    return _json({'data': invoice});
  }

  http.Response _payment(String id, Map<String, dynamic> body) {
    final invoice = _invoice(id)!;
    invoice['paid_on'] = body['paid_on'];
    invoice['status'] = body['paid_on'] == null ? 'issued' : 'paid';
    return _json({'data': invoice});
  }

  /// Cancels like the server: a credit note with the next number and the same lines.
  http.Response _cancel(String id) {
    final invoice = _invoice(id)!;
    if (!['issued', 'paid'].contains(invoice['status']) || invoice['credit_note_for'] != null) {
      return _json({'message': 'Wrong state.'}, 409);
    }
    final number =
        '2026-${'${invoices.where((each) => each['number'] != null).length + 1}'.padLeft(4, '0')}';
    final credit = <String, Object?>{
      ...invoice,
      'id': 'credit-$id',
      'status': 'issued',
      'overdue': false,
      'number': number,
      'job': null,
      'issued_on': '2026-12-14',
      'due_on': '2026-12-14',
      'paid_on': null,
      'credit_note_for': {'id': id, 'number': invoice['number'], 'issued_on': invoice['issued_on']},
      'cancelled_by': null,
    };
    invoices.add(credit);
    invoice.addAll({
      'status': 'cancelled',
      'overdue': false,
      'cancelled_by': {'id': credit['id'], 'number': number},
    });
    return _json({'data': credit}, 201);
  }

  /// Saves the company's details like the server: IBAN in capitals without spaces.
  http.Response _saveCompany(Map<String, dynamic> body) {
    if (body['iban'] case final String iban when iban.length < 15) {
      return _json({
        'message': 'Invalid.',
        'errors': {
          'iban': ['The iban field format is invalid.'],
        },
      }, 422);
    }
    companyDetails.addAll({
      ...body,
      if (body['iban'] case final String iban) 'iban': iban.replaceAll(' ', '').toUpperCase(),
    });
    return _json({'data': companyDetails});
  }

  /// The PDFs the app handed to the platform to share or save, with their file names.
  final sharedPdfs = <(Uint8List, String)>[];

  /// Phone numbers and email addresses the app opened, and whether the device could.
  final openedLinks = <Uri>[];
  bool canOpenLinks = true;

  /// XML files the app saved, such as e-invoices, with their names.
  final savedXml = <(String, String)>[];

  /// Uploaded photos (`photo-<id>`) and signatures (`signature-<job id>`).
  final files = <String, Uint8List>{};

  http.Response _savePhoto(String jobId, Map<String, dynamic> body, Map<String, Object?> user) {
    final job = jobs.where((each) => each['id'] == jobId).firstOrNull;
    if (job == null || !_visibleTo(job, user)) return _json({'message': 'Not found.'}, 404);
    if (body['photo'] is! Uint8List) {
      return validationError({'photo': 'The photo field must be an image.'});
    }
    files['photo-${body['id']}'] = body['photo'] as Uint8List;
    job['photos'] = [
      ...(job['photos']! as List).where((photo) => (photo as Map)['id'] != body['id']),
      {
        'id': body['id'],
        'user': {'id': user['id'], 'name': user['name']},
        'taken_at': body['taken_at'],
      },
    ];
    return _json({'data': job});
  }

  http.Response _deletePhoto(String id) {
    for (final job in jobs) {
      job['photos'] = [...(job['photos']! as List).where((photo) => (photo as Map)['id'] != id)];
    }
    files.remove('photo-$id');
    return http.Response('', 204);
  }

  http.Response _sign(String jobId, Map<String, dynamic> body) {
    final job = jobs.firstWhere((each) => each['id'] == jobId);
    if (body['signature'] is! Uint8List) {
      return validationError({'signature': 'The signature field must be an image.'});
    }
    files['signature-$jobId'] = body['signature'] as Uint8List;
    job['signature'] = {'name': body['name'], 'signed_at': body['signed_at']};
    return _json({'data': job});
  }

  http.Response _file(Uint8List? bytes) => bytes == null
      ? _json({'message': 'Not found.'}, 404)
      : http.Response.bytes(bytes, 200, headers: {'content-type': 'image/png'});

  /// The fields of a multipart form; files come as their bytes.
  static Map<String, dynamic> _formFields(http.Request request) {
    final boundary = request.headers['content-type']!.split('boundary=').last;
    final body = latin1.decode(request.bodyBytes);
    final fields = <String, dynamic>{};
    for (final part in body.split('--$boundary')) {
      final split = part.indexOf('\r\n\r\n');
      if (split < 0) continue;
      final headers = part.substring(0, split);
      final value = part.substring(split + 4, part.length - 2); // without the closing CRLF
      final name = RegExp(r'name="([^"]*)"').firstMatch(headers)!.group(1)!;
      // As in Laravel, a text field wins over a file of the same name.
      if (headers.contains('filename=')) {
        fields.putIfAbsent(name, () => Uint8List.fromList(latin1.encode(value)));
      } else {
        fields[name] = utf8.decode(latin1.encode(value));
      }
    }
    return fields;
  }

  http.Response _jobs(Map<String, String> query, Map<String, Object?> user) {
    final unscheduled = query['unscheduled'] != null;
    final from = unscheduled ? null : DateTime.parse(query['from']!);
    final to = unscheduled ? null : DateTime.parse(query['to']!);
    final found =
        jobs.where((job) {
          final assigned = (job['assignees']! as List).any(
            (person) => (person as Map)['id'] == user['id'],
          );
          if (user['role'] == 'worker' && !assigned) return false;
          final startsAt = job['starts_at'] as String?;
          if (unscheduled || startsAt == null) return unscheduled && startsAt == null;
          final start = DateTime.parse(startsAt);
          return !start.isBefore(from!) && start.isBefore(to!);
        }).toList()..sort(
          (a, b) => '${a['starts_at']}${a['title']}'.compareTo('${b['starts_at']}${b['title']}'),
        );
    return _json(_page(found, 1, 100));
  }

  http.Response _customers(Map<String, String> query) {
    final q = (query['q'] ?? '').toLowerCase();
    final found =
        customers
            .where((customer) => (customer['name']! as String).toLowerCase().contains(q))
            .toList()
          ..sort((a, b) => (a['name']! as String).compareTo(b['name']! as String));
    final page = int.parse(query['page'] ?? '1');
    final paged = _page(found, page, customersPerPage);
    paged['data'] = [
      for (final customer in paged['data']! as List)
        {
          ...customer as Map,
          'sites_count': sites.where((site) => site['customer_id'] == customer['id']).length,
        },
    ];
    return _json(paged);
  }

  http.Response _customer(String id) {
    final customer = customers.where((each) => each['id'] == id).firstOrNull;
    if (customer == null) return _json({'message': 'Not found.'}, 404);
    return _json({
      'data': {...customer, 'sites': sites.where((site) => site['customer_id'] == id).toList()},
    });
  }

  http.Response _saveCustomer(Map<String, dynamic> body, {String? id}) {
    if ((body['name'] as String? ?? '').isEmpty) {
      return _json({
        'message': 'Invalid.',
        'errors': {
          'name': ['The name field is required.'],
        },
      }, 422);
    }
    id ??= 'cust-${customers.length + 1}';
    customers.removeWhere((each) => each['id'] == id);
    customers.add({
      'id': id,
      'name': body['name'],
      'email': body['email'],
      'phone': body['phone'],
      'notes': body['notes'],
      'street': body['street'],
      'postal_code': body['postal_code'],
      'city': body['city'],
      'country': body['country'],
      'vat_id': body['vat_id'],
      'buyer_reference': body['buyer_reference'],
      'peppol_id': body['peppol_id'],
    });
    return _customer(id);
  }

  http.Response _saveSite(Map<String, dynamic> body, {String? id, String? customerId}) {
    customerId ??= sites.firstWhere((each) => each['id'] == id)['customer_id']! as String;
    id ??= 'site-${sites.length + 1}';
    sites.removeWhere((each) => each['id'] == id);
    final site = {
      'id': id,
      'customer_id': customerId,
      'notes': null,
      'latitude': null,
      'longitude': null,
      ...body,
    };
    sites.add(site);
    return _json({'data': site}, 201);
  }

  http.Response _saveJob(Map<String, dynamic> body, {String? id}) {
    final site = sites.firstWhere((each) => each['id'] == body['site_id']);
    final customer = customers.firstWhere((each) => each['id'] == body['customer_id']);
    final assigneeIds = (body['assignee_ids'] as List).cast<int>();
    id ??= 'job-${jobs.length + 1}';
    final before = jobs.where((each) => each['id'] == id).firstOrNull;
    final ticked = {
      for (final item in (before?['checklist'] as List? ?? []).cast<Map>())
        item['id']: item['done'],
    };
    jobs.removeWhere((each) => each['id'] == id);
    final job = {
      'id': id,
      'title': body['title'],
      'description': body['description'],
      'work_notes': before?['work_notes'],
      'status': body['status'],
      'starts_at': body['starts_at'],
      'ends_at': body['ends_at'],
      'customer': {'id': customer['id'], 'name': customer['name']},
      'site': site,
      'assignees': [
        for (final person in team)
          if (assigneeIds.contains(person['id'])) {'id': person['id'], 'name': person['name']},
      ],
      'checklist': [
        for (final (index, item) in (body['checklist'] as List).cast<Map>().indexed)
          {
            'id': item['id'] ?? '$id-new-${index + 1}',
            'label': item['label'],
            'done': ticked[item['id']] ?? false,
          },
      ],
      'time_entries': before?['time_entries'] ?? <Object>[],
      'materials': before?['materials'] ?? <Object>[],
      'photos': before?['photos'] ?? <Object>[],
      'signature': before?['signature'],
    };
    jobs.add(job);
    return _json({'data': job}, 201);
  }

  http.Response? _inUse(String kind, String id) =>
      jobs.any((job) => (job[kind]! as Map)['id'] == id)
      ? _json({'message': "This $kind has jobs, so it can't be deleted."}, 409)
      : null;

  http.Response _one(List<Map<String, Object?>> records, String id) {
    final record = records.where((each) => each['id'] == id).firstOrNull;
    return record == null ? _json({'message': 'Not found.'}, 404) : _json({'data': record});
  }

  http.Response _delete(List<Map<String, Object?>> records, String id) {
    records.removeWhere((each) => each['id'] == id);
    return http.Response('', 204);
  }

  Map<String, Object?> _page(List<Map<String, Object?>> all, int page, int perPage) {
    final lastPage = all.isEmpty ? 1 : (all.length / perPage).ceil();
    final items = all.skip((page - 1) * perPage).take(perPage).toList();
    return {
      'data': items,
      'links': {'first': null, 'last': null, 'prev': null, 'next': null},
      'meta': {
        'current_page': page,
        'from': items.isEmpty ? null : (page - 1) * perPage + 1,
        'last_page': lastPage,
        'links': <Object>[],
        'path': 'http://server.test/api',
        'per_page': perPage,
        'to': items.isEmpty ? null : (page - 1) * perPage + items.length,
        'total': all.length,
      },
    };
  }

  /// A Laravel validation error with one message per field.
  static http.Response validationError(Map<String, String> errors) => _json({
    'message': 'Invalid.',
    'errors': {
      for (final MapEntry(:key, :value) in errors.entries) key: [value],
    },
  }, 422);

  static http.Response serverError() => _json({'message': 'Server Error'}, 500);

  static http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// A stand-in for Firebase Cloud Messaging on an Android phone.
class FakePush implements PushMessaging {
  FakePush({this.permission, this.answer = true, this.launchJobId});

  /// Whether notifications are allowed: null until the person is asked.
  bool? permission;

  /// What the person answers when asked.
  final bool answer;

  /// The job of the notification that started the app.
  final String? launchJobId;

  String deviceToken = 'fcm-token-1';
  int asked = 0;
  bool forgotten = false;
  final refreshed = StreamController<String>.broadcast();
  final tapped = StreamController<String>.broadcast();

  @override
  sl.PushTokenStoreRequestPlatformEnum get platform => sl.PushTokenStoreRequestPlatformEnum.android;

  @override
  Future<bool?> allowed() async => permission;

  @override
  Future<bool> askPermission() async {
    asked++;
    if (answer) permission = true; // A "no" stays as it was set: for good, or not on Android.
    return answer;
  }

  @override
  Future<String?> token() async => deviceToken;

  @override
  Stream<String> get tokenRefreshed => refreshed.stream;

  @override
  Stream<String> get openedJobIds => tapped.stream;

  @override
  Future<String?> openedJobIdAtLaunch() async => launchJobId;

  @override
  Future<void> forget() async => forgotten = true;
}

/// A stand-in for Reverb: takes the app's connections and sends it events.
class FakeLive {
  static const socketId = '1234.5678';

  /// Where the app connected to, each time.
  final urls = <Uri>[];

  /// What the app sent on the current connection.
  final sent = <Map<String, dynamic>>[];

  /// While true, connecting fails.
  bool down = false;

  StreamChannelController<dynamic>? _connection;

  Future<StreamChannel<dynamic>> connect(Uri url) async {
    urls.add(url);
    if (down) throw WebSocketChannelException('Connection refused');
    final connection = StreamChannelController<dynamic>();
    _connection = connection;
    sent.clear();
    connection.foreign.stream.listen(
      (message) => sent.add(jsonDecode(message as String) as Map<String, dynamic>),
      // The app hung up: the server closes its side too.
      onDone: () => unawaited(connection.foreign.sink.close()),
    );
    connection.foreign.sink.add(
      jsonEncode({
        'event': 'pusher:connection_established',
        'data': jsonEncode({'socket_id': socketId, 'activity_timeout': 30}),
      }),
    );
    return connection.local;
  }

  /// The channels the app subscribed to, with their signatures.
  Map<String, String> get subscriptions => {
    for (final message in sent)
      if (message['event'] == 'pusher:subscribe')
        message['data']['channel'] as String: message['data']['auth'] as String,
  };

  /// Sends [event] on [channel], as Laravel broadcasts it.
  void send(String channel, String event, Map<String, Object?> data) => _connection!.foreign.sink
      .add(jsonEncode({'event': event, 'channel': channel, 'data': jsonEncode(data)}));

  void ping() => _connection!.foreign.sink.add(jsonEncode({'event': 'pusher:ping', 'data': {}}));

  /// The server goes away.
  Future<void> drop() => _connection!.foreign.sink.close();
}

/// A real PNG of one pixel.
final onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// A database in memory, standing in for the one on the device.
AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Starts the app against [server]. Narrow screens get the phone layout.
///
/// Pass the same [database] again to start the app a second time on the same device.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeServer server,
  required MemoryTokenStore tokens,
  Locale? locale,
  Size size = const Size(1000, 800), // Wide, but one screen at a time; see navigation_test.dart.
  AppDatabase? database,
  PushMessaging? push,
}) async {
  await tester.pumpWidget(const SizedBox.shrink()); // A fresh start, as after closing the app.
  if (locale != null) tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiProvider.overrideWithValue(
          Api(baseUrl: 'http://server.test', httpClient: server.client),
        ),
        tokenStoreProvider.overrideWithValue(tokens),
        clockProvider.overrideWithValue(() => today),
        databaseProvider.overrideWithValue(database ?? memoryDatabase()),
        mapTilesProvider.overrideWithValue(() => const SizedBox.shrink()),
        liveSocketProvider.overrideWithValue(server.live.connect),
        pushMessagingProvider.overrideWithValue(push),
        openLinkProvider.overrideWithValue((link) async {
          server.openedLinks.add(link);
          return server.canOpenLinks;
        }),
        sharePdfProvider.overrideWithValue(
          (pdf, fileName) async => server.sharedPdfs.add((pdf, fileName)),
        ),
        saveXmlProvider.overrideWithValue(
          (xml, name) async => server.savedXml.add((utf8.decode(xml), name)),
        ),
        pickPhotoProvider.overrideWithValue(
          (source) async => XFile.fromData(onePixelPng, name: 'board.png'),
        ),
        recorderProvider.overrideWithValue(() => server.recorder),
      ],
      child: const SitelineApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> signIn(
  WidgetTester tester, {
  String email = 'owner@example.com',
  String password = 'right-password',
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
}

/// Starts the app already signed in as the owner, or as a worker.
Future<void> pumpSignedIn(
  WidgetTester tester,
  FakeServer server, {
  bool worker = false,
  Size size = const Size(1000, 800), // Wide, but one screen at a time; see navigation_test.dart.
  AppDatabase? database,
  MemoryTokenStore? tokens,
  PushMessaging? push,
}) => pumpApp(
  tester,
  server: server,
  tokens: tokens ?? (MemoryTokenStore()..token = worker ? 'token-2' : 'token-1'),
  size: size,
  database: database,
  push: push,
);

/// Taps the form's Save button, scrolling to it first.
Future<void> tapSave(WidgetTester tester) async {
  // Leave the text field first, as a tap elsewhere would; a focused field scrolls back to itself.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final save = find.widgetWithText(FilledButton, 'Save');
  final form = find.descendant(of: find.byType(Form), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(save, 200, scrollable: form); // builds it
  await tester.ensureVisible(save); // brings it on screen
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

/// A widget test that closes the app at the end, so the database's live queries wind down.
void appTest(String description, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

/// A microphone that "records" [audio], or isn't allowed when [allowed] is false.
class FakeRecorder implements Recorder {
  bool allowed = true;
  bool recording = false;
  bool cancelled = false;
  final audio = Uint8List.fromList(utf8.encode('RIFF-fake-recording'));
  final loudness = StreamController<double>.broadcast();

  @override
  Stream<double> get levels => loudness.stream;

  @override
  Future<bool> start() async => recording = allowed;

  @override
  Future<Uint8List> stop() async {
    recording = false;
    return audio;
  }

  @override
  Future<void> cancel() async {
    recording = false;
    cancelled = true;
  }
}
