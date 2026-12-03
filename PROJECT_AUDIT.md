# KSCOS PROJECT AUDIT & BASELINE RECORD (Milestone 0)
**Project:** KSCOS — KIOT Campus Super App  
**Platform:** Flutter 3.50.1 / Dart 3.14.0 / Android 17 (API 37)  
**Audit Date:** 2026-11-27  
**Auditor:** KSCOS Principal Software Architect  

---

## 1. Executive Summary & Current State
The project is an active Flutter application targeting the KIOT (Knowledge Institute of Technology) campus ecosystem. A clean architecture foundation is established using Riverpod 3.5.0 and GoRouter 18.1.4.

An initial foundation with theme tokens, vector Chef Crown logo, a 3.8s opening splash screen, a student home screen, mock repositories, and data models currently exists. However, it requires a comprehensive upgrade to satisfy the **"Black & Gold Luxe"** master specification:
- Transition from orange/saffron theme to the signature Black & Gold Luxe system (deep obsidian canvas, machined solid-edge cards with 0.5px hairline highlights, champagne-gold metallic gradient accents).
- Implement the formal `MotionTier { high, balanced, lite }` runtime engine with spring physics (`SpringSimulation`).
- Implement the reusable `Luxe*` component language (`LuxeSurface`, `LuxeButton`, `LuxeCard`, `LuxeChip`, `LuxeSheet`, `LuxeNavBar`).
- Expand from single-screen mockups into the full campus ecosystem: All 5 shops (Main Food Court, B Block, Xerox Wizard, Juice Bar, Central Stationery), Cart with single-stall enforcement, live order tracker with QR pass, Owner portal & POS, Delivery workflow, Central Admin, and AI Assistant.

---

## 2. Environment Verification
- **Flutter SDK:** 3.50.1 (Channel stable)
- **Dart SDK:** 3.14.0
- **Android Target SDK:** API 37 (Android 17)
- **Java Virtual Machine:** JDK 25
- **Desugar Libs:** `com.android.tools:desugar_jdk_libs:2.1.5` enabled
- **Connected Active Devices:**
  - `emulator-5554`: `sdk gphone64 arm64` • Android 17 (API 37) — **ACTIVE & VERIFIED**
  - macOS Darwin Desktop & Google Chrome Web available
- **Compilation & Tests:**
  - `flutter analyze`: **0 issues found**
  - `flutter test`: **All tests passed**
  - Android debug APK build pipeline: **VERIFIED**

---

## 3. Architecture Map
```
lib/
├── core/
│   ├── motion/              # MotionTier, spring physics, frame rate monitor
│   ├── services/            # Haptics, audio, local storage
│   ├── theme/               # Black & Gold Luxe tokens, typography, dark/light themes
│   ├── router/              # Declarative GoRouter configuration & route guards
│   └── widgets/             # Luxe* component suite (LuxeSurface, LuxeButton, LuxeCard, LuxeChip, LuxeSheet, LuxeNavBar)
├── features/
│   ├── splash/              # Multi-stage cinematic brand reveal & Hero handoff
│   ├── onboarding/          # Parallax 3-card swipe walkthrough
│   ├── home/                # Student home dashboard with collapsing luxe header, story rail, live tracker pill
│   ├── shop/                # Detailed stall views for all 5 campus establishments
│   ├── xerox/               # Interactive printing step-wizard & live price calculator
│   ├── cart/                # Single-stall validation, coupon unlock, time-slot selection
│   ├── orders/              # Live order timeline & QR pass card
│   ├── owner/               # Shop owner dashboard, catalog management & live order inbox
│   ├── pos/                 # In-store counter billing & thermal receipt preview
│   ├── delivery/            # Student delivery partner workflow & job claim
│   ├── admin/               # Central campus administrative controls
│   └── ai_assistant/        # Intent-driven campus AI assistant & voice input
└── shared/
    ├── models/              # Immutable domain entities (Shop, MenuItem, CartItem, Order, UserRole)
    ├── providers/           # Riverpod state management & notifiers
    └── repositories/        # Repository interfaces & MockCampusRepository
```

