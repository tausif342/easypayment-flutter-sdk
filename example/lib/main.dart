import 'package:flutter/material.dart';
import 'package:easypayment_flutter/easypayment_flutter.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Easy Payment Flutter SDK - Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF10B981),
        useMaterial3: true,
      ),
      home: const PaymentScreen(),
    );
  }
}

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late EasyPaymentClient _client;
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _amountController = TextEditingController(text: '100.00');
  final _nameController = TextEditingController(text: 'John Doe');
  final _emailController = TextEditingController(text: 'john@example.com');
  final _phoneController = TextEditingController(text: '+1234567890');
  final _referenceController = TextEditingController();

  PaymentMethod _selectedMethod = PaymentMethod.card;
  bool _isLoading = false;
  String? _statusMessage;
  PaymentResponse? _lastPayment;
  VerificationResponse? _verification;

  @override
  void initState() {
    super.initState();

    // Initialize the Easy Payment client
    _client = EasyPaymentClient.initialize(
      apiKey: 'your-api-key',
      apiSecret: 'your-api-secret',
      gatewaySlug: 'your-gateway-slug',
      sandbox: true, // Use sandbox mode for testing
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _referenceController.dispose();
    _client.dispose();
    super.dispose();
  }

  /// Create a payment using the API
  Future<void> _createPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _statusMessage = null;
      _verification = null;
    });

    try {
      final request = PaymentRequest(
        amount: double.parse(_amountController.text),
        method: _selectedMethod,
        customerName: _nameController.text,
        customerEmail: _emailController.text,
        customerPhone: _phoneController.text,
        reference: _referenceController.text.isNotEmpty
            ? _referenceController.text
            : null,
      );

      final response = await _client.createPayment(request);

      setState(() {
        _lastPayment = response;
        _statusMessage = 'Payment created! TrxID: ${response.trxId}';
      });

      // Show success snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment created: ${response.trxId}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on EasyPaymentException catch (e) {
      setState(() {
        _statusMessage = 'Error: ${e.message}';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Unexpected error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Verify the last payment
  Future<void> _verifyPayment() async {
    if (_lastPayment == null) return;

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final verification = await _client.verifyPayment(_lastPayment!.trxId);

      setState(() {
        _verification = verification;
        _statusMessage = 'Payment status: ${verification.status.value}';
      });

      if (mounted) {
        // Show payment status widget
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => PaymentStatusWidget(
            status: verification.status,
            amount: verification.amount,
            currency: verification.currency,
            trxId: verification.trxId,
            customerName: verification.customerName,
            onDone: () => Navigator.of(context).pop(),
            onRetry: verification.isFailed ? _createPayment : null,
          ),
        );
      }
    } on EasyPaymentException catch (e) {
      setState(() {
        _statusMessage = 'Verification error: ${e.message}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Show the payment bottom sheet
  void _showPaymentSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentSheet(
        client: _client,
        amount: double.tryParse(_amountController.text) ?? 0,
        currency: 'USD',
        customerName: _nameController.text,
        customerEmail: _emailController.text,
        customerPhone: _phoneController.text,
        reference: _referenceController.text.isNotEmpty
            ? _referenceController.text
            : null,
        onSuccess: (response) {
          Navigator.of(context).pop();
          setState(() {
            _lastPayment = response;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment created: ${response.trxId}'),
              backgroundColor: Colors.green,
            ),
          );
        },
        onFailure: (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment failed: ${error.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
      ),
    );
  }

  /// Refund the last payment
  Future<void> _refundPayment() async {
    if (_lastPayment == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _client.refundPayment(_lastPayment!.trxId);

      setState(() {
        _statusMessage = result['success'] == true
            ? 'Refund processed!'
            : 'Refund failed';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_statusMessage!),
            backgroundColor:
                result['success'] == true ? Colors.green : Colors.red,
          ),
        );
      }
    } on EasyPaymentException catch (e) {
      setState(() {
        _statusMessage = 'Refund error: ${e.message}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Easy Payment SDK'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const Text(
                'Payment Demo',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Test the Easy Payment Flutter SDK',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),

              // Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) return 'Enter a valid amount';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Required';
                  if (!value!.contains('@')) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Reference
              TextFormField(
                controller: _referenceController,
                decoration: const InputDecoration(
                  labelText: 'Reference (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Payment Method
              const Text(
                'Payment Method',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<PaymentMethod>(
                segments: const [
                  ButtonSegment(
                    value: PaymentMethod.card,
                    label: Text('Card'),
                    icon: Icon(Icons.credit_card),
                  ),
                  ButtonSegment(
                    value: PaymentMethod.mobile,
                    label: Text('Mobile'),
                    icon: Icon(Icons.phone_android),
                  ),
                  ButtonSegment(
                    value: PaymentMethod.bank,
                    label: Text('Bank'),
                    icon: Icon(Icons.account_balance),
                  ),
                ],
                selected: {_selectedMethod},
                onSelectionChanged: (methods) {
                  setState(() {
                    _selectedMethod = methods.first;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Action buttons
              FilledButton(
                onPressed: _isLoading ? null : _createPayment,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Create Payment'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _isLoading ? null : _showPaymentSheet,
                child: const Text('Open Payment Sheet'),
              ),
              if (_lastPayment != null) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _isLoading ? null : _verifyPayment,
                  child: const Text('Verify Payment'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _isLoading ? null : _refundPayment,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  child: const Text('Refund Payment'),
                ),
              ],

              // Status message
              if (_statusMessage != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],

              // Payment details
              if (_lastPayment != null) ...[
                const SizedBox(height: 24),
                _buildPaymentDetailsCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Last Payment',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const Divider(),
            _buildDetailRow('Transaction ID', _lastPayment!.trxId),
            _buildDetailRow('Status', _lastPayment!.status.value),
            _buildDetailRow('Amount', '\$${_lastPayment!.amount.toStringAsFixed(2)}'),
            if (_lastPayment!.paymentUrl != null)
              _buildDetailRow('Payment URL', _lastPayment!.paymentUrl!),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
