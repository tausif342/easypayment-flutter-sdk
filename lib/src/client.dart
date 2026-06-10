import 'package:easypayment_flutter/src/exceptions.dart';
import 'package:easypayment_flutter/src/http/http_client.dart';
import 'package:easypayment_flutter/src/models/payment_request.dart';
import 'package:easypayment_flutter/src/models/payment_response.dart';
import 'package:easypayment_flutter/src/models/verification_response.dart';

/// Configuration for the Easy Payment client.
class EasyPaymentConfig {
  /// Your Easy Payment API key.
  final String apiKey;

  /// Your Easy Payment API secret.
  final String apiSecret;

  /// Your gateway slug identifier.
  final String gatewaySlug;

  /// Whether to use sandbox mode for testing.
  final bool sandbox;

  /// Custom base URL (overrides default).
  final String? baseUrl;

  /// Request timeout in seconds.
  final Duration timeout;

  const EasyPaymentConfig({
    required this.apiKey,
    required this.apiSecret,
    required this.gatewaySlug,
    this.sandbox = false,
    this.baseUrl,
    this.timeout = const Duration(seconds: 30),
  });

  /// Get the API base URL based on sandbox mode.
  String get apiBaseUrl {
    if (baseUrl != null) return baseUrl!;
    return sandbox
        ? 'https://sandbox-api.easypayment.dev'
        : 'https://api.easypayment.dev';
  }
}

/// Main client for interacting with the Easy Payment API.
///
/// This client handles payment creation, verification, and refunds.
/// It manages API authentication and HTTP communication.
///
/// Example:
/// ```dart
/// final client = EasyPaymentClient.initialize(
///   apiKey: 'your-api-key',
///   apiSecret: 'your-api-secret',
///   gatewaySlug: 'your-gateway-slug',
///   sandbox: true,
/// );
///
/// // Create a payment
/// final payment = await client.createPayment(
///   PaymentRequest(
///     amount: 50.0,
///     method: PaymentMethod.card,
///     customerName: 'John Doe',
///     customerEmail: 'john@example.com',
///     customerPhone: '+1234567890',
///   ),
/// );
///
/// // Verify a payment
/// final verification = await client.verifyPayment(payment.trxId);
///
/// // Refund a payment
/// final refundResult = await client.refundPayment(payment.trxId);
/// ```
class EasyPaymentClient {
  /// The configuration for this client.
  final EasyPaymentConfig config;

  /// The HTTP client used for API requests.
  late final EasyPaymentHttpClient _httpClient;

  static EasyPaymentClient? _instance;

  /// Private constructor. Use [initialize] or the public constructor.
  EasyPaymentClient._(this.config) {
    _httpClient = EasyPaymentHttpClient(
      baseUrl: config.apiBaseUrl,
      apiKey: config.apiKey,
      apiSecret: config.apiSecret,
      timeout: config.timeout,
    );
  }

  /// Creates and initializes a new Easy Payment client.
  ///
  /// This is the recommended way to create a client instance.
  /// It also sets the singleton instance accessible via [instance].
  factory EasyPaymentClient.initialize({
    required String apiKey,
    required String apiSecret,
    required String gatewaySlug,
    bool sandbox = false,
    String? baseUrl,
    Duration timeout = const Duration(seconds: 30),
  }) {
    final config = EasyPaymentConfig(
      apiKey: apiKey,
      apiSecret: apiSecret,
      gatewaySlug: gatewaySlug,
      sandbox: sandbox,
      baseUrl: baseUrl,
      timeout: timeout,
    );

    _instance = EasyPaymentClient._(config);
    return _instance!;
  }

  /// Creates a client with the given config.
  EasyPaymentClient(this.config) {
    _httpClient = EasyPaymentHttpClient(
      baseUrl: config.apiBaseUrl,
      apiKey: config.apiKey,
      apiSecret: config.apiSecret,
      timeout: config.timeout,
    );
  }

