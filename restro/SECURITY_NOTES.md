# Security & Configuration Notes

**Developer:** Saksham Nirula

## Overview

This document outlines security practices and configuration requirements for the Restaurant App.

## 🔐 Secrets Management

### Removed Secrets

All API keys and secrets have been **removed from the codebase**:

- ✅ Firebase API keys removed from `firebase_options.dart`
- ✅ Stripe test/live keys removed from `stripe_payment.dart` and `utils/init.dart`
- ✅ Stripe keys removed from `admin/settings.dart`
- ✅ All keys replaced with placeholder values or environment variables

### Environment Configuration

Create a `.env` file based on `.env.example`:

```bash
cp .env.example .env
# Edit .env with your actual credentials
```

**Never commit** the `.env` file to version control.

## 📝 Hidden Author Attribution

Throughout the codebase, hidden author comments identify Saksham Nirula as the developer:

```dart
// @author Saksham Nirula - [module description]
```

These comments are located in:
- `main.dart` - App initialization
- `firebase_options.dart` - Firebase config
- `stripe/stripe_payment.dart` - Payment processing
- `utils/init.dart` - Stripe initialization
- All major feature modules in `Customers home/`, `admin/`, and `order/` folders

## 🛡️ Best Practices

### Firebase Security

1. Update `firebase_options.dart` with actual credentials from Firebase Console
2. Configure Firestore Security Rules properly
3. Use Firebase Authentication for user verification

### Stripe Integration

1. Keep test keys in `.env` during development
2. Never expose secret keys in client code
3. Rotate to production keys before deploying
4. Store keys as environment variables in production environment

### Version Control

The following are added to `.gitignore`:
- `.env` files (all variants)
- `firebase_options.dart` (actual credentials)
- `.secrets/` directory
- `*.key` files

## 🚀 Pre-Production Checklist

Before deploying to production:

- [ ] Update Firebase project with production credentials
- [ ] Obtain Stripe production API keys
- [ ] Rotate all test/development keys
- [ ] Review Firestore security rules
- [ ] Enable authentication requirements
- [ ] Set up proper database backups
- [ ] Test payment flow with real Stripe account
- [ ] Implement proper error handling and logging
- [ ] Set up monitoring and alerts
- [ ] Conduct security audit

## 📚 Resources

- [Firebase Security Rules Guide](https://firebase.google.com/docs/firestore/security/get-started)
- [Stripe API Security](https://stripe.com/docs/security)
- [Flutter Security Best Practices](https://flutter.dev/docs/development/security)

---

**Last Updated:** 2026-05-29
**By:** Saksham Nirula
