# KSCOS DESIGN SYSTEM SPECIFICATION (v2: "Black & Gold Luxe")
**Brand Identity:** KSCOS — KIOT Campus Super App  
**Tagline:** "Enjoy Your Food"  
**Aesthetic Style:** Ultra-Premium Neo-Luxury ("Black & Gold Luxe")  
**Design Ethos:** Monochrome base, ONE signature champagne-gold metallic accent system, machined solid-edge components with 0.5px hairline highlights, spring physics, and haptics.

---

## 1. Color Palette Tokens

```dart
// Monochrome Canvas & Surfaces
static const Color obsidianCanvas = Color(0xFF07090D);   // Deepest background
static const Color graphiteSurface = Color(0xFF10141D);  // Primary surface
static const Color charcoalElevated = Color(0xFF181F2C); // Popovers, modals, chips
static const Color charcoalCard = Color(0xFF141923);     // Card background
static const Color surfaceBorder = Color(0xFF232B3B);    // 0.8px hairline border
static const Color surfaceHighlight = Color(0xFF2E384D); // Top highlight

// Signature Champagne Gold Accent System (Only for Logo, CTAs, Active States, Success)
static const Color goldPrimary = Color(0xFFD4AF37);      // Classic rich gold
static const Color goldChampagne = Color(0xFFF3E5AB);    // Pale champagne highlight
static const Color goldDark = Color(0xFFAA820A);         // Deep antique gold
static const Color goldAccent = Color(0xFFE5C158);       // Warm amber gold
static const Color goldGlow = Color(0x33D4AF37);         // Radial ambient glow

// Dietary & Semantic Tokens
static const Color vegGreen = Color(0xFF10B981);         // Pure Vegetarian (Emerald)
static const Color nonVegRed = Color(0xFFEF4444);        // Non-Vegetarian (Crimson)
static const Color warningAmber = Color(0xFFF59E0B);     // Preparing / In Progress
static const Color infoBlue = Color(0xFF3B82F6);         // On Delivery / Transit
```

---

## 2. Reusable "Luxe*" Component Language

1. **`LuxeSurface`:** Machined container with 0.5px hairline border, top-edge inner highlight, and contact shadow.
2. **`LuxeButton`:** Interactive CTA with `SpringSimulation` physics, metallic gold gradient, icon support, loading state, and haptic impact.
3. **`LuxeCard`:** Elevated graphite card with spring press feedback and gold active highlight.
4. **`LuxeChip`:** Category/filter pill with active metallic gold border and subtle glow.
5. **`LuxeSheet`:** Spring modal bottom sheet with drag handle and dark glass aesthetic.
6. **`LuxeNavBar`:** Elastic/magnetic bottom navigation bar with fluid active indicator.

---

## 3. Motion System & Motion Tiers

- **`MotionTier.high`:** Shaders, particles, tilt/parallax, spring physics, Hero transitions, staged entrances.
- **`MotionTier.balanced`:** Spring physics, Hero transitions, simple entrances, static gradients (no shaders/tilt).
- **`MotionTier.lite`:** Static posters, instant transitions, no continuous loops (reduced-motion parity).

Spring Physics Tuning:
- `mass: 1.0`
- `stiffness: 260.0`
- `damping: 20.0` (snappy response, natural weight)

---

## 4. Haptic Feedback Service

- Selection tick: `HapticsService.selectionClick()`
- Stepper / button press: `HapticsService.lightImpact()`
- Add to cart / toggle: `HapticsService.mediumImpact()`
- Order confirmed: `HapticsService.successBurst()`
- Error / validation fail: `HapticsService.errorAlert()`
