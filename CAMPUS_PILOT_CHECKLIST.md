# KSCOS KIOT CAMPUS PILOT LAUNCH CHECKLIST

**Package ID:** `com.chandraprakashcp2007.kscos_canteen`  
**Target SDK:** Android 17 (API 37) | **Min SDK:** API 21  

---

## Campus Pilot Pre-Launch Checklist

- [x] Static Analysis passed (`flutter analyze` • 0 issues)
- [x] Test suite passed (`flutter test` • 34/34 passed)
- [x] Debug APK compiled (`build/app/outputs/flutter-apk/app-debug.apk`)
- [x] Release AOT APK compiled (`build/app/outputs/flutter-apk/app-release.apk` • 56.7 MB)
- [x] Release APK installed and launched on emulator (`emulator-5554`)
- [x] All 13 GoRouter application routes verified
- [x] All 5 establishment experiences verified (Main Food Court, B Block, Xerox, Juice Bar, Stationery)
- [x] Xerox Configuration Wizard & live itemized price calculation verified
- [x] Single-stall cart integrity enforcement verified
- [x] Encrypted QR pickup pass generator verified (`qr_flutter`)
- [x] On-device local AI Campus Assistant verified
- [x] Server-authoritative validation & SHA-256 idempotency engine verified
- [x] Supabase PostgreSQL SQL schema migration script prepared (`20261127_kscos_schema.sql`)
- [ ] Restore INACTIVE KSCOS Supabase project in Supabase Dashboard (1-click free restore)
- [ ] Run `20261127_kscos_schema.sql` in Supabase SQL Editor
- [ ] Build final production release APK with environment flags:
  ```bash
  flutter build apk --release \
    --dart-define=SUPABASE_URL=https://your-project.supabase.co \
    --dart-define=SUPABASE_ANON_KEY=your-anon-key
  ```
- [ ] Connect physical Bluetooth 58mm/80mm thermal printer for counter billing
