//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class InvoiceEInvoiceApi {
  InvoiceEInvoiceApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'GET /invoices/{invoice}/e-invoice' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] invoice (required):
  ///   The invoice ID
  ///
  /// * [String] format (required):
  Future<Response> invoiceEInvoiceWithHttpInfo(String invoice, String format, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/invoices/{invoice}/e-invoice'
      .replaceAll('{invoice}', invoice);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'format', format));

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
  ///
  /// * [String] format (required):
  Future<String?> invoiceEInvoice(String invoice, String format, { Future<void>? abortTrigger, }) async {
    final response = await invoiceEInvoiceWithHttpInfo(invoice, format, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'String',) as String;
    
    }
    return null;
  }
}
