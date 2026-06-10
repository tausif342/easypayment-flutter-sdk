# Easy Payment Flutter SDK

The official Flutter SDK for integrating Easy Payment Gateway into your mobile applications. Accept card, mobile, and bank transfer payments with a beautiful, customizable UI.

## Features

- 🚀 **Easy Integration** — Get started with just a few lines of code
- 💳 **Multiple Payment Methods** — Cards, mobile wallets, bank transfers
- 🎨 **Customizable UI** — Pre-built payment sheet and status widgets
- ✅ **Type-Safe Models** — Full Dart type safety with null safety
- 🔒 **Secure** — API key authentication and webhook verification
- 🧪 **Well-Tested** — Comprehensive unit test coverage
- 📱 **Cross-Platform** — iOS, Android, macOS, Windows, Linux, Web

## Requirements

- Flutter >= 3.10.0
- Dart >= 3.0.0

## Installation

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  easypayment_flutter: ^1.0.0
```

Then install it:

```bash
flutter pub get
```

## Quick Start

### 1. Initialize the Client

```dart
import 'package:easypayment_flutter/easypayment_flutter.dart';

// Initialize the SDK with your credentials
final client = EasyPaymentClient.initialize(
  apiKey: 'your-api-key',
  apiSecret: 'your-api-secret',
  gatewaySlug: 'your-gateway-slug',
  sandbox: true, // Use sandbox mode for testing
);
```

### 2. Create a Payment

```dart
final response = await client.createPayment(
  PaymentRequest(
    amount: 100.0,
    method: PaymentMethod.card,
    customerName: 'John Doe',
    customerEmail: 'john@example.com',
    customerPhone: '+1234567890',
    reference: 'ORDER-123', // optional
  ),
);

print('Transaction ID: ${response.trxId}');
print('Payment URL: ${response.paymentUrl}');
```

### 3. Verify a Payment

```dart
final verification = await client.verifyPayment(response.trxId);

if (verification.isSuccessful) {
  print('Payment confirmed!');
} else if (verification.isPending) {
  print('Payment still pending...');
} else if (verification.isFailed) {
  print('Payment failed');
}
```

### 4. Refund a Payment

```dart
final result = await client.refundPayment(response.trxId);

if (result['success'] == true) {
  print('Refund processed!');
}
```

## Payment Sheet Widget

Use the pre-built bottom sheet for a complete payment UI:

```dart
void _showPaymentSheet() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => PaymentSheet(
      client: client,
      amount: 99.99,
      currency: 'USD',
      customerName: 'John Doe',
      customerEmail: 'john@example.com',
      customerPhone: '+1234567890',
      reference: 'ORDER-123',
      onSuccess: (response) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment successful!')),
        );
      },
      onFailure: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment failed: ${error.message}')),
        );
      },
    ),
  );
}
```

### Payment Sheet Customization

```dart
PaymentSheet(
  client: client,
  amount: 50.0,
  currency: 'EUR',
  customerName: 'John Doe',
  customerEmail: 'john@example.com',
  customerPhone: '+1234567890',
  // Customization options
  title: 'Complete Your Order',
  description: 'Pay for your items securely',
  showSecureBadge: true,
  primaryColor: Colors.teal,
  paymentMethods: [PaymentMethod.card, PaymentMethod.mobile],
  onSuccess: (response) => print('Success!'),
  onFailure: (error) => print('Failed: ${error.message}'),
  onDismiss: () => print('Dismissed'),
);
```

## Payment Status Widget

Display payment status with a beautiful pre-built widget:

```dart
// Show as bottom sheet
showModalBottomSheet(
  context: context,
  builder: (context) => PaymentStatusWidget(
    status: PaymentStatus.success,
    amount: 99.99,
    currency: 'USD',
    trxId: 'trx_abc123',
    customerName: 'John Doe',
    onDone: () => Navigator.of(context).pop(),
  ),
);

// Show for failed payment with retry
PaymentStatusWidget(
  status: PaymentStatus.failed,
  amount: 50.0,
  currency: 'USD',
  trxId: 'trx_xyz789',
  onRetry: () => _retryPayment(),
  onDone: () => Navigator.of(context).pop(),
);

