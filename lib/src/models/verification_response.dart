import 'payment_response.dart';

/// Response model for a payment verification request.
///
/// Contains the full payment details and current status
/// returned by the Easy Payment API when verifying a payment.
///
/// Example:
/// ```dart
/// final verification = await client.verifyPayment('trx_abc123');
/// if (verification.isSuccessful) {
///   print('Amount paid: ${verification.amount}');
///   print('Customer: ${verification.customerName}');
/// }
/// ```
class VerificationResponse {
  /// The unique transaction ID.
  final String trxId;

  /// The current payment status.
  final PaymentStatus status;

  /// The payment amount.
  final double amount;

  /// The currency code (e.g., USD, EUR).
  final String? currency;

  /// The payment method used.
  final String? method;

  /// Customer's full name.
  final String? customerName;

  /// Customer's email address.
  final String? customerEmail;

  /// Customer's phone number.
  final String? customerPhone;

  /// The reference provided during payment creation.
  final String? reference;

  /// The gateway slug used for this payment.
  final String? slug;

  /// The date/time the payment was created.
  final String? createdAt;

  /// The date/time the payment was last updated.
  final String? updatedAt;

  /// Additional data returned by the API.
  final Map<String, dynamic>? metadata;

  const VerificationResponse({
    required this.trxId,
    required this.status,
    required this.amount,
    this.currency,
    this.method,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.reference,
    this.slug,
    this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  /// Whether the payment is successful.
  bool get isSuccessful => status.isSuccessful;

  /// Whether the payment is pending.
  bool get isPending => status.isPending;

  /// Whether the payment has failed.
  bool get isFailed => status.isFailed;

  /// Whether the payment has been refunded.
  bool get isRefunded => status.isRefunded;

  /// Create from JSON response.
  factory VerificationResponse.fromJson(Map<String, dynamic> json) {
    return VerificationResponse(
      trxId: json['trxId'] as String? ?? '',
      status: PaymentStatus.fromString(
        json['status'] as String? ?? 'unknown',
      ),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String?,
      method: json['method'] as String?,
      customerName: json['customerName'] as String?,
      customerEmail: json['customerEmail'] as String?,
      customerPhone: json['customerPhone'] as String?,
      reference: json['reference'] as String?,
      slug: json['slug'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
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

    if (currency != null) json['currency'] = currency;
    if (method != null) json['method'] = method;
    if (customerName != null) json['customerName'] = customerName;
    if (customerEmail != null) json['customerEmail'] = customerEmail;
    if (customerPhone != null) json['customerPhone'] = customerPhone;
    if (reference != null) json['reference'] = reference;
    if (slug != null) json['slug'] = slug;
    if (createdAt != null) json['createdAt'] = createdAt;
    if (updatedAt != null) json['updatedAt'] = updatedAt;
    if (metadata != null) json['metadata'] = metadata;

    return json;
  }

  @override
  String toString() {
    return 'VerificationResponse(trxId: $trxId, status: ${status.value}, '
        'amount: $amount, currency: $currency)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerificationResponse &&
        other.trxId == trxId &&
        other.status == status &&
        other.amount == amount &&
        other.currency == currency &&
        other.method == method &&
        other.customerName == customerName &&
        other.customerEmail == customerEmail &&
        other.reference == reference;
  }

  @override
  int get hashCode {
    return Object.hash(
      trxId,
      status,
      amount,
      currency,
      method,
      customerName,
      customerEmail,
      reference,
    );
  }
}
