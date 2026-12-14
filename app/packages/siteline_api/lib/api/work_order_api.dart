//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class WorkOrderApi {
  WorkOrderApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Jobs with an invoice stay, so the invoice keeps its job
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  Future<Response> jobsDestroyWithHttpInfo(String job, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs/{job}'
      .replaceAll('{job}', job);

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

  /// Jobs with an invoice stay, so the invoice keeps its job
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  Future<void> jobsDestroy(String job, { Future<void>? abortTrigger, }) async {
    final response = await jobsDestroyWithHttpInfo(job, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Jobs by start time, 100 a page, with optional filters
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [JobStatus] status:
  ///
  /// * [String] customerId:
  ///
  /// * [int] assigneeId:
  ///
  /// * [String] unscheduled:
  ///   Only jobs without a start time, such as those made from accepted quotes.
  ///
  /// * [int] page:
  Future<Response> jobsIndexWithHttpInfo({ DateTime? from, DateTime? to, JobStatus? status, String? customerId, int? assigneeId, String? unscheduled, int? page, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (from != null) {
      queryParams.addAll(_queryParams('', 'from', from));
    }
    if (to != null) {
      queryParams.addAll(_queryParams('', 'to', to));
    }
    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }
    if (customerId != null) {
      queryParams.addAll(_queryParams('', 'customer_id', customerId));
    }
    if (assigneeId != null) {
      queryParams.addAll(_queryParams('', 'assignee_id', assigneeId));
    }
    if (unscheduled != null) {
      queryParams.addAll(_queryParams('', 'unscheduled', unscheduled));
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

  /// Jobs by start time, 100 a page, with optional filters
  ///
  /// Parameters:
  ///
  /// * [DateTime] from:
  ///
  /// * [DateTime] to:
  ///
  /// * [JobStatus] status:
  ///
  /// * [String] customerId:
  ///
  /// * [int] assigneeId:
  ///
  /// * [String] unscheduled:
  ///   Only jobs without a start time, such as those made from accepted quotes.
  ///
  /// * [int] page:
  Future<JobsIndex200Response?> jobsIndex({ DateTime? from, DateTime? to, JobStatus? status, String? customerId, int? assigneeId, String? unscheduled, int? page, Future<void>? abortTrigger, }) async {
    final response = await jobsIndexWithHttpInfo(from: from, to: to, status: status, customerId: customerId, assigneeId: assigneeId, unscheduled: unscheduled, page: page, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JobsIndex200Response',) as JobsIndex200Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /jobs/{job}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  Future<Response> jobsShowWithHttpInfo(String job, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs/{job}'
      .replaceAll('{job}', job);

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
  /// * [String] job (required):
  ///   The job ID
  Future<JobPhotoStore200Response?> jobsShow(String job, { Future<void>? abortTrigger, }) async {
    final response = await jobsShowWithHttpInfo(job, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JobPhotoStore200Response',) as JobPhotoStore200Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'POST /jobs' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [WorkOrderRequest] workOrderRequest (required):
  Future<Response> jobsStoreWithHttpInfo(WorkOrderRequest workOrderRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs';

    // ignore: prefer_final_locals
    Object? postBody = workOrderRequest;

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
  /// * [WorkOrderRequest] workOrderRequest (required):
  Future<JobPhotoStore200Response?> jobsStore(WorkOrderRequest workOrderRequest, { Future<void>? abortTrigger, }) async {
    final response = await jobsStoreWithHttpInfo(workOrderRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JobPhotoStore200Response',) as JobPhotoStore200Response;
    
    }
    return null;
  }

  /// Performs an HTTP 'PUT /jobs/{job}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [WorkOrderRequest] workOrderRequest (required):
  Future<Response> jobsUpdateWithHttpInfo(String job, WorkOrderRequest workOrderRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs/{job}'
      .replaceAll('{job}', job);

    // ignore: prefer_final_locals
    Object? postBody = workOrderRequest;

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
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [WorkOrderRequest] workOrderRequest (required):
  Future<JobPhotoStore200Response?> jobsUpdate(String job, WorkOrderRequest workOrderRequest, { Future<void>? abortTrigger, }) async {
    final response = await jobsUpdateWithHttpInfo(job, workOrderRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JobPhotoStore200Response',) as JobPhotoStore200Response;
    
    }
    return null;
  }
}
