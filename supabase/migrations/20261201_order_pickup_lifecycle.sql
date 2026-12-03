-- Secure pickup token rotation, audited redemption and student cancellation.
-- Apply after the existing KSCOS migrations. Do not apply to the remote project
-- until its applied migration history and schema have been reviewed.
BEGIN;

ALTER TABLE public.orders
  ADD COLUMN IF NOT EXISTS pickup_expires_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS pickup_redeemed_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS pickup_redeemed_by UUID REFERENCES public.profiles(id),
  ADD COLUMN IF NOT EXISTS cancelled_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS cancelled_by UUID REFERENCES public.profiles(id),
  ADD COLUMN IF NOT EXISTS refund_status TEXT NOT NULL DEFAULT 'not_applicable',
  ADD COLUMN IF NOT EXISTS refund_amount NUMERIC(10,2) NOT NULL DEFAULT 0;

UPDATE public.orders
SET pickup_expires_at = created_at + INTERVAL '24 hours'
WHERE pickup_expires_at IS NULL;

ALTER TABLE public.orders
  ALTER COLUMN pickup_expires_at SET DEFAULT (NOW() + INTERVAL '24 hours'),
  ALTER COLUMN pickup_expires_at SET NOT NULL;

-- Legacy short codes do not meet the entropy/format requirement. Rotate tokens
-- for still-active pickup orders so every displayed pass uses the new format.
UPDATE public.orders
SET pickup_token = encode(gen_random_bytes(32), 'hex')
WHERE status IN ('pending_acceptance', 'accepted', 'preparing', 'ready_for_pickup', 'out_for_delivery');

ALTER TABLE public.orders
  DROP CONSTRAINT IF EXISTS orders_refund_status_check;
ALTER TABLE public.orders
  ADD CONSTRAINT orders_refund_status_check
  CHECK (refund_status IN ('not_applicable', 'pending', 'processed', 'failed'));
ALTER TABLE public.orders
  ADD CONSTRAINT orders_refund_amount_check CHECK (refund_amount >= 0);

CREATE TABLE IF NOT EXISTS public.order_status_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id TEXT NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  from_status TEXT NOT NULL,
  to_status TEXT NOT NULL,
  actor_id UUID REFERENCES public.profiles(id),
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_order_status_events_order_created
  ON public.order_status_events(order_id, created_at);

ALTER TABLE public.order_status_events ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.order_status_events TO authenticated;
DROP POLICY IF EXISTS "Authorized users read order status history"
  ON public.order_status_events;
CREATE POLICY "Authorized users read order status history"
  ON public.order_status_events FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM public.orders o
    WHERE o.id = order_status_events.order_id
      AND (
        o.student_id = auth.uid()
        OR o.delivery_partner_id = auth.uid()
        OR EXISTS (
          SELECT 1 FROM public.profiles p
          WHERE p.id = auth.uid()
            AND (
              p.role = 'admin'
              OR (p.role IN ('shop_owner', 'shop_employee')
                  AND p.assigned_shop_id = o.shop_id)
            )
        )
      )
  ));

CREATE OR REPLACE FUNCTION public.record_order_status_event()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    INSERT INTO public.order_status_events(
      order_id, from_status, to_status, actor_id
    ) VALUES (
      NEW.id, OLD.status, NEW.status, auth.uid()
    );
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS orders_record_status_event ON public.orders;
CREATE TRIGGER orders_record_status_event
AFTER UPDATE OF status ON public.orders
FOR EACH ROW EXECUTE FUNCTION public.record_order_status_event();