// Show for pending payment
PaymentStatusWidget(
  status: PaymentStatus.pending,
  amount: 25.0,
  currency: 'USD',
  trxId: 'trx_pending',
  onDone: () => Navigator.of(context).pop(),
);
```

## API Reference

### EasyPaymentClient

The main client for interacting with the Easy Payment API.

#### Constructor

```dart
EasyPaymentClient.initialize({
  required String apiKey,
  required String apiSecret,
  required String gatewaySlug,
  bool sandbox = false,
  String? baseUrl,
  Duration timeout = const Duration(seconds: 30),
})
```

#### Methods

| Method | Description | Returns |
|--------|-------------|---------|
| `createPayment(PaymentRequest)` | Create a new payment | `Future<PaymentResponse>` |
| `verifyPayment(String trxId)` | Verify a payment status | `Future<VerificationResponse>` |
| `refundPayment(String trxId)` | Refund a payment | `Future<Map<String, dynamic>>` |
| `testConnection()` | Test API connectivity | `Future<bool>` |
| `dispose()` | Clean up resources | `void` |

#### Singleton Access

```dart
// After initialize(), access anywhere
final client = EasyPaymentClient.instance;

// Check if initialized
if (EasyPaymentClient.isInitialized) {
  // Use the client
}
```

### PaymentRequest

| Property | Type | Required | Description |
|----------|------|----------|-------------|
| `amount` | `double` | Yes | Payment amount (must be > 0) |
| `method` | `PaymentMethod` | Yes | Payment method (card, mobile, bank) |
| `customerName` | `String` | Yes | Customer's full name |
| `customerEmail` | `String` | Yes | Customer's email address |
| `customerPhone` | `String` | Yes | Customer's phone number |
| `reference` | `String?` | No | Optional tracking reference |

#### Methods

- `validate()` — Validate all fields, throws `ArgumentError` if invalid
- `toJson()` — Convert to API request format
- `fromJson(Map)` — Create from JSON
- `copyWith(...)` — Create a modified copy

### PaymentResponse

| Property | Type | Description |
|----------|------|-------------|
| `trxId` | `String` | Transaction ID |
| `status` | `PaymentStatus` | Payment status |
| `amount` | `double` | Payment amount |
| `paymentUrl` | `String?` | URL for payment redirect |
| `method` | `String?` | Payment method used |
| `reference` | `String?` | Tracking reference |
| `createdAt` | `String?` | Creation timestamp |
| `metadata` | `Map?` | Additional data |

#### Computed Properties

- `isSuccessful` — Whether the payment was successful
- `isPending` — Whether the payment is pending
- `isFailed` — Whether the payment failed
- `hasPaymentUrl` — Whether a payment redirect URL exists

### VerificationResponse

| Property | Type | Description |
|----------|------|-------------|
| `trxId` | `String` | Transaction ID |
| `status` | `PaymentStatus` | Current payment status |
| `amount` | `double` | Payment amount |
| `currency` | `String?` | Currency code |
| `method` | `String?` | Payment method |
| `customerName` | `String?` | Customer name |
| `customerEmail` | `String?` | Customer email |
| `customerPhone` | `String?` | Customer phone |
| `reference` | `String?` | Tracking reference |
| `slug` | `String?` | Gateway slug |
| `createdAt` | `String?` | Creation timestamp |
| `updatedAt` | `String?` | Last update timestamp |
| `metadata` | `Map?` | Additional data |

### PaymentMethod Enum

| Value | Display Name |
|-------|-------------|
| `card` | Credit / Debit Card |
| `mobile` | Mobile Payment |
| `bank` | Bank Transfer |

### PaymentStatus Enum

| Value | isSuccessful | isPending | isFailed | isRefunded |
|-------|-------------|-----------|----------|------------|
| `success` | ✅ | ❌ | ❌ | ❌ |
| `completed` | ✅ | ❌ | ❌ | ❌ |
| `paid` | ✅ | ❌ | ❌ | ❌ |
| `pending` | ❌ | ✅ | ❌ | ❌ |
| `failed` | ❌ | ❌ | ✅ | ❌ |
| `expired` | ❌ | ❌ | ✅ | ❌ |
| `refunded` | ❌ | ❌ | ❌ | ✅ |
| `unknown` | ❌ | ❌ | ❌ | ❌ |

## Error Handling

The SDK provides specific exception types for different error scenarios:

```dart
try {
  final response = await client.createPayment(request);
} on EasyPaymentAuthenticationException catch (e) {
  // Invalid API credentials (401, 403)
  print('Auth error: ${e.message}');
} on EasyPaymentInvalidRequestException catch (e) {
  // Invalid request parameters (400, 422)
  print('Invalid request: ${e.message}');
} on EasyPaymentNotFoundException catch (e) {
  // Resource not found (404)
  print('Not found: ${e.message}');
} on EasyPaymentRateLimitException catch (e) {
  // Rate limit exceeded (429)
  print('Rate limited. Retry after: ${e.retryAfter}s');
} on EasyPaymentNetworkException catch (e) {
  // Network connectivity issues
  print('Network error: ${e.message}');
} on EasyPaymentServerException catch (e) {
  // Server error (5xx)
  print('Server error: ${e.message}');
} on EasyPaymentException catch (e) {
  // Catch-all for any Easy Payment error
  print('Payment error: ${e.message}');
}
```

### Exception Hierarchy

```
EasyPaymentException (base)
├── EasyPaymentAuthenticationException   (401, 403)
├── EasyPaymentInvalidRequestException   (400, 422)
├── EasyPaymentNotFoundException         (404)
├── EasyPaymentRateLimitException        (429)
├── EasyPaymentNetworkException          (network errors)
├── EasyPaymentServerException           (5xx)
└── EasyPaymentFailedException           (payment-specific failures)
```

### Exception Properties

| Property | Type | Description |
|----------|------|-------------|
| `message` | `String` | Human-readable error message |
| `code` | `String?` | Error code from the API |
| `statusCode` | `int?` | HTTP status code |
| `details` | `Map?` | Additional error details |

## Widgets

### PaymentSheet

A customizable bottom sheet for initiating payments.

| Property | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `client` | `EasyPaymentClient` | Yes | - | SDK client instance |
| `amount` | `double` | Yes | - | Payment amount |
| `currency` | `String` | No | `'USD'` | Currency code |
| `customerName` | `String` | Yes | - | Customer name |
| `customerEmail` | `String` | Yes | - | Customer email |
| `customerPhone` | `String` | Yes | - | Customer phone |
| `reference` | `String?` | No | `null` | Tracking reference |
| `paymentMethods` | `List<PaymentMethod>` | No | All | Available methods |
| `onSuccess` | `Function(PaymentResponse)?` | No | `null` | Success callback |
| `onFailure` | `Function(EasyPaymentException)?` | No | `null` | Failure callback |
| `onDismiss` | `VoidCallback?` | No | `null` | Dismiss callback |
| `title` | `String?` | No | `'Complete Payment'` | Sheet title |
| `description` | `String?` | No | `null` | Sheet description |
| `showSecureBadge` | `bool` | No | `true` | Show security badge |
| `primaryColor` | `Color?` | No | Theme color | Accent color |

### PaymentStatusWidget

A widget for displaying payment status with appropriate visuals.

| Property | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `status` | `PaymentStatus` | Yes | - | Payment status |
| `amount` | `double?` | No | `null` | Payment amount |
| `currency` | `String?` | No | `null` | Currency code |
| `trxId` | `String?` | No | `null` | Transaction ID |
| `customerName` | `String?` | No | `null` | Customer name |
| `message` | `String?` | No | `null` | Custom message |
| `onRetry` | `VoidCallback?` | No | `null` | Retry button callback |
| `onDone` | `VoidCallback?` | No | `null` | Done button callback |
| `showTrxId` | `bool` | No | `true` | Show transaction ID |
| `primaryColor` | `Color?` | No | Theme color | Accent color |

## Sandbox Mode

Use sandbox mode during development to test without processing real payments:

```dart
final client = EasyPaymentClient.initialize(
  apiKey: 'your-sandbox-api-key',
  apiSecret: 'your-sandbox-api-secret',
  gatewaySlug: 'your-gateway-slug',
  sandbox: true, // Uses sandbox-api.easypayment.dev
);
```

## Complete Example

```dart
import 'package:flutter/material.dart';
import 'package:easypayment_flutter/easypayment_flutter.dart';

