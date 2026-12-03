-- Shop-scoped inventory ledger. Review against remote migration history before applying.
BEGIN;

CREATE TABLE IF NOT EXISTS public.shop_inventory (
  menu_item_id TEXT PRIMARY KEY REFERENCES public.menu_items(id) ON DELETE CASCADE,
  shop_id TEXT NOT NULL REFERENCES public.shops(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  low_stock_threshold INTEGER NOT NULL DEFAULT 5 CHECK (low_stock_threshold >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.inventory_movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  menu_item_id TEXT NOT NULL REFERENCES public.menu_items(id),
  shop_id TEXT NOT NULL REFERENCES public.shops(id),
  actor_id UUID REFERENCES public.profiles(id),
  quantity_delta INTEGER NOT NULL CHECK (quantity_delta <> 0),
  resulting_quantity INTEGER NOT NULL CHECK (resulting_quantity >= 0),
  reason TEXT NOT NULL CHECK (length(trim(reason)) BETWEEN 1 AND 300),
  idempotency_key TEXT NOT NULL CHECK (length(trim(idempotency_key)) BETWEEN 1 AND 128),
  request_fingerprint TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(actor_id, idempotency_key)
);

CREATE TABLE IF NOT EXISTS public.inventory_reservations (
  order_item_id UUID PRIMARY KEY REFERENCES public.order_items(id) ON DELETE CASCADE,
  menu_item_id TEXT NOT NULL REFERENCES public.menu_items(id),
  shop_id TEXT NOT NULL REFERENCES public.shops(id),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  released_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_shop_inventory_shop
  ON public.shop_inventory(shop_id, menu_item_id);
CREATE INDEX IF NOT EXISTS idx_inventory_movements_shop_created
  ON public.inventory_movements(shop_id, created_at DESC);

ALTER TABLE public.shop_inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_reservations ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.inventory_reservations FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.shop_inventory, public.inventory_movements TO authenticated;

DROP POLICY IF EXISTS "Assigned shop staff read inventory" ON public.shop_inventory;
CREATE POLICY "Assigned shop staff read inventory" ON public.shop_inventory
FOR SELECT TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.profiles p
  WHERE p.id = auth.uid()
    AND (p.role = 'admin'
      OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = shop_id))
));

DROP POLICY IF EXISTS "Assigned shop staff read inventory history" ON public.inventory_movements;
CREATE POLICY "Assigned shop staff read inventory history" ON public.inventory_movements
FOR SELECT TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.profiles p
  WHERE p.id = auth.uid()
    AND (p.role = 'admin'
      OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = shop_id))
));

-- When an item has a tracked inventory row, order-item insertion reserves stock
-- under a row lock. Any order transaction failure rolls the deduction back.
CREATE OR REPLACE FUNCTION public.reserve_shop_inventory_for_order_item()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_shop_id TEXT;
  v_item_shop_id TEXT;
  v_quantity INTEGER;
BEGIN
  SELECT shop_id INTO v_shop_id FROM public.orders WHERE id = NEW.order_id;
  SELECT shop_id INTO v_item_shop_id FROM public.menu_items WHERE id = NEW.menu_item_id;
  IF v_shop_id IS NULL OR v_item_shop_id IS NULL OR v_shop_id <> v_item_shop_id THEN
    RAISE EXCEPTION 'The order item does not belong to the order shop.';
  END IF;

  SELECT quantity INTO v_quantity
    FROM public.shop_inventory
    WHERE menu_item_id = NEW.menu_item_id AND shop_id = v_shop_id
    FOR UPDATE;
  IF FOUND THEN
    IF auth.uid() IS NULL THEN
      RAISE EXCEPTION 'An authenticated student order is required for stock reservation.';
    END IF;
    IF NEW.quantity < 1 OR v_quantity < NEW.quantity THEN
      RAISE EXCEPTION 'Not enough stock is available for this item.';
    END IF;
    UPDATE public.shop_inventory
      SET quantity = quantity - NEW.quantity, updated_at = NOW()
      WHERE menu_item_id = NEW.menu_item_id;
    INSERT INTO public.inventory_movements(
      menu_item_id, shop_id, actor_id, quantity_delta,
      resulting_quantity, reason, idempotency_key, request_fingerprint
    ) VALUES (
      NEW.menu_item_id, v_shop_id, auth.uid(), -NEW.quantity,
      v_quantity - NEW.quantity, 'Order stock reservation',
      'order-item:' || NEW.id::TEXT,
      encode(digest(jsonb_build_object(
        'order_id', NEW.order_id,
        'menu_item_id', NEW.menu_item_id,
        'quantity', NEW.quantity
      )::TEXT, 'sha256'), 'hex')
    );
    INSERT INTO public.inventory_reservations(
      order_item_id, menu_item_id, shop_id, quantity
    ) VALUES (NEW.id, NEW.menu_item_id, v_shop_id, NEW.quantity);
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS reserve_inventory_before_order_item ON public.order_items;
CREATE TRIGGER reserve_inventory_before_order_item
BEFORE INSERT ON public.order_items
FOR EACH ROW EXECUTE FUNCTION public.reserve_shop_inventory_for_order_item();

CREATE OR REPLACE FUNCTION public.release_shop_inventory_for_terminal_order()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_reservation public.inventory_reservations%ROWTYPE;
  v_quantity INTEGER;
