// @author Saksham Nirula - Admin dashboard
import 'package:flutter/material.dart';
import 'menu_config.dart';
import 'deals_config.dart';
import 'theme.dart';
import 'settings.dart'; // ⚙️ new settings page
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Customers home/signup/signup.dart'; // 👈 for logout redirect

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = true;
  String? _adminName;

  @override
  void initState() {
    super.initState();
    _loadAdminName();
  }

  Future<void> _loadAdminName() async {
    final user = _auth.currentUser;
    setState(() {
      _adminName =
          user?.displayName ?? user?.email?.split('@').first ?? 'Admin';
      _isLoading = false;
    });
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = _isLoading
        ? 'Loading...'
        : _adminName ??
            _auth.currentUser?.email?.split('@').first ??
            'Admin';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin Dashboard',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '👨‍🍳 Restaurant Admin Panel',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Text(
                'Welcome, $displayName! Manage your restaurant below:',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // 🍽 Menu
              ElevatedButton.icon(
                icon: const Icon(Icons.restaurant_menu, size: 26),
                label: const Text('Configure Menu'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  minimumSize: const Size(double.infinity, 55),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const MenuConfigPage()),
                  );
                },
              ),

              const SizedBox(height: 16),

              // 💸 Deals
              ElevatedButton.icon(
                icon: const Icon(Icons.local_offer, size: 26),
                label: const Text('Configure Deals'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: theme.colorScheme.onSecondary,
                  minimumSize: const Size(double.infinity, 55),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DealsConfigPage()),
                  );
                },
              ),

              const SizedBox(height: 16),


              ElevatedButton.icon(
                icon: const Icon(Icons.color_lens, size: 26),
                label: const Text('Theme Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.tertiaryContainer,
                  foregroundColor: theme.colorScheme.onTertiaryContainer,
                  minimumSize: const Size(double.infinity, 55),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ThemePage()),
                  );
                },
              ),

              const SizedBox(height: 16),

              // ⚙️ Settings
              ElevatedButton.icon(
                icon: const Icon(Icons.settings, size: 26),
                label: const Text('Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  foregroundColor: theme.colorScheme.onSurface,
                  minimumSize: const Size(double.infinity, 55),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SettingsPage()),
                  );
                },
              ),

              const SizedBox(height: 25),

              ElevatedButton.icon(
                icon: const Icon(Icons.people, size: 24),
                label: const Text('View Orders (Coming Soon)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.disabledColor.withOpacity(0.2),
                  foregroundColor: theme.colorScheme.onSurface,
                  minimumSize: const Size(double.infinity, 55),
                ),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
