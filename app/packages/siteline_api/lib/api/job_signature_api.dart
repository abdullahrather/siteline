//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class JobSignatureApi {
  JobSignatureApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// The signature image
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  Future<Response> jobSignatureShowWithHttpInfo(String job, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs/{job}/signature'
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

  /// The signature image
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  Future<Object?> jobSignatureShow(String job, { Future<void>? abortTrigger, }) async {
    final response = await jobSignatureShowWithHttpInfo(job, abortTrigger: abortTrigger,);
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

  /// Saves the signature, replacing an earlier one
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [String] name (required):
  ///
  /// * [DateTime] signedAt (required):
  ///
  /// * [MultipartFile] signature (required):
  ///   Maximum file size: 2048 kilobytes.
  Future<Response> jobSignatureStoreWithHttpInfo(String job, String name, DateTime signedAt, MultipartFile signature, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs/{job}/signature'
      .replaceAll('{job}', job);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['multipart/form-data'];

    bool hasFields = false;
    final mp = MultipartRequest('POST', Uri.parse(path));
    if (name != null) {
      hasFields = true;
      mp.fields[r'name'] = parameterToString(name);
    }
    if (signedAt != null) {
      hasFields = true;
      mp.fields[r'signed_at'] = parameterToString(signedAt);
    }
    if (signature != null) {
      hasFields = true;
      mp.fields[r'signature'] = signature.field;
      mp.files.add(signature);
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

  /// Saves the signature, replacing an earlier one
  ///
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [String] name (required):
  ///
  /// * [DateTime] signedAt (required):
  ///
  /// * [MultipartFile] signature (required):
  ///   Maximum file size: 2048 kilobytes.
  Future<JobPhotoStore200Response?> jobSignatureStore(String job, String name, DateTime signedAt, MultipartFile signature, { Future<void>? abortTrigger, }) async {
    final response = await jobSignatureStoreWithHttpInfo(job, name, signedAt, signature, abortTrigger: abortTrigger,);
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
