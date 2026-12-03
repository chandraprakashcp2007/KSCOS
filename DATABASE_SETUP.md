# KSCOS SUPABASE DATABASE SETUP GUIDE

**Migration File:** `supabase/migrations/20261127_kscos_schema.sql`  
**Database System:** PostgreSQL 15+ (Supabase)  

---

## 1. Overview
The KSCOS Supabase backend schema provides relational data storage, Row Level Security (RLS) policies, and server-authoritative order transaction processing via PL/pgSQL Stored Procedures (RPC).

---

## 2. Setup Instructions

### Step 1: Initialize Supabase Project
1. Log in to [Supabase Console](https://supabase.com).
2. Create a new project named `kscos-production`.
3. Save the project URL (`SUPABASE_URL`) and Anon API key (`SUPABASE_ANON_KEY`).

### Step 2: Apply SQL Migration
1. Open the **SQL Editor** in your Supabase dashboard.
2. Paste the contents of `supabase/migrations/20261127_kscos_schema.sql`.
3. Click **RUN** to execute the script.

### Step 3: Verify Created Resources
- **Tables Created:**
  - `public.profiles`
  - `public.shops`
  - `public.menu_items`
  - `public.orders`
  - `public.order_items`
  - `public.coupons`
  - `public.audit_logs`
- **RPC Function Created:**
  - `public.process_order_transaction(...)`

---

## 3. Row Level Security (RLS) Rules Summary
- **Shops & Menu Items:** Public READ for authenticated users; UPDATE restricted to assigned `shop_owner` or `admin`.
- **Orders:** Students SELECT/INSERT own orders (`student_id = auth.uid()`); Shop Owners SELECT/UPDATE matching shop orders (`assigned_shop_id = shop_id`); Delivery Partners SELECT/UPDATE available delivery jobs.
- **Coupons:** READ active coupons (`is_active = TRUE`).
