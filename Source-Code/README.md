# Source-Code/ — Vaulta Flutter App

This folder contains the **Vaulta** Flutter project (`com.example.vaulta`, version `1.0.0+1`) targeting Android and Web.

## Quick Commands

```powershell
# Install dependencies
flutter pub get

# Static analysis & tests
flutter analyze
flutter test

# Web preview (Chrome)
flutter run -d chrome --web-port=8080

# Android device / emulator
flutter run

# Release APK build
flutter build apk --release
```

## Key Folders

- `lib/main.dart` — app bootstrap & `VaultaStore` initialization
- `lib/app.dart` — Material 3 theme binding & auth gate
- `lib/state/vaulta_store.dart` — offline-first `ChangeNotifier` + `SharedPreferences`
- `lib/models/models.dart` — typed domain models with JSON serialization
- `lib/data/seed_data.dart` — offline catalog of schemes, services, guides & FAQs
- `lib/screens/` — all 25 integrated feature modules organized by area
- `test/` — unit and widget test suites
