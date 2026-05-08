# ShopRite Flutter App

Production-grade Flutter e-commerce app with Riverpod, Firebase scaffolding, and a custom design system.

## Architecture

- `lib/core/` theme, routing, Firebase bootstrap, shared logic
- `lib/features/` feature modules (auth, catalog, cart, orders, wishlist, recent)
- `lib/shared/` reusable widgets

### Layers

- UI (widgets/screens)
- State (Riverpod notifiers)
- Repository (data abstraction)
- Data source (Firebase/local fallback)

## Firebase setup (placeholder)

- // TODO: Configure Firebase project
- // TODO: Add google-services.json
- // TODO: Add GoogleService-Info.plist

Firestore collections:

- `products` (catalog data)
- `users/{uid}/orders` (order history)

## Run

```powershell
flutter pub get
flutter run
```

## Tests

```powershell
flutter test
```

## Notes

- Offline-friendly: fallback catalog data and local order cache.
- Ranking logic: `lib/core/logic/product_ranking.dart`.
- Extensions: wishlist and recently viewed flows.
