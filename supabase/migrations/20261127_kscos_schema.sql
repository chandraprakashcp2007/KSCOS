-- =============================================================================
-- KSCOS — KIOT Campus Super App Database Schema & RLS Security Policies
-- Migration Version: 20261127_kscos_schema.sql
-- Target Database: PostgreSQL 15+ (Supabase)
-- =============================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. Profiles Table (Linked to Supabase Auth users)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (
    role IN ('student', 'shop_owner', 'shop_employee', 'delivery_partner', 'admin')
  ),
  full_name TEXT NOT NULL,
  phone_number TEXT,
  student_id TEXT,
  assigned_shop_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 2. Shops Table (5 Primary Campus Stalls)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.shops (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('mainFoodCourt', 'bBlockFoodCourt', 'xeroxCentre', 'juiceShop', 'stationeryShop')),
  location TEXT NOT NULL,
  timing TEXT NOT NULL,
  rating NUMERIC(2,1) NOT NULL DEFAULT 4.8,
  total_reviews INT NOT NULL DEFAULT 0,
  is_open BOOLEAN NOT NULL DEFAULT TRUE,
  banner_url TEXT NOT NULL,
  description TEXT,
  tags TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 3. Menu Items Table (Food, Xerox, Juices & Stationery Catalogue)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.menu_items (
  id TEXT PRIMARY KEY,
  shop_id TEXT NOT NULL REFERENCES public.shops(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  category TEXT NOT NULL,
  image_url TEXT NOT NULL,
  is_veg BOOLEAN NOT NULL DEFAULT TRUE,
  is_available BOOLEAN NOT NULL DEFAULT TRUE,
  prep_time_minutes INT NOT NULL DEFAULT 10,
  rating NUMERIC(2,1) NOT NULL DEFAULT 4.8,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 4. Orders Table
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.orders (
  id TEXT PRIMARY KEY,
  shop_id TEXT NOT NULL REFERENCES public.shops(id),
  shop_name TEXT NOT NULL,
  student_id UUID NOT NULL REFERENCES public.profiles(id),
  student_name TEXT NOT NULL,
  total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
  delivery_fee NUMERIC(10,2) NOT NULL DEFAULT 15.00,
  discount_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  status TEXT NOT NULL DEFAULT 'pending_acceptance' CHECK (status IN ('pending_acceptance', 'placed', 'accepted', 'rejected', 'expired', 'preparing', 'ready_for_pickup', 'out_for_delivery', 'completed', 'cancelled', 'payment_pending', 'payment_verified', 'failed')),
  pickup_token TEXT NOT NULL UNIQUE,
  is_delivery BOOLEAN NOT NULL DEFAULT FALSE,
  delivery_location TEXT,
  delivery_partner_id UUID REFERENCES public.profiles(id),
  idempotency_key TEXT UNIQUE,
  idempotency_fingerprint TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 5. Order Items Table
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.order_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id TEXT NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  menu_item_id TEXT NOT NULL REFERENCES public.menu_items(id),
  item_name TEXT NOT NULL,
  unit_price NUMERIC(10,2) NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  custom_option TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 6. Coupons Table
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.coupons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT UNIQUE NOT NULL,
  discount_amount NUMERIC(10,2) NOT NULL CHECK (discount_amount > 0),
  min_order_amount NUMERIC(10,2) NOT NULL DEFAULT 0.00,
  scope_shop_id TEXT REFERENCES public.shops(id),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 7. Audit Logs Table
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES public.profiles(id),
  event TEXT NOT NULL,
  metadata JSONB DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- Indexes for High Performance Querying
-- -----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_menu_items_shop_id ON public.menu_items(shop_id);
CREATE INDEX IF NOT EXISTS idx_orders_student_id ON public.orders(student_id);
CREATE INDEX IF NOT EXISTS idx_orders_shop_id ON public.orders(shop_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON public.orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_pickup_token ON public.orders(pickup_token);

-- -----------------------------------------------------------------------------
-- Row Level Security (RLS) Policies
-- -----------------------------------------------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shops ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.coupons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- Public catalog reads are intentional; private rows remain protected by RLS.
GRANT SELECT ON public.shops, public.menu_items TO anon, authenticated;
GRANT SELECT ON public.profiles, public.orders, public.order_items, public.coupons
  TO authenticated;

-- Profiles are provisioned and role-managed by trusted administration only.
-- Users can read their own role, but cannot update role or shop assignment.
CREATE POLICY "Users can view own profile" ON public.profiles
  FOR SELECT TO authenticated
  USING (auth.uid() = id);

-- Shops: Public Read for authenticated users; Owner/Admin update
CREATE POLICY "Public shops read access" ON public.shops
  FOR SELECT USING (TRUE);

CREATE POLICY "Owners update assigned shop" ON public.shops
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND (
        profiles.role = 'admin'
        OR (profiles.role = 'shop_owner' AND profiles.assigned_shop_id = shops.id)
      )
    )
  );

-- Menu Items: Public Read; Owner/Admin manage
CREATE POLICY "Public menu items read access" ON public.menu_items
  FOR SELECT USING (TRUE);

CREATE POLICY "Owners insert/update menu items" ON public.menu_items
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND (
        profiles.role = 'admin'
        OR (
          profiles.role IN ('shop_owner', 'shop_employee')
          AND profiles.assigned_shop_id = menu_items.shop_id
        )
      )
    )
  );

