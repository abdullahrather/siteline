//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class QuoteApi {
  QuoteApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The customer accepted a sent quote: makes the job, planned and not scheduled yet
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<Response> quoteAcceptWithHttpInfo(String quote, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes/{quote}/accept'
      .replaceAll('{quote}', quote);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// The customer accepted a sent quote: makes the job, planned and not scheduled yet
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<QuotesStore201Response?> quoteAccept(String quote, { Future<void>? abortTrigger, }) async {
    final response = await quoteAcceptWithHttpInfo(quote, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesStore201Response',) as QuotesStore201Response;
    
    }
    return null;
  }

  /// The customer declined a sent quote
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<Response> quoteDeclineWithHttpInfo(String quote, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes/{quote}/decline'
      .replaceAll('{quote}', quote);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// The customer declined a sent quote
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<QuotesStore201Response?> quoteDecline(String quote, { Future<void>? abortTrigger, }) async {
    final response = await quoteDeclineWithHttpInfo(quote, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesStore201Response',) as QuotesStore201Response;
    
    }
    return null;
  }

  /// The customer changed their mind: a declined quote waits for their answer again
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<Response> quoteReopenWithHttpInfo(String quote, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes/{quote}/reopen'
      .replaceAll('{quote}', quote);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// The customer changed their mind: a declined quote waits for their answer again
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<QuotesStore201Response?> quoteReopen(String quote, { Future<void>? abortTrigger, }) async {
    final response = await quoteReopenWithHttpInfo(quote, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesStore201Response',) as QuotesStore201Response;
    
    }
    return null;
  }

  /// Gives a draft the next quote number of the year and today's date, in the company's time zone
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<Response> quoteSendWithHttpInfo(String quote, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes/{quote}/send'
      .replaceAll('{quote}', quote);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Gives a draft the next quote number of the year and today's date, in the company's time zone
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<QuotesStore201Response?> quoteSend(String quote, { Future<void>? abortTrigger, }) async {
    final response = await quoteSendWithHttpInfo(quote, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesStore201Response',) as QuotesStore201Response;
    
    }
    return null;
  }

  /// Only drafts can go; a sent quote keeps its number
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<Response> quotesDestroyWithHttpInfo(String quote, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes/{quote}'
      .replaceAll('{quote}', quote);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Only drafts can go; a sent quote keeps its number
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<void> quotesDestroy(String quote, { Future<void>? abortTrigger, }) async {
    final response = await quotesDestroyWithHttpInfo(quote, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Newest first, 50 a page, optionally only those with one `status`
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [QuoteStatus] status:
  ///
  /// * [int] page:
  Future<Response> quotesIndexWithHttpInfo({ QuoteStatus? status, int? page, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (page != null) {
      queryParams.addAll(_queryParams('', 'page', page));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Newest first, 50 a page, optionally only those with one `status`
  ///
  /// Parameters:
  ///
  /// * [QuoteStatus] status:
  ///
  /// * [int] page:
  Future<QuotesIndex200Response?> quotesIndex({ QuoteStatus? status, int? page, Future<void>? abortTrigger, }) async {
    final response = await quotesIndexWithHttpInfo(status: status, page: page, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesIndex200Response',) as QuotesIndex200Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /quotes/{quote}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<Response> quotesShowWithHttpInfo(String quote, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes/{quote}'
      .replaceAll('{quote}', quote);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  Future<QuotesStore201Response?> quotesShow(String quote, { Future<void>? abortTrigger, }) async {
    final response = await quotesShowWithHttpInfo(quote, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesStore201Response',) as QuotesStore201Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /quotes' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [QuoteRequest] quoteRequest (required):
  Future<Response> quotesStoreWithHttpInfo(QuoteRequest quoteRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes';

    // ignore: prefer_final_locals
    Object? postBody = quoteRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [QuoteRequest] quoteRequest (required):
  Future<QuotesStore201Response?> quotesStore(QuoteRequest quoteRequest, { Future<void>? abortTrigger, }) async {
    final response = await quotesStoreWithHttpInfo(quoteRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesStore201Response',) as QuotesStore201Response;
    
    }
    return null;
  }

  /// Changes a draft
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  ///
  /// * [QuoteRequest] quoteRequest (required):
  Future<Response> quotesUpdateWithHttpInfo(String quote, QuoteRequest quoteRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/quotes/{quote}'
      .replaceAll('{quote}', quote);

    // ignore: prefer_final_locals
    Object? postBody = quoteRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Changes a draft
  ///
  /// Parameters:
  ///
  /// * [String] quote (required):
  ///   The quote ID
  ///
  /// * [QuoteRequest] quoteRequest (required):
  Future<QuotesStore201Response?> quotesUpdate(String quote, QuoteRequest quoteRequest, { Future<void>? abortTrigger, }) async {
    final response = await quotesUpdateWithHttpInfo(quote, quoteRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'QuotesStore201Response',) as QuotesStore201Response;
    
    }
    return null;
  }
}
