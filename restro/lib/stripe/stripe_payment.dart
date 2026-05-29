import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Customers home/menu.dart';

// @author Saksham Nirula - Payment processing module
class StripePaymentPage extends StatefulWidget {
  final double totalAmount;
  const StripePaymentPage({super.key, required this.totalAmount});

  @override
  State<StripePaymentPage> createState() => _StripePaymentPageState();
}

// @author Saksham Nirula
class _StripePaymentPageState extends State<StripePaymentPage> {
  bool _isLoading = true;
  bool _isPaying = false;

  final String _publishableKey = String.fromEnvironment('STRIPE_PUBLISHABLE_KEY', defaultValue: '');
  final String _merchantId = 'merchant.com.restro.app';

  CardFieldInputDetails? _cardDetails;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initStripe();
  }

  Future<void> _initStripe() async {
    try {
      Stripe.publishableKey = _publishableKey;
      Stripe.merchantIdentifier = _merchantId;
      await Stripe.instance.applySettings();
      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Stripe initialization failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stripe initialization failed: $e')),
        );
      }
      Navigator.pop(context);
    }
  }

  // @author Saksham Nirula
  Future<void> _saveOrderToFirestore() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final firestore = FirebaseFirestore.instance;

  final items = Cart.items.values.map((item) {
    return {
      'title': item.title,
      'price': double.tryParse(item.price) ?? 0.0,
      'quantity': item.quantity,
      'image': item.image,
    };
  }).toList();

  final orderData = {
    'total': widget.totalAmount,
    'items': items,
    'status': 'Paid',
    'createdAt': FieldValue.serverTimestamp(),
  };

  final infoRef = firestore
      .collection('customers')
      .doc('users')
      .collection(user.uid)
      .doc('info');

  final orderHistoryRef = infoRef.collection('order history');
  final orderHistorySnap = await orderHistoryRef.get();

  if (orderHistorySnap.docs.isEmpty) {
    await infoRef.set({
      'hasOrderHistory': true,
      'lastOrderAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  await orderHistoryRef.add(orderData);
}


  // @author Saksham Nirula
  Future<void> _processPayment() async {
    if (_cardDetails == null || !_cardDetails!.complete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete card details')),
      );
      return;
    }

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the cardholder name')),
      );
      return;
    }

    setState(() => _isPaying = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      await _saveOrderToFirestore();
      await Cart.clearCart();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment Successful — Order Placed!')),
        );

        await Cart.resetOrderFlag();

        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Payment failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stripe Payment'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.payment_rounded,
                      size: 80, color: Colors.green),
                  const SizedBox(height: 20),
                  Text(
                    'Total to Pay:',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '\$${widget.totalAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  TextField(
                    controller: _nameController,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.colorScheme.surface,
                      labelText: 'Cardholder Name',
                      labelStyle: TextStyle(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                      hintText: 'Enter name on card',
                      hintStyle: TextStyle(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      prefixIcon: Icon(
                        Icons.person,
                        color: theme.colorScheme.primary.withOpacity(0.8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary.withOpacity(0.4),
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CardFormField(
                    style: CardFormStyle(
                      textColor: theme.colorScheme.onSurface,
                      placeholderColor:
                          theme.colorScheme.onSurface.withOpacity(0.6),
                      borderColor:
                          theme.colorScheme.primary.withOpacity(0.4),
                      borderRadius: 12,
                      backgroundColor: theme.colorScheme.surface,
                      fontSize: 16,
                    ),
                    onCardChanged: (card) {
                      setState(() => _cardDetails = card);
                    },
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: _isPaying ? null : _processPayment,
                    icon: const Icon(Icons.credit_card),
                    label: _isPaying
                        ? const Text('Processing...')
                        : const Text('Pay with Stripe (Test Mode)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      minimumSize: const Size(double.infinity, 55),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