-- Orders: Students read own; Owners read assigned shop; Delivery read available/claimed
CREATE POLICY "Students read own orders" ON public.orders
  FOR SELECT USING (
    student_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
      AND (
        profiles.role = 'admin'
        OR (profiles.role = 'shop_owner' AND profiles.assigned_shop_id = orders.shop_id)
        OR (profiles.role = 'delivery_partner' AND (orders.delivery_partner_id = auth.uid() OR orders.status = 'ready_for_pickup'))
      )
    )
  );

-- Order creation must go through process_order_transaction so prices and
-- inventory are checked atomically on the server.
DROP POLICY IF EXISTS "Students insert own orders" ON public.orders;

-- Order status transitions must be performed by narrowly scoped server
-- functions; broad client updates would let partners/owners forge completion.
DROP POLICY IF EXISTS "Owners and Delivery update orders" ON public.orders;

-- Coupons: Public Read for active coupons; Admin ALL
CREATE POLICY "Public read active coupons" ON public.coupons
  FOR SELECT USING (is_active = TRUE);

-- -----------------------------------------------------------------------------
-- Stored Procedure: Atomic Server-Authoritative Order Transaction (RPC)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.process_order_transaction(
  p_student_id UUID,
  p_shop_id TEXT,
  p_items JSONB,
  p_coupon_code TEXT DEFAULT NULL,
  p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_shop public.shops%ROWTYPE;
  v_student public.profiles%ROWTYPE;
  v_item_record public.menu_items%ROWTYPE;
  v_item_elem JSONB;
  v_menu_item_id TEXT;
  v_quantity INT;
  v_custom_option TEXT;
  v_subtotal NUMERIC(10,2) := 0.00;
  v_discount NUMERIC(10,2) := 0.00;
  v_delivery_fee NUMERIC(10,2) := 15.00;
  v_grand_total NUMERIC(10,2) := 0.00;
  v_coupon public.coupons%ROWTYPE;
  v_order_id TEXT;
  v_created_at TIMESTAMPTZ;
  v_response_deadline_at TIMESTAMPTZ;
  v_pickup_token TEXT;
  v_token_bytes BYTEA;
  v_existing_order public.orders%ROWTYPE;
  v_request_fingerprint TEXT;
BEGIN
  IF p_items IS NULL OR jsonb_typeof(p_items) <> 'array' THEN
    RAISE EXCEPTION 'Order items must be provided as an array.';
  END IF;
  IF jsonb_array_length(p_items) = 0 THEN
    RAISE EXCEPTION 'At least one valid order item is required.';
  END IF;

  -- Never trust a client-supplied student ID or execute an unauthenticated RPC.
  IF auth.uid() IS NULL OR auth.uid() <> p_student_id THEN
    RAISE EXCEPTION 'Authenticated student does not match the order owner.';
  END IF;
  IF p_idempotency_key IS NULL OR LENGTH(TRIM(p_idempotency_key)) = 0 THEN
    RAISE EXCEPTION 'An idempotency key is required.';
  END IF;

  -- Serialize retries by authenticated user and idempotency key so a timed-out
  -- client retry observes the first transaction's committed order.
  v_request_fingerprint := encode(
    digest(
      jsonb_build_object(
        'student_id', auth.uid(),
        'shop_id', p_shop_id,
        'coupon_code', NULLIF(UPPER(BTRIM(p_coupon_code)), ''),
        'items', p_items
      )::TEXT,
      'sha256'
    ),
    'hex'
  );
  PERFORM pg_advisory_xact_lock(
    hashtext(auth.uid()::TEXT || ':' || p_idempotency_key)
  );

  -- 1. Idempotency Check (scoped to the authenticated student and payload).
  SELECT * INTO v_existing_order
    FROM public.orders
    WHERE idempotency_key = p_idempotency_key
      AND student_id = auth.uid();
  IF FOUND THEN
    IF v_existing_order.idempotency_fingerprint IS DISTINCT FROM v_request_fingerprint THEN
      RAISE EXCEPTION 'This idempotency key was already used for a different order.';
    END IF;
    RETURN jsonb_build_object(
      'success', true,
      'order_id', v_existing_order.id,
      'pickup_token', v_existing_order.pickup_token,
      'grand_total', v_existing_order.total_amount,
      'created_at', v_existing_order.created_at,
      'response_deadline_at', v_existing_order.response_deadline_at,
      'status_updated_at', v_existing_order.status_updated_at,
      'message', 'Order already processed (idempotency key match).'
    );
  END IF;

  -- 2. Verify Shop Open Status
  SELECT * INTO v_shop FROM public.shops WHERE id = p_shop_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Stall ID % not found.', p_shop_id;
  END IF;

  IF NOT v_shop.is_open THEN
    RAISE EXCEPTION 'Stall "%" is currently closed.', v_shop.name;
  END IF;

  -- 3. Verify Student Profile
  SELECT * INTO v_student
    FROM public.profiles
    WHERE id = auth.uid() AND role = 'student';
  IF NOT FOUND THEN
    RAISE EXCEPTION 'An authorized student profile is required to order.';
  END IF;

  -- 4. Calculate Server-Authoritative Subtotal & Validate Item Availability
  FOR v_item_elem IN SELECT * FROM jsonb_array_elements(p_items) LOOP
    v_menu_item_id := v_item_elem->>'menu_item_id';
    v_quantity := (v_item_elem->>'quantity')::INT;
    v_custom_option := v_item_elem->>'custom_option';
    IF v_quantity IS NULL OR v_quantity < 1 OR v_quantity > 99 THEN
      RAISE EXCEPTION 'Order quantity must be between 1 and 99.';
    END IF;

    SELECT * INTO v_item_record FROM public.menu_items WHERE id = v_menu_item_id;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Menu item % not found.', v_menu_item_id;
    END IF;

    IF v_item_record.shop_id != p_shop_id THEN
      RAISE EXCEPTION 'Cross-stall item "%" detected in order for "%". Single-stall rule violated.', v_item_record.name, v_shop.name;
    END IF;

    IF NOT v_item_record.is_available THEN
      RAISE EXCEPTION 'Item "%" is currently sold out.', v_item_record.name;
    END IF;

    v_subtotal := v_subtotal + (v_item_record.price * v_quantity);
  END LOOP;

  -- 5. Validate Server-Side Coupon
  IF p_coupon_code IS NOT NULL AND TRIM(p_coupon_code) != '' THEN
    SELECT * INTO v_coupon FROM public.coupons WHERE UPPER(code) = UPPER(TRIM(p_coupon_code)) AND is_active = TRUE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Coupon code "%" is invalid or expired.', p_coupon_code;
    END IF;

    IF v_subtotal < v_coupon.min_order_amount THEN
      RAISE EXCEPTION 'Coupon "%" requires a minimum order subtotal of ₹%.', v_coupon.code, v_coupon.min_order_amount;
    END IF;

    IF v_coupon.scope_shop_id IS NOT NULL AND v_coupon.scope_shop_id != p_shop_id THEN
      RAISE EXCEPTION 'Coupon "%" is not valid for stall "%".', v_coupon.code, v_shop.name;
    END IF;

    v_discount := v_coupon.discount_amount;
  END IF;

  v_grand_total := GREATEST(0.00, v_subtotal + v_delivery_fee - v_discount);

  -- 6. Generate IDs & Tokens
  v_order_id := 'ORD-' || REPLACE(gen_random_uuid()::TEXT, '-', '');
  v_token_bytes := gen_random_bytes(4);
  v_pickup_token := 'KSCOS-PASS-' || LPAD(
    ((
      get_byte(v_token_bytes, 0)::BIGINT * 16777216
      + get_byte(v_token_bytes, 1)::BIGINT * 65536
      + get_byte(v_token_bytes, 2)::BIGINT * 256
      + get_byte(v_token_bytes, 3)::BIGINT
    ) % 9000 + 1000)::TEXT,
    4,
    '0'
  );

  -- 7. Insert Order Record
  INSERT INTO public.orders (
    id, shop_id, shop_name, student_id, student_name,
    total_amount, delivery_fee, discount_amount,
    status, pickup_token, idempotency_key, idempotency_fingerprint
  ) VALUES (
    v_order_id, p_shop_id, v_shop.name, p_student_id, v_student.full_name,
    v_grand_total, v_delivery_fee, v_discount,
    'pending_acceptance', v_pickup_token, p_idempotency_key, v_request_fingerprint
  )
  RETURNING created_at, response_deadline_at
    INTO v_created_at, v_response_deadline_at;

  -- 8. Insert Order Items Records
  FOR v_item_elem IN SELECT * FROM jsonb_array_elements(p_items) LOOP
    v_menu_item_id := v_item_elem->>'menu_item_id';
    v_quantity := (v_item_elem->>'quantity')::INT;
    v_custom_option := v_item_elem->>'custom_option';
    IF v_quantity IS NULL OR v_quantity < 1 OR v_quantity > 99 THEN
      RAISE EXCEPTION 'Order quantity must be between 1 and 99.';
    END IF;

    SELECT * INTO v_item_record FROM public.menu_items WHERE id = v_menu_item_id;

    INSERT INTO public.order_items (
      order_id, menu_item_id, item_name, unit_price, quantity, custom_option
    ) VALUES (
      v_order_id, v_menu_item_id, v_item_record.name, v_item_record.price, v_quantity, v_custom_option
    );
  END LOOP;

  RETURN jsonb_build_object(
    'success', true,
    'order_id', v_order_id,
    'pickup_token', v_pickup_token,
    'grand_total', v_grand_total,
    'created_at', v_created_at,
    'response_deadline_at', v_response_deadline_at,
    'status_updated_at', v_created_at,
    'message', 'Order processed and verified server-side.'
  );
END;
$$;

-- SECURITY DEFINER is required for the atomic transaction, so constrain its
-- search path and expose execution only to authenticated users.
ALTER FUNCTION public.process_order_transaction(UUID, TEXT, JSONB, TEXT, TEXT)
  SET search_path = public, pg_temp;
REVOKE ALL ON FUNCTION public.process_order_transaction(UUID, TEXT, JSONB, TEXT, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.process_order_transaction(UUID, TEXT, JSONB, TEXT, TEXT)
  TO authenticated;
