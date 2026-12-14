//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InvoiceApi {
  InvoiceApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Cancels an issued or paid invoice with a credit note (Stornorechnung), which is returned: the next number, today's date, the same lines, and the cancelled invoice's number. The job can then have a new invoice
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<Response> invoiceCancelWithHttpInfo(String invoice, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices/{invoice}/cancel'
      .replaceAll('{invoice}', invoice);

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

  /// Cancels an issued or paid invoice with a credit note (Stornorechnung), which is returned: the next number, today's date, the same lines, and the cancelled invoice's number. The job can then have a new invoice
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<InvoicesShow200Response?> invoiceCancel(String invoice, { Future<void>? abortTrigger, }) async {
    final response = await invoiceCancelWithHttpInfo(invoice, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoicesShow200Response',) as InvoicesShow200Response;
    
    }
    return null;
  }

  /// Issues a draft: gives it the next number, today's date and the due date from the company's payment term. Needs the company's address and VAT ID or tax number, the customer's billing address and at least one line; what's missing comes back as `company`, `customer` or `lines`
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<Response> invoiceIssueWithHttpInfo(String invoice, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices/{invoice}/issue'
      .replaceAll('{invoice}', invoice);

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

  /// Issues a draft: gives it the next number, today's date and the due date from the company's payment term. Needs the company's address and VAT ID or tax number, the customer's billing address and at least one line; what's missing comes back as `company`, `customer` or `lines`
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<InvoicesShow200Response?> invoiceIssue(String invoice, { Future<void>? abortTrigger, }) async {
    final response = await invoiceIssueWithHttpInfo(invoice, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoicesShow200Response',) as InvoicesShow200Response;
    
    }
    return null;
  }

  /// Records the day the invoice was paid, or, with `paid_on` empty, that it wasn't after all
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  ///
  /// * [InvoicePaymentRequest] invoicePaymentRequest:
  Future<Response> invoicePaymentWithHttpInfo(String invoice, { InvoicePaymentRequest? invoicePaymentRequest, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices/{invoice}/payment'
      .replaceAll('{invoice}', invoice);

    // ignore: prefer_final_locals
    Object? postBody = invoicePaymentRequest;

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

  /// Records the day the invoice was paid, or, with `paid_on` empty, that it wasn't after all
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  ///
  /// * [InvoicePaymentRequest] invoicePaymentRequest:
  Future<InvoicesShow200Response?> invoicePayment(String invoice, { InvoicePaymentRequest? invoicePaymentRequest, Future<void>? abortTrigger, }) async {
    final response = await invoicePaymentWithHttpInfo(invoice, invoicePaymentRequest: invoicePaymentRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoicesShow200Response',) as InvoicesShow200Response;
    
    }
    return null;
  }

  /// Only drafts can go; an issued invoice keeps its number for good
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<Response> invoicesDestroyWithHttpInfo(String invoice, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices/{invoice}'
      .replaceAll('{invoice}', invoice);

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

  /// Only drafts can go; an issued invoice keeps its number for good
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<void> invoicesDestroy(String invoice, { Future<void>? abortTrigger, }) async {
    final response = await invoicesDestroyWithHttpInfo(invoice, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Newest first, 50 a page. `status` shows only drafts, issued (unpaid) or paid ones
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [InvoiceStatus] status:
  ///
  /// * [int] page:
  Future<Response> invoicesIndexWithHttpInfo({ InvoiceStatus? status, int? page, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices';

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

  /// Newest first, 50 a page. `status` shows only drafts, issued (unpaid) or paid ones
  ///
  /// Parameters:
  ///
  /// * [InvoiceStatus] status:
  ///
  /// * [int] page:
  Future<InvoicesIndex200Response?> invoicesIndex({ InvoiceStatus? status, int? page, Future<void>? abortTrigger, }) async {
    final response = await invoicesIndexWithHttpInfo(status: status, page: page, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoicesIndex200Response',) as InvoicesIndex200Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /invoices/{invoice}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<Response> invoicesShowWithHttpInfo(String invoice, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices/{invoice}'
      .replaceAll('{invoice}', invoice);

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
  /// * [String] invoice (required):
  ///   The invoice ID
  Future<InvoicesShow200Response?> invoicesShow(String invoice, { Future<void>? abortTrigger, }) async {
    final response = await invoicesShowWithHttpInfo(invoice, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoicesShow200Response',) as InvoicesShow200Response;
    
    }
    return null;
  }

  /// Changes a draft: its title, currency and lines
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  ///
  /// * [InvoiceRequest] invoiceRequest (required):
  Future<Response> invoicesUpdateWithHttpInfo(String invoice, InvoiceRequest invoiceRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices/{invoice}'
      .replaceAll('{invoice}', invoice);

    // ignore: prefer_final_locals
    Object? postBody = invoiceRequest;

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

  /// Changes a draft: its title, currency and lines
  ///
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  ///
  /// * [InvoiceRequest] invoiceRequest (required):
  Future<InvoicesShow200Response?> invoicesUpdate(String invoice, InvoiceRequest invoiceRequest, { Future<void>? abortTrigger, }) async {
    final response = await invoicesUpdateWithHttpInfo(invoice, invoiceRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'InvoicesShow200Response',) as InvoicesShow200Response;
    
    }
    return null;
  }
}
