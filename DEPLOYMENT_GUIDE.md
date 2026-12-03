# KSCOS FLUTTER DEPLOYMENT GUIDE

**Package ID:** `com.chandraprakashcp2007.kscos_canteen`  
**Target SDK:** Android 17 (API 37) | **Min SDK:** API 21  

---

## 1. Android Release Build Instructions

### Prerequisites
- Flutter SDK `3.50.1` / Dart `3.14.0`
- JDK 17+

### Step-by-Step Release Compilation
1. Clean previous build caches:
   ```bash
   flutter clean
   flutter pub get
   ```
2. Build optimized release APK:
   ```bash
   flutter build apk --release
   ```
   **Output:** `build/app/outputs/flutter-apk/app-release.apk` (56.6 MB)

3. Install on connected Android device/emulator:
   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

---

## 2. Environment Configuration
When deploying to staging or production, inject environment parameters via `--dart-define`:
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

---

## 3. Hardware & Camera Permissions
The `AndroidManifest.xml` is pre-configured with permissions for:
- Bluetooth printer discovery (`BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN`)
- Camera QR Scanning (`CAMERA`)
- Push Notifications (`POST_NOTIFICATIONS`)
