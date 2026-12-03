-- Shop-scoped order acceptance and in-app notification primitives.
-- Apply after 20261127_kscos_schema.sql. This migration does not alter payment state.
BEGIN;

ALTER TABLE public.orders
  DROP CONSTRAINT IF EXISTS orders_status_check;

ALTER TABLE public.orders
  ADD CONSTRAINT orders_status_check CHECK (
    status IN (
      'pending_acceptance', 'accepted', 'rejected', 'expired',
      'preparing', 'ready_for_pickup', 'out_for_delivery',
      'completed', 'cancelled', 'payment_pending', 'payment_verified', 'failed'
    )
  );

ALTER TABLE public.orders
  ADD COLUMN IF NOT EXISTS response_deadline_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS accepted_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS accepted_by UUID REFERENCES public.profiles(id),
  ADD COLUMN IF NOT EXISTS rejected_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS rejected_by UUID REFERENCES public.profiles(id),
  ADD COLUMN IF NOT EXISTS rejection_reason TEXT,
  ADD COLUMN IF NOT EXISTS status_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ADD COLUMN IF NOT EXISTS idempotency_fingerprint TEXT;

ALTER TABLE public.orders ALTER COLUMN status SET DEFAULT 'pending_acceptance';
ALTER TABLE public.orders ALTER COLUMN response_deadline_at
  SET DEFAULT (NOW() + INTERVAL '5 minutes');

CREATE INDEX IF NOT EXISTS idx_orders_pending_shop_deadline
  ON public.orders(shop_id, response_deadline_at)
  WHERE status = 'pending_acceptance';

CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  recipient_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  entity_type TEXT NOT NULL,
  entity_id TEXT,
  notification_type TEXT NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  read_at TIMESTAMPTZ,
  dedupe_key TEXT NOT NULL,
  UNIQUE (recipient_id, dedupe_key)
);

CREATE INDEX IF NOT EXISTS idx_notifications_recipient_unread
  ON public.notifications(recipient_id, created_at DESC)
  WHERE read_at IS NULL;

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.notifications TO authenticated;
GRANT UPDATE (read_at) ON public.notifications TO authenticated;
CREATE POLICY "Recipients read own notifications" ON public.notifications
  FOR SELECT TO authenticated USING (recipient_id = auth.uid());
CREATE POLICY "Recipients mark own notifications read" ON public.notifications
  FOR UPDATE TO authenticated USING (recipient_id = auth.uid())
  WITH CHECK (recipient_id = auth.uid());

-- Replace the legacy owner-only order policy. Delivery partners can read only
-- orders already assigned to their own profile.
DROP POLICY IF EXISTS "Students read own orders" ON public.orders;
CREATE POLICY "Users read authorized orders" ON public.orders
  FOR SELECT TO authenticated USING (
    student_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id = auth.uid()
        AND (
          p.role = 'admin'
          OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = orders.shop_id)
          OR (p.role = 'delivery_partner' AND orders.delivery_partner_id = auth.uid())
        )
    )
  );

-- A new order goes only to staff assigned to its exact shop.
CREATE OR REPLACE FUNCTION public.notify_shop_of_order_request()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp AS $$
BEGIN
  INSERT INTO public.notifications (
    recipient_id, entity_type, entity_id, notification_type,
    title, message, dedupe_key
  )
  SELECT p.id, 'order', NEW.id, 'order_request',
         'New order request',
         'Order #' || NEW.id || ' is waiting for your shop to respond.',
         'order_request:' || NEW.id
  FROM public.profiles p
  WHERE p.assigned_shop_id = NEW.shop_id
    AND p.role IN ('shop_owner', 'shop_employee')
  ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS orders_notify_shop_request ON public.orders;
CREATE TRIGGER orders_notify_shop_request
AFTER INSERT ON public.orders
FOR EACH ROW EXECUTE FUNCTION public.notify_shop_of_order_request();

