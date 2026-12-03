# KSCOS INDIVIDUAL ROLE AUTHENTICATION REPORT

**Project:** KSCOS — KIOT Smart Campus Super App (`kscos_canteen`)  
**Report Date:** 2026-11-28  

---

## 1. Overview
The KSCOS security architecture enforces distinct, role-specific login experiences for all 5 campus personas ([`RoleLoginScreen`](file:///Users/sudharsanh/Documents/FlutterProjects/kscos_canteen/lib/features/auth/login_screen.dart)). Client-side role switching without authenticated server validation is strictly prohibited.

---

## 2. Role-Specific Authentication Portals Matrix

| User Role | Dedicated Login Route | Target Authenticated Portal | Role Permissions & Access Control |
|---|---|---|---|
| **A. Student** | `/login/student` | `/student` (Student Home) | Food ordering from 5 stalls, Xerox wizard, Juices, Stationery, Cart, Checkout, QR pass tracking. |
| **B. Shop Owner** | `/login/owner` | `/owner` (Owner Dashboard) | Assigned stall menu & price management, stock toggle, incoming order inbox, POS counter billing. |
| **C. Shop Employee** | `/login/employee` | `/owner` (Staff View) | Owner-authorized staff view for order preparation and counter billing. No access to other shops or admin settings. |
| **D. Delivery Partner** | `/login/delivery` | `/delivery` (Delivery Fleet) | Online/offline toggle, job broadcast board, atomic delivery job claiming, OTP pickup & dropoff verification. |
| **E. Central Administrator** | `/login/admin` | `/admin` (Central Admin) | Gross revenue analytics, 5-stall activation/deactivation, delivery fee config, coupon management, audit logs. |

---

## 3. Server Authorization & Session Integrity
- **JWT Session Tokens:** Managed by [`SupabaseAuthService`](file:///Users/sudharsanh/Documents/FlutterProjects/kscos_canteen/lib/core/services/supabase_auth_service.dart), verifying role claims (`UserRole`) before authorizing navigation.
- **Route Protection:** GoRouter routes check active user role permissions before rendering target screens.
- **Password Recovery:** Role-specific password reset flow integrated into `RoleLoginScreen`.
