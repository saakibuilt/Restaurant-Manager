// @author Saksham Nirula - Order checkout process
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Customers home/menu.dart';
import '../stripe/stripe_payment.dart';
import '../themes/theme2.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String? _name;
  String? _phone;
  bool _loadingUser = true;

  Map<String, dynamic>? _activeDeal;
  double _discountValue = 0.0;
  double _finalTotal = 0.0;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadActiveDeal();
  }

  Future<void> _loadActiveDeal() async {
    final prefs = await SharedPreferences.getInstance();
    final dealJson = prefs.getString('activeDeal');
    if (dealJson != null) {
      final decoded = jsonDecode(dealJson);
      setState(() {
        _activeDeal = decoded;
      });
    }
  }

  Future<void> _loadUserInfo() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final docRef = FirebaseFirestore.instance
          .collection('customers')
          .doc('users')
          .collection(user.uid)
          .doc('info');

      final docSnap = await docRef.get();

      if (docSnap.exists) {
        setState(() {
          _name = docSnap.data()?['name'] ?? user.displayName ?? 'User';
          _phone = docSnap.data()?['phone'] ?? user.phoneNumber ?? 'Not provided';
          _loadingUser = false;
        });
      } else {
        setState(() {
          _name = user.displayName ?? 'User';
          _phone = user.phoneNumber ?? 'Not provided';
          _loadingUser = false;
        });
      }
    } catch (e) {
      debugPrint('Error: Error loading user info: $e');
      setState(() => _loadingUser = false);
    }
  }

  void _updateCart() => setState(() => _recalculateTotal());

  double _getCartTotal() {
    double total = 0;
    for (var item in Cart.items.values) {
      total += (double.tryParse(item.price) ?? 0) * item.quantity;
    }
    return total;
  }

  void _recalculateTotal() {
    final subtotal = _getCartTotal();
    double discount = 0.0;

    if (_activeDeal != null) {
      final type = _activeDeal!['type'];
      final value = (_activeDeal!['value'] as num).toDouble();

      if (type == 'percent') {
        discount = subtotal * (value / 100);
      } else if (type == 'amount') {
        discount = value;
      }
    }

    final total = (subtotal - discount).clamp(0, double.infinity);

    setState(() {
      _discountValue = discount;
      _finalTotal = total.toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = Cart.items.values.toList();

    _recalculateTotal();

    return AnimatedGradientBackground( // 🌈 Wraps entire checkout page
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('🛒 Checkout')),
        body: items.isEmpty
            ? const Center(child: Text('Cart is empty'))
            : Column(
                children: [
                  // 🧑‍💼 USER INFO CARD
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _loadingUser
                        ? const Center(child: CircularProgressIndicator())
                        : Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      theme.colorScheme.primary,
                                      theme.colorScheme.primary.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.colorScheme.primary.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.person_rounded,
                                    color: Colors.white, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _name ?? 'User',
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 18,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(Icons.phone_rounded,
                                            size: 16,
                                            color: theme.colorScheme.onSurfaceVariant),
                                        const SizedBox(width: 6),
                                        Text(
                                          _phone ?? 'Not provided',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: theme.colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),

                  // 🛍️ ITEM LIST
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: theme.colorScheme.surfaceVariant,
                                  ),
                                  child: item.image.isNotEmpty
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(14),
                                          child: Image.network(
                                            item.image,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Icon(Icons.fastfood_rounded,
                                          size: 36,
                                          color: theme.colorScheme.primary),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${item.price}',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surfaceVariant,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_rounded),
                                        iconSize: 20,
                                        onPressed: () {
                                          Cart.removeItem(item.id);
                                          _updateCart();
                                        },
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add_rounded),
                                        iconSize: 20,
                                        onPressed: () {
                                          Cart.addItem(
                                            item.id,
                                            item.title,
                                            item.price,
                                            item.image,
                                          );
                                          _updateCart();
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // 💰 TOTAL SECTION
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (_activeDeal != null) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: theme.colorScheme.primary.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.local_offer_rounded,
                                    color: theme.colorScheme.primary, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _activeDeal!['title'] ?? '',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Discount',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  )),
                              Text(
                                '- \$${_discountValue.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Divider(color: theme.colorScheme.outline.withOpacity(0.3)),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                )),
                            Text(
                              '\$${_finalTotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      StripePaymentPage(totalAmount: _finalTotal),
                                ),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.payment_rounded, size: 22),
                                SizedBox(width: 10),
                                Text(
                                  'Pay Now',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