class PaymentScreen extends StatefulWidget {
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late EasyPaymentClient _client;

  @override
  void initState() {
    super.initState();
    _client = EasyPaymentClient.initialize(
      apiKey: 'your-api-key',
      apiSecret: 'your-api-secret',
      gatewaySlug: 'your-gateway-slug',
      sandbox: true,
    );
  }

  void _pay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => PaymentSheet(
        client: _client,
        amount: 49.99,
        currency: 'USD',
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
        onSuccess: (response) async {
          Navigator.of(context).pop();

          // Verify the payment
          final verification = await _client.verifyPayment(response.trxId);

          showModalBottomSheet(
            context: context,
            builder: (context) => PaymentStatusWidget(
              status: verification.status,
              amount: verification.amount,
              currency: verification.currency,
              trxId: verification.trxId,
              onDone: () => Navigator.of(context).pop(),
            ),
          );
        },
        onFailure: (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error.message}')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Checkout')),
      body: Center(
        child: ElevatedButton(
          onPressed: _pay,
          child: Text('Pay \$49.99'),
        ),
      ),
    );
  }
}
```

## File Structure

```
flutter-sdk/
├── pubspec.yaml                          # Package configuration
├── lib/
│   ├── easypayment_flutter.dart          # Main library export
│   ├── src/
│   │   ├── client.dart                   # EasyPaymentClient
│   │   ├── exceptions.dart               # Custom exceptions
│   │   ├── models/
│   │   │   ├── payment_request.dart      # Payment request model
│   │   │   ├── payment_response.dart     # Payment response model
│   │   │   └── verification_response.dart # Verification model
│   │   └── http/
│   │       └── http_client.dart          # HTTP client (dart:http)
│   └── widgets/
│       ├── payment_sheet.dart            # Payment bottom sheet
│       └── payment_status.dart           # Status display widget
├── example/
│   └── lib/
│       └── main.dart                     # Example application
├── test/
│   └── easypayment_test.dart             # Unit tests
├── LICENSE                               # MIT License
└── README.md                             # This file
```

## Troubleshooting

### Client not initialized

Make sure to call `EasyPaymentClient.initialize()` before using `EasyPaymentClient.instance`:

```dart
// ✅ Correct
EasyPaymentClient.initialize(apiKey: '...', apiSecret: '...', gatewaySlug: '...');
final client = EasyPaymentClient.instance;

