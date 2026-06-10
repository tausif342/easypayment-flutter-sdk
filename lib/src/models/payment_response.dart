/// Payment status types returned by the Easy Payment API.
enum PaymentStatus {
  /// Payment has been successfully completed.
  success('success'),

  /// Payment is pending and awaiting completion.
  pending('pending'),

  /// Payment has failed.
  failed('failed'),

  /// Payment has been refunded.
  refunded('refunded'),

  /// Payment has expired without completion.
  expired('expired'),

  /// Payment is completed (alias for success).
  completed('completed'),

  /// Payment was paid (alias for success).
  paid('paid'),

  /// Unknown status.
  unknown('unknown');

  const PaymentStatus(this.value);

  /// The string value from the API.
  final String value;

  /// Create a [PaymentStatus] from a string value.
  static PaymentStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'success':
        return PaymentStatus.success;
      case 'pending':
        return PaymentStatus.pending;
      case 'failed':
        return PaymentStatus.failed;
      case 'refunded':
        return PaymentStatus.refunded;
      case 'expired':
        return PaymentStatus.expired;
      case 'completed':
        return PaymentStatus.completed;
      case 'paid':
        return PaymentStatus.paid;
      default:
        return PaymentStatus.unknown;
    }
  }

  /// Whether this status represents a successful payment.
  bool get isSuccessful =>
      this == PaymentStatus.success ||
      this == PaymentStatus.completed ||
      this == PaymentStatus.paid;

  /// Whether this status represents a pending payment.
  bool get isPending => this == PaymentStatus.pending;

  /// Whether this status represents a failed payment.
  bool get isFailed =>
      this == PaymentStatus.failed || this == PaymentStatus.expired;

  /// Whether this status represents a refunded payment.
  bool get isRefunded => this == PaymentStatus.refunded;

  @override
  String toString() => value;
}

/// Response model for a payment creation request.
///
/// Contains the transaction details returned by the
/// Easy Payment API after creating a payment.
///
/// Example:
/// ```dart
/// final response = await client.createPayment(request);
/// print('Transaction ID: ${response.trxId}');
/// print('Payment URL: ${response.paymentUrl}');
/// print('Status: ${response.status.value}');
/// ```
class PaymentResponse {
  /// The unique transaction ID for this payment.
  final String trxId;

  /// The payment status.
  final PaymentStatus status;

  /// The payment amount.
  final double amount;

  /// The URL to redirect the customer to for payment completion.
  ///
  /// May be null if the payment doesn't require a redirect.
  final String? paymentUrl;

  /// The payment method used.
  final String? method;

  /// A reference for tracking (if provided in the request).
  final String? reference;

  /// The date/time the payment was created.
  final String? createdAt;

  /// Additional data returned by the API.
  final Map<String, dynamic>? metadata;

  const PaymentResponse({
    required this.trxId,
    required this.status,
    required this.amount,
    this.paymentUrl,
    this.method,
    this.reference,
    this.createdAt,
    this.metadata,
  });

  /// Whether this payment is successful.
  bool get isSuccessful => status.isSuccessful;

  /// Whether this payment is pending.
  bool get isPending => status.isPending;

  /// Whether this payment has failed.
  bool get isFailed => status.isFailed;

  /// Whether a payment URL is available for redirect.
  bool get hasPaymentUrl => paymentUrl != null && paymentUrl!.isNotEmpty;

  /// Create from JSON response.
  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      trxId: json['trxId'] as String? ?? '',
      status: PaymentStatus.fromString(
        json['status'] as String? ?? 'pending',
      ),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentUrl: json['paymentUrl'] as String?,
      method: json['method'] as String?,
      reference: json['reference'] as String?,
      createdAt: json['createdAt'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert to JSON.
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'trxId': trxId,
      'status': status.value,
      'amount': amount,
    };

    if (paymentUrl != null) json['paymentUrl'] = paymentUrl;
    if (method != null) json['method'] = method;
    if (reference != null) json['reference'] = reference;
    if (createdAt != null) json['createdAt'] = createdAt;
    if (metadata != null) json['metadata'] = metadata;

    return json;
  }

  @override
  String toString() {
    return 'PaymentResponse(trxId: $trxId, status: ${status.value}, '
        'amount: $amount, paymentUrl: $paymentUrl)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentResponse &&
        other.trxId == trxId &&
        other.status == status &&
        other.amount == amount &&
        other.paymentUrl == paymentUrl &&
        other.method == method &&
        other.reference == reference;
  }

  @override
  int get hashCode {
    return Object.hash(trxId, status, amount, paymentUrl, method, reference);
  }
}
