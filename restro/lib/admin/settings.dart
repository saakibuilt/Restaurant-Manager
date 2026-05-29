import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  final _pkTestController = TextEditingController();
  final _skTestController = TextEditingController();
  final _skLiveController = TextEditingController();
  final _taxController = TextEditingController(); // 💰 New Tax % field

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadStripeKeys();
  }

  Future<void> _loadStripeKeys() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final docRef =
        _firestore.collection('admins').doc(uid).collection('settings').doc('stripe');
    final doc = await docRef.get();

    if (doc.exists) {
      final data = doc.data()!;
      _pkTestController.text = data['publishable_key'] ??
          ''YOUR_STRIPE_PUBLISHABLE_KEY'';
      _skTestController.text = data['test_key'] ??
          ''YOUR_STRIPE_TEST_KEY'';
      _skLiveController.text = data['live_key'] ??
          ''YOUR_STRIPE_LIVE_KEY'';
      _taxController.text = (data['tax_percent']?.toString() ?? '0');
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveStripeKeys() async {
    setState(() => _isSaving = true);
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final docRef =
        _firestore.collection('admins').doc(uid).collection('settings').doc('stripe');

    final taxValue = double.tryParse(_taxController.text.trim()) ?? 0.0;

    await docRef.set({
      'publishable_key': _pkTestController.text.trim(),
      'test_key': _skTestController.text.trim(),
      'live_key': _skLiveController.text.trim(),
      'tax_percent': taxValue, // 💰 Store tax percentage
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    setState(() => _isSaving = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Successfully completed: Stripe settings & tax updated!')),
    );
  }

  @override
  void dispose() {
    _pkTestController.dispose();
    _skTestController.dispose();
    _skLiveController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('⚙️ Settings'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stripe Configuration',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Publishable Key
                  TextField(
                    controller: _pkTestController,
                    decoration: InputDecoration(
                      labelText: 'Publishable Key (Test)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.vpn_key_outlined),
                    ),
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 16),

                  // Secret Key (Test)
                  TextField(
                    controller: _skTestController,
                    decoration: InputDecoration(
                      labelText: 'Secret Key (Test)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    obscureText: true,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 16),

                  // Secret Key (Live)
                  TextField(
                    controller: _skLiveController,
                    decoration: InputDecoration(
                      labelText: 'Secret Key (Live)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.security_outlined),
                    ),
                    obscureText: true,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 20),

                  // 💰 Tax Percentage
                  TextField(
                    controller: _taxController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Tax Percentage (%)',
                      hintText: 'e.g. 8.25',
                      prefixIcon: const Icon(Icons.percent_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 25),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.save_outlined),
                    label: _isSaving
                        ? const Text('Saving...')
                        : const Text('Save to Firebase'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: _isSaving ? null : _saveStripeKeys,
                  ),

                  const SizedBox(height: 20),
                  Text(
                    'Warning: Note: Only admins can update these keys. They are stored securely under your admin settings in Firestore.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
