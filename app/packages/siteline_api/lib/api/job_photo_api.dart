//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class JobPhotoApi {
  JobPhotoApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Uploads a photo
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [String] id (required):
  ///
  /// * [DateTime] takenAt (required):
  ///
  /// * [MultipartFile] photo (required):
  ///   Maximum file size: 10240 kilobytes.
  Future<Response> jobPhotoStoreWithHttpInfo(String job, String id, DateTime takenAt, MultipartFile photo, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs/{job}/photos'
      .replaceAll('{job}', job);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['multipart/form-data'];

    bool hasFields = false;
    final mp = MultipartRequest('POST', Uri.parse(path));
    if (id != null) {
      hasFields = true;
      mp.fields[r'id'] = parameterToString(id);
    }
    if (takenAt != null) {
      hasFields = true;
      mp.fields[r'taken_at'] = parameterToString(takenAt);
    }
    if (photo != null) {
      hasFields = true;
      mp.fields[r'photo'] = photo.field;
      mp.files.add(photo);
    }
    if (hasFields) {
      postBody = mp;
    }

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

  /// Uploads a photo
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [String] id (required):
  ///
  /// * [DateTime] takenAt (required):
  ///
  /// * [MultipartFile] photo (required):
  ///   Maximum file size: 10240 kilobytes.
  Future<JobPhotoStore200Response?> jobPhotoStore(String job, String id, DateTime takenAt, MultipartFile photo, { Future<void>? abortTrigger, }) async {
    final response = await jobPhotoStoreWithHttpInfo(job, id, takenAt, photo, abortTrigger: abortTrigger,);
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

  /// Performs an HTTP 'DELETE /photos/{photo}' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] photo (required):
  Future<Response> photosDestroyWithHttpInfo(String photo, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/photos/{photo}'
      .replaceAll('{photo}', photo);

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

  /// Parameters:
  ///
  /// * [String] photo (required):
  Future<void> photosDestroy(String photo, { Future<void>? abortTrigger, }) async {
    final response = await photosDestroyWithHttpInfo(photo, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// The photo itself
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] photo (required):
  ///   The photo ID
  Future<Response> photosShowWithHttpInfo(String photo, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/photos/{photo}'
      .replaceAll('{photo}', photo);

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

  /// The photo itself
  ///
  /// Parameters:
  ///
  /// * [String] photo (required):
  ///   The photo ID
  Future<Object?> photosShow(String photo, { Future<void>? abortTrigger, }) async {
    final response = await photosShowWithHttpInfo(photo, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'Object',) as Object;
    
    }
    return null;
  }
}
