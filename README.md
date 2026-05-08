# 🛒 ShopRite Flutter App

> A production-grade Flutter e-commerce platform with secure payments, persistent data, and offline-first architecture.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.x-green.svg)](https://riverpod.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Latest-orange.svg)](https://firebase.google.com)

---

## ✨ Key Features

### 🛍️ Shopping Experience
- **Product Catalog** - Browse products with smart ranking and search
- **Wishlist** - Save favorite items with real-time sync
- **Recently Viewed** - Track browsing history automatically
- **Search & Filter** - Full-text search with category filtering
- **Product Details** - Rich product pages with images, specs, and reviews

### 🛒 Cart & Checkout
- **Smart Cart** - Add/remove items with real-time totals
- **Saved Addresses** - Multiple delivery addresses per user (Firestore-backed)
- **Address Persistence** - Addresses survive app reinstall
- **Address Sync** - Same addresses across devices after login

### 💳 Payments
- **Razorpay Integration** - Secure payment gateway
- **Pay Now / Pay Later** - Flexible checkout options
- **Order History** - Track all purchases with status
- **Payment Retry** - Complete pending payments from order history
- **Payment Tracking** - Real-time payment status updates

### 👤 User Management
- **Firebase Authentication** - Email/password signup and login
- **Persistent Sessions** - Auto-login on app restart
- **Account Management** - User profile and preferences
- **Address Management** - CRUD operations for delivery addresses

### 🔄 Data Persistence
- **Firestore Backend** - Cloud-based data storage
- **Local Caching** - Automatic offline fallback
- **Real-time Sync** - Instant updates across devices
- **Hot Reload Friendly** - Data persists through development reload

### 📱 Mobile Optimization
- **Android Keyboard Support** - Seamless text input handling
- **Responsive Design** - Works on all screen sizes
- **Optimized Performance** - Efficient state management with Riverpod
- **Loading States** - Spinner feedback during operations

---

## 🏗️ Architecture

### Layered Architecture

```
┌─────────────────────────────────────┐
│    UI Layer (Screens/Widgets)       │
├─────────────────────────────────────┤
│   State Layer (Riverpod Notifiers)  │
├─────────────────────────────────────┤
│   Repository Layer (Data Abstraction)
├─────────────────────────────────────┤
│ Data Sources (Firebase/Local Cache) │
└─────────────────────────────────────┘
```

### Project Structure

```
lib/
├── core/                          # Shared core logic
│   ├── firebase/                  # Firebase initialization
│   ├── network/                   # Network status monitoring
│   ├── payments/                  # Razorpay integration
│   ├── router/                    # GoRouter navigation
│   ├── theme/                     # App styling & colors
│   └── logic/                     # Shared utilities
│
├── features/                      # Feature modules
│   ├── auth/                      # Authentication (Firebase)
│   │   ├── presentation/          # Login/signup screens
│   │   ├── state/                 # Auth state management
│   │   └── data/                  # Auth repositories
│   │
│   ├── catalog/                   # Product browsing
│   │   ├── presentation/          # Browse/search screens
│   │   ├── state/                 # Catalog state
│   │   └── data/                  # Product repositories
│   │
│   ├── cart/                      # Shopping cart
│   │   ├── presentation/          # Cart screen
│   │   ├── state/                 # Cart & checkout state
│   │   └── data/                  # Cart repositories
│   │
│   ├── orders/                    # Order management
│   │   ├── presentation/          # Order history
│   │   ├── state/                 # Order state
│   │   ├── domain/                # Order model
│   │   └── data/                  # Order repositories
│   │
│   ├── account/                   # User account & addresses
│   │   ├── presentation/          # Account/address screens
│   │   ├── state/                 # Address state management
│   │   ├── domain/                # Address model
│   │   └── data/                  # Address repositories
│   │
│   ├── wishlist/                  # Wishlist feature
│   │   ├── presentation/          # Wishlist screen
│   │   ├── state/                 # Wishlist state
│   │   └── data/                  # Wishlist repositories
│   │
│   └── recent/                    # Recently viewed tracking
│       ├── presentation/          # Recently viewed screen
│       ├── state/                 # Recent state
│       └── data/                  # Recent repositories
│
└── shared/                        # Shared widgets
    └── widgets/                   # Reusable UI components
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter 3.0+** - [Install Flutter](https://flutter.dev/docs/get-started/install)
- **Dart 3.0+** - Comes with Flutter
- **Firebase Account** - [Create free account](https://firebase.google.com)

### Installation

1. **Clone the repository**
   ```powershell
   git clone https://github.com/yourusername/shoprite_flutter_app.git
   cd shoprite_flutter_app
   ```

2. **Install dependencies**
   ```powershell
   flutter pub get
   ```

3. **Configure Firebase**
   
   **For Android:**
   - Download `google-services.json` from Firebase Console
   - Place in `android/app/`
   - Run: `flutterfire configure --project=YOUR_FIREBASE_PROJECT`

   **For iOS:**
   - Download `GoogleService-Info.plist` from Firebase Console
   - Open `ios/Runner.xcworkspace` in Xcode
   - Drag and drop file into Runner target
   - Run: `flutterfire configure --project=YOUR_FIREBASE_PROJECT`

4. **Configure Firestore Security Rules**

   Go to Firebase Console → Firestore Database → Rules → Replace with:

   ```firestore
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /products/{document=**} {
         allow read: if true;
       }
       match /users/{userId} {
         allow read, write: if request.auth.uid == userId;
         match /addresses/{addressId} {
           allow read, write: if request.auth.uid == userId;
         }
         match /orders/{orderId} {
           allow read, write: if request.auth.uid == userId;
         }
       }
       match /{document=**} {
         allow read, write: if false;
       }
     }
   }
   ```

   Click **Publish** to apply.

5. **Set Razorpay Keys**
   
   Edit `lib/core/payments/razorpay_config.dart`:
   ```dart
   const String RAZORPAY_KEY = 'your_razorpay_key_here';
   ```
   Get from: [Razorpay Dashboard](https://dashboard.razorpay.com)

---

## 📱 Running the App

### Development Mode
```powershell
flutter run
```

### Production Build
```powershell
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

