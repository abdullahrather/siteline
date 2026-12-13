//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class JobDictationApi {
  JobDictationApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'POST /jobs/{job}/dictation' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [MultipartFile] audio (required):
  ///   The app sends WAV; nothing else goes on to Whisper's decoder. Up to 25 MB: about 13 minutes at the app's 16 kHz mono.
  ///
  /// * [String] language (required):
  Future<Response> jobDictationWithHttpInfo(String job, MultipartFile audio, String language, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/jobs/{job}/dictation'
      .replaceAll('{job}', job);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['multipart/form-data'];

    bool hasFields = false;
    final mp = MultipartRequest('POST', Uri.parse(path));
    if (audio != null) {
      hasFields = true;
      mp.fields[r'audio'] = audio.field;
      mp.files.add(audio);
    }
    if (language != null) {
      hasFields = true;
      mp.fields[r'language'] = parameterToString(language);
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

  /// Parameters:
  ///
  /// * [String] job (required):
  ///   The job ID
  ///
  /// * [MultipartFile] audio (required):
  ///   The app sends WAV; nothing else goes on to Whisper's decoder. Up to 25 MB: about 13 minutes at the app's 16 kHz mono.
  ///
  /// * [String] language (required):
  Future<JobDictation200Response?> jobDictation(String job, MultipartFile audio, String language, { Future<void>? abortTrigger, }) async {
    final response = await jobDictationWithHttpInfo(job, audio, language, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'JobDictation200Response',) as JobDictation200Response;
    
    }
    return null;
  }
}
