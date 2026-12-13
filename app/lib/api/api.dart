import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:siteline_api/api.dart' as sl;

export 'package:siteline_api/api.dart' show InvoiceStatus, JobStatus, QuoteStatus, Role, Unit;

/// Shorter names for the generated API models.
typedef Me = sl.AuthLogin200ResponseUser;
typedef Member = sl.UserResource;
typedef Customer = sl.CustomerResource;
typedef CustomerInput = sl.CustomerRequest;
typedef Site = sl.SiteResource;
typedef SiteInput = sl.SiteRequest;
typedef Job = sl.WorkOrderResource;
typedef JobInput = sl.WorkOrderRequest;
typedef ChecklistItem = sl.WorkOrderResourceChecklistInner;
typedef ChecklistItemInput = sl.WorkOrderRequestChecklistInner;
typedef TimeEntry = sl.WorkOrderResourceTimeEntriesInner;
typedef JobMaterial = sl.WorkOrderResourceMaterialsInner;
typedef Photo = sl.WorkOrderResourcePhotosInner;
typedef Signature = sl.WorkOrderResourceSignature;
typedef CompanyDetails = sl.CompanyDetailsResource;
typedef CompanyInput = sl.CompanyRequest;
typedef Invoice = sl.InvoiceResource;
typedef InvoiceLine = sl.InvoiceResourceLinesInner;
typedef InvoiceInput = sl.InvoiceRequest;
typedef InvoiceLineInput = sl.InvoiceRequestLinesInner;
typedef Quote = sl.QuoteResource;
typedef QuoteInput = sl.QuoteRequest;
typedef Notice = sl.NotificationResource;
typedef NoticeKind = sl.NotificationResourceKindEnum;

/// Why a request failed, in terms the screens can explain to people.
enum ApiFailure {
  invalidCredentials,
  invalid,
  tooManyAttempts,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  offline,
  server,
}

class ApiException implements Exception {
  const ApiException(this.failure, {this.fieldErrors = const {}});

  final ApiFailure failure;

  /// For [ApiFailure.invalid]: the server's message for each field it rejected.
  final Map<String, String> fieldErrors;

  @override
  String toString() => 'ApiException($failure)';
}

/// The generated client for the Siteline server, carrying this device's token.
class Api {
  Api({required String baseUrl, http.Client? httpClient})
    : client = sl.ApiClient(basePath: '$baseUrl/api', authentication: _DeviceToken()) {
    if (httpClient != null) client.client = httpClient;
  }

  final sl.ApiClient client;

  set token(String? token) => (client.authentication! as _DeviceToken).token = token;

  late final auth = sl.AuthApi(client);
  late final customers = sl.CustomerApi(client);
  late final sites = sl.SiteApi(client);
  late final jobs = sl.WorkOrderApi(client);
  late final team = sl.TeamApi(client);
  late final company = sl.CompanyApi(client);
  late final jobStatus = sl.JobStatusApi(client);
  late final jobWorkNotes = sl.JobWorkNotesApi(client);
  late final checklist = sl.ChecklistItemApi(client);
  late final timeEntries = sl.TimeEntryApi(client);
  late final materials = sl.MaterialApi(client);
  late final photos = sl.JobPhotoApi(client);
  late final signature = sl.JobSignatureApi(client);
  late final report = sl.JobReportApi(client);
  late final invoices = sl.InvoiceApi(client);
  late final jobInvoice = sl.JobInvoiceApi(client);
  late final invoicePdf = sl.InvoicePdfApi(client);
  late final invoiceEInvoice = sl.InvoiceEInvoiceApi(client);
  late final quotes = sl.QuoteApi(client);
  late final quotePdf = sl.QuotePdfApi(client);
  late final sync = sl.SyncApi(client);
  late final live = sl.LiveApi(client);
  late final notifications = sl.NotificationApi(client);
  late final pushTokens = sl.PushTokenApi(client);

  /// Sends a form with one file to [path], such as a photo, and returns the job it was added to.
  ///
  /// The generated upload methods also send a text field named like the file, which Laravel
  /// then validates instead of the file; so the form is built here.
  Future<Job> uploadToJob(String path, Map<String, String> fields, http.MultipartFile file) =>
      call(() async => Job.fromJson(await _postForm(path, fields, file)));

