-- Complete student notification coverage for existing delivery assignment
-- transitions. Reuses delivery_assignment_events and notifications.
-- Apply after 20261204_order_lifecycle_notifications.sql.
BEGIN;

CREATE OR REPLACE FUNCTION public.notify_student_of_delivery_assignment_event()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_student_id UUID;
  v_order_id TEXT;
  v_shop_name TEXT;
BEGIN
  IF NEW.action <> 'cancelled' THEN
    RETURN NEW;
  END IF;

  -- Match the copied assignment recipient to the order's current owner. A stale
  -- or corrupted assignment must never route an event to a different account.
  SELECT a.student_id, o.id, o.shop_name
    INTO v_student_id, v_order_id, v_shop_name
    FROM public.delivery_assignments a
    JOIN public.orders o
      ON o.id = a.order_id
     AND o.student_id = a.student_id
    WHERE a.id = NEW.assignment_id;
  IF NOT FOUND THEN
    RETURN NEW;
  END IF;

  INSERT INTO public.notifications (
    recipient_id,
    entity_type,
    entity_id,
    notification_type,
    title,
    message,
    dedupe_key
  ) VALUES (
    v_student_id,
    'order',
    v_order_id,
    'delivery_cancelled',
    'Delivery cancelled',
    'Delivery for your order from ' || v_shop_name || ' was cancelled. Contact the shop for help.',
    'delivery_cancelled:' || NEW.assignment_id::TEXT || ':' || NEW.event_number::TEXT
  )
  ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS delivery_assignment_student_notification
  ON public.delivery_assignment_events;
CREATE TRIGGER delivery_assignment_student_notification
AFTER INSERT ON public.delivery_assignment_events
FOR EACH ROW
EXECUTE FUNCTION public.notify_student_of_delivery_assignment_event();

REVOKE ALL ON FUNCTION public.notify_student_of_delivery_assignment_event()
  FROM PUBLIC, anon, authenticated;

-- An RPC retry after a successful reoffer must not rotate the live code or
-- create a second notification. A later real reoffer has a new event number.
CREATE OR REPLACE FUNCTION public.reassign_delivery_assignment(
  p_assignment_id UUID,
  p_shop_id TEXT
)
RETURNS public.delivery_assignments
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_assignment public.delivery_assignments%ROWTYPE;
  v_code TEXT;
  v_random BYTEA;
  v_reoffer_event_number BIGINT;
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = auth.uid()
      AND (
        p.role = 'admin'
        OR (p.role IN ('shop_owner', 'shop_employee')
            AND p.assigned_shop_id = p_shop_id)
      )
  ) THEN
    RAISE EXCEPTION 'Only assigned shop staff can reassign delivery.';
  END IF;

  SELECT * INTO v_assignment
    FROM public.delivery_assignments
    WHERE id = p_assignment_id AND shop_id = p_shop_id
    FOR UPDATE;
  IF NOT FOUND OR v_assignment.status IN ('pickedUp', 'delivered') THEN
    RAISE EXCEPTION 'This delivery can no longer be reassigned.';
  END IF;

  IF v_assignment.status = 'offered' AND v_assignment.partner_id IS NULL THEN
    RETURN v_assignment;
  END IF;

  v_random := gen_random_bytes(4);
  v_code := LPAD(
    (
      (
        get_byte(v_random, 0)::BIGINT * 65536
        + get_byte(v_random, 1)::BIGINT * 256
        + get_byte(v_random, 2)::BIGINT
      ) % 1000000
    )::TEXT,
    6,
    '0'
  );

  UPDATE public.delivery_assignments
    SET partner_id = NULL,
        status = 'offered',
        accepted_at = NULL,
        delivery_confirmation_hash = encode(digest(v_code, 'sha256'), 'hex'),
        delivery_confirmation_expires_at = NOW() + INTERVAL '24 hours',
        delivery_confirmation_attempts = 0,
        updated_at = NOW()
    WHERE id = p_assignment_id
    RETURNING * INTO v_assignment;

  INSERT INTO public.delivery_assignment_events(assignment_id, action, actor_id)
    VALUES (p_assignment_id, 'reoffered', auth.uid())
    RETURNING event_number INTO v_reoffer_event_number;

  INSERT INTO public.notifications (
    recipient_id,
    entity_type,
    entity_id,
    notification_type,
    title,
    message,
    dedupe_key
  ) VALUES (
    v_assignment.student_id,
    'order',
    v_assignment.order_id,
    'delivery_code',
    'Updated delivery verification code',
    'Share this code with your delivery partner at handoff: ' || v_code,
    'delivery_code:' || p_assignment_id::TEXT || ':reoffered:' || v_reoffer_event_number::TEXT
  )
  ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;

  RETURN v_assignment;
END;
$$;

REVOKE ALL ON FUNCTION public.reassign_delivery_assignment(UUID, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.reassign_delivery_assignment(UUID, TEXT)
  TO authenticated;

COMMIT;
