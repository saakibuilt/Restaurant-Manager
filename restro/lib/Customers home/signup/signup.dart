// @author Saksham Nirula - Authentication module
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'finish_signup.dart';
import 'login.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _appleAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkAppleAvailability();
  }

  Future<void> _checkAppleAvailability() async {
    try {
      // Apple is officially supported on iOS, and potentially on macOS.
      // sign_in_with_apple can check native availability.
      if (Platform.isIOS || Platform.isMacOS) {
        final available = await SignInWithApple.isAvailable();
        if (mounted) setState(() => _appleAvailable = available);
      }
    } catch (_) {
      if (mounted) setState(() => _appleAvailable = false);
    }
  }

  // ---------------- SAVE USER CACHE ----------------
  Future<void> _cacheUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cached_uid', user.uid);
  }

  void _toast(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            error ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Future<void> _goFinish() async {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const FinishSignUpPage()),
    );
  }

  // ---------------- EMAIL SIGNUP (with auto-login fallback) ----------------
  Future<void> _signUpWithEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user != null) await _cacheUser(user);

      _toast('Account created successfully');
      await _goFinish();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        try {
          final signInCred = await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
          final user = signInCred.user;
          if (user != null) await _cacheUser(user);

          _toast('Welcome back! Logged you in');
          await _goFinish();
        } on FirebaseAuthException catch (se) {
          if (se.code == 'wrong-password') {
            _toast(
              'Account exists, but password is incorrect. Please log in or reset your password.',
              error: true,
            );
            if (!mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          } else if (se.code == 'too-many-requests') {
            _toast('Too many attempts. Please try again later.', error: true);
          } else {
            _toast(se.message ?? 'Sign-in failed.', error: true);
          }
        }
      } else if (e.code == 'weak-password') {
        _toast('Password should be at least 6 characters.', error: true);
      } else if (e.code == 'invalid-email') {
        _toast('Please enter a valid email address.', error: true);
      } else {
        _toast(e.message ?? 'Sign-up failed.', error: true);
      }
    } catch (e) {
      _toast('Unexpected error: $e', error: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------------- GOOGLE SIGN-IN ----------------
  Future<void> _signInWithGoogle() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final googleProvider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile');

      final credential = (Platform.isAndroid || Platform.isIOS)
          ? await FirebaseAuth.instance.signInWithProvider(googleProvider)
          : await FirebaseAuth.instance.signInWithPopup(googleProvider);

      final user = credential.user;
      if (user != null) await _cacheUser(user);

      _toast('Signed in with Google successfully');
      await _goFinish();
    } catch (e) {
      _toast('Google sign-in failed: $e', error: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------------- APPLE SIGN-IN (iOS/macOS native) ----------------
  // Firebase requires a cryptographic nonce to prevent replay attacks.
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = math.Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _signInWithApple() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      // 1) Create cryptographic nonce
      final rawNonce = _generateNonce();
      final hashedNonce = _sha256ofString(rawNonce);

      // 2) Request Apple credential
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: hashedNonce, // IMPORTANT: pass SHA-256 of the nonce
      );

      // 3) Build OAuth credential for Firebase
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce, // IMPORTANT: pass original (unhashed) nonce here
        // Do NOT put authorizationCode in accessToken. Firebase ignores it.
      );

      // 4) Sign in to Firebase
      final userCred = await FirebaseAuth.instance.signInWithCredential(oauthCredential);
      final user = userCred.user;
      if (user != null) await _cacheUser(user);

      _toast('Signed in with Apple successfully');
      await _goFinish();
    } on SignInWithAppleAuthorizationException catch (e) {
      // More specific messaging for common Apple flows
      if (e.code == AuthorizationErrorCode.canceled) {
        _toast('Apple sign-in was canceled.', error: true);
      } else if (e.code == AuthorizationErrorCode.failed) {
        _toast('Apple sign-in failed. Please try again.', error: true);
      } else if (e.code == AuthorizationErrorCode.invalidResponse) {
        _toast('Apple gave an invalid response. Try again.', error: true);
      } else if (e.code == AuthorizationErrorCode.notHandled) {
        _toast('Apple sign-in not handled. Try again.', error: true);
      } else if (e.code == AuthorizationErrorCode.unknown) {
        _toast('Unknown Apple sign-in error.', error: true);
      } else {
        _toast('Apple sign-in error: ${e.message}', error: true);
      }
    } on FirebaseAuthException catch (e) {
      // Common Firebase-side issues (e.g., invalid credential / mismatch)
      _toast(e.message ?? 'Firebase rejected Apple sign-in.', error: true);
    } catch (e) {
      _toast('Apple sign-in failed: $e', error: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: AbsorbPointer(
            absorbing: _isLoading,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text(
                    'Create Your Account',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // ---------- GOOGLE SIGN-IN ----------
                  ElevatedButton.icon(
                    onPressed: _signInWithGoogle,
                    icon: const Icon(Icons.g_mobiledata, size: 32),
                    label: const Text('Sign in with Google'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.surface,
                      foregroundColor: theme.colorScheme.onSurface,
                      minimumSize: const Size(double.infinity, 50),
                      side: BorderSide(color: theme.dividerColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ---------- APPLE SIGN-IN (only if available) ----------
                  if (_appleAvailable)
                    SignInWithAppleButton(
                      onPressed: _signInWithApple,
                      style: SignInWithAppleButtonStyle.black,
                    ),

                  const SizedBox(height: 20),
                  Divider(color: theme.dividerColor),
                  Text('or sign up with email', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 20),

                  // ---------- EMAIL ----------
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      final val = v?.trim() ?? '';
                      final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(val);
                      return ok ? null : 'Enter valid email';
                    },
                  ),
                  const SizedBox(height: 15),

                  // ---------- PASSWORD ----------
                  TextFormField(
                    controller: _passwordController,
                    obscureText: !_isPasswordVisible,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () =>
                            setState(() => _isPasswordVisible = !_isPasswordVisible),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.length < 6) ? 'Min 6 characters' : null,
                  ),
                  const SizedBox(height: 25),

                  // ---------- SIGN UP BUTTON ----------
                  _isLoading
                      ? CircularProgressIndicator(color: theme.colorScheme.primary)
                      : ElevatedButton(
                          onPressed: _signUpWithEmail,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: Text(
                            'Sign Up with Email',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                  const SizedBox(height: 30),
                  const Divider(),

                  // ---------- LOGIN BUTTON ----------
                  Text('Already have an account?', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginPage()),
                            );
                          },
                    icon: const Icon(Icons.login),
                    label: const Text('Log In'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      side: BorderSide(color: theme.colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
