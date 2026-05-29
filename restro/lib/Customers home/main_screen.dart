import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:restro/order/checkout.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/footer_bar.dart';
import 'signup/signup.dart';
import '../admin/admin_home.dart';
import 'menu.dart'; // for Cart
import '../themes/theme2.dart'; // for AnimatedGradientBackground

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _username;
  bool _isLoading = true;

  static const String adminUid = '8e5RiqVltMT4QOTOQUvI5B3jgc73';

  @override
  void initState() {
    super.initState();
    _checkAdminAndLoadUser();
  }

  Future<void> _checkAdminAndLoadUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    if (user.uid == adminUid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminHomePage()),
        );
      });
      return;
    }

    await _loadUserName(user.uid);
  }

  Future<void> _loadUserName(String uid) async {
    try {
      final docRef = _firestore
          .collection('customers')
          .doc('users')
          .collection(uid)
          .doc('info');

      final docSnap = await docRef.get();

      setState(() {
        _username = docSnap.exists
            ? (docSnap.data()?['name'] ??
                _auth.currentUser?.email?.split('@').first)
            : _auth.currentUser?.email?.split('@').first ?? 'User';
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error: Error loading username: $e');
      setState(() {
        _username = _auth.currentUser?.email?.split('@').first ?? 'User';
        _isLoading = false;
      });
    }
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cached_uid');

      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const SignUpPage()),
          (route) => false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign out failed: $e')),
        );
      }
    }
  }

  void _refreshCart() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = _isLoading
        ? 'Loading...'
        : _username ?? _auth.currentUser?.email?.split('@').first ?? 'User';

    return AnimatedGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Welcome $displayName',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: theme.colorScheme.primary,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Sign Out',
              onPressed: () => _signOut(context),
            ),
          ],
        ),

        // 🧭 FooterBar will handle navigation (Menu, Deals, Profile etc.)
        body: const FooterBar(),

        // 🛒 Global Floating Cart Button (visible on all tabs)
        floatingActionButton: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: child,
          ),
          child: Cart.totalItems > 0
              ? Padding(
                  key: const ValueKey('fab-visible'),
                  padding: const EdgeInsets.only(bottom: 60),
                  child: FloatingActionButton.extended(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CheckoutPage(),
                        ),
                      );
                      _refreshCart();
                    },
                    backgroundColor: theme.colorScheme.primary,
                    elevation: 8,
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.shopping_cart,
                            color: Colors.white, size: 24),
                        Positioned(
                          right: -8,
                          top: -8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints:
                                const BoxConstraints(minWidth: 20, minHeight: 20),
                            child: Text(
                              '${Cart.totalItems}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                    label: const Text(
                      'View Cart',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              : const SizedBox(key: ValueKey('fab-hidden')),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}
