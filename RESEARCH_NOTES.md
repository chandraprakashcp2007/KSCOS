# KSCOS TECHNICAL & PRODUCT RESEARCH NOTES (v2: "Black & Gold Luxe")

## 1. Architectural & Technology Evaluation

### A. State Management: Riverpod 3.5.0
- **Status:** APPROVED & CORE
- **Reason:** Compile-time safe dependency injection, seamless async state handling with `AsyncNotifier`, decoupled business logic, and testability.
- **Impeller / Flutter 3.50.1 Compatibility:** Verified 100% compatible.
- **Usage:** Scoped providers for Cart (`cartProvider`), Campus Stalls (`campusShopsProvider`), Active Orders (`ordersProvider`), Motion Tier (`motionTierProvider`), and Auth/Role (`authProvider`).

### B. Declarative Routing: GoRouter 18.1.4
- **Status:** APPROVED & CORE
- **Reason:** Declarative routing, deep-link parsing, nested navigation shells, role-based redirection guards (`/student`, `/owner`, `/pos`, `/delivery`, `/admin`), and custom page transitions (`CustomTransitionPage`).

### C. Motion System & Physics: SpringSimulation vs Canned Tweens
- **Status:** APPROVED & CORE (Built into Flutter Framework `flutter/physics.dart`)
- **Reason:** `SpringSimulation` provides weighted, natural, physical movement for card presses, bottom sheets, and elastic navigation pills without relying on heavy external runtime engines.
- **Specification:**
  - Spring Description: `mass: 1.0`, `stiffness: 180.0`, `damping: 20.0` for snappy, zero-overshoot tactile responses.
  - Reduced-motion parity: If system accessibility or Lite motion tier is enabled, snap or fade immediately (duration: 0ms or simple 150ms Opacity).

### D. Motion Tiers Architecture (`MotionTier { high, balanced, lite }`)
- **Status:** APPROVED & CORE
- **Runtime Resolution:**
  - HIGH: Shaders, particle bursts, gyroscope/accelerometer tilt, spring physics, Hero transitions, staged entrances.
  - BALANCED: Spring physics, Hero transitions, simple entrances, static gradients (no shaders, no continuous gyro sensor loop).
  - LITE: Static posters, fades only, no particles, reduced animations.
- **Frame Budget:** Build <= 8ms, Raster <= 8ms (targets 60Hz and 90/120Hz).
- **Adaptive Fallback:** Frame timing callback drops from High to Balanced if consecutive frames exceed 16.6ms.

### E. Haptics Architecture: `HapticFeedback` (Native Flutter Services)
- **Status:** APPROVED & ZERO-OVERHEAD
- **Reason:** Uses Android `Vibrator` / `VibrationEffect` with zero external package dependency bloat.
- **Events:**
  - Selection: `HapticFeedback.selectionClick()`
  - Add to cart: `HapticFeedback.lightImpact()`
  - Order success / Critical alert: `HapticFeedback.heavyImpact()`

### F. Typography & Font System
- **Status:** System Serif + Clean Geometric Sans with Tabular Figures
- **Specification:**
  - Headings: High-contrast display serif (`serif` fallback to Georgia / Playfair style)
  - UI & Body: Geometric sans (`sans-serif` fallback to Roboto / Inter)
  - Numbers & Prices: `FontFeature.tabularFigures()` to prevent jitter during quantity changes.
  - Tamil Glyph support: Native Android HarfBuzz text shaping ensures Tamil Unicode (`U+0B80` to `U+0BFF`) renders cleanly.

### G. Visual Signature: "Black & Gold Luxe"
- **Base Canvas:** Deep obsidian (`#07090D`), dark graphite (`#12161F`), elevated charcoal (`#1A202C`).
- **Signature Accent:** Champagne Gold (`#D4AF37`, `#F3E5AB`, `#AA820A`) metallic gradient.
- **Surfaces:** Machined solid-edge cards with 0.5px hairline borders and subtle top inner highlight (`LuxeSurface`, `LuxeCard`).
- **Dietary Badges:** Clean emerald (`#10B981`) for pure vegetarian; crimson (`#EF4444`) for non-vegetarian.
