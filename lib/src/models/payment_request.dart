/// Payment method types supported by Easy Payment.
enum PaymentMethod {
  /// Credit or debit card payment.
  card('card'),

  /// Mobile wallet payment.
  mobile('mobile'),

  /// Bank transfer payment.
  bank('bank');

  const PaymentMethod(this.value);

  /// The string value sent to the API.
  final String value;

  /// Create a [PaymentMethod] from a string value.
  static PaymentMethod fromString(String value) {
    switch (value.toLowerCase()) {
      case 'card':
        return PaymentMethod.card;
      case 'mobile':
        return PaymentMethod.mobile;
      case 'bank':
        return PaymentMethod.bank;
      default:
        throw ArgumentError('Unsupported payment method: $value');
    }
  }

  /// Human-readable display name.
  String get displayName {
    switch (this) {
      case PaymentMethod.card:
        return 'Credit / Debit Card';
      case PaymentMethod.mobile:
        return 'Mobile Payment';
      case PaymentMethod.bank:
        return 'Bank Transfer';
    }
  }

  @override
  String toString() => value;
}

/// Request model for creating a payment.
///
/// Contains all the required and optional parameters for
/// initiating a payment through the Easy Payment API.
///
/// Example:
/// ```dart
/// final request = PaymentRequest(
///   amount: 100.0,
///   method: PaymentMethod.card,
///   customerName: 'John Doe',
///   customerEmail: 'john@example.com',
///   customerPhone: '+1234567890',
///   reference: 'ORDER-123',
/// );
/// ```
class PaymentRequest {
  /// The payment amount.
  ///
  /// Must be a positive number.
  final double amount;

  /// The payment method.
  final PaymentMethod method;

  /// Customer's full name.
  final String customerName;

  /// Customer's email address.
  final String customerEmail;

  /// Customer's phone number.
  final String customerPhone;

  /// Optional reference for tracking (e.g., order ID).
  final String? reference;

  const PaymentRequest({
    required this.amount,
    required this.method,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    this.reference,
  });

  /// Create a copy with optional overrides.
  PaymentRequest copyWith({
    double? amount,
    PaymentMethod? method,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? reference,
  }) {
    return PaymentRequest(
      amount: amount ?? this.amount,
      method: method ?? this.method,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      reference: reference ?? this.reference,
    );
  }

  /// Convert to JSON for API request.
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'amount': amount,
      'method': method.value,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
    };

    if (reference != null) {
      json['reference'] = reference;
    }

    return json;
  }

  /// Create from JSON.
  factory PaymentRequest.fromJson(Map<String, dynamic> json) {
    return PaymentRequest(
      amount: (json['amount'] as num).toDouble(),
      method: PaymentMethod.fromString(json['method'] as String),
      customerName: json['customerName'] as String,
      customerEmail: json['customerEmail'] as String,
      customerPhone: json['customerPhone'] as String,
      reference: json['reference'] as String?,
    );
  }

  /// Validate the request fields.
  ///
  /// Throws [ArgumentError] if any validation fails.
  void validate() {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }
    if (customerName.trim().isEmpty) {
      throw ArgumentError('Customer name is required');
    }
    if (customerEmail.trim().isEmpty) {
      throw ArgumentError('Customer email is required');
    }
    // Basic email validation
    if (!customerEmail.contains('@') || !customerEmail.contains('.')) {
      throw ArgumentError('Invalid email address');
    }
    if (customerPhone.trim().isEmpty) {
      throw ArgumentError('Customer phone is required');
    }
  }

  @override
  String toString() {
    return 'PaymentRequest(amount: $amount, method: ${method.value}, '
        'customerName: $customerName, customerEmail: $customerEmail, '
        'customerPhone: $customerPhone, reference: $reference)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentRequest &&
        other.amount == amount &&
        other.method == method &&
        other.customerName == customerName &&
        other.customerEmail == customerEmail &&
        other.customerPhone == customerPhone &&
        other.reference == reference;
  }

  @override
  int get hashCode {
    return Object.hash(
      amount,
      method,
      customerName,
      customerEmail,
      customerPhone,
      reference,
    );
  }
}