-- Call the existing atomic order transaction, then replace its legacy short
-- pickup code with 256 bits of cryptographic randomness in the same transaction.
CREATE OR REPLACE FUNCTION public.process_order_transaction_secure(
  p_student_id UUID,
  p_shop_id TEXT,
  p_items JSONB,
  p_coupon_code TEXT DEFAULT NULL,
  p_idempotency_key TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_result JSONB;
  v_order_id TEXT;
  v_token TEXT;
  v_expiry TIMESTAMPTZ;
BEGIN
  IF auth.uid() IS NULL OR auth.uid() <> p_student_id THEN
    RAISE EXCEPTION 'Authenticated student does not match the order owner.';
  END IF;

  v_result := public.process_order_transaction(
    p_student_id, p_shop_id, p_items, p_coupon_code, p_idempotency_key
  );
  IF v_result->>'success' IS DISTINCT FROM 'true' THEN
    RETURN v_result;
  END IF;

  v_order_id := v_result->>'order_id';
  IF v_result->>'message' IS DISTINCT FROM
      'Order already processed (idempotency key match).' THEN
    v_token := encode(gen_random_bytes(32), 'hex');
    UPDATE public.orders
      SET pickup_token = v_token,
          pickup_expires_at = NOW() + INTERVAL '24 hours'
      WHERE id = v_order_id AND student_id = auth.uid()
      RETURNING pickup_expires_at INTO v_expiry;
    IF NOT FOUND THEN RAISE EXCEPTION 'Created order could not be secured.'; END IF;
  ELSE
    SELECT pickup_token, pickup_expires_at
      INTO v_token, v_expiry
      FROM public.orders
      WHERE id = v_order_id AND student_id = auth.uid();
    IF NOT FOUND THEN RAISE EXCEPTION 'Previously created order was not found.'; END IF;
  END IF;

  v_result := jsonb_set(v_result, '{pickup_token}', to_jsonb(v_token), true);
  v_result := jsonb_set(v_result, '{pickup_expires_at}', to_jsonb(v_expiry), true);
  RETURN v_result;
END;
$$;

-- Prevent clients from bypassing token rotation by calling the legacy RPC.
REVOKE ALL ON FUNCTION public.process_order_transaction(UUID, TEXT, JSONB, TEXT, TEXT)
  FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.process_order_transaction_secure(UUID, TEXT, JSONB, TEXT, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.process_order_transaction_secure(UUID, TEXT, JSONB, TEXT, TEXT)
  TO authenticated;

CREATE TABLE IF NOT EXISTS public.pickup_redemption_audit (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id TEXT REFERENCES public.orders(id) ON DELETE SET NULL,
  shop_id TEXT NOT NULL,
  actor_id UUID REFERENCES public.profiles(id),
  token_digest TEXT NOT NULL,
  outcome TEXT NOT NULL CHECK (
    outcome IN ('invalid', 'expired', 'already_redeemed', 'wrong_status', 'redeemed')
  ),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_pickup_audit_order_created
  ON public.pickup_redemption_audit(order_id, created_at DESC);
ALTER TABLE public.pickup_redemption_audit ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.redeem_pickup_token(
  p_shop_id TEXT,
  p_pickup_token TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_order public.orders%ROWTYPE;
  v_digest TEXT;
  v_outcome TEXT;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in to verify pickup.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('shop_owner', 'shop_employee', 'admin') THEN
    RAISE EXCEPTION 'Only authorized shop staff can verify pickup.';
  END IF;
  IF v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM p_shop_id THEN
    RAISE EXCEPTION 'This scanner is not assigned to the selected shop.';
  END IF;

  v_digest := encode(digest(COALESCE(p_pickup_token, ''), 'sha256'), 'hex');
  IF p_pickup_token IS NULL OR p_pickup_token !~ '^[0-9a-f]{64}$' THEN
    INSERT INTO public.pickup_redemption_audit(shop_id, actor_id, token_digest, outcome)
    VALUES (p_shop_id, auth.uid(), v_digest, 'invalid');
    RETURN jsonb_build_object('success', false, 'status', 'invalid');
  END IF;

  SELECT * INTO v_order
    FROM public.orders
    WHERE shop_id = p_shop_id AND pickup_token = p_pickup_token
    FOR UPDATE;
  IF NOT FOUND THEN
    INSERT INTO public.pickup_redemption_audit(shop_id, actor_id, token_digest, outcome)
    VALUES (p_shop_id, auth.uid(), v_digest, 'invalid');
    RETURN jsonb_build_object('success', false, 'status', 'invalid');
  END IF;

  IF v_order.pickup_redeemed_at IS NOT NULL THEN
    v_outcome := 'already_redeemed';
  ELSIF v_order.pickup_expires_at <= NOW() THEN
    v_outcome := 'expired';
  ELSIF v_order.status <> 'ready_for_pickup' THEN
    v_outcome := 'wrong_status';
  ELSE
    v_outcome := 'redeemed';
    UPDATE public.orders
      SET pickup_redeemed_at = NOW(),
          pickup_redeemed_by = auth.uid(),
          status = 'completed',
          status_updated_at = NOW(),
          updated_at = NOW()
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

  INSERT INTO public.pickup_redemption_audit(
    order_id, shop_id, actor_id, token_digest, outcome
  ) VALUES (v_order.id, p_shop_id, auth.uid(), v_digest, v_outcome);

  RETURN jsonb_build_object(
    'success', v_outcome = 'redeemed',
    'status', v_outcome,
    'order_id', v_order.id
  );
END;
$$;

REVOKE ALL ON FUNCTION public.redeem_pickup_token(TEXT, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.redeem_pickup_token(TEXT, TEXT)
  TO authenticated;

CREATE OR REPLACE FUNCTION public.cancel_student_order(p_order_id TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_order public.orders%ROWTYPE;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in to cancel an order.'; END IF;
  SELECT * INTO v_order
    FROM public.orders
    WHERE id = p_order_id AND student_id = auth.uid()
    FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Order not found for this student.'; END IF;
  IF v_order.status <> 'pending_acceptance' THEN
    RETURN jsonb_build_object('success', false, 'status', v_order.status);
  END IF;

  UPDATE public.orders
    SET status = 'cancelled',
        cancelled_at = NOW(),
        cancelled_by = auth.uid(),
        status_updated_at = NOW(),
        updated_at = NOW()
    WHERE id = p_order_id;
  INSERT INTO public.notifications(
    recipient_id, entity_type, entity_id, notification_type,
    title, message, dedupe_key
  ) SELECT p.id, 'order', v_order.id, 'order_cancelled',
           'Order request cancelled',
           'The student cancelled the request before shop acceptance.',
           'order_cancelled:' || v_order.id
    FROM public.profiles p
    WHERE p.assigned_shop_id = v_order.shop_id
      AND p.role IN ('shop_owner', 'shop_employee')
  ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;

  RETURN jsonb_build_object('success', true, 'status', 'cancelled');
END;
$$;

REVOKE ALL ON FUNCTION public.cancel_student_order(TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cancel_student_order(TEXT) TO authenticated;

COMMIT;
