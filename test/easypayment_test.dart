import 'package:flutter_test/flutter_test.dart';

import 'package:easypayment_flutter/easypayment_flutter.dart';

void main() {
  group('PaymentMethod', () {
    test('fromString returns correct enum value', () {
      expect(PaymentMethod.fromString('card'), PaymentMethod.card);
      expect(PaymentMethod.fromString('mobile'), PaymentMethod.mobile);
      expect(PaymentMethod.fromString('bank'), PaymentMethod.bank);
    });

    test('fromString throws on invalid value', () {
      expect(
        () => PaymentMethod.fromString('invalid'),
        throwsArgumentError,
      );
    });

    test('value property returns correct string', () {
      expect(PaymentMethod.card.value, 'card');
      expect(PaymentMethod.mobile.value, 'mobile');
      expect(PaymentMethod.bank.value, 'bank');
    });

    test('displayName returns human-readable name', () {
      expect(PaymentMethod.card.displayName, 'Credit / Debit Card');
      expect(PaymentMethod.mobile.displayName, 'Mobile Payment');
      expect(PaymentMethod.bank.displayName, 'Bank Transfer');
    });
  });

  group('PaymentStatus', () {
    test('fromString returns correct enum value', () {
      expect(PaymentStatus.fromString('success'), PaymentStatus.success);
      expect(PaymentStatus.fromString('pending'), PaymentStatus.pending);
      expect(PaymentStatus.fromString('failed'), PaymentStatus.failed);
      expect(PaymentStatus.fromString('refunded'), PaymentStatus.refunded);
      expect(PaymentStatus.fromString('expired'), PaymentStatus.expired);
      expect(PaymentStatus.fromString('completed'), PaymentStatus.completed);
      expect(PaymentStatus.fromString('paid'), PaymentStatus.paid);
    });

    test('fromString returns unknown for invalid value', () {
      expect(PaymentStatus.fromString('invalid'), PaymentStatus.unknown);
    });

    test('isSuccessful is true for success statuses', () {
      expect(PaymentStatus.success.isSuccessful, true);
      expect(PaymentStatus.completed.isSuccessful, true);
      expect(PaymentStatus.paid.isSuccessful, true);
      expect(PaymentStatus.pending.isSuccessful, false);
      expect(PaymentStatus.failed.isSuccessful, false);
    });

    test('isPending is true only for pending status', () {
      expect(PaymentStatus.pending.isPending, true);
      expect(PaymentStatus.success.isPending, false);
      expect(PaymentStatus.failed.isPending, false);
    });

    test('isFailed is true for failed and expired statuses', () {
      expect(PaymentStatus.failed.isFailed, true);
      expect(PaymentStatus.expired.isFailed, true);
      expect(PaymentStatus.success.isFailed, false);
      expect(PaymentStatus.pending.isFailed, false);
    });

    test('isRefunded is true only for refunded status', () {
      expect(PaymentStatus.refunded.isRefunded, true);
      expect(PaymentStatus.success.isRefunded, false);
      expect(PaymentStatus.failed.isRefunded, false);
    });
  });

  group('PaymentRequest', () {
    test('toJson includes all required fields', () {
      final request = PaymentRequest(
        amount: 100.0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      final json = request.toJson();

      expect(json['amount'], 100.0);
      expect(json['method'], 'card');
      expect(json['customerName'], 'John Doe');
      expect(json['customerEmail'], 'john@example.com');
      expect(json['customerPhone'], '+1234567890');
      expect(json.containsKey('reference'), false);
    });

    test('toJson includes reference when provided', () {
      final request = PaymentRequest(
        amount: 50.0,
        method: PaymentMethod.mobile,
        customerName: 'Jane Doe',
        customerEmail: 'jane@example.com',
        customerPhone: '+9876543210',
        reference: 'ORDER-123',
      );

      final json = request.toJson();

      expect(json['reference'], 'ORDER-123');
    });

    test('validate passes for valid request', () {
      final request = PaymentRequest(
        amount: 100.0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      expect(() => request.validate(), returnsNormally);
    });

    test('validate throws for zero amount', () {
      final request = PaymentRequest(
        amount: 0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      expect(() => request.validate(), throwsArgumentError);
    });

    test('validate throws for negative amount', () {
      final request = PaymentRequest(
        amount: -10.0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      expect(() => request.validate(), throwsArgumentError);
    });

    test('validate throws for empty name', () {
      final request = PaymentRequest(
        amount: 100.0,
        method: PaymentMethod.card,
        customerName: '   ',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      expect(() => request.validate(), throwsArgumentError);
    });

    test('validate throws for invalid email', () {
      final request = PaymentRequest(
        amount: 100.0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'invalid-email',
        customerPhone: '+1234567890',
      );

      expect(() => request.validate(), throwsArgumentError);
    });

    test('copyWith creates a modified copy', () {
      final request = PaymentRequest(
        amount: 100.0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      final modified = request.copyWith(
        amount: 200.0,
        method: PaymentMethod.bank,
      );

      expect(modified.amount, 200.0);
      expect(modified.method, PaymentMethod.bank);
      expect(modified.customerName, 'John Doe');
      expect(modified.customerEmail, 'john@example.com');
    });

    test('fromJson creates correct instance', () {
      final json = {
        'amount': 75.0,
        'method': 'mobile',
        'customerName': 'Alice',
        'customerEmail': 'alice@example.com',
        'customerPhone': '+1111111111',
        'reference': 'REF-001',
      };

      final request = PaymentRequest.fromJson(json);

      expect(request.amount, 75.0);
      expect(request.method, PaymentMethod.mobile);
      expect(request.customerName, 'Alice');
      expect(request.customerEmail, 'alice@example.com');
      expect(request.customerPhone, '+1111111111');
      expect(request.reference, 'REF-001');
    });

    test('equality works correctly', () {
      final request1 = PaymentRequest(
        amount: 100.0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      final request2 = PaymentRequest(
        amount: 100.0,
        method: PaymentMethod.card,
        customerName: 'John Doe',
        customerEmail: 'john@example.com',
        customerPhone: '+1234567890',
      );

      expect(request1, equals(request2));
      expect(request1.hashCode, equals(request2.hashCode));
    });
  });

  group('PaymentResponse', () {
    test('fromJson creates correct instance', () {
      final json = {
        'trxId': 'trx_abc123',
        'status': 'success',
        'amount': 100.0,
        'paymentUrl': 'https://pay.easypayment.dev/abc123',
        'method': 'card',
        'reference': 'ORDER-001',
        'createdAt': '2024-01-01T00:00:00Z',
      };

      final response = PaymentResponse.fromJson(json);

      expect(response.trxId, 'trx_abc123');
      expect(response.status, PaymentStatus.success);
      expect(response.amount, 100.0);
      expect(response.paymentUrl, 'https://pay.easypayment.dev/abc123');
      expect(response.method, 'card');
      expect(response.reference, 'ORDER-001');
      expect(response.isSuccessful, true);
      expect(response.hasPaymentUrl, true);
    });

    test('fromJson handles missing optional fields', () {
      final json = {
        'trxId': 'trx_xyz789',
        'status': 'pending',
        'amount': 50.0,
      };

      final response = PaymentResponse.fromJson(json);

      expect(response.trxId, 'trx_xyz789');
      expect(response.status, PaymentStatus.pending);
      expect(response.amount, 50.0);
      expect(response.paymentUrl, isNull);
      expect(response.hasPaymentUrl, false);
      expect(response.isSuccessful, false);
      expect(response.isPending, true);
    });

    test('toJson includes all fields', () {
      const response = PaymentResponse(
        trxId: 'trx_test',
        status: PaymentStatus.success,
        amount: 75.0,
        paymentUrl: 'https://pay.easypayment.dev/test',
        method: 'mobile',
        reference: 'REF-001',
      );

      final json = response.toJson();

      expect(json['trxId'], 'trx_test');
      expect(json['status'], 'success');
      expect(json['amount'], 75.0);
      expect(json['paymentUrl'], 'https://pay.easypayment.dev/test');
    });

    test('isSuccessful works for all success variants', () {
      for (final status in [PaymentStatus.success, PaymentStatus.completed, PaymentStatus.paid]) {
        final response = PaymentResponse(
          trxId: 'test',
          status: status,
          amount: 10.0,
        );
        expect(response.isSuccessful, true);
      }
    });
  });

  group('VerificationResponse', () {
    test('fromJson creates correct instance', () {
      final json = {
        'trxId': 'trx_verify123',
        'status': 'success',
        'amount': 250.0,
        'currency': 'USD',
        'method': 'card',
        'customerName': 'John Doe',
        'customerEmail': 'john@example.com',
        'customerPhone': '+1234567890',
        'reference': 'ORDER-456',
        'slug': 'my-gateway',
        'createdAt': '2024-01-01T12:00:00Z',
        'updatedAt': '2024-01-01T12:05:00Z',
      };

      final response = VerificationResponse.fromJson(json);

      expect(response.trxId, 'trx_verify123');
      expect(response.status, PaymentStatus.success);
      expect(response.amount, 250.0);
      expect(response.currency, 'USD');
      expect(response.method, 'card');
      expect(response.customerName, 'John Doe');
      expect(response.customerEmail, 'john@example.com');
      expect(response.customerPhone, '+1234567890');
      expect(response.reference, 'ORDER-456');
      expect(response.slug, 'my-gateway');
      expect(response.isSuccessful, true);
      expect(response.isPending, false);
      expect(response.isFailed, false);
      expect(response.isRefunded, false);
    });

    test('toJson includes all fields', () {
      const response = VerificationResponse(
        trxId: 'trx_test',
        status: PaymentStatus.pending,
        amount: 100.0,
        currency: 'EUR',
        method: 'bank',
      );

      final json = response.toJson();

      expect(json['trxId'], 'trx_test');
      expect(json['status'], 'pending');
      expect(json['amount'], 100.0);
      expect(json['currency'], 'EUR');
      expect(json['method'], 'bank');
    });
  });

  group('EasyPaymentException', () {
    test('toString includes message', () {
      const exception = EasyPaymentException(message: 'Test error');
      expect(exception.toString(), contains('Test error'));
      expect(exception.toString(), contains('EasyPaymentException'));
    });

    test('toString includes code and status code when provided', () {
      const exception = EasyPaymentException(
        message: 'API error',
        code: 'INVALID_KEY',
        statusCode: 401,
      );

      final str = exception.toString();
      expect(str, contains('INVALID_KEY'));
      expect(str, contains('401'));
    });

    test('ExceptionFactory creates correct exception types', () {
      final authException = EasyPaymentExceptionFactory.fromHttpResponse(
        statusCode: 401,
        message: 'Unauthorized',
      );
      expect(authException, isA<EasyPaymentAuthenticationException>());

      final invalidException = EasyPaymentExceptionFactory.fromHttpResponse(
        statusCode: 400,
        message: 'Bad request',
      );
      expect(invalidException, isA<EasyPaymentInvalidRequestException>());

      final notFoundException = EasyPaymentExceptionFactory.fromHttpResponse(
        statusCode: 404,
        message: 'Not found',
      );
      expect(notFoundException, isA<EasyPaymentNotFoundException>());

      final rateLimitException = EasyPaymentExceptionFactory.fromHttpResponse(
        statusCode: 429,
        message: 'Too many requests',
      );
      expect(rateLimitException, isA<EasyPaymentRateLimitException>());

      final serverException = EasyPaymentExceptionFactory.fromHttpResponse(
        statusCode: 500,
        message: 'Server error',
      );
      expect(serverException, isA<EasyPaymentServerException>());
    });
  });

  group('EasyPaymentClient', () {
    tearDown(() {
      EasyPaymentClient.reset();
    });

    test('initialize creates a client instance', () {
      final client = EasyPaymentClient.initialize(
        apiKey: 'test-key',
        apiSecret: 'test-secret',
        gatewaySlug: 'test-slug',
        sandbox: true,
      );

      expect(client, isNotNull);
      expect(EasyPaymentClient.isInitialized, true);
    });

    test('instance getter returns the singleton', () {
      final client = EasyPaymentClient.initialize(
        apiKey: 'test-key',
        apiSecret: 'test-secret',
        gatewaySlug: 'test-slug',
      );

      expect(EasyPaymentClient.instance, same(client));
    });

    test('instance getter throws when not initialized', () {
      expect(
        () => EasyPaymentClient.instance,
        throwsA(isA<EasyPaymentException>()),
      );
    });

    test('reset clears the singleton', () {
      EasyPaymentClient.initialize(
        apiKey: 'test-key',
        apiSecret: 'test-secret',
        gatewaySlug: 'test-slug',
      );

      expect(EasyPaymentClient.isInitialized, true);

      EasyPaymentClient.reset();

      expect(EasyPaymentClient.isInitialized, false);
    });

    test('config uses sandbox URL when sandbox is true', () {
      final client = EasyPaymentClient.initialize(
        apiKey: 'test-key',
        apiSecret: 'test-secret',
        gatewaySlug: 'test-slug',
        sandbox: true,
      );

      expect(client.config.apiBaseUrl, contains('sandbox'));
    });

    test('config uses production URL when sandbox is false', () {
      final client = EasyPaymentClient.initialize(
        apiKey: 'test-key',
        apiSecret: 'test-secret',
        gatewaySlug: 'test-slug',
        sandbox: false,
      );

      expect(client.config.apiBaseUrl, isNot(contains('sandbox')));
    });

    test('config uses custom baseUrl when provided', () {
      final client = EasyPaymentClient.initialize(
        apiKey: 'test-key',
        apiSecret: 'test-secret',
        gatewaySlug: 'test-slug',
        baseUrl: 'https://custom.api.dev',
      );

      expect(client.config.apiBaseUrl, 'https://custom.api.dev');
    });
  });

  group('EasyPaymentConfig', () {
    test('default values are set correctly', () {
      const config = EasyPaymentConfig(
        apiKey: 'key',
        apiSecret: 'secret',
        gatewaySlug: 'slug',
      );

      expect(config.sandbox, false);
      expect(config.baseUrl, isNull);
      expect(config.timeout, const Duration(seconds: 30));
    });

    test('apiBaseUrl returns sandbox URL when sandbox is true', () {
      const config = EasyPaymentConfig(
        apiKey: 'key',
        apiSecret: 'secret',
        gatewaySlug: 'slug',
        sandbox: true,
      );

      expect(config.apiBaseUrl, 'https://sandbox-api.easypayment.dev');
    });

    test('apiBaseUrl returns production URL when sandbox is false', () {
      const config = EasyPaymentConfig(
        apiKey: 'key',
        apiSecret: 'secret',
        gatewaySlug: 'slug',
        sandbox: false,
      );

      expect(config.apiBaseUrl, 'https://api.easypayment.dev');
    });

    test('apiBaseUrl returns custom URL when baseUrl is set', () {
      const config = EasyPaymentConfig(
        apiKey: 'key',
        apiSecret: 'secret',
        gatewaySlug: 'slug',
        baseUrl: 'https://custom.api.dev',
        sandbox: true, // Should be ignored when baseUrl is set
      );

      expect(config.apiBaseUrl, 'https://custom.api.dev');
    });
  });
}
