//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ApiClient {
  ApiClient({this.basePath = 'http://localhost:8100/api', this.authentication,});

  final String basePath;
  final Authentication? authentication;

  var _client = Client();
  final _defaultHeaderMap = <String, String>{};

  /// Returns the current HTTP [Client] instance to use in this class.
  ///
  /// The return value is guaranteed to never be null.
  Client get client => _client;

  /// Requests to use a new HTTP [Client] in this class.
  set client(Client newClient) {
    _client = newClient;
  }

  Map<String, String> get defaultHeaderMap => _defaultHeaderMap;

  void addDefaultHeader(String key, String value) {
     _defaultHeaderMap[key] = value;
  }

  // We don't use a Map<String, String> for queryParams.
  // If collectionFormat is 'multi', a key might appear multiple times.
  Future<Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType, {
    Future<void>? abortTrigger,
  }) async {
    await authentication?.applyToParams(queryParams, headerParams);

    headerParams.addAll(_defaultHeaderMap);
    if (contentType != null) {
      headerParams['Content-Type'] = contentType;
    }

    final urlEncodedQueryParams = queryParams.map((param) => '$param');
    final queryString = urlEncodedQueryParams.isNotEmpty ? '?${urlEncodedQueryParams.join('&')}' : '';
    final uri = Uri.parse('$basePath$path$queryString');

    try {
      // Special case for uploading a single file which isn't a 'multipart/form-data'.
      if (
        body is MultipartFile && (contentType == null ||
        !contentType.toLowerCase().startsWith('multipart/form-data'))
      ) {
        final request = AbortableStreamedRequest(method, uri, abortTrigger: abortTrigger);
        request.headers.addAll(headerParams);
        request.contentLength = body.length;
        body.finalize().listen(
          request.sink.add,
          onDone: request.sink.close,
          // ignore: avoid_types_on_closure_parameters
          onError: (Object error, StackTrace trace) => request.sink.close(),
          cancelOnError: true,
        );
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      if (body is MultipartRequest) {
        final request = AbortableMultipartRequest(method, uri, abortTrigger: abortTrigger);
        request.fields.addAll(body.fields);
        request.files.addAll(body.files);
        request.headers.addAll(body.headers);
        request.headers.addAll(headerParams);
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      final msgBody = contentType == 'application/x-www-form-urlencoded'
        ? formParams
        : await serializeAsync(body);
      final nullableHeaderParams = headerParams.isEmpty ? null : headerParams;

      final request = AbortableRequest(method, uri, abortTrigger: abortTrigger);
      if (nullableHeaderParams != null) {
        request.headers.addAll(nullableHeaderParams);
      }
      if (msgBody is String && msgBody.isNotEmpty) {
        request.body = msgBody;
      } else if (msgBody is List<int> && msgBody.isNotEmpty) {
        request.bodyBytes = msgBody;
      } else if (msgBody is Map<String, String>) {
        request.bodyFields = msgBody;
      }
      final response = await _client.send(request);
      return Response.fromStream(response);
    } on SocketException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }
  }

  Future<dynamic> deserializeAsync(String value, String targetType, {bool growable = false,}) async =>
    // ignore: deprecated_member_use_from_same_package
    deserialize(value, targetType, growable: growable);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use deserializeAsync() instead.')
  dynamic deserialize(String value, String targetType, {bool growable = false,}) {
    // Remove all spaces. Necessary for regular expressions as well.
    targetType = targetType.replaceAll(' ', ''); // ignore: parameter_assignments

    // If the expected target type is String, nothing to do...
    return targetType == 'String'
      ? value
      : fromJson(json.decode(value), targetType, growable: growable);
  }

  // ignore: deprecated_member_use_from_same_package
  Future<String> serializeAsync(Object? value) async => serialize(value);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use serializeAsync() instead.')
  String serialize(Object? value) => value == null ? '' : json.encode(value);

  /// Returns a native instance of an OpenAPI class matching the [specified type][targetType].
  static dynamic fromJson(dynamic value, String targetType, {bool growable = false,}) {
    try {
      switch (targetType) {
        case 'String':
          return value is String ? value : value.toString();
        case 'int':
          return value is int ? value : int.parse('$value');
        case 'double':
          return value is double ? value : double.parse('$value');
        case 'bool':
          if (value is bool) {
            return value;
          }
          final valueString = '$value'.toLowerCase();
          return valueString == 'true' || valueString == '1';
        case 'DateTime':
          return value is DateTime ? value : DateTime.tryParse(value);
        case 'AuthLogin200Response':
          return AuthLogin200Response.fromJson(value);
        case 'AuthLogin200ResponseUser':
          return AuthLogin200ResponseUser.fromJson(value);
        case 'AuthLogin429Response':
          return AuthLogin429Response.fromJson(value);
        case 'AuthLoginRequest':
          return AuthLoginRequest.fromJson(value);
        case 'AuthMe200Response':
          return AuthMe200Response.fromJson(value);
        case 'ChecklistItem200Response':
          return ChecklistItem200Response.fromJson(value);
        case 'ChecklistItemRequest':
          return ChecklistItemRequest.fromJson(value);
        case 'CompanyDetailsResource':
          return CompanyDetailsResource.fromJson(value);
        case 'CompanyRequest':
          return CompanyRequest.fromJson(value);
        case 'CompanyResource':
          return CompanyResource.fromJson(value);
        case 'CompanyShow200Response':
          return CompanyShow200Response.fromJson(value);
        case 'CustomerRequest':
          return CustomerRequest.fromJson(value);
        case 'CustomerResource':
          return CustomerResource.fromJson(value);
        case 'CustomersDestroy409Response':
          return CustomersDestroy409Response.fromJson(value);
        case 'CustomersIndex200Response':
          return CustomersIndex200Response.fromJson(value);
        case 'CustomersIndex200ResponseLinks':
          return CustomersIndex200ResponseLinks.fromJson(value);
        case 'CustomersIndex200ResponseMeta':
          return CustomersIndex200ResponseMeta.fromJson(value);
        case 'CustomersIndex200ResponseMetaLinksInner':
          return CustomersIndex200ResponseMetaLinksInner.fromJson(value);
        case 'CustomersStore201Response':
          return CustomersStore201Response.fromJson(value);
        case 'CustomersStore201ResponseData':
          return CustomersStore201ResponseData.fromJson(value);
        case 'InlineObject':
          return InlineObject.fromJson(value);
        case 'InvoicePaymentRequest':
          return InvoicePaymentRequest.fromJson(value);
        case 'InvoiceRequest':
          return InvoiceRequest.fromJson(value);
        case 'InvoiceRequestLinesInner':
          return InvoiceRequestLinesInner.fromJson(value);
        case 'InvoiceResource':
          return InvoiceResource.fromJson(value);
        case 'InvoiceResourceBuyer':
          return InvoiceResourceBuyer.fromJson(value);
        case 'InvoiceResourceCustomer':
          return InvoiceResourceCustomer.fromJson(value);
        case 'InvoiceResourceJob':
          return InvoiceResourceJob.fromJson(value);
        case 'InvoiceResourceLinesInner':
          return InvoiceResourceLinesInner.fromJson(value);
        case 'InvoiceResourceSeller':
          return InvoiceResourceSeller.fromJson(value);
        case 'InvoiceResourceVatRatesInner':
          return InvoiceResourceVatRatesInner.fromJson(value);
        case 'InvoiceStatus':
          return InvoiceStatusTypeTransformer().decode(value);
        case 'InvoicesIndex200Response':
          return InvoicesIndex200Response.fromJson(value);
        case 'InvoicesShow200Response':
          return InvoicesShow200Response.fromJson(value);
        case 'JobDictation200Response':
          return JobDictation200Response.fromJson(value);
        case 'JobDictation200ResponseData':
          return JobDictation200ResponseData.fromJson(value);
        case 'JobDictation200ResponseDataMaterialsInner':
          return JobDictation200ResponseDataMaterialsInner.fromJson(value);
        case 'JobDictation200ResponseDataMaterialsInnerUnit':
          return JobDictation200ResponseDataMaterialsInnerUnit.fromJson(value);
        case 'JobDictation503Response':
          return JobDictation503Response.fromJson(value);
        case 'JobDictation503ResponseAnyOf':
          return JobDictation503ResponseAnyOf.fromJson(value);
        case 'JobDictation503ResponseAnyOf1':
          return JobDictation503ResponseAnyOf1.fromJson(value);
        case 'JobInvoiceRequest':
          return JobInvoiceRequest.fromJson(value);
        case 'JobPhotoStore200Response':
          return JobPhotoStore200Response.fromJson(value);
        case 'JobStatus':
          return JobStatusTypeTransformer().decode(value);
        case 'JobStatusRequest':
          return JobStatusRequest.fromJson(value);
        case 'JobWorkNotesRequest':
          return JobWorkNotesRequest.fromJson(value);
        case 'JobsIndex200Response':
          return JobsIndex200Response.fromJson(value);
        case 'Live200Response':
          return Live200Response.fromJson(value);
        case 'MaterialsUpdateRequest':
          return MaterialsUpdateRequest.fromJson(value);
        case 'NotificationIndex200Response':
          return NotificationIndex200Response.fromJson(value);
        case 'NotificationResource':
          return NotificationResource.fromJson(value);
        case 'PushTokenStoreRequest':
          return PushTokenStoreRequest.fromJson(value);
        case 'QuoteRequest':
          return QuoteRequest.fromJson(value);
        case 'QuoteResource':
          return QuoteResource.fromJson(value);
        case 'QuoteResourceJob':
          return QuoteResourceJob.fromJson(value);
        case 'QuoteStatus':
          return QuoteStatusTypeTransformer().decode(value);
        case 'QuotesIndex200Response':
          return QuotesIndex200Response.fromJson(value);
        case 'QuotesStore201Response':
          return QuotesStore201Response.fromJson(value);
        case 'Role':
          return RoleTypeTransformer().decode(value);
        case 'SiteRequest':
          return SiteRequest.fromJson(value);
        case 'SiteResource':
          return SiteResource.fromJson(value);
        case 'SiteStore201Response':
          return SiteStore201Response.fromJson(value);
        case 'Sync200Response':
          return Sync200Response.fromJson(value);
        case 'TeamIndex200Response':
          return TeamIndex200Response.fromJson(value);
        case 'TimeEntriesUpdateRequest':
          return TimeEntriesUpdateRequest.fromJson(value);
        case 'Unit':
          return UnitTypeTransformer().decode(value);
        case 'UserResource':
          return UserResource.fromJson(value);
        case 'WorkOrderRequest':
          return WorkOrderRequest.fromJson(value);
        case 'WorkOrderRequestChecklistInner':
          return WorkOrderRequestChecklistInner.fromJson(value);
        case 'WorkOrderResource':
          return WorkOrderResource.fromJson(value);
        case 'WorkOrderResourceAssigneesInner':
          return WorkOrderResourceAssigneesInner.fromJson(value);
        case 'WorkOrderResourceChecklistInner':
          return WorkOrderResourceChecklistInner.fromJson(value);
        case 'WorkOrderResourceMaterialsInner':
          return WorkOrderResourceMaterialsInner.fromJson(value);
        case 'WorkOrderResourcePhotosInner':
          return WorkOrderResourcePhotosInner.fromJson(value);
        case 'WorkOrderResourceSignature':
          return WorkOrderResourceSignature.fromJson(value);
        case 'WorkOrderResourceTimeEntriesInner':
          return WorkOrderResourceTimeEntriesInner.fromJson(value);
        default:
          dynamic match;
          if (value is List && (match = _regList.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toList(growable: growable);
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toSet();
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)?.group(1)) != null) {
            return Map<String, dynamic>.fromIterables(
              value.keys.cast<String>(),
              value.values.map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,)),
            );
          }
      }
    } on Exception catch (error, trace) {
      throw ApiException.withInner(HttpStatus.internalServerError, 'Exception during deserialization.', error, trace,);
    }
    throw ApiException(HttpStatus.internalServerError, 'Could not find a suitable class for deserialization',);
  }
}

/// Primarily intended for use in an isolate.
class DeserializationMessage {
  const DeserializationMessage({
    required this.json,
    required this.targetType,
    this.growable = false,
  });

  /// The JSON value to deserialize.
  final String json;

  /// Target type to deserialize to.
  final String targetType;

  /// Whether to make deserialized lists or maps growable.
  final bool growable;
}

/// Primarily intended for use in an isolate.
Future<dynamic> decodeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : json.decode(message.json);
}

/// Primarily intended for use in an isolate.
Future<dynamic> deserializeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : ApiClient.fromJson(
        json.decode(message.json),
        targetType,
        growable: message.growable,
      );
}

/// Primarily intended for use in an isolate.
Future<String> serializeAsync(Object? value) async => value == null ? '' : json.encode(value);