---

## 4. Screen Inventory & Progress

| Screen / Feature | Status | Notes |
|---|---|---|
| Splash Screen | Implemented (v1) | Needs upgrade to Black & Gold Luxe with metallic foil sweep & reduced-motion fallback |
| Onboarding | Incomplete | 3-card cinematic parallax swipe flow to be built |
| Student Home | Implemented (v1) | Needs upgrade to Black & Gold Luxe with collapsing header, live-order pill, tilt carousel |
| Main Food Court Detail | Incomplete | To be built with categories, veg/non-veg filter, timing |
| B Block Food Court Detail | Incomplete | To be built with independent menu and specials |
| Xerox Printing Wizard | Incomplete | To be built with live price calculator, page/binding options |
| Juice Bar Detail | Incomplete | To be built with smoothies, ice creams, sugar/ice options |
| Central Stationery Detail | Incomplete | To be built with lab records, engineering tools, notebooks |
| Cart & Checkout | Partial (Model only) | Needs single-stall constraint UI, time slot picker, swipe-to-confirm |
| Live Order Tracker & QR Pass | Partial (Model only) | Needs animated timeline, ETA countdown, and QR pass with validity ring |
| Owner Dashboard & POS | Incomplete | Needs tablet-friendly layout, order inbox, sales chart, walk-in billing |
| Delivery Partner System | Incomplete | Needs job dispatch, online toggle, pickup OTP flow |
| Central Admin | Incomplete | Needs platform metrics, shop management, fee config |
| AI Campus Assistant | Incomplete | Needs voice/text query interface and rule-based campus NLP |

---

## 5. Model Inventory
- `Shop`: `id`, `name`, `type` (`mainFoodCourt`, `bBlockFoodCourt`, `xeroxCentre`, `juiceShop`, `stationeryShop`), `location`, `timing`, `rating`, `totalReviews`, `isOpen`, `bannerUrl`, `description`, `tags`.
- `MenuItem`: `id`, `shopId`, `name`, `description`, `price`, `category`, `imageUrl`, `isVeg`, `isAvailable`, `preparationTimeMinutes`, `rating`.
- `CartItem`: `menuItem`, `quantity`, `customNotes`.
- `Order`: `id`, `shopId`, `studentId`, `items`, `totalAmount`, `status`, `placedAt`, `pickupOtp`, `qrPayload`, `deliveryLocation`, `isDelivered`.
- `UserRole`: `student`, `deliveryPartner`, `shopOwner`, `admin`.

---

## 6. Design Gaps & Action Items
1. **Color Token Alignment:** Replace previous warm orange with Champagne Gold (`#D4AF37`) & Metallic Foil gradients on obsidian (`#07090D`) and graphite (`#12161F`).
2. **Machined Solid-Edge Components:** Build `LuxeSurface`, `LuxeButton`, `LuxeCard`, `LuxeChip`, `LuxeSheet`, `LuxeNavBar` with 0.5px hairline borders and top-edge inner highlight.
3. **Motion Tiers:** Build `MotionTier` engine with `high`, `balanced`, and `lite` modes.
4. **Haptics Integration:** Wire selection, add-to-cart, and order-success haptics.

---

## Current implementation audit — 2026-11-30

This section supersedes the 2026-11-27 screen inventory above. The earlier inventory described planned work and is not current implementation evidence.

### Repository and architecture

- One Flutter application with feature folders under lib/features (account, admin, AI assistant, auth, cart, delivery, home, orders, owner, POS, shop, Xerox), shared models/providers/repositories, and core services/router/theme/widgets.
- Riverpod 3 providers and GoRouter are used. The active shop/menu providers still read MockCampusRepository; a Supabase repository exists for orders, shops and menus but is not wired as the active marketplace provider.
- Supabase migrations are local; remote project is inactive and the applied migration history cannot be read.
- The working tree already contains many user modifications and untracked files. Branch is main; HEAD is 66dc8e5. No changes were staged, committed or pushed in this audit.

