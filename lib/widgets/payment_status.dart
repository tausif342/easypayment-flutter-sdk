import 'package:flutter/material.dart';

import 'package:easypayment_flutter/src/models/payment_response.dart';

/// A widget that displays the current payment status with appropriate
/// visuals and animations.
///
/// This widget can be used to show payment success, pending, failed,
/// or refunded states.
///
/// Example:
/// ```dart
/// PaymentStatusWidget(
///   status: PaymentStatus.success,
///   amount: 99.99,
///   currency: 'USD',
///   trxId: 'trx_abc123',
///   onRetry: () => _retryPayment(),
///   onDone: () => Navigator.of(context).pop(),
/// )
/// ```
class PaymentStatusWidget extends StatelessWidget {
  /// The current payment status.
  final PaymentStatus status;

  /// The payment amount.
  final double? amount;

  /// The currency code.
  final String? currency;

  /// The transaction ID.
  final String? trxId;

  /// Optional customer name.
  final String? customerName;

  /// Optional message to display.
  final String? message;

  /// Callback when the user taps "Retry" (shown on failed status).
  final VoidCallback? onRetry;

  /// Callback when the user taps "Done" or "Close".
  final VoidCallback? onDone;

  /// Whether to show the transaction ID.
  final bool showTrxId;

  /// Custom primary color.
  final Color? primaryColor;

  const PaymentStatusWidget({
    super.key,
    required this.status,
    this.amount,
    this.currency,
    this.trxId,
    this.customerName,
    this.message,
    this.onRetry,
    this.onDone,
    this.showTrxId = true,
    this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),

          // Status icon
          _buildStatusIcon(),

          const SizedBox(height: 24),

          // Status title
          _buildStatusTitle(context),

          const SizedBox(height: 8),

          // Status description
          _buildStatusDescription(context),

          // Amount
          if (amount != null) ...[
            const SizedBox(height: 24),
            _buildAmountDisplay(context),
          ],

          // Transaction ID
          if (showTrxId && trxId != null) ...[
            const SizedBox(height: 16),
            _buildTrxIdDisplay(context),
          ],

          // Custom message
          if (message != null) ...[
            const SizedBox(height: 16),
            _buildCustomMessage(context),
          ],

          const SizedBox(height: 32),

          // Action buttons
          _buildActions(context),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStatusIcon() {
    switch (status) {
      case PaymentStatus.success:
      case PaymentStatus.completed:
      case PaymentStatus.paid:
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle,
            size: 48,
            color: Color(0xFF4CAF50),
          ),
        );
      case PaymentStatus.pending:
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFFFFC107).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.access_time,
            size: 48,
            color: Color(0xFFFFC107),
          ),
        );
      case PaymentStatus.failed:
      case PaymentStatus.expired:
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFFF44336).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.error,
            size: 48,
            color: Color(0xFFF44336),
          ),
        );
      case PaymentStatus.refunded:
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF2196F3).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.replay,
            size: 48,
            color: Color(0xFF2196F3),
          ),
        );
      case PaymentStatus.unknown:
        return Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.help_outline,
            size: 48,
            color: Colors.grey[600],
          ),
        );
    }
  }

  Widget _buildStatusTitle(BuildContext context) {
    String title;
    switch (status) {
      case PaymentStatus.success:
      case PaymentStatus.completed:
      case PaymentStatus.paid:
        title = 'Payment Successful!';
        break;
      case PaymentStatus.pending:
        title = 'Payment Pending';
        break;
      case PaymentStatus.failed:
        title = 'Payment Failed';
        break;
      case PaymentStatus.expired:
        title = 'Payment Expired';
        break;
      case PaymentStatus.refunded:
        title = 'Payment Refunded';
        break;
      case PaymentStatus.unknown:
        title = 'Payment Status Unknown';
        break;
    }

    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildStatusDescription(BuildContext context) {
    String description;
    switch (status) {
      case PaymentStatus.success:
      case PaymentStatus.completed:
      case PaymentStatus.paid:
        description = customerName != null
            ? 'Your payment has been processed successfully, $customerName.'
            : 'Your payment has been processed successfully.';
        break;
      case PaymentStatus.pending:
        description = 'Your payment is being processed. You will be notified once it is confirmed.';
        break;
      case PaymentStatus.failed:
        description = 'Your payment could not be processed. Please try again.';
        break;
      case PaymentStatus.expired:
        description = 'The payment session has expired. Please initiate a new payment.';
        break;
      case PaymentStatus.refunded:
        description = 'The payment has been refunded to your original payment method.';
        break;
      case PaymentStatus.unknown:
        description = 'The payment status could not be determined. Please contact support.';
        break;
    }

    return Text(
      description,
      style: TextStyle(
        fontSize: 15,
        color: Colors.grey[600],
        height: 1.4,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildAmountDisplay(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (currency != null) ...[
            Text(
              currency!,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            amount!.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrxIdDisplay(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Transaction ID: ',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
          Flexible(
            child: Text(
              trxId!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                fontFamily: 'monospace',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomMessage(BuildContext context) {
    return Text(
      message!,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[700],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActions(BuildContext context) {
    final primaryColor = this.primaryColor ?? Theme.of(context).primaryColor;

    if (status.isFailed || status == PaymentStatus.expired) {
      return Column(
        children: [
          if (onRetry != null)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          if (onRetry != null && onDone != null)
            const SizedBox(height: 12),
          if (onDone != null)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: onDone,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey[700],
                  side: BorderSide(color: Colors.grey[300]!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
        ],
      );
    }

    if (status.isPending) {
      return Column(
        children: [
          if (onDone != null)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: onDone,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey[700],
                  side: BorderSide(color: Colors.grey[300]!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
        ],
      );
    }

    // Success or refunded
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onDone,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Done',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
