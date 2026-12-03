-- Read-only, shop-authorized transaction preview before the existing atomic redemption.
-- Apply only after reviewing the migration history on a disposable database.
BEGIN;

CREATE OR REPLACE FUNCTION public.preview_pickup_qr(
  p_shop_id TEXT,
  p_qr_token TEXT
) RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_counter public.counter_transactions%ROWTYPE;
  v_order public.orders%ROWTYPE;
  v_digest TEXT;
  v_status TEXT := 'invalid';
  v_items JSONB;
  v_shop_name TEXT;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in to preview pickup.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('shop_owner','shop_employee','admin')
    OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM p_shop_id) THEN
    RAISE EXCEPTION 'This account cannot preview pickup for the selected shop.';
  END IF;
  v_digest := encode(digest(COALESCE(p_qr_token, ''), 'sha256'), 'hex');

  IF p_qr_token ~ '^KSCOS-CASH-[0-9a-f]{64}$' THEN
    SELECT * INTO v_counter FROM public.counter_transactions
      WHERE qr_token_digest = v_digest;
    IF NOT FOUND THEN
      INSERT INTO public.counter_qr_audit(shop_id, actor_id, token_digest, outcome)
        VALUES (p_shop_id, auth.uid(), v_digest, 'invalid');
      RETURN jsonb_build_object('status', 'invalid');
    END IF;
    IF v_counter.shop_id <> p_shop_id THEN
      v_status := 'wrong_shop';
    ELSIF v_counter.qr_redeemed_at IS NOT NULL THEN
      v_status := 'already_redeemed';
    ELSIF v_counter.qr_expires_at <= NOW() THEN
      v_status := 'expired';
    ELSIF v_counter.payment_status <> 'paid' THEN
      v_status := 'wrong_status';
    ELSE
      v_status := 'valid';
    END IF;
    IF v_status <> 'valid' THEN
      INSERT INTO public.counter_qr_audit(transaction_id, shop_id, actor_id, token_digest, outcome)
        VALUES (v_counter.id, p_shop_id, auth.uid(), v_digest,
          CASE WHEN v_status = 'wrong_status' THEN 'invalid' ELSE v_status END);
      RETURN jsonb_build_object('status', v_status);
    END IF;
    SELECT name INTO v_shop_name FROM public.shops WHERE id = v_counter.shop_id;
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'item_name', item_name, 'quantity', quantity, 'unit_price', unit_price
      ) ORDER BY item_name), '[]'::jsonb)
      INTO v_items FROM public.counter_transaction_items
      WHERE transaction_id = v_counter.id;
    RETURN jsonb_build_object(
      'status', 'valid',
      'transaction_id', v_counter.id,
      'shop_id', v_counter.shop_id,
      'shop_name', v_shop_name,
      'payment_method', v_counter.payment_method,
      'payment_status', v_counter.payment_status,
      'amount', v_counter.amount,
      'expires_at', v_counter.qr_expires_at,
      'items', v_items
    );
  END IF;

  IF p_qr_token IS NULL OR p_qr_token !~ '^[0-9a-f]{64}$' THEN
    INSERT INTO public.pickup_redemption_audit(shop_id, actor_id, token_digest, outcome)
      VALUES (p_shop_id, auth.uid(), v_digest, 'invalid');
    RETURN jsonb_build_object('status', 'invalid');
  END IF;

  SELECT * INTO v_order FROM public.orders WHERE pickup_token = p_qr_token;
  IF NOT FOUND THEN
    INSERT INTO public.pickup_redemption_audit(shop_id, actor_id, token_digest, outcome)
      VALUES (p_shop_id, auth.uid(), v_digest, 'invalid');
    RETURN jsonb_build_object('status', 'invalid');
  END IF;
  IF v_order.shop_id <> p_shop_id THEN
    v_status := 'wrong_shop';
  ELSIF v_order.pickup_redeemed_at IS NOT NULL THEN
    v_status := 'already_redeemed';
  ELSIF v_order.pickup_expires_at <= NOW() THEN
    v_status := 'expired';
  ELSIF v_order.status <> 'ready_for_pickup' OR v_order.is_delivery
    OR v_order.payment_status <> 'paid'
    OR v_order.pickup_activated_at IS NULL THEN
    v_status := 'wrong_status';
  ELSE
    v_status := 'valid';
  END IF;
  IF v_status <> 'valid' THEN
    INSERT INTO public.pickup_redemption_audit(order_id, shop_id, actor_id, token_digest, outcome)
      VALUES (v_order.id, p_shop_id, auth.uid(), v_digest,
        CASE WHEN v_status = 'wrong_shop' THEN 'invalid' ELSE v_status END);
    RETURN jsonb_build_object('status', v_status);
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'item_name', item_name, 'quantity', quantity, 'unit_price', unit_price
    ) ORDER BY item_name), '[]'::jsonb)
    INTO v_items FROM public.order_items WHERE order_id = v_order.id;
  RETURN jsonb_build_object(
    'status', 'valid',
    'transaction_id', v_order.id,
    'shop_id', v_order.shop_id,
    'shop_name', v_order.shop_name,
    'payment_method', v_order.payment_method,
    'payment_status', v_order.payment_status,
    'amount', v_order.total_amount,
    'expires_at', v_order.pickup_expires_at,
    'items', v_items
  );
END;
$$;

REVOKE ALL ON FUNCTION public.preview_pickup_qr(TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.preview_pickup_qr(TEXT, TEXT) TO authenticated;

COMMIT;
