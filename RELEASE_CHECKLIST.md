# KSCOS MASTER RELEASE CHECKLIST

**Package ID:** `com.chandraprakashcp2007.kscos_canteen`  
**Target SDK:** Android 17 (API 37) | **Min SDK:** API 21  

---

## Pre-Release Verification Checklist

- [x] Static Analysis passed (`flutter analyze` • 0 issues)
- [x] Unit & Widget test suite passed (`flutter test` • 34/34 passed)
- [x] Debug APK compiled (`build/app/outputs/flutter-apk/app-debug.apk` • 10.5s)
- [x] Release AOT APK compiled (`build/app/outputs/flutter-apk/app-release.apk` • 56.7 MB)
- [x] Release APK installed and launched on emulator (`emulator-5554` • API 37)
- [x] All 13 GoRouter application routes verified
- [x] All 5 establishment experiences verified (Main Food Court, B Block, Xerox, Juice Bar, Stationery)
- [x] Xerox Configuration Wizard & live itemized price calculation verified
- [x] Single-stall cart integrity enforcement verified
- [x] QR pickup pass generator verified (`qr_flutter`)
- [x] On-device local AI Campus Assistant verified
- [x] Server-authoritative validation & SHA-256 idempotency engine verified
- [x] Supabase PostgreSQL SQL schema migration script prepared (`20261127_kscos_schema.sql`)
- [x] Security audit completed (`SECURITY_FINAL_REPORT.md`)
- [x] Performance audit completed (`PERFORMANCE_FINAL_REPORT.md`)
