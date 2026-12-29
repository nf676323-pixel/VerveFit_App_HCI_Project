# VerveFit — Online Clothing Store with Virtual Size Guide (Flutter / Dart App)

A **14-screen**, Material 3 **Flutter / Dart** mobile application showcasing **24 curated garments** across **6 categories** (`Tops`, `Outerwear`, `Knitwear`, `Bottoms`, `Dresses`, `Activewear`) paired with an interactive `CustomPainter` **Virtual Size Guide**.

## How to Run (Flutter SDK Required)
1. Install Flutter SDK (3.16+) from https://docs.flutter.dev/get-started/install
2. Open a terminal inside this folder (`VerveFit_Flutter_App/`) and run:
   ```bash
   flutter pub get
   flutter run
   ```
3. Works on Android Emulator, iOS Simulator, Chrome (`flutter run -d chrome`), or physical devices.
4. *(If running on a new clone without platform folders, run `flutter create .` first to generate `android/` and `ios/` wrappers without overwriting `lib/` or `assets/`.)*

## Architecture (`lib/`)
- `main.dart` — Material 3 `VerveFitApp` + `MainNavigationShell` (5-tab thumb-zone `NavigationBar`)
- `theme/app_theme.dart` — Luxury Emerald (`#143628`) + Warm Ivory (`#FAF8F4`) + Champagne palette, WCAG 2.1 AA/AAA contrast, High Contrast & Large Text theme builders
- `models/models.dart` — `Product`, `BodyProfile`, `FitRecommendation`, `EaseZone`, `CartItem`, `StoreOrder`
- `data/catalog_data.dart` — **24 garments** + size charts (`XS–XXL`) + seeded demo profiles & orders
- `services/sizing_engine.dart` — Weighted virtual sizing algorithm (`cm/in`, `kg/lb`, fit ease & confidence %)
- `services/app_state.dart` — Reactive `ChangeNotifier` state store (Auth, Profiles, Wishlist, Bag, Promo `VERVE10`, Orders, Accessibility)
- `widgets/silhouette_painter.dart` — Live `CustomPainter` proportional body silhouette with highlighted zone guides
- `widgets/shared_widgets.dart` — `ConfidenceRing`, `EaseMeterCard`, `ProductTileCard`, `StatusPill`

## 14 Connected Screens (`lib/screens/`)
1. `onboarding_screen.dart` — 3-Slide Visual Onboarding Carousel with Skip
2. `auth_screen.dart` — Sign In / Create Account with inline validation & Quick Demo Sign-In
3. `home_screen.dart` — Editorial Home Feed with active fit pill & 6 category chips
4. `catalog_screen.dart` — 24-Garment Search, recent search chips, filter bottom sheet & Best-Fit % sort
5. `product_detail_screen.dart` — Product gallery, color/size pickers, Ease Meter & sticky Add-to-Bag
6. `size_guide_screen.dart` — Interactive Virtual Size Guide with live `CustomPainter` silhouette & size chart table
7. `quick_scan_screen.dart` — Privacy-first Quick Fit Calibration guided flow
8. `body_profiles_screen.dart` — Saved Body Profiles manager (delete confirmation dialog) & category size matrix
9. `wishlist_screen.dart` — Saved Wishlist grid with Move to Bag & Undo SnackBar
10. `bag_screen.dart` — Shopping Bag with free-shipping bar, **size-mismatch warning + 1-tap fix**, promo (`VERVE10`)
11. `checkout_screen.dart` — 3-Step Validated Checkout
12. `order_confirmation_screen.dart` — Order Confirmation & 30-day Fit Guarantee receipt
13. `orders_screen.dart` — Order tracking progress & one-tap Free Size Exchange sheet
14. `profile_settings_screen.dart` — User profile, shortcuts & Accessibility controls (`cm/in`, High Contrast, Larger Text 1.15×, Reduced Motion)
# My Flutter App

A Flutter application built using Dart.

## Features
- User-friendly interface
- Responsive design

## Technologies
- Flutter
- Dart

## Getting Started

1. Clone the repository
2. Run flutter pub get
3. Run flutter run
