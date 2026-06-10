import 'dart:convert';
import 'dart:io';

import 'package:easypayment_flutter/src/exceptions.dart';

/// HTTP client for making requests to the Easy Payment API.
///
/// Handles authentication, request formatting, and response parsing.
/// This class is used internally by [EasyPaymentClient].
class EasyPaymentHttpClient {
  /// The API base URL.
  final String baseUrl;

  /// The API key for authentication.
  final String apiKey;

  /// The API secret for authentication.
  final String apiSecret;

  /// Request timeout.
  final Duration timeout;

  /// The underlying HTTP client.
  final HttpClient _httpClient;

  /// Creates a new HTTP client.
  EasyPaymentHttpClient({
    required this.baseUrl,
    required this.apiKey,
    required this.apiSecret,
    this.timeout = const Duration(seconds: 30),
  }) : _httpClient = HttpClient() {
    _httpClient.connectionTimeout = timeout;
  }

  /// Make a GET request.
  ///
  /// [endpoint] - The API endpoint (e.g., '/api/pay/verify/trx_123')
  /// [queryParams] - Optional query parameters
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    final uri = _buildUri(endpoint, queryParams);

    try {
      final request = await _httpClient.getUrl(uri);
      _addHeaders(request);

      final response = await request.close();
      return await _handleResponse(response);
    } on SocketException catch (e) {
      throw EasyPaymentNetworkException(
        message: 'Network error: ${e.message}',
      );
    } on HandshakeException catch (e) {
      throw EasyPaymentNetworkException(
        message: 'SSL/TLS error: ${e.message}',
      );
    } on EasyPaymentException {
      rethrow;
    } catch (e) {
      throw EasyPaymentNetworkException(
        message: 'Unexpected network error: ${e.toString()}',
      );
    }
  }

  /// Make a POST request.
  ///
  /// [endpoint] - The API endpoint
  /// [body] - The request body as a map
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final uri = _buildUri(endpoint);

    try {
      final request = await _httpClient.postUrl(uri);
      _addHeaders(request);

      final jsonBody = jsonEncode(body);
      request.write(jsonBody);

      final response = await request.close();
      return await _handleResponse(response);
    } on SocketException catch (e) {
      throw EasyPaymentNetworkException(
        message: 'Network error: ${e.message}',
      );
    } on HandshakeException catch (e) {
      throw EasyPaymentNetworkException(
        message: 'SSL/TLS error: ${e.message}',
      );
    } on EasyPaymentException {
      rethrow;
    } catch (e) {
      throw EasyPaymentNetworkException(
        message: 'Unexpected network error: ${e.toString()}',
      );
    }
  }

  /// Make a PUT request.
  ///
  /// [endpoint] - The API endpoint
  /// [body] - The request body as a map
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final uri = _buildUri(endpoint);

    try {
      final request = await _httpClient.putUrl(uri);
      _addHeaders(request);

      final jsonBody = jsonEncode(body);
      request.write(jsonBody);

      final response = await request.close();
      return await _handleResponse(response);
    } on SocketException catch (e) {
      throw EasyPaymentNetworkException(
        message: 'Network error: ${e.message}',
      );
    } on HandshakeException catch (e) {
      throw EasyPaymentNetworkException(
        message: 'SSL/TLS error: ${e.message}',
      );
    } on EasyPaymentException {
      rethrow;
    } catch (e) {
      throw EasyPaymentNetworkException(
        message: 'Unexpected network error: ${e.toString()}',
      );
    }
  }

  /// Build the full URI from an endpoint.
  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final urlString = '$baseUrl$endpoint';
    final uri = Uri.parse(urlString);

    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }

    return uri;
  }

  /// Add authentication and content headers to a request.
  void _addHeaders(HttpClientRequest request) {
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Accept', 'application/json');
    request.headers.set('X-API-Key', apiKey);
    request.headers.set('X-API-Secret', apiSecret);
    request.headers.set('User-Agent', 'EasyPayment-Flutter-SDK/1.0.0');
  }

  /// Handle the HTTP response and parse the JSON body.
  Future<Map<String, dynamic>> _handleResponse(HttpClientResponse response) async {
    final statusCode = response.statusCode;
    final responseBody = await _readResponseBody(response);

    // Parse JSON
    Map<String, dynamic>? data;
    try {
      if (responseBody.isNotEmpty) {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        } else if (decoded is List) {
          data = {'data': decoded};
        } else {
          data = {'raw': decoded};
        }
      }
    } catch (e) {
      throw EasyPaymentException(
        message: 'Invalid JSON response from API',
        statusCode: statusCode,
      );
    }

    // Handle error status codes
    if (statusCode >= 400) {
      final errorMessage = data?['message'] as String? ?? 'Unknown API error';
      final errorCode = data?['code'] as String?;

      throw EasyPaymentExceptionFactory.fromHttpResponse(
        statusCode: statusCode,
        message: errorMessage,
        code: errorCode,
        details: data,
      );
    }

    return data ?? {};
  }

  /// Read the full response body as a string.
  Future<String> _readResponseBody(HttpClientResponse response) async {
    final completer = StringBuffer();
    await for (final chunk in response.transform(utf8.decoder)) {
      completer.write(chunk);
    }
    return completer.toString();
  }

  /// Close the HTTP client and free resources.
  void close() {
    _httpClient.close();
  }
}
