# KSCOS SYSTEM ARCHITECTURE
**Product:** KIOT Campus Super App (KSCOS)  
**Architecture Paradigm:** Clean Architecture + Feature-First Modular Structure  
**State Management:** Riverpod 3.x (`flutter_riverpod`)  
**Routing:** GoRouter 18.x with role-based routing guards  

---

## 1. High-Level Architecture Diagram

```
+-----------------------------------------------------------------------------------+
|                                 PRESENTATION LAYER                                |
|  +--------------------+  +--------------------+  +-----------------------------+  |
|  |     Screens        |  |  Reusable Widgets  |  |  State Notifiers / Providers |  |
|  | (Student/Owner/etc)|  | (Cards, Badges,..) |  | (Cart, Auth, Orders, etc.)  |  |
|  +--------------------+  +--------------------+  +-----------------------------+  |
+-----------------------------------------+-----------------------------------------+
                                          | uses
+-----------------------------------------v-----------------------------------------+
|                                    DOMAIN LAYER                                   |
|  +--------------------+  +--------------------+  +-----------------------------+  |
|  |   Entity Models    |  | Value Objects / Enums | Validation & Business Rules |  |
|  | (Shop, Food, Order)|  | (Role, OrderStatus)|  | (Cart single-shop constraint)|  |
|  +--------------------+  +--------------------+  +-----------------------------+  |
+-----------------------------------------+-----------------------------------------+
                                          | implements
+-----------------------------------------v-----------------------------------------+
|                                     DATA LAYER                                    |
|  +--------------------+  +--------------------+  +-----------------------------+  |
|  | Repository Pattern |  | Local Cache / Store|  | Mock / Remote Data Sources  |  |
|  | (Interfaces + Impl)|  | (SharedPreferences)|  | (Realistic Campus Fixtures) |  |
|  +--------------------+  +--------------------+  +-----------------------------+  |
+-----------------------------------------------------------------------------------+
```

---

## 2. Directory Structure Conventions

```
lib/
├── core/
│   ├── constants/            # App constants, campus locations, shop IDs
│   ├── errors/               # Failure classes and exception types
│   ├── network/              # Network state monitor & offline handler
│   ├── router/               # GoRouter configuration & route names
│   ├── theme/                # Custom KSCOS design tokens, colors, typography
│   └── utils/                # Formatters (currency, dates), helpers
├── features/
│   ├── auth/                 # Splash, onboarding, role selection, login, profile
│   ├── home/                 # Student home, service switchboard, announcements
│   ├── food_court/           # Main Food Court & B Block Food Court
│   ├── xerox/                # Xerox & digital printing marketplace + file upload
│   ├── juice/                # Fresh juice & smoothie catalog
│   ├── stationery/           # Stationery, books, records & lab materials
│   ├── cart/                 # Single-shop cart validation, checkout summary
│   ├── orders/               # Order status timeline, pickup QR view, tracking
│   ├── qr/                   # Shop pickup QR scanner & server verification mock
│   ├── delivery/             # Student delivery partner workflow, jobs, earnings
│   ├── owner/                # Shop owner dashboard, product management, orders
│   ├── pos/                  # In-store counter billing & thermal receipt preview
│   ├── ai_assistant/         # Conversational campus assistant & intent engine
│   ├── notifications/        # In-app notification center & alerts
│   └── admin/                # Central campus administration & analytics
└── shared/
    ├── models/               # Domain entities (Shop, MenuItem, CartItem, Order)
    ├── repositories/         # Repository contracts & mock implementations
    └── widgets/              # Standard KSCOS UI components (buttons, headers, chips)
```

---

## 3. Core Business Rules

1. **Single-Shop Cart Rule:**
   - A single order checkout cannot combine items from different physical stalls (e.g. Main Food Court and Xerox).
   - If a student attempts to add an item from Shop B when Shop A items are in the cart, the system prompts the student to switch or clear the existing cart.
2. **Pickup QR Integrity:**
   - Order pickup QR encodes signed order token payload (`orderId`, `shopId`, `timestamp`, `hash`).
   - Scanner UI verifies shop match, one-time redemption status, and state transitions to `Collected`.
3. **Atomic Delivery Job Claims:**
   - A delivery job can only be accepted by one active verified delivery partner.
4. **Offline Resilience:**
   - Menus, active order summaries, and campus directory are cached locally.
   - Any order submission requires live network confirmation; offline orders are queued with a visual "Pending connection" badge and never claimed as paid or confirmed until resolved.

---

## 5. Observed architecture and gaps — 2026-11-30

The diagrams and directory conventions above describe the intended architecture; they are not proof that every integration exists. Current source uses Riverpod providers and GoRouter. Core state and screens are in lib/core and lib/features; domain models and repositories are in lib/shared. The data layer currently has both MockCampusRepository and SupabaseCampusRepository.

Observed wiring:

- campusShopsProvider and shopMenuItemsProvider return static mock repository data. The Supabase repository's shop/menu fetch methods are not the active provider path.
- Checkout invokes process_order_transaction with authenticated user ID, item IDs/quantities/options, coupon and idempotency key. It requires backend confirmation before reporting placement.
- Owner order list is filtered to assigned shop and transitions call backend RPCs; refresh is polling, not a confirmed realtime subscription.
- Student history queries the current authenticated user's orders and polls every 15 seconds.
- Routing resolves server-provided session roles for protected role routes. A local userRoleProvider.setRole also exists and must not be treated as authorization; server/RLS checks remain authoritative.
- Notifications are local in-memory state; database notification schema exists only as local migration intent until the project can be reached.
- POS, admin mutations, delivery, QR redemption, Xerox upload lifecycle, map/location, and durable offline outbox are not fully connected to backend transactions.

Supabase currently reports INACTIVE, so the intended server trust boundaries, RLS policies and transaction behavior have not been live tested. Use the feature matrix and remaining-work file as the current implementation map.

