import 'package:flutter/material.dart';

import 'package:easypayment_flutter/src/client.dart';
import 'package:easypayment_flutter/src/exceptions.dart';
import 'package:easypayment_flutter/src/models/payment_request.dart';
import 'package:easypayment_flutter/src/models/payment_response.dart';

/// A customizable bottom sheet widget for initiating payments.
///
/// This widget provides a complete UI for customers to review
/// payment details and submit their payment.
///
/// Example:
/// ```dart
/// void _showPaymentSheet() {
///   showModalBottomSheet(
///     context: context,
///     isScrollControlled: true,
///     builder: (context) => PaymentSheet(
///       client: paymentClient,
///       amount: 99.99,
///       customerName: 'John Doe',
///       customerEmail: 'john@example.com',
///       customerPhone: '+1234567890',
///       onSuccess: (response) {
///         Navigator.of(context).pop();
///         ScaffoldMessenger.of(context).showSnackBar(
///           SnackBar(content: Text('Payment successful!')),
///         );
///       },
///       onFailure: (error) {
///         ScaffoldMessenger.of(context).showSnackBar(
///           SnackBar(content: Text('Payment failed: $error')),
///         );
///       },
///     ),
///   );
/// }
/// ```
class PaymentSheet extends StatefulWidget {
  /// The Easy Payment client instance.
  final EasyPaymentClient client;

  /// The payment amount.
  final double amount;

  /// The currency code (e.g., USD, EUR).
  final String currency;

  /// Customer's full name.
  final String customerName;

  /// Customer's email address.
  final String customerEmail;

  /// Customer's phone number.
  final String customerPhone;

  /// Optional reference for tracking.
  final String? reference;

  /// Available payment methods (defaults to all).
  final List<PaymentMethod> paymentMethods;

  /// Callback when payment is successful.
  final void Function(PaymentResponse response)? onSuccess;

  /// Callback when payment fails.
  final void Function(EasyPaymentException error)? onFailure;

  /// Callback when the sheet is dismissed.
  final VoidCallback? onDismiss;

  /// Custom title for the sheet.
  final String? title;

  /// Custom description for the sheet.
  final String? description;

  /// Whether to show the secure badge.
  final bool showSecureBadge;

  /// Custom theme colors.
  final Color? primaryColor;

  const PaymentSheet({
    super.key,
    required this.client,
    required this.amount,
    this.currency = 'USD',
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    this.reference,
    this.paymentMethods = PaymentMethod.values,
    this.onSuccess,
    this.onFailure,
    this.onDismiss,
    this.title,
    this.description,
    this.showSecureBadge = true,
    this.primaryColor,
  });

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  PaymentMethod _selectedMethod = PaymentMethod.card;
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final request = PaymentRequest(
        amount: widget.amount,
        method: _selectedMethod,
        customerName: widget.customerName,
        customerEmail: widget.customerEmail,
        customerPhone: widget.customerPhone,
        reference: widget.reference,
      );

      request.validate();

      final response = await widget.client.createPayment(request);

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
      });

      if (response.isSuccessful || response.isPending) {
        widget.onSuccess?.call(response);
      } else {
        _setError('Payment was not successful. Status: ${response.status.value}');
      }
    } on EasyPaymentException catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
      });
      _setError(e.message);
      widget.onFailure?.call(e);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
      });
      _setError('An unexpected error occurred: ${e.toString()}');
      widget.onFailure?.call(
        EasyPaymentException(message: e.toString()),
      );
    }
  }

  void _setError(String message) {
    setState(() {
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = widget.primaryColor ?? theme.primaryColor;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          _buildDragHandle(),

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                bottom: bottomPadding + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  _buildTitle(primaryColor),

                  const SizedBox(height: 16),

                  // Amount display
                  _buildAmountDisplay(primaryColor),

                  const SizedBox(height: 24),

                  // Payment method selection
                  _buildPaymentMethodSelector(primaryColor),

                  const SizedBox(height: 24),

                  // Error message
                  if (_errorMessage != null) ...[
                    _buildErrorMessage(),
                    const SizedBox(height: 16),
                  ],

                  // Pay button
                  _buildPayButton(primaryColor),

                  const SizedBox(height: 12),

                  // Secure badge
                  if (widget.showSecureBadge) _buildSecureBadge(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title ?? 'Complete Payment',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        if (widget.description != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.description!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAmountDisplay(Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.currency,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            widget.amount.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSelector(Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Method',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ...widget.paymentMethods.map((method) {
          return _buildPaymentMethodOption(method, primaryColor);
        }),
      ],
    );
  }

  Widget _buildPaymentMethodOption(PaymentMethod method, Color primaryColor) {
    final isSelected = _selectedMethod == method;

    IconData icon;
    String subtitle;
    switch (method) {
      case PaymentMethod.card:
        icon = Icons.credit_card;
        subtitle = 'Pay with credit or debit card';
        break;
      case PaymentMethod.mobile:
        icon = Icons.phone_android;
        subtitle = 'Pay with mobile wallet';
        break;
      case PaymentMethod.bank:
        icon = Icons.account_balance;
        subtitle = 'Pay via bank transfer';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: _isProcessing
            ? null
            : () {
                setState(() {
                  _selectedMethod = method;
                });
              },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? primaryColor : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? primaryColor.withValues(alpha: 0.05) : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? primaryColor : Colors.grey[600],
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.displayName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? primaryColor : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: primaryColor,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[700], size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(
                fontSize: 13,
                color: Colors.red[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayButton(Color primaryColor) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : _processPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: _isProcessing
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'Pay ${widget.currency} ${widget.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildSecureBadge() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 6),
        Text(
          'Secured by Easy Payment',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }
}
