/// Base exception class for all Easy Payment errors.
///
/// All specific exceptions extend this class, allowing you to
/// catch all Easy Payment errors with a single catch clause.
///
/// Example:
/// ```dart
/// try {
///   await client.createPayment(request);
/// } on EasyPaymentException catch (e) {
///   print('Payment error: ${e.message}');
/// }
/// ```
class EasyPaymentException implements Exception {
  /// A human-readable error message.
  final String message;

  /// An optional error code from the API.
  final String? code;

  /// The HTTP status code (if applicable).
  final int? statusCode;

  /// Additional details about the error.
  final Map<String, dynamic>? details;

  const EasyPaymentException({
    required this.message,
    this.code,
    this.statusCode,
    this.details,
  });

  @override
  String toString() {
    final buffer = StringBuffer('EasyPaymentException: $message');
    if (code != null) buffer.write(' (code: $code)');
    if (statusCode != null) buffer.write(' [HTTP $statusCode]');
    return buffer.toString();
  }
}

/// Exception thrown when the API returns an authentication error.
///
/// This usually means the API key or secret is invalid.
class EasyPaymentAuthenticationException extends EasyPaymentException {
  const EasyPaymentAuthenticationException({
    required super.message,
    super.code,
    super.statusCode,
    super.details,
  });
}

/// Exception thrown when the API request is invalid.
///
/// This could be due to missing required fields, invalid amounts, etc.
class EasyPaymentInvalidRequestException extends EasyPaymentException {
  const EasyPaymentInvalidRequestException({
    required super.message,
    super.code,
    super.statusCode,
    super.details,
  });
}

/// Exception thrown when a payment operation fails.
///
/// This could be due to insufficient funds, declined card, etc.
class EasyPaymentFailedException extends EasyPaymentException {
  const EasyPaymentFailedException({
    required super.message,
    super.code,
    super.statusCode,
    super.details,
  });
}

/// Exception thrown when a network error occurs.
///
/// This includes connection timeouts, DNS resolution failures,
/// and other network-related errors.
class EasyPaymentNetworkException extends EasyPaymentException {
  const EasyPaymentNetworkException({
    required super.message,
    super.code,
    super.statusCode,
    super.details,
  });
}

/// Exception thrown when the API rate limit is exceeded.
class EasyPaymentRateLimitException extends EasyPaymentException {
  /// The number of seconds to wait before retrying.
  final int? retryAfter;

  const EasyPaymentRateLimitException({
    required super.message,
    this.retryAfter,
    super.code,
    super.statusCode,
    super.details,
  });
}

/// Exception thrown when a requested resource is not found.
class EasyPaymentNotFoundException extends EasyPaymentException {
  const EasyPaymentNotFoundException({
    required super.message,
    super.code,
    super.statusCode,
    super.details,
  });
}

/// Exception thrown when the API returns a server error (5xx).
class EasyPaymentServerException extends EasyPaymentException {
  const EasyPaymentServerException({
    required super.message,
    super.code,
    super.statusCode,
    super.details,
  });
}

/// Factory to create the appropriate exception based on the HTTP status code.
class EasyPaymentExceptionFactory {
  /// Create an exception from an HTTP response.
  static EasyPaymentException fromHttpResponse({
    required int statusCode,
    required String message,
    String? code,
    Map<String, dynamic>? details,
  }) {
    switch (statusCode) {
      case 401:
      case 403:
        return EasyPaymentAuthenticationException(
          message: message,
          code: code,
          statusCode: statusCode,
          details: details,
        );
      case 400:
      case 422:
        return EasyPaymentInvalidRequestException(
          message: message,
          code: code,
          statusCode: statusCode,
          details: details,
        );
      case 404:
        return EasyPaymentNotFoundException(
          message: message,
          code: code,
          statusCode: statusCode,
          details: details,
        );
      case 429:
        return EasyPaymentRateLimitException(
          message: message,
          code: code,
          statusCode: statusCode,
          details: details,
          retryAfter: details?['retryAfter'] as int?,
        );
      default:
        if (statusCode >= 500) {
          return EasyPaymentServerException(
            message: message,
            code: code,
            statusCode: statusCode,
            details: details,
          );
        }
        return EasyPaymentException(
          message: message,
          code: code,
          statusCode: statusCode,
          details: details,
        );
    }
  }
}
