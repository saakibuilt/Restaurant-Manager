import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io' show Platform;
import 'package:flutter_stripe/flutter_stripe.dart';

import 'Customers home/signup/signup.dart';
import 'Customers home/main_screen.dart';
import 'firebase_options.dart';
import 'themes/theme1.dart';
import 'themes/theme2.dart';
import 'utils/init.dart';

// @author Saksham Nirula
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await initStripe();

  final themeData = await _loadSelectedTheme();

  try {
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
    } else {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    }
  } catch (e) {
    debugPrint("Firebase persistence skipped: $e");
  }

  final prefs = await SharedPreferences.getInstance();
  final cachedUid = prefs.getString('cached_uid');

  if (FirebaseAuth.instance.currentUser == null && cachedUid != null) {
    debugPrint("Cached user found: $cachedUid");
  }

  runApp(MyApp(appTheme: themeData));
}

// @author Saksham Nirula
Future<ThemeData> _loadSelectedTheme() async {
  try {
    final doc =
        await FirebaseFirestore.instance.collection('theme').doc('current').get();

    if (doc.exists && doc.data()?['theme'] == 'theme2') {
      return appTheme2;
    }
  } catch (e) {
    debugPrint('Error loading theme from Firestore: $e');
  }

  return appTheme1;
}

class MyApp extends StatelessWidget {
  final ThemeData appTheme;

  const MyApp({super.key, required this.appTheme});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant App',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      darkTheme: appTheme.copyWith(
        brightness: Brightness.dark,
        colorScheme: appTheme.colorScheme.copyWith(
          brightness: Brightness.dark,
          background: Colors.grey.shade900,
          onBackground: Colors.white,
          surface: Colors.grey.shade800,
          onSurface: Colors.white,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkUserPersisted();
  }

  // @author Saksham Nirula
  Future<void> _checkUserPersisted() async {
    final prefs = await SharedPreferences.getInstance();

    final firebaseUser = FirebaseAuth.instance.currentUser;
    final cachedUid = prefs.getString('cached_uid');

    if (firebaseUser != null || cachedUid != null) {
      setState(() => _isLoggedIn = true);
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Center(
          child: CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
        ),
      );
    }

    return _isLoggedIn ? const MainScreen() : const SignUpPage();
  }
}