### Baseline evidence

- Flutter 3.50.1 stable / Dart 3.14.0. flutter pub get exited 0; 7 newer package releases are outside current constraints. flutter analyze exited 0 with no issues. The previously running flutter test session (shell-222) was inspected and finished exit 0: 43 passed.
- flutter doctor -v exited 0; Android SDK/API 37 and JDK 25 available. Xcode is incomplete and CocoaPods absent.
- Historical 2026-11-29 debug APK and Web builds exited 0. Historical release APK build also exited 0, but release currently uses debug signing and is not a production release artifact.

### Current workflow status summary

- Auth/profile code uses Supabase Auth and server profile role; local password/profile tests pass, live auth/profile/Storage/RLS remain unverified.
- Shop/product screens are usable against deterministic fixtures; active data providers remain mock-backed, so shop-controlled availability is not connected.
- Cart enforces a single shop and rotates/reuses an idempotency key. Checkout calls the process_order_transaction RPC and refuses to claim success without server response. Database price/stock/coupon behavior remains unverified.
- Owner dashboard requests the profile-assigned shop's orders, supports RPC accept/reject/preparing/ready, and polls every 10 seconds. Remote authorization and transitions are unverified; catalog persistence is incomplete.
- Student tracking queries the authenticated user's orders and polls every 15 seconds. There is no verified event-history/realtime feed.
- Notification table/SQL intent exists; the Flutter notifier is ephemeral and includes generated sample suggestions. No persistent center or push delivery is connected.
- POS/admin state changes are local. QR has a server-returned token model but no demonstrated one-time shop redemption. Delivery screen explicitly does not show fake jobs. Xerox file picker is mock. AI assistant is scripted and disclaims live data. No maps implementation or durable offline outbox was found.

### Current Android configuration

compileSdk=37; Flutter defaults supply min/target SDK. AGP 9.3.1, Kotlin plugin 2.4.20, Java/Kotlin target 17, desugaring enabled with desugar_jdk_libs:2.1.5. Runtime JDK is 25. Source app manifest declares no permissions. Existing merged release manifest includes plugin-supplied INTERNET, ACCESS_NETWORK_STATE and POST_NOTIFICATIONS (plus related Firebase/notification permissions); no location/camera/NFC permissions were found. Release signing currently points at the debug signing configuration.

### Completion estimate

The evidence-weighted workflow coverage index is 38.5/100. It assigns explicit weights to 14 capabilities and factors: verified=1.00, implemented but unverified=0.50, partial=0.25, not implemented/blocked=0.00. Full calculation and per-feature evidence are in FEATURE_COMPLETION_MATRIX.md. This measures demonstrated workflow coverage, not source code or screen count.

### Blocking condition and next action

Supabase project xollllnwzjyavxwlvvxf remains listed but INACTIVE. Remote migration history timed out; database tables were inaccessible; no Edge Functions were listed. Do not call schema/RLS/realtime live-verified. The next phase is to resume this existing project via its dashboard (or use dashboard recovery/support if Resume is absent), then run a read-only migration/schema/RLS comparison before any deployment or SQL mutation.

### Owner development demo — 2026-11-30

Implemented behind KSCOS_OWNER_DEMO_MODE (default off); release mode always rejects it. Demo uses a separate in-memory session/store with sample shop catalog, orders, quantities and local counter-sale totals. It never creates a Supabase session or calls order RPCs from demo-specific order/catalog/POS handlers. Dashboard logout clears demo state. Tests cover default-off/release-deny policy, opt-in owner login, sample dashboard, unauthenticated Supabase state and demo data reset/mutations. This developer workspace is not included in production completion scoring.