  /// Get the singleton instance.
  ///
  /// Throws [EasyPaymentException] if [initialize] has not been called.
  static EasyPaymentClient get instance {
    if (_instance == null) {
      throw EasyPaymentException(
        'EasyPaymentClient has not been initialized. '
        'Call EasyPaymentClient.initialize() first.',
      );
    }
    return _instance!;
  }

  /// Whether the client has been initialized.
  static bool get isInitialized => _instance != null;

  /// Reset the singleton instance (useful for testing).
  static void reset() {
    _instance = null;
  }

  /// Create a new payment.
  ///
  /// Sends a payment creation request to the Easy Payment API.
  /// Returns a [PaymentResponse] with the transaction details.
  ///
  /// Throws [EasyPaymentException] if the request fails.
  ///
  /// Example:
  /// ```dart
  /// final response = await client.createPayment(
  ///   PaymentRequest(
  ///     amount: 100.0,
  ///     method: PaymentMethod.card,
  ///     customerName: 'John Doe',
  ///     customerEmail: 'john@example.com',
  ///     customerPhone: '+1234567890',
  ///   ),
  /// );
  /// print('Transaction ID: ${response.trxId}');
  /// print('Payment URL: ${response.paymentUrl}');
  /// ```
  Future<PaymentResponse> createPayment(PaymentRequest request) async {
    try {
      final body = <String, dynamic>{
        'slug': config.gatewaySlug,
        'amount': request.amount,
        'method': request.method.value,
        'customerName': request.customerName,
        'customerEmail': request.customerEmail,
        'customerPhone': request.customerPhone,
      };

      if (request.reference != null) {
        body['reference'] = request.reference;
      }

      final response = await _httpClient.post('/api/pay/create', body);

      return PaymentResponse.fromJson(response);
    } on EasyPaymentException {
      rethrow;
    } catch (e) {
      throw EasyPaymentException(
        'Failed to create payment: ${e.toString()}',
      );
    }
  }

  /// Verify a payment by transaction ID.
  ///
  /// Checks the current status of a payment with the Easy Payment API.
  /// Returns a [VerificationResponse] with the payment details and status.
  ///
  /// Throws [EasyPaymentException] if the request fails.
  ///
  /// Example:
  /// ```dart
  /// final verification = await client.verifyPayment('trx_abc123');
  /// if (verification.isSuccessful) {
  ///   print('Payment confirmed!');
  /// } else if (verification.isPending) {
  ///   print('Payment still pending...');
  /// }
  /// ```
  Future<VerificationResponse> verifyPayment(String trxId) async {
    try {
      final response = await _httpClient.get('/api/pay/verify/$trxId');

      return VerificationResponse.fromJson(response);
    } on EasyPaymentException {
      rethrow;
    } catch (e) {
      throw EasyPaymentException(
        'Failed to verify payment: ${e.toString()}',
      );
    }
  }

  /// Refund a payment by transaction ID.
  ///
  /// Initiates a refund for a completed payment.
  /// Returns a map with the refund result.
  ///
  /// Throws [EasyPaymentException] if the request fails.
  ///
  /// Example:
  /// ```dart
  /// final result = await client.refundPayment('trx_abc123');
  /// if (result['success'] == true) {
  ///   print('Refund processed!');
  /// }
  /// ```
  Future<Map<String, dynamic>> refundPayment(String trxId) async {
    try {
      final response = await _httpClient.post('/api/pay/refund', {
        'trxId': trxId,
      });

      return response;
    } on EasyPaymentException {
      rethrow;
    } catch (e) {
      throw EasyPaymentException(
        'Failed to refund payment: ${e.toString()}',
      );
    }
  }

  /// Test the API connection.
  ///
  /// Useful for verifying that API credentials are valid
  /// and the service is reachable.
  ///
  /// Returns `true` if the connection is successful.
  Future<bool> testConnection() async {
    try {
      await _httpClient.get('/api/pay/verify/test-connection');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Dispose of resources.
  void dispose() {
    _httpClient.close();
  }
}
