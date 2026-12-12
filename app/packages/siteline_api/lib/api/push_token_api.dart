//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class PushTokenApi {
  PushTokenApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Registers this device for push notifications, or updates it. A device that was signed in as someone else before now belongs to the person signed in. Signing out removes it
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [PushTokenStoreRequest] pushTokenStoreRequest (required):
  Future<Response> pushTokenStoreWithHttpInfo(PushTokenStoreRequest pushTokenStoreRequest, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/push-tokens';

    // ignore: prefer_final_locals
    Object? postBody = pushTokenStoreRequest;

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

  /// Registers this device for push notifications, or updates it. A device that was signed in as someone else before now belongs to the person signed in. Signing out removes it
  ///
  /// Parameters:
  ///
  /// * [PushTokenStoreRequest] pushTokenStoreRequest (required):
  Future<void> pushTokenStore(PushTokenStoreRequest pushTokenStoreRequest, { Future<void>? abortTrigger, }) async {
    final response = await pushTokenStoreWithHttpInfo(pushTokenStoreRequest, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
