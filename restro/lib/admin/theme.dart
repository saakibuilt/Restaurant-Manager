import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../themes/theme1.dart';
import '../themes/theme2.dart';

class ThemePage extends StatefulWidget {
  const ThemePage({super.key});

  @override
  State<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<ThemePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _selectedThemeKey = "theme1"; // Default
  late ThemeData _selectedTheme = appTheme1;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSavedTheme();
  }

  /
  Future<void> _loadSavedTheme() async {
    try {
      final doc = await _firestore.collection('theme').doc('current').get();
      if (doc.exists) {
        final themeKey = doc.data()?['theme'] ?? 'theme1';
        setState(() {
          _selectedThemeKey = themeKey;
          _selectedTheme = (themeKey == 'theme2') ? appTheme2 : appTheme1;
        });
      }
    } catch (e) {
      debugPrint("Error loading theme: $e");
    }
  }

  /// 💾 Save selected theme to Firestore
  Future<void> _saveTheme() async {
    setState(() => _isSaving = true);
    try {
      await _firestore.collection('theme').doc('current').set({
        'theme': _selectedThemeKey,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedThemeKey == "theme1"
                ? "Applied Bright & Cute Theme 🌸"
                : "Applied Holiday Theme 🎄🎃",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error saving theme: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _selectedTheme,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Theme Theme Settings'),
          backgroundColor: _selectedTheme.colorScheme.primary,
          foregroundColor: _selectedTheme.colorScheme.onPrimary,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Choose a Theme:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // ☀️ Theme 1 (Bright & Cute)
              Card(
                child: RadioListTile<String>(
                  value: "theme1",
                  groupValue: _selectedThemeKey,
                  title: const Text('Bright & Cute Theme'),
                  subtitle: const Text('Soft pastel colors, cheerful look'),
                  secondary: const Icon(Icons.wb_sunny_outlined, color: Colors.orange),
                  onChanged: (value) {
                    setState(() {
                      _selectedThemeKey = value!;
                      _selectedTheme = appTheme1;
                    });
                  },
                ),
              ),

              const SizedBox(height: 10),

              // 🎄 Theme 2 (Holiday Animated)
              Card(
                child: RadioListTile<String>(
                  value: "theme2",
                  groupValue: _selectedThemeKey,
                  title: const Text('Holiday Theme'),
                  subtitle: const Text('Christmas & Halloween animations'),
                  secondary: const Icon(Icons.snowing, color: Colors.green),
                  onChanged: (value) {
                    setState(() {
                      _selectedThemeKey = value!;
                      _selectedTheme = appTheme2;
                    });
                  },
                ),
              ),

              const Spacer(),

              _isSaving
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Save & Apply Theme'),
                      onPressed: _saveTheme,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
