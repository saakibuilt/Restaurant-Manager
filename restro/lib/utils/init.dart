import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter/foundation.dart';

// @author Saksham Nirula
Future<void> initStripe() async {
  try {
    Stripe.publishableKey =
        String.fromEnvironment('STRIPE_PUBLISHABLE_KEY', defaultValue: '');

    Stripe.merchantIdentifier = 'restaurant.app';
    await Stripe.instance.applySettings();

    debugPrint('Stripe initialized successfully');
  } catch (e) {
    debugPrint('Stripe initialization failed: $e');
  }
}
