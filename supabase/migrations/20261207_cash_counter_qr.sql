-- Cash at pickup and authenticated counter sales with one-time QR redemption.
-- Local migration only: review schema history and test on a disposable Supabase DB.
BEGIN;

ALTER TABLE public.orders
  ADD COLUMN IF NOT EXISTS payment_method TEXT NOT NULL DEFAULT 'cash_at_pickup',
  ADD COLUMN IF NOT EXISTS payment_status TEXT NOT NULL DEFAULT 'pending',
  ADD COLUMN IF NOT EXISTS cash_confirmed_by UUID REFERENCES public.profiles(id),
  ADD COLUMN IF NOT EXISTS cash_confirmed_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS pickup_activated_at TIMESTAMPTZ;

ALTER TABLE public.orders
  ADD CONSTRAINT orders_payment_method_check
  CHECK (payment_method IN ('cash_at_pickup', 'cash_at_counter', 'online'));
ALTER TABLE public.orders
  ADD CONSTRAINT orders_payment_status_check
  CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded'));

-- Do not activate order QR passes on order placement. New token activation occurs
-- only in confirm_order_cash_payment after an assigned shop employee confirms cash.
UPDATE public.orders SET pickup_activated_at = NULL WHERE pickup_activated_at IS NOT NULL;

CREATE OR REPLACE FUNCTION public.redeem_pickup_token(
  p_shop_id TEXT,
  p_pickup_token TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_order public.orders%ROWTYPE;
  v_digest TEXT;
  v_outcome TEXT := 'invalid';
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in to verify pickup.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('shop_owner','shop_employee','admin')
    OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM p_shop_id) THEN
    RAISE EXCEPTION 'This account cannot verify pickup for the selected shop.';
  END IF;

  v_digest := encode(digest(COALESCE(p_pickup_token, ''), 'sha256'), 'hex');
  IF p_pickup_token IS NULL OR p_pickup_token !~ '^[0-9a-f]{64}$' THEN
    INSERT INTO public.pickup_redemption_audit(shop_id, actor_id, token_digest, outcome)
      VALUES (p_shop_id, auth.uid(), v_digest, 'invalid');
    RETURN jsonb_build_object('success', false, 'status', 'invalid');
  END IF;

  SELECT * INTO v_order FROM public.orders
    WHERE shop_id = p_shop_id AND pickup_token = p_pickup_token FOR UPDATE;
  IF NOT FOUND THEN
    INSERT INTO public.pickup_redemption_audit(shop_id, actor_id, token_digest, outcome)
      VALUES (p_shop_id, auth.uid(), v_digest, 'invalid');
    RETURN jsonb_build_object('success', false, 'status', 'invalid');
  END IF;

  IF v_order.pickup_redeemed_at IS NOT NULL THEN
    v_outcome := 'already_redeemed';
  ELSIF v_order.pickup_expires_at <= NOW() THEN
    v_outcome := 'expired';
  ELSIF v_order.status <> 'ready_for_pickup'
    OR v_order.payment_status <> 'paid'
    OR v_order.pickup_activated_at IS NULL THEN
    v_outcome := 'wrong_status';
  ELSE
    v_outcome := 'redeemed';
    UPDATE public.orders SET pickup_redeemed_at = NOW(),
      pickup_redeemed_by = auth.uid(), status = 'completed',
      status_updated_at = NOW(), updated_at = NOW()
    WHERE id = v_order.id;
    INSERT INTO public.notifications(
      recipient_id, entity_type, entity_id, notification_type,
      title, message, dedupe_key
    ) VALUES (
      v_order.student_id, 'order', v_order.id, 'order_completed',
      'Order collected',
      'Your pickup from ' || v_order.shop_name || ' was confirmed.',
      'order_completed:' || v_order.id
    ) ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;
  END IF;

  INSERT INTO public.pickup_redemption_audit(order_id, shop_id, actor_id, token_digest, outcome)
    VALUES (v_order.id, p_shop_id, auth.uid(), v_digest, v_outcome);
  RETURN jsonb_build_object('success', v_outcome = 'redeemed',
    'status', v_outcome, 'order_id', v_order.id);