BEGIN
  IF NEW.status NOT IN ('rejected', 'cancelled', 'expired', 'failed') THEN
    RETURN NEW;
  END IF;

  FOR v_reservation IN
    SELECT r.* FROM public.inventory_reservations r
    JOIN public.order_items oi ON oi.id = r.order_item_id
    WHERE oi.order_id = NEW.id AND r.released_at IS NULL
    FOR UPDATE OF r
  LOOP
    UPDATE public.shop_inventory
      SET quantity = quantity + v_reservation.quantity, updated_at = NOW()
      WHERE menu_item_id = v_reservation.menu_item_id
        AND shop_id = v_reservation.shop_id
      RETURNING quantity INTO v_quantity;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'The inventory reservation cannot be released.';
    END IF;

    UPDATE public.inventory_reservations
      SET released_at = NOW()
      WHERE order_item_id = v_reservation.order_item_id;
    INSERT INTO public.inventory_movements(
      menu_item_id, shop_id, actor_id, quantity_delta,
      resulting_quantity, reason, idempotency_key, request_fingerprint
    ) VALUES (
      v_reservation.menu_item_id, v_reservation.shop_id, auth.uid(),
      v_reservation.quantity, v_quantity,
      'Stock reservation released for terminal order',
      'release:' || v_reservation.order_item_id::TEXT,
      encode(digest(jsonb_build_object(
        'order_item_id', v_reservation.order_item_id,
        'released_quantity', v_reservation.quantity
      )::TEXT, 'sha256'), 'hex')
    );
  END LOOP;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS release_inventory_after_terminal_order ON public.orders;
CREATE TRIGGER release_inventory_after_terminal_order
AFTER UPDATE OF status ON public.orders
FOR EACH ROW WHEN (OLD.status IS DISTINCT FROM NEW.status)
EXECUTE FUNCTION public.release_shop_inventory_for_terminal_order();

CREATE OR REPLACE FUNCTION public.adjust_shop_inventory(
  p_shop_id TEXT,
  p_menu_item_id TEXT,
  p_quantity_delta INTEGER,
  p_reason TEXT,
  p_idempotency_key TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor UUID := auth.uid();
  v_role TEXT;
  v_item_shop TEXT;
  v_quantity INTEGER;
  v_fingerprint TEXT;
  v_existing public.inventory_movements%ROWTYPE;
  v_movement public.inventory_movements%ROWTYPE;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Sign in before changing inventory.';
  END IF;
  IF p_quantity_delta IS NULL OR p_quantity_delta = 0
     OR p_idempotency_key IS NULL
     OR length(trim(p_idempotency_key)) NOT BETWEEN 1 AND 128
     OR p_reason IS NULL OR length(trim(p_reason)) NOT BETWEEN 1 AND 300 THEN
    RAISE EXCEPTION 'The inventory adjustment is invalid.';
  END IF;

  SELECT role INTO v_role FROM public.profiles WHERE id = v_actor;
  IF v_role IS NULL OR NOT (
    v_role = 'admin'
    OR (v_role IN ('shop_owner', 'shop_employee')
        AND EXISTS (SELECT 1 FROM public.profiles
                    WHERE id = v_actor AND assigned_shop_id = p_shop_id))
  ) THEN
    RAISE EXCEPTION 'This account cannot change inventory for this shop.';
  END IF;

  SELECT shop_id INTO v_item_shop
    FROM public.menu_items WHERE id = p_menu_item_id;
  IF v_item_shop IS NULL OR v_item_shop <> p_shop_id THEN
    RAISE EXCEPTION 'The product does not belong to this shop.';
  END IF;

  v_fingerprint := encode(digest(jsonb_build_object(
    'shop_id', p_shop_id,
    'menu_item_id', p_menu_item_id,
    'quantity_delta', p_quantity_delta,
    'reason', trim(p_reason)
  )::TEXT, 'sha256'), 'hex');

  PERFORM pg_advisory_xact_lock(hashtextextended(v_actor::TEXT || ':' || p_idempotency_key, 0));
  SELECT * INTO v_existing FROM public.inventory_movements
    WHERE actor_id = v_actor AND idempotency_key = p_idempotency_key;
  IF FOUND THEN
    IF v_existing.request_fingerprint <> v_fingerprint THEN
      RAISE EXCEPTION 'This idempotency key was already used for another stock adjustment.';
    END IF;
    RETURN to_jsonb(v_existing);
  END IF;

  INSERT INTO public.shop_inventory(menu_item_id, shop_id, quantity)
    VALUES (p_menu_item_id, p_shop_id, 0)
    ON CONFLICT (menu_item_id) DO NOTHING;
  SELECT quantity INTO v_quantity FROM public.shop_inventory
    WHERE menu_item_id = p_menu_item_id AND shop_id = p_shop_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Inventory record does not belong to the requested shop.';
  END IF;
  IF v_quantity + p_quantity_delta < 0 THEN
    RAISE EXCEPTION 'The adjustment would make inventory negative.';
  END IF;

  UPDATE public.shop_inventory
    SET quantity = quantity + p_quantity_delta, updated_at = NOW()
    WHERE menu_item_id = p_menu_item_id
    RETURNING quantity INTO v_quantity;
  INSERT INTO public.inventory_movements(
    menu_item_id, shop_id, actor_id, quantity_delta,
    resulting_quantity, reason, idempotency_key, request_fingerprint
  ) VALUES (
    p_menu_item_id, p_shop_id, v_actor, p_quantity_delta,
    v_quantity, trim(p_reason), p_idempotency_key, v_fingerprint
  ) RETURNING * INTO v_movement;

  RETURN to_jsonb(v_movement);
END;
$$;

REVOKE ALL ON FUNCTION public.adjust_shop_inventory(TEXT, TEXT, INTEGER, TEXT, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.adjust_shop_inventory(TEXT, TEXT, INTEGER, TEXT, TEXT)
  TO authenticated;

COMMIT;