### With Verbose Logging
```powershell
flutter run --verbose
```

---

## 🧪 Testing

### Run All Tests
```powershell
flutter test
```

### Run Specific Test
```powershell
flutter test test/search_test.dart
```

### Watch Mode (Re-run on changes)
```powershell
flutter test --watch
```

---

## 📊 Firestore Schema

### Collections

```
firestore
├── products/
│   └── {productId}
│       ├── name: string
│       ├── price: number
│       ├── image: string
│       └── ...
│
├── users/{uid}/
│   ├── addresses/
│   │   └── {addressId}
│   │       ├── id: string
│   │       ├── label: string (Home, Work)
│   │       ├── recipientName: string
│   │       ├── line1: string
│   │       ├── city: string
│   │       ├── postalCode: string
│   │       ├── phone: string
│   │       └── createdAt: timestamp
│   │
│   └── orders/
│       └── {orderId}
│           ├── id: string
│           ├── items: array
│           ├── total: number
│           ├── paymentStatus: string (paid/pending/failed)
│           ├── paymentId: string
│           └── createdAt: timestamp
```

---

## 🔑 Key Technologies

| Technology | Purpose | Version |
|-----------|---------|---------|
| **Flutter** | Cross-platform mobile framework | 3.x |
| **Dart** | Programming language | 3.x |
| **Riverpod** | State management | 2.x |
| **Firebase** | Backend services | Latest |
| **GoRouter** | Navigation | 11.x |
| **Razorpay** | Payment gateway | 1.6.0 |
| **SharedPreferences** | Local storage | 2.2.2 |

---

## 💡 Development Tips

### Hot Reload Friendly
- Addresses and orders persist through `flutter run` reload
- Auth state restored automatically
- No data loss during development

### Debugging
- Enable verbose logging: `flutter run --verbose`
- Check Firebase Emulator for local development
- Use Chrome DevTools for UI inspection: `flutter run -d chrome`

### Common Issues

**Builds failing on iOS?**
```powershell
flutter clean
cd ios
rm -rf Pods
pod install
cd ..
flutter pub get
flutter run
```

**Addresses not saving?**
- Check Firestore Security Rules are published
- Verify user is authenticated (not 'local')
- Check Firebase Console Logs for errors

**Keyboard not opening on Android?**
- This is fixed! Search bar now properly requests focus
- Tap search field to open keyboard

**PaymentError in Checkout?**
- Verify Razorpay Key is set correctly
- Check payment gateway credentials in Razorpay Dashboard

---

## 📈 Performance Features

- ✅ **Efficient State Management** - Riverpod caches providers, no unnecessary rebuilds
- ✅ **Network Optimization** - Offline fallback with local cache
- ✅ **Smart Ranking** - Products ranked by relevance and popularity
- ✅ **Lazy Loading** - Infinite scroll for catalog
- ✅ **Image Optimization** - Cached product images

---

## 🔐 Security

- ✅ Firebase Authentication - Secure user accounts
- ✅ Firestore Security Rules - Role-based access control
- ✅ HTTPS Everywhere - Encrypted data in transit
- ✅ No Sensitive Data Locally - PII stored only in Firestore
- ✅ Payment Gateway Integration - Razorpay handles PCI compliance

---

## 📝 API Endpoints

### REST Services
- **Firebase Firestore** - Primary data storage
- **Firebase Authentication** - User account management
- **Firebase Cloud Storage** - Product images
- **Razorpay API** - Payment processing

### Local Services
- **SharedPreferences** - Address caching, offline fallback
- **Provider Caching** - Client-side state management

---

## 🤝 Contributing

Contributions welcome! Please follow:

1. Fork the repository
2. Create feature branch: `git checkout -b feature/new-feature`
3. Make changes following the layered architecture
4. Run tests: `flutter test`
5. Commit with clear messages: `git commit -m "feat: add new feature"`
6. Push to branch: `git push origin feature/new-feature`
7. Open pull request

---


## 📞 Support

- 📧 Email: support@shoprite.app
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/shoprite_flutter_app/issues)
- 💬 Discussions: [GitHub Discussions](https://github.com/yourusername/shoprite_flutter_app/discussions)

---

## 🎯 Roadmap

- [ ] Order Tracking with Maps
- [ ] Product Reviews & Ratings
- [ ] Wishlist Sharing
- [ ] Email Notifications
- [ ] Push Notifications
- [ ] Loyalty Programs
- [ ] Multiple Payment Methods
- [ ] Bulk Order Discounts
- [ ] Admin Dashboard
- [ ] Customer Analytics

---

**Made with ❤️ using Flutter**