END;
$$;

CREATE TABLE IF NOT EXISTS public.counter_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id TEXT NOT NULL REFERENCES public.shops(id),
  actor_id UUID NOT NULL REFERENCES public.profiles(id),
  amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
  payment_method TEXT NOT NULL DEFAULT 'cash'
    CHECK (payment_method = 'cash'),
  payment_status TEXT NOT NULL DEFAULT 'paid'
    CHECK (payment_status IN ('paid', 'refunded')),
  qr_token_digest TEXT NOT NULL UNIQUE,
  qr_expires_at TIMESTAMPTZ NOT NULL,
  qr_redeemed_at TIMESTAMPTZ,
  qr_redeemed_by UUID REFERENCES public.profiles(id),
  idempotency_key TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(actor_id, idempotency_key)
);
CREATE INDEX IF NOT EXISTS idx_counter_transactions_shop_created
  ON public.counter_transactions(shop_id, created_at DESC);

CREATE TABLE IF NOT EXISTS public.counter_qr_secrets (
  transaction_id UUID PRIMARY KEY REFERENCES public.counter_transactions(id) ON DELETE CASCADE,
  qr_token TEXT NOT NULL UNIQUE CHECK (qr_token ~ '^KSCOS-CASH-[0-9a-f]{64}$'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE public.counter_qr_secrets ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.counter_qr_secrets FROM PUBLIC, anon, authenticated;

CREATE TABLE IF NOT EXISTS public.counter_transaction_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id UUID NOT NULL REFERENCES public.counter_transactions(id) ON DELETE CASCADE,
  menu_item_id TEXT NOT NULL REFERENCES public.menu_items(id),
  item_name TEXT NOT NULL,
  unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
  quantity INTEGER NOT NULL CHECK (quantity BETWEEN 1 AND 99)
);

CREATE TABLE IF NOT EXISTS public.counter_qr_audit (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id UUID REFERENCES public.counter_transactions(id),
  shop_id TEXT NOT NULL REFERENCES public.shops(id),
  actor_id UUID REFERENCES public.profiles(id),
  token_digest TEXT NOT NULL,
  outcome TEXT NOT NULL CHECK (outcome IN ('invalid', 'expired', 'already_redeemed', 'wrong_shop', 'redeemed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_counter_qr_audit_shop_created
  ON public.counter_qr_audit(shop_id, created_at DESC);

ALTER TABLE public.counter_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counter_transaction_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.counter_qr_audit ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.counter_transactions, public.counter_transaction_items, public.counter_qr_audit
  FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.counter_transactions, public.counter_transaction_items, public.counter_qr_audit
  TO authenticated;

CREATE POLICY "Assigned staff read counter transactions" ON public.counter_transactions
  FOR SELECT TO authenticated USING (EXISTS (
    SELECT 1 FROM public.profiles p WHERE p.id = auth.uid()
      AND (p.role = 'admin' OR
        (p.role IN ('shop_owner','shop_employee') AND p.assigned_shop_id = shop_id))
  ));
CREATE POLICY "Assigned staff read counter transaction items" ON public.counter_transaction_items
  FOR SELECT TO authenticated USING (EXISTS (
    SELECT 1 FROM public.counter_transactions t
    JOIN public.profiles p ON p.id = auth.uid()
    WHERE t.id = transaction_id AND
      (p.role = 'admin' OR
       (p.role IN ('shop_owner','shop_employee') AND p.assigned_shop_id = t.shop_id))
  ));
CREATE POLICY "Assigned staff read counter QR audit" ON public.counter_qr_audit
  FOR SELECT TO authenticated USING (EXISTS (
    SELECT 1 FROM public.profiles p WHERE p.id = auth.uid()
      AND (p.role = 'admin' OR
        (p.role IN ('shop_owner','shop_employee') AND p.assigned_shop_id = shop_id))
  ));

CREATE OR REPLACE FUNCTION public.confirm_order_cash_payment(p_order_id TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_order public.orders%ROWTYPE;
  v_token TEXT;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in to confirm cash payment.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND THEN RAISE EXCEPTION 'An authorized profile is required.'; END IF;
  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Order not found.'; END IF;
  IF v_actor.role NOT IN ('admin','shop_owner','shop_employee')
    OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM v_order.shop_id) THEN
    RAISE EXCEPTION 'This account cannot confirm payment for this shop.';
  END IF;
  IF v_order.is_delivery OR v_order.status <> 'ready_for_pickup'
    OR v_order.payment_method <> 'cash_at_pickup' THEN
    RAISE EXCEPTION 'Cash can be confirmed only for a ready pickup order.';
  END IF;
  IF v_order.payment_status = 'paid' THEN
    RETURN jsonb_build_object('success', true, 'status', 'already_paid',
      'order_id', v_order.id, 'payment_status', v_order.payment_status);
  END IF;
  IF v_order.payment_status <> 'pending' THEN
    RAISE EXCEPTION 'This order is not awaiting cash payment.';
  END IF;

  v_token := encode(gen_random_bytes(32), 'hex');
  UPDATE public.orders SET
    payment_status = 'paid',
    cash_confirmed_by = auth.uid(),
    cash_confirmed_at = NOW(),
    pickup_token = v_token,
    pickup_expires_at = NOW() + INTERVAL '2 hours',
    pickup_activated_at = NOW(),
    updated_at = NOW()
  WHERE id = v_order.id;

  INSERT INTO public.audit_logs(user_id, event, metadata)
  VALUES (auth.uid(), 'cash_payment_confirmed',
    jsonb_build_object('order_id', v_order.id, 'shop_id', v_order.shop_id,
      'amount', v_order.total_amount, 'method', 'cash_at_pickup'));
  INSERT INTO public.notifications(
    recipient_id, entity_type, entity_id, notification_type,
    title, message, dedupe_key
  ) VALUES (
    v_order.student_id, 'order', v_order.id, 'payment_confirmed',
    'Cash payment confirmed',
    'Cash was confirmed by ' || v_order.shop_name || '. Your pickup pass is active.',
    'cash_payment_confirmed:' || v_order.id
  ) ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;
  RETURN jsonb_build_object('success', true, 'status', 'paid',
    'order_id', v_order.id, 'payment_status', 'paid',
    'pickup_expires_at', (NOW() + INTERVAL '2 hours'));
END;
$$;

CREATE OR REPLACE FUNCTION public.create_counter_cash_sale(
  p_shop_id TEXT,
  p_items JSONB,
  p_cash_received_confirmed BOOLEAN,
  p_idempotency_key TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_sale_id UUID;
  v_line JSONB;
  v_item public.menu_items%ROWTYPE;
  v_stock INTEGER;
  v_qty INTEGER;
  v_total NUMERIC(10,2) := 0;
  v_token TEXT;
  v_digest TEXT;
  v_fingerprint TEXT;
  v_existing public.counter_transactions%ROWTYPE;
  v_existing_token TEXT;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in to record a counter sale.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('admin','shop_owner','shop_employee')
    OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM p_shop_id) THEN
    RAISE EXCEPTION 'This account cannot sell for the selected shop.';
  END IF;
  IF p_cash_received_confirmed IS DISTINCT FROM TRUE THEN
    RAISE EXCEPTION 'Confirm that cash was physically received before recording the sale.';
  END IF;
  DELETE FROM public.counter_qr_secrets s
  USING public.counter_transactions t
  WHERE t.id = s.transaction_id AND t.qr_expires_at <= NOW();
  IF p_items IS NULL OR jsonb_typeof(p_items) <> 'array'
    OR jsonb_array_length(p_items) = 0 OR jsonb_array_length(p_items) > 100 THEN
    RAISE EXCEPTION 'Add between 1 and 100 sale lines.';
  END IF;
  IF p_idempotency_key IS NULL OR length(trim(p_idempotency_key)) NOT BETWEEN 1 AND 128 THEN
    RAISE EXCEPTION 'A valid idempotency key is required.';
  END IF;
  IF EXISTS (
    SELECT 1 FROM (
      SELECT value->>'menu_item_id' AS item_id
      FROM jsonb_array_elements(p_items)
      GROUP BY value->>'menu_item_id' HAVING COUNT(*) > 1
    ) duplicates
  ) THEN RAISE EXCEPTION 'Combine duplicate item lines before recording the sale.'; END IF;
  SELECT encode(digest(p_shop_id || ':' ||
      COALESCE(jsonb_agg(value ORDER BY value->>'menu_item_id')::TEXT, '[]'), 'sha256'), 'hex')
    INTO v_fingerprint
    FROM jsonb_array_elements(p_items);
  SELECT * INTO v_existing FROM public.counter_transactions
    WHERE actor_id = auth.uid() AND idempotency_key = p_idempotency_key;
  IF FOUND THEN
    IF v_existing.request_fingerprint <> v_fingerprint THEN
      RAISE EXCEPTION 'This idempotency key was used for a different sale.';
    END IF;
    SELECT qr_token INTO v_existing_token FROM public.counter_qr_secrets
      WHERE transaction_id = v_existing.id;
    IF v_existing_token IS NULL THEN
      RETURN jsonb_build_object('success', false, 'status', 'duplicate_request');
    END IF;
    RETURN jsonb_build_object('success', true, 'status', 'paid',
      'transaction_id', v_existing.id, 'amount', v_existing.amount,
      'payment_method', 'cash', 'qr_token', v_existing_token,
      'qr_expires_at', v_existing.qr_expires_at, 'replayed', true);
  END IF;

  v_sale_id := gen_random_uuid();
  v_token := 'KSCOS-CASH-' || encode(gen_random_bytes(32), 'hex');
  v_digest := encode(digest(v_token, 'sha256'), 'hex');

  -- Validate every line and decrement tracked inventory under row locks. Any
  -- exception rolls back the whole sale, including stock and audit writes.
  FOR v_line IN SELECT value FROM jsonb_array_elements(p_items)
      ORDER BY value->>'menu_item_id' LOOP
    IF jsonb_typeof(v_line) <> 'object'
      OR (v_line->>'quantity') !~ '^[1-9][0-9]{0,1}$' THEN
      RAISE EXCEPTION 'Invalid sale line or quantity.';
    END IF;
    v_qty := (v_line->>'quantity')::INTEGER;
    SELECT * INTO v_item FROM public.menu_items
      WHERE id = v_line->>'menu_item_id' AND shop_id = p_shop_id
      FOR UPDATE;
    IF NOT FOUND OR NOT v_item.is_available THEN
      RAISE EXCEPTION 'An item is unavailable or belongs to another shop.';
    END IF;
    SELECT quantity INTO v_stock FROM public.shop_inventory
      WHERE menu_item_id = v_item.id AND shop_id = p_shop_id FOR UPDATE;
    IF FOUND THEN
      IF v_stock < v_qty THEN RAISE EXCEPTION 'Insufficient stock for %.', v_item.name; END IF;
      UPDATE public.shop_inventory SET quantity = quantity - v_qty, updated_at = NOW()
        WHERE menu_item_id = v_item.id;
      INSERT INTO public.inventory_movements(menu_item_id, shop_id, actor_id,
        quantity_delta, resulting_quantity, reason, idempotency_key, request_fingerprint)
      VALUES (v_item.id, p_shop_id, auth.uid(), -v_qty, v_stock - v_qty,
        'Counter cash sale ' || v_sale_id::TEXT,
        'counter:' || encode(digest(p_idempotency_key || ':' || v_item.id, 'sha256'), 'hex'),
        encode(digest(p_idempotency_key || ':' || v_item.id, 'sha256'), 'hex'));
    END IF;
    v_total := v_total + v_item.price * v_qty;
  END LOOP;

  INSERT INTO public.counter_transactions(id, shop_id, actor_id, amount,
    qr_token_digest, qr_expires_at, idempotency_key, request_fingerprint)
  VALUES (v_sale_id, p_shop_id, auth.uid(), v_total, v_digest,
    NOW() + INTERVAL '2 hours', p_idempotency_key, v_fingerprint);
  INSERT INTO public.counter_qr_secrets(transaction_id, qr_token)
    VALUES (v_sale_id, v_token);
  FOR v_line IN SELECT value FROM jsonb_array_elements(p_items) LOOP
    SELECT * INTO v_item FROM public.menu_items
      WHERE id = v_line->>'menu_item_id' AND shop_id = p_shop_id;
    INSERT INTO public.counter_transaction_items(transaction_id, menu_item_id,
      item_name, unit_price, quantity)
    VALUES (v_sale_id, v_item.id, v_item.name, v_item.price,
      (v_line->>'quantity')::INTEGER);
  END LOOP;
  INSERT INTO public.audit_logs(user_id, event, metadata)
  VALUES (auth.uid(), 'counter_cash_sale_created',
    jsonb_build_object('transaction_id', v_sale_id, 'shop_id', p_shop_id,
      'amount', v_total, 'qr_digest', v_digest));

  RETURN jsonb_build_object('success', true, 'status', 'paid',
    'transaction_id', v_sale_id, 'amount', v_total, 'payment_method', 'cash',
    'qr_token', v_token, 'qr_expires_at', NOW() + INTERVAL '2 hours');
END;
$$;

CREATE OR REPLACE FUNCTION public.redeem_counter_sale_qr(p_shop_id TEXT, p_qr_token TEXT)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_sale public.counter_transactions%ROWTYPE;
  v_digest TEXT;
  v_outcome TEXT := 'invalid';
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in to redeem this receipt.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('admin','shop_owner','shop_employee')
    OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM p_shop_id) THEN
    RAISE EXCEPTION 'This account cannot redeem for the selected shop.';
  END IF;
  v_digest := encode(digest(COALESCE(p_qr_token, ''), 'sha256'), 'hex');
  IF p_qr_token ~ '^KSCOS-CASH-[0-9a-f]{64}$' THEN
    SELECT * INTO v_sale FROM public.counter_transactions
      WHERE qr_token_digest = v_digest FOR UPDATE;
    IF FOUND THEN
      IF v_sale.shop_id <> p_shop_id THEN
        v_outcome := 'wrong_shop';
      ELSIF v_sale.payment_status <> 'paid' OR v_sale.qr_redeemed_at IS NOT NULL THEN
        v_outcome := 'already_redeemed';
      ELSIF v_sale.qr_expires_at <= NOW() THEN
        v_outcome := 'expired';
        DELETE FROM public.counter_qr_secrets WHERE transaction_id = v_sale.id;
      ELSE
        v_outcome := 'redeemed';
        UPDATE public.counter_transactions SET qr_redeemed_at = NOW(),
          qr_redeemed_by = auth.uid() WHERE id = v_sale.id;
        DELETE FROM public.counter_qr_secrets WHERE transaction_id = v_sale.id;
      END IF;
    END IF;
  END IF;
  INSERT INTO public.counter_qr_audit(transaction_id, shop_id, actor_id, token_digest, outcome)
  VALUES (CASE WHEN v_sale.id IS NOT NULL THEN v_sale.id ELSE NULL END, p_shop_id, auth.uid(), v_digest, v_outcome);
  RETURN jsonb_build_object('success', v_outcome = 'redeemed',
    'status', v_outcome, 'transaction_id', CASE WHEN v_outcome = 'redeemed' THEN v_sale.id END);
END;
$$;

REVOKE ALL ON FUNCTION public.confirm_order_cash_payment(TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.create_counter_cash_sale(TEXT, JSONB, BOOLEAN, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.redeem_counter_sale_qr(TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.confirm_order_cash_payment(TEXT),
  public.create_counter_cash_sale(TEXT, JSONB, BOOLEAN, TEXT),
  public.redeem_counter_sale_qr(TEXT, TEXT) TO authenticated;

COMMIT;