// ❌ Wrong - will throw
final client = EasyPaymentClient.instance; // Not initialized yet!
```

### Network errors on Android

Ensure you have internet permissions in your `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### Network errors on iOS

iOS automatically handles network permissions. If you have issues with ATS (App Transport Security), ensure your `Info.plist` allows connections to `easypayment.dev`.

### Payment sheet not showing

Make sure to use `isScrollControlled: true` when showing the bottom sheet:

```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,  // Required!
  builder: (context) => PaymentSheet(...),
);
```

## Support

- **Documentation**: [https://docs.easypayment.dev](https://docs.easypayment.dev)
- **API Reference**: [https://docs.easypayment.dev/api](https://docs.easypayment.dev/api)
- **Email**: support@easypayment.dev
- **GitHub Issues**: [https://github.com/easypayment/flutter-sdk/issues](https://github.com/easypayment/flutter-sdk/issues)

## Changelog

### 1.0.0 (2024-01-01)

- Initial release
- Support for card, mobile, and bank payment methods
- `EasyPaymentClient` with payment creation, verification, and refund
- `PaymentSheet` widget with customizable UI
- `PaymentStatusWidget` for status display
- Type-safe models with null safety
- Comprehensive error handling with specific exception types
- Sandbox mode for testing
- Unit tests

## License

This package is released under the [MIT License](LICENSE).