CREATE OR REPLACE FUNCTION public.decide_order_request(
  p_order_id TEXT,
  p_decision TEXT,
  p_rejection_reason TEXT DEFAULT NULL
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp AS $$
DECLARE
  v_order public.orders%ROWTYPE;
  v_actor public.profiles%ROWTYPE;
  v_now TIMESTAMPTZ := NOW();
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Sign in to respond to an order.';
  END IF;
  IF p_decision NOT IN ('accepted', 'rejected') THEN
    RAISE EXCEPTION 'Decision must be accepted or rejected.';
  END IF;
  IF p_decision = 'rejected'
     AND NULLIF(BTRIM(p_rejection_reason), '') IS NULL THEN
    RAISE EXCEPTION 'A rejection reason is required.';
  END IF;

  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('shop_owner', 'shop_employee', 'admin') THEN
    RAISE EXCEPTION 'You are not authorized to respond to shop orders.';
  END IF;

  -- The row lock makes accept/reject a single-winner decision.
  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Order request not found.';
  END IF;
  IF v_actor.role <> 'admin'
     AND v_actor.assigned_shop_id IS DISTINCT FROM v_order.shop_id THEN
    RAISE EXCEPTION 'This order belongs to another shop.';
  END IF;
  IF v_order.status <> 'pending_acceptance' THEN
    RAISE EXCEPTION 'This request has already received a response or expired.';
  END IF;
  IF v_order.response_deadline_at IS NOT NULL
     AND v_order.response_deadline_at <= v_now THEN
    UPDATE public.orders SET status = 'expired', status_updated_at = v_now,
      updated_at = v_now WHERE id = p_order_id;
    INSERT INTO public.notifications (
      recipient_id, entity_type, entity_id, notification_type,
      title, message, dedupe_key
    ) VALUES (
      v_order.student_id, 'order', v_order.id, 'order_expired',
      'Shop confirmation timed out',
      v_order.shop_name || ' did not respond in time. Please contact the shop or choose another.',
      'order_expired:' || v_order.id
    ) ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;
    RETURN jsonb_build_object('success', false, 'status', 'expired');
  END IF;

  UPDATE public.orders SET
    status = p_decision,
    accepted_at = CASE WHEN p_decision = 'accepted' THEN v_now ELSE NULL END,
    accepted_by = CASE WHEN p_decision = 'accepted' THEN auth.uid() ELSE NULL END,
    rejected_at = CASE WHEN p_decision = 'rejected' THEN v_now ELSE NULL END,
    rejected_by = CASE WHEN p_decision = 'rejected' THEN auth.uid() ELSE NULL END,
    rejection_reason = CASE WHEN p_decision = 'rejected'
      THEN BTRIM(p_rejection_reason) ELSE NULL END,
    status_updated_at = v_now,
    updated_at = v_now
  WHERE id = p_order_id;

  INSERT INTO public.notifications (
    recipient_id, entity_type, entity_id, notification_type,
    title, message, dedupe_key
  ) VALUES (
    v_order.student_id, 'order', v_order.id,
    CASE WHEN p_decision = 'accepted' THEN 'order_accepted' ELSE 'order_rejected' END,
    CASE WHEN p_decision = 'accepted' THEN 'Order accepted' ELSE 'Order rejected' END,
    CASE WHEN p_decision = 'accepted'
      THEN 'Your order has been accepted by ' || v_order.shop_name || '.'
      ELSE 'Sorry! ' || v_order.shop_name ||
        ' couldn''t accept your order. Reason: ' || BTRIM(p_rejection_reason) ||
        '. You can visit the shop directly or choose another available shop.'
    END,
    'order_' || p_decision || ':' || v_order.id
  ) ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;

  RETURN jsonb_build_object('success', true, 'status', p_decision);
END;
$$;

CREATE OR REPLACE FUNCTION public.advance_order_status(
  p_order_id TEXT,
  p_new_status TEXT
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp AS $$
DECLARE
  v_order public.orders%ROWTYPE;
  v_actor public.profiles%ROWTYPE;
  v_title TEXT;
  v_message TEXT;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in is required.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Order not found.'; END IF;
  IF v_actor.role NOT IN ('admin', 'shop_owner', 'shop_employee')
     OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM v_order.shop_id) THEN
    RAISE EXCEPTION 'You are not authorized to update this order.';
  END IF;
  IF NOT (
    (v_order.status = 'accepted' AND p_new_status = 'preparing')
    OR (v_order.status = 'preparing' AND p_new_status = 'ready_for_pickup')
  ) THEN
    RAISE EXCEPTION 'Invalid order status transition from % to %.', v_order.status, p_new_status;
  END IF;

  UPDATE public.orders SET status = p_new_status,
    status_updated_at = NOW(), updated_at = NOW()
  WHERE id = p_order_id;

  v_title := CASE WHEN p_new_status = 'preparing'
    THEN 'Order preparation started' ELSE 'Order ready for pickup' END;
  v_message := CASE WHEN p_new_status = 'preparing'
    THEN v_order.shop_name || ' has started preparing your order.'
    ELSE 'Your order from ' || v_order.shop_name || ' is ready for pickup.' END;
  INSERT INTO public.notifications (
    recipient_id, entity_type, entity_id, notification_type,
    title, message, dedupe_key
  ) VALUES (
    v_order.student_id, 'order', v_order.id, p_new_status,
    v_title, v_message, 'order_' || p_new_status || ':' || v_order.id
  ) ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;

  RETURN jsonb_build_object('success', true, 'status', p_new_status);
END;
$$;

REVOKE ALL ON FUNCTION public.notify_shop_of_order_request() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.decide_order_request(TEXT, TEXT, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.advance_order_status(TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.decide_order_request(TEXT, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.advance_order_status(TEXT, TEXT) TO authenticated;

COMMIT;
