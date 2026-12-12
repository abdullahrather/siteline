//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class CustomerApi {
  CustomerApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Customers with jobs stay, so the job history keeps its customer
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] customer (required):
  ///   The customer ID
  Future<Response> customersDestroyWithHttpInfo(String customer, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/customers/{customer}'
      .replaceAll('{customer}', customer);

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

  /// Customers with jobs stay, so the job history keeps its customer
  ///
  /// Parameters:
  ///
  /// * [String] customer (required):
  ///   The customer ID
  Future<void> customersDestroy(String customer, { Future<void>? abortTrigger, }) async {
    final response = await customersDestroyWithHttpInfo(customer, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Customers by name, 50 a page. `q` searches name, email and phone
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] q:
  ///
  /// * [int] page:
  Future<Response> customersIndexWithHttpInfo({ String? q, int? page, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/customers';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (q != null) {
      queryParams.addAll(_queryParams('', 'q', q));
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

  /// Customers by name, 50 a page. `q` searches name, email and phone
  ///
  /// Parameters:
  ///
  /// * [String] q:
  ///
  /// * [int] page:
  Future<CustomersIndex200Response?> customersIndex({ String? q, int? page, Future<void>? abortTrigger, }) async {
    final response = await customersIndexWithHttpInfo(q: q, page: page, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomersIndex200Response',) as CustomersIndex200Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /customers/{customer}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] customer (required):
  ///   The customer ID
  Future<Response> customersShowWithHttpInfo(String customer, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/customers/{customer}'
      .replaceAll('{customer}', customer);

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
  /// * [String] customer (required):
  ///   The customer ID
  Future<CustomersStore201Response?> customersShow(String customer, { Future<void>? abortTrigger, }) async {
    final response = await customersShowWithHttpInfo(customer, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomersStore201Response',) as CustomersStore201Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /customers' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [CustomerRequest] customerRequest (required):
  Future<Response> customersStoreWithHttpInfo(CustomerRequest customerRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/customers';

    // ignore: prefer_final_locals
    Object? postBody = customerRequest;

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
  /// * [CustomerRequest] customerRequest (required):
  Future<CustomersStore201Response?> customersStore(CustomerRequest customerRequest, { Future<void>? abortTrigger, }) async {
    final response = await customersStoreWithHttpInfo(customerRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomersStore201Response',) as CustomersStore201Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'PUT /customers/{customer}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] customer (required):
  ///   The customer ID
  ///
  /// * [CustomerRequest] customerRequest (required):
  Future<Response> customersUpdateWithHttpInfo(String customer, CustomerRequest customerRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/customers/{customer}'
      .replaceAll('{customer}', customer);

    // ignore: prefer_final_locals
    Object? postBody = customerRequest;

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

  /// Parameters:
  ///
  /// * [String] customer (required):
  ///   The customer ID
  ///
  /// * [CustomerRequest] customerRequest (required):
  Future<CustomersStore201Response?> customersUpdate(String customer, CustomerRequest customerRequest, { Future<void>? abortTrigger, }) async {
    final response = await customersUpdateWithHttpInfo(customer, customerRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CustomersStore201Response',) as CustomersStore201Response;
    
    }
    return null;
  }
}
