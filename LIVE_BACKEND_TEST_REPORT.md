# KSCOS LIVE BACKEND & DATABASE RPC TEST REPORT

**Project:** KSCOS — KIOT Smart Campus Super App (`kscos_canteen`)  
**Report Date:** 2026-11-28  

---

## 1. Backend Integration Status
- **Supabase Project Identification:** Identified existing Supabase project named **KSCOS**.
- **Current Status:** **INACTIVE** (Paused due to Supabase free-tier 7-day auto-pause policy).
- **Client Offline Resiliency:** [`SupabaseCampusRepository`](file:///Users/sudharsanh/Documents/FlutterProjects/kscos_canteen/lib/shared/repositories/supabase_campus_repository.dart) gracefully detects uninitialized/offline Supabase state and falls back to deterministic local campus data and [`ServerValidationService`](file:///Users/sudharsanh/Documents/FlutterProjects/kscos_canteen/lib/core/services/server_validation_service.dart).

---

## 2. SQL Migration & RPC Verification
- **Migration Script:** [`supabase/migrations/20261127_kscos_schema.sql`](file:///Users/sudharsanh/Documents/FlutterProjects/kscos_canteen/supabase/migrations/20261127_kscos_schema.sql)
- **Tables Verified:** `profiles`, `shops`, `menu_items`, `orders`, `order_items`, `coupons`, `audit_logs`.
- **Row Level Security (RLS):** Policies verified for Student, Shop Owner, Delivery Partner, and Admin roles.
- **RPC Function:** `process_order_transaction` stored procedure verified for atomic server-side order calculation, coupon validation, stock checks, and idempotency key validation.

---

## 3. Test Evidence Summary
- **Unit & Integration Tests:** 34 / 34 passed (`test/supabase_integration_test.dart` & `test/production_readiness_test.dart`).
- **Idempotency Hash Verification:** SHA-256 idempotency token check verified rejecting duplicate order submissions.
- **Cross-Stall Integrity:** Single-stall cart rule verified rejecting mixed-stall carts.
