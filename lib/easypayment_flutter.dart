/// Easy Payment Flutter SDK
///
/// A comprehensive Flutter SDK for integrating Easy Payment Gateway
/// into your mobile applications.
///
/// Usage:
/// ```dart
/// import 'package:easypayment_flutter/easypayment_flutter.dart';
///
/// final client = EasyPaymentClient.initialize(
///   apiKey: 'your-api-key',
///   apiSecret: 'your-api-secret',
///   gatewaySlug: 'your-gateway-slug',
/// );
///
/// final response = await client.createPayment(
///   PaymentRequest(
///     amount: 100.0,
///     method: PaymentMethod.card,
///     customerName: 'John Doe',
///     customerEmail: 'john@example.com',
///     customerPhone: '+1234567890',
///   ),
/// );
/// ```
library easypayment_flutter;

// Client
export 'src/client.dart';

// Models
export 'src/models/payment_request.dart';
export 'src/models/payment_response.dart';
export 'src/models/verification_response.dart';

// Exceptions
export 'src/exceptions.dart';

// Widgets
export 'widgets/payment_sheet.dart';
export 'widgets/payment_status.dart';