  /// Sends a recording of what someone said about job [jobId], in [language] ("en" or "de");
  /// returns the work notes and materials the server heard in it. Nothing is saved yet.
  Future<sl.JobDictation200ResponseData> dictate(String jobId, String language, Uint8List wav) =>
      call(
        () async => sl.JobDictation200ResponseData.fromJson(
          await _postForm('/jobs/$jobId/dictation', {
            'language': language,
          }, http.MultipartFile.fromBytes('audio', wav, filename: 'dictation.wav')),
        ),
      );

  /// Posts a form with one file to [path] and returns the answer's `data`.
  Future<Object?> _postForm(
    String path,
    Map<String, String> fields,
    http.MultipartFile file,
  ) async {
    final form = http.MultipartRequest('POST', Uri.parse(path))
      ..fields.addAll(fields)
      ..files.add(file);
    final response = await client.invokeAPI(path, 'POST', [], form, {}, {}, null);
    if (response.statusCode >= 400) throw sl.ApiException(response.statusCode, response.body);
    return (jsonDecode(response.body) as Map<String, dynamic>)['data'];
  }

  /// Signs this connection's subscription to a private live channel; returns the signature.
  Future<String> authorizeChannel(String socketId, String channel) => call(() async {
    final response = await client.invokeAPI(
      '/broadcasting/auth',
      'POST',
      [],
      {'socket_id': socketId, 'channel_name': channel},
      {},
      {},
      'application/json',
    );
    if (response.statusCode >= 400) throw sl.ApiException(response.statusCode, response.body);
    return (jsonDecode(response.body) as Map<String, dynamic>)['auth'] as String;
  });

  /// Runs [request] and returns its result. Failures become an [ApiException].
  static Future<T> call<T extends Object>(Future<T?> Function() request) async {
    final T? result;
    try {
      result = await request();
    } on sl.ApiException catch (error) {
      throw _failure(error);
    }
    return result ?? (throw const ApiException(ApiFailure.server));
  }

  /// Runs a [request] for a file, such as a photo, and returns its bytes.
  static Future<Uint8List> bytes(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request();
    } on sl.ApiException catch (error) {
      throw _failure(error);
    }
    if (response.statusCode >= 400) {
      throw _failure(sl.ApiException(response.statusCode, response.body));
    }
    return response.bodyBytes;
  }

  /// Runs a [request] that answers without a body. Failures become an [ApiException].
  static Future<void> send(Future<void> Function() request) async {
    try {
      await request();
    } on sl.ApiException catch (error) {
      throw _failure(error);
    }
  }

  static ApiException _failure(sl.ApiException error) {
    // The generated client reports network errors with the underlying exception attached.
    if (error.innerException != null) return const ApiException(ApiFailure.offline);
    return switch (error.code) {
      401 => const ApiException(ApiFailure.unauthorized),
      403 => const ApiException(ApiFailure.forbidden),
      404 => const ApiException(ApiFailure.notFound),
      409 => const ApiException(ApiFailure.conflict),
      422 => ApiException(ApiFailure.invalid, fieldErrors: _fieldErrors(error.message)),
      429 => const ApiException(ApiFailure.tooManyAttempts),
      _ => const ApiException(ApiFailure.server),
    };
  }

  /// The first message for each field in a Laravel validation response.
  static Map<String, String> _fieldErrors(String? body) {
    try {
      final json = jsonDecode(body ?? '') as Map<String, dynamic>;
      final errors = json['errors'] as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in errors.entries)
          if (value case [final String first, ...]) key: first,
      };
    } on Object {
      return const {};
    }
  }
}

/// Sends the device token, and asks for JSON so errors come back as JSON too.
class _DeviceToken implements sl.Authentication {
  String? token;

  @override
  Future<void> applyToParams(
    List<sl.QueryParam> queryParams,
    Map<String, String> headerParams,
  ) async {
    headerParams['Accept'] = 'application/json';
    if (token != null) headerParams['Authorization'] = 'Bearer $token';
  }
}
