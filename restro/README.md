# 🍜 Restaurant App

A modern, feature-rich Flutter application for managing restaurant operations with real-time ordering, payment processing, and comprehensive admin controls.

**Developed by: Saksham Nirula**

## ✨ Features

### Customer Features
- **User Authentication** - Secure login and registration with Firebase Auth
- **Dynamic Menu** - Browse restaurant menu with real-time updates
- **Smart Cart** - Add/remove items with persistent local storage
- **Order Management** - Track order history and status in real-time
- **Secure Payments** - Stripe integration for safe payment processing
- **User Profile** - Manage account information and preferences
- **Deals & Promotions** - Access exclusive deals and special offers

### Admin Features
- **Menu Management** - Create, update, and delete menu items
- **Deals Configuration** - Manage promotional offers and discounts
- **Order Dashboard** - Monitor all customer orders and statuses
- **Theme Customization** - Switch between multiple themes (Theme 1 & Theme 2)
- **User Management** - View and manage customer information
- **Settings Panel** - Configure app-wide preferences and policies

## 🛠 Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **Backend**: Firebase (Auth, Firestore, Realtime Database)
- **Payments**: Stripe API
- **State Management**: StatefulWidget with Provider pattern
- **Local Storage**: SharedPreferences
- **UI Design**: Material Design 3

## 📋 Prerequisites

Before running the application, ensure you have:

- Flutter SDK (v3.0+) installed
- Dart SDK (v3.0+)
- Firebase project created
- Stripe account (test keys)
- Android SDK tools / Xcode (for mobile)
- A code editor (VS Code, Android Studio, or IntelliJ)

## 🚀 Quick Start

### 1. Clone & Setup

```bash
# Clone the repository
git clone <repository-url>
cd restro

# Get Flutter dependencies
flutter pub get
```

### 2. Configure Environment Variables

Create a `.env` file in the project root based on `.env.example`:

```bash
cp .env.example .env
```

Update the following values:

```env
# Firebase credentials
FIREBASE_API_KEY=your_firebase_api_key
FIREBASE_PROJECT_ID=your_project_id
# ... other Firebase keys

# Stripe keys
STRIPE_PUBLISHABLE_KEY=pk_test_your_key
STRIPE_SECRET_KEY=sk_test_your_key
```

### 3. Configure Firebase

Generate Firebase configuration files:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Initialize Firebase
flutterfire configure
```

### 4. Run the Application

```bash
# Run on iOS
flutter run -d iPhone

# Run on Android
flutter run -d android

# Run on web
flutter run -d chrome
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point & auth gate
├── firebase_options.dart     # Firebase configuration
├── Customers home/           # Customer-facing screens
│   ├── home.dart
│   ├── menu.dart
│   ├── profile.dart
│   ├── deals.dart
│   ├── main_screen.dart
│   └── signup/
│       ├── login.dart
│       ├── signup.dart
│       └── finish_signup.dart
├── admin/                    # Admin dashboard screens
│   ├── admin_home.dart
│   ├── menu_config.dart
│   ├── deals_config.dart
│   ├── users_detail.dart
│   ├── settings.dart
│   └── theme.dart
├── order/                    # Order management
│   ├── cart.dart
│   ├── checkout.dart
│   └── order_history.dart
├── stripe/                   # Payment processing
│   └── stripe_payment.dart
├── themes/                   # Theme definitions
│   ├── theme1.dart
│   └── theme2.dart
└── utils/                    # Utilities & helpers
    ├── init.dart
    └── footer_bar.dart
```

## 🔐 Security Considerations

### Environment Variables

- **Never commit** `.env` files with real keys
- Use `.env.example` as a template for setup
- Stripe test keys are safe to use during development
- Always rotate keys before production deployment

### Firebase Security Rules

Ensure your Firestore security rules are properly configured:

```
match /customers/{document=**} {
  allow read, write: if request.auth.uid == userId;
}
```

### Payment Security

- Stripe is handled client-side with test mode during development
- Move to production keys and server-side validation for live deployments
- Never expose secret keys in client code

## 🎯 Usage Guide

### For Customers

1. **Sign Up** - Create account with email and password
2. **Browse Menu** - View items, add to cart
3. **Checkout** - Review cart, enter delivery details
4. **Payment** - Complete transaction via Stripe
5. **Order History** - Track past orders

### For Admins

1. **Login** - Access admin dashboard
2. **Configure Menu** - Add/edit/delete menu items
3. **Manage Deals** - Create promotional offers
4. **Monitor Orders** - View real-time order status
5. **Customize Theme** - Switch app themes

## 🔄 API Integration

### Firebase Firestore Collections

```
customers/
  └── users/
      └── {uid}/
          ├── info (basic user info)
          └── order history/

admin/
  ├── menu items
  ├── deals
  └── settings

theme/
  └── current (active theme config)
```

## 🧪 Testing

Run tests with:

```bash
flutter test
```

## 📦 Building for Production

### iOS

```bash
flutter build ios --release
```

### Android

```bash
flutter build apk --release
flutter build appbundle --release
```

### Web

```bash
flutter build web --release
```

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Developer

**Saksham Nirula**

Feel free to reach out for support or inquiries.

## 🐛 Troubleshooting

### Firebase Connection Issues
- Verify `.env` configuration
- Check Firebase project settings
- Ensure authentication is enabled

### Stripe Errors
- Validate test API keys
- Check Stripe SDK version compatibility
- Review Stripe dashboard for errors

### Build Errors
- Run `flutter clean` and `flutter pub get`
- Update Flutter SDK to latest stable
- Check minimum SDK requirements

## 📚 Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase for Flutter](https://firebase.flutter.dev)
- [Stripe Flutter Integration](https://stripe.dev/docs/stripe-js)
- [Material Design 3](https://m3.material.io)

---

**Made with ❤️ by Saksham Nirula**
