-- Delivery assignment lifecycle. Review against live migration history before applying.
-- Partner availability/approval stays in profiles; order assignment is atomic.
BEGIN;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS delivery_is_approved BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS delivery_is_available BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS public.delivery_assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id TEXT NOT NULL UNIQUE REFERENCES public.orders(id) ON DELETE CASCADE,
  shop_id TEXT NOT NULL REFERENCES public.shops(id),
  student_id UUID NOT NULL REFERENCES public.profiles(id),
  partner_id UUID REFERENCES public.profiles(id),
  status TEXT NOT NULL DEFAULT 'offered'
    CHECK (status IN ('offered', 'accepted', 'pickedUp', 'delivered', 'cancelled')),
  delivery_confirmation_hash TEXT,
  delivery_confirmation_expires_at TIMESTAMPTZ,
  delivery_confirmation_attempts INT NOT NULL DEFAULT 0 CHECK (delivery_confirmation_attempts BETWEEN 0 AND 5),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  accepted_at TIMESTAMPTZ,
  picked_up_at TIMESTAMPTZ,
  delivered_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_delivery_assignments_partner_status
  ON public.delivery_assignments(partner_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_delivery_assignments_shop_status
  ON public.delivery_assignments(shop_id, status, created_at DESC);

CREATE TABLE IF NOT EXISTS public.delivery_assignment_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  assignment_id UUID NOT NULL REFERENCES public.delivery_assignments(id) ON DELETE CASCADE,
  event_number BIGINT GENERATED ALWAYS AS IDENTITY UNIQUE,
  action TEXT NOT NULL,
  actor_id UUID REFERENCES public.profiles(id),
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_delivery_assignment_events_history
  ON public.delivery_assignment_events(assignment_id, created_at);

ALTER TABLE public.delivery_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.delivery_assignment_events ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.delivery_assignments, public.delivery_assignment_events TO authenticated;

DROP POLICY IF EXISTS "Delivery assignments scoped reads" ON public.delivery_assignments;
CREATE POLICY "Delivery assignments scoped reads" ON public.delivery_assignments
  FOR SELECT TO authenticated
  USING (
    student_id = auth.uid()
    OR partner_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id = auth.uid()
        AND (
          p.role = 'admin'
          OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = shop_id)
          OR (p.role = 'delivery_partner' AND p.delivery_is_approved
              AND p.delivery_is_available AND status = 'offered' AND partner_id IS NULL)
        )
    )
  );

DROP POLICY IF EXISTS "Delivery assignment history scoped reads"
  ON public.delivery_assignment_events;
CREATE POLICY "Delivery assignment history scoped reads"
  ON public.delivery_assignment_events
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM public.delivery_assignments a
    WHERE a.id = assignment_id
  ));

CREATE OR REPLACE FUNCTION public.record_delivery_assignment_event()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO public.delivery_assignment_events(assignment_id, action, actor_id)
    VALUES (NEW.id, 'offered', auth.uid());
  ELSIF OLD.status IS DISTINCT FROM NEW.status
      OR OLD.partner_id IS DISTINCT FROM NEW.partner_id THEN
    INSERT INTO public.delivery_assignment_events(assignment_id, action, actor_id)
    VALUES (NEW.id, NEW.status, auth.uid());
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS delivery_assignment_event_trigger ON public.delivery_assignments;
CREATE TRIGGER delivery_assignment_event_trigger
AFTER INSERT OR UPDATE OF status, partner_id ON public.delivery_assignments
FOR EACH ROW EXECUTE FUNCTION public.record_delivery_assignment_event();

-- Remove the old broad rule that exposed every ready-for-pickup order to any
-- delivery partner. Partners can read order details only after assignment.
DROP POLICY IF EXISTS "Students read own orders" ON public.orders;
DROP POLICY IF EXISTS "Users read authorized orders" ON public.orders;
CREATE POLICY "Users read authorized orders" ON public.orders
  FOR SELECT TO authenticated
  USING (
    student_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id = auth.uid()
        AND (
          p.role = 'admin'
          OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = shop_id)
          OR (p.role = 'delivery_partner' AND delivery_partner_id = auth.uid())
        )
    )
  );

CREATE OR REPLACE FUNCTION public.set_delivery_partner_availability(p_is_available BOOLEAN)
RETURNS JSONB
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_profile public.profiles%ROWTYPE;
BEGIN
  SELECT * INTO v_profile FROM public.profiles WHERE id = auth.uid() FOR UPDATE;
  IF NOT FOUND OR v_profile.role <> 'delivery_partner' THEN
    RAISE EXCEPTION 'An authenticated delivery partner account is required.';
  END IF;
  IF p_is_available AND NOT v_profile.delivery_is_approved THEN
    RAISE EXCEPTION 'Delivery partner approval is required before going online.';
  END IF;
  UPDATE public.profiles
    SET delivery_is_available = p_is_available, updated_at = NOW()
    WHERE id = auth.uid()
    RETURNING * INTO v_profile;
  RETURN jsonb_build_object(
    'id', v_profile.id,
    'display_name', v_profile.full_name,
    'is_approved', v_profile.delivery_is_approved,
    'is_available', v_profile.delivery_is_available,
    'eligible_shop_ids', '[]'::jsonb
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_set_delivery_partner_approval(
  p_partner_id UUID,
  p_approved BOOLEAN
)
RETURNS BOOLEAN
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'admin') THEN
    RAISE EXCEPTION 'Administrator permission is required.';
  END IF;
  UPDATE public.profiles
    SET delivery_is_approved = p_approved,
        delivery_is_available = CASE WHEN p_approved THEN delivery_is_available ELSE FALSE END,
        updated_at = NOW()
    WHERE id = p_partner_id AND role = 'delivery_partner';
  RETURN FOUND;
END;
$$;

CREATE OR REPLACE FUNCTION public.create_delivery_offer(p_order_id TEXT)
RETURNS public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_order public.orders%ROWTYPE;
  v_assignment public.delivery_assignments%ROWTYPE;
  v_code TEXT;
  v_random BYTEA;
BEGIN
  SELECT * INTO v_order FROM public.orders WHERE id = p_order_id FOR UPDATE;
  IF NOT FOUND OR NOT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = auth.uid()
      AND p.role IN ('shop_owner', 'shop_employee')
      AND p.assigned_shop_id = v_order.shop_id
  ) THEN
    RAISE EXCEPTION 'Order is not assigned to this shop.';
  END IF;
  IF NOT v_order.is_delivery OR v_order.status <> 'ready_for_pickup' THEN
    RAISE EXCEPTION 'Only ready delivery orders can be offered.';
  END IF;

  v_random := gen_random_bytes(4);
  v_code := LPAD(((get_byte(v_random, 0)::BIGINT * 65536
      + get_byte(v_random, 1)::BIGINT * 256
      + get_byte(v_random, 2)::BIGINT) % 1000000)::TEXT, 6, '0');

  INSERT INTO public.delivery_assignments(
    order_id, shop_id, student_id, status, delivery_confirmation_hash,
    delivery_confirmation_expires_at, delivery_confirmation_attempts
  ) VALUES (
    v_order.id, v_order.shop_id, v_order.student_id, 'offered',
    encode(digest(v_code, 'sha256'), 'hex'), NOW() + INTERVAL '24 hours', 0
  )
  ON CONFLICT (order_id) DO UPDATE
    SET partner_id = NULL,
        status = 'offered',
        accepted_at = NULL,
        picked_up_at = NULL,
        delivered_at = NULL,
        delivery_confirmation_hash = encode(digest(v_code, 'sha256'), 'hex'),
        delivery_confirmation_expires_at = NOW() + INTERVAL '24 hours',
        delivery_confirmation_attempts = 0,
        updated_at = NOW()
    WHERE public.delivery_assignments.status = 'cancelled'
  RETURNING * INTO v_assignment;
  IF NOT FOUND THEN RAISE EXCEPTION 'This order already has an active delivery assignment.'; END IF;

  INSERT INTO public.notifications(
    recipient_id, entity_type, entity_id, notification_type, title, message, dedupe_key
  ) VALUES (
    v_order.student_id, 'order', v_order.id, 'delivery_code',
    'Campus delivery verification code',
    'Share this code with your delivery partner at handoff: ' || v_code,
    'delivery_code:' || v_assignment.id::TEXT || ':' || v_assignment.updated_at::TEXT
  ) ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;

  RETURN v_assignment;
END;
$$;

CREATE OR REPLACE FUNCTION public.list_available_delivery_assignments()
RETURNS SETOF public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'delivery_partner'
      AND delivery_is_approved AND delivery_is_available
  ) THEN
    RAISE EXCEPTION 'An approved online delivery partner account is required.';
  END IF;
  RETURN QUERY
    SELECT a.* FROM public.delivery_assignments a
    WHERE a.status = 'offered' AND a.partner_id IS NULL
      AND NOT EXISTS (
        SELECT 1 FROM public.delivery_assignment_events e
        WHERE e.assignment_id = a.id AND e.actor_id = auth.uid() AND e.action = 'declined'
          AND e.event_number > COALESCE((
            SELECT MAX(reopen.event_number)
            FROM public.delivery_assignment_events reopen
            WHERE reopen.assignment_id = a.id
              AND reopen.action IN ('offered', 'reoffered')
          ), 0)
      )
    ORDER BY a.created_at;
END;
$$;

CREATE OR REPLACE FUNCTION public.list_my_delivery_assignments()
RETURNS SETOF public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'delivery_partner') THEN
    RAISE EXCEPTION 'Delivery partner access is required.';
  END IF;
  RETURN QUERY SELECT a.* FROM public.delivery_assignments a
    WHERE a.partner_id = auth.uid() ORDER BY a.updated_at DESC;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_student_delivery_assignment(
  p_student_id UUID,
  p_order_id TEXT
)
RETURNS SETOF public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF auth.uid() IS DISTINCT FROM p_student_id THEN
    RAISE EXCEPTION 'Students can only view their own delivery tracking.';
  END IF;
  RETURN QUERY SELECT a.* FROM public.delivery_assignments a
    WHERE a.student_id = auth.uid() AND a.order_id = p_order_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.list_shop_delivery_assignments(p_shop_id TEXT)
RETURNS SETOF public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.profiles p WHERE p.id = auth.uid()
      AND (p.role = 'admin' OR
        (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = p_shop_id))
  ) THEN
    RAISE EXCEPTION 'This account cannot view another shop’s delivery assignments.';
  END IF;
  RETURN QUERY SELECT a.* FROM public.delivery_assignments a
    WHERE a.shop_id = p_shop_id ORDER BY a.created_at DESC;
END;
$$;

CREATE OR REPLACE FUNCTION public.accept_delivery_assignment(p_assignment_id UUID)
RETURNS public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_assignment public.delivery_assignments%ROWTYPE;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid()
      AND role = 'delivery_partner' AND delivery_is_approved AND delivery_is_available) THEN
    RAISE EXCEPTION 'An approved online delivery partner account is required.';
  END IF;
  SELECT * INTO v_assignment FROM public.delivery_assignments
    WHERE id = p_assignment_id FOR UPDATE;
  IF NOT FOUND OR v_assignment.status <> 'offered' OR v_assignment.partner_id IS NOT NULL THEN
    RAISE EXCEPTION 'This delivery offer is no longer available.';
  END IF;
  UPDATE public.delivery_assignments
    SET partner_id = auth.uid(), status = 'accepted',
        accepted_at = NOW(), updated_at = NOW()
    WHERE id = p_assignment_id RETURNING * INTO v_assignment;
  RETURN v_assignment;
END;
$$;

CREATE OR REPLACE FUNCTION public.reject_delivery_assignment(
  p_assignment_id UUID,
  p_reason TEXT
)
RETURNS public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_assignment public.delivery_assignments%ROWTYPE;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'delivery_partner') THEN
    RAISE EXCEPTION 'Delivery partner access is required.';
  END IF;
  SELECT * INTO v_assignment FROM public.delivery_assignments
    WHERE id = p_assignment_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Delivery assignment not found.'; END IF;

  IF v_assignment.status = 'offered' AND v_assignment.partner_id IS NULL THEN
    INSERT INTO public.delivery_assignment_events(assignment_id, action, actor_id, reason)
    VALUES (p_assignment_id, 'declined', auth.uid(), NULLIF(LEFT(TRIM(p_reason), 200), ''));
  ELSIF v_assignment.partner_id = auth.uid() AND v_assignment.status = 'accepted' THEN
    UPDATE public.delivery_assignments
      SET partner_id = NULL, status = 'offered', accepted_at = NULL, updated_at = NOW()
      WHERE id = p_assignment_id RETURNING * INTO v_assignment;
    INSERT INTO public.delivery_assignment_events(assignment_id, action, actor_id, reason)
    VALUES (p_assignment_id, 'released', auth.uid(), NULLIF(LEFT(TRIM(p_reason), 200), ''));
  ELSE
    RAISE EXCEPTION 'Only an unclaimed offer or your accepted job can be declined.';
  END IF;
  RETURN v_assignment;
END;
$$;

CREATE OR REPLACE FUNCTION public.confirm_delivery_pickup(p_assignment_id UUID)
RETURNS public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_assignment public.delivery_assignments%ROWTYPE;
  v_order public.orders%ROWTYPE;
BEGIN
  SELECT * INTO v_assignment FROM public.delivery_assignments
    WHERE id = p_assignment_id FOR UPDATE;
  IF NOT FOUND OR v_assignment.partner_id IS DISTINCT FROM auth.uid()
      OR v_assignment.status <> 'accepted' THEN
    RAISE EXCEPTION 'Only the accepted delivery partner can confirm pickup.';
  END IF;
  SELECT * INTO v_order FROM public.orders WHERE id = v_assignment.order_id FOR UPDATE;
  IF NOT FOUND OR NOT v_order.is_delivery OR v_order.status <> 'ready_for_pickup' THEN
    RAISE EXCEPTION 'The order is not ready for delivery pickup.';
  END IF;
  UPDATE public.orders SET status = 'out_for_delivery',
      delivery_partner_id = auth.uid(), updated_at = NOW()
    WHERE id = v_order.id;
  UPDATE public.delivery_assignments SET status = 'pickedUp',
      picked_up_at = NOW(),
      delivery_confirmation_expires_at = NOW() + INTERVAL '30 minutes',
      delivery_confirmation_attempts = 0,
      updated_at = NOW()
    WHERE id = p_assignment_id RETURNING * INTO v_assignment;
  RETURN v_assignment;
END;
$$;

CREATE OR REPLACE FUNCTION public.confirm_delivery_completion(
  p_assignment_id UUID,
  p_confirmation_code TEXT
)
RETURNS public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_assignment public.delivery_assignments%ROWTYPE;
BEGIN
  SELECT * INTO v_assignment FROM public.delivery_assignments
    WHERE id = p_assignment_id FOR UPDATE;
  IF NOT FOUND OR v_assignment.partner_id IS DISTINCT FROM auth.uid()
      OR v_assignment.status <> 'pickedUp' THEN
    RAISE EXCEPTION 'Only the assigned partner can complete an active delivery.';
  END IF;
  IF v_assignment.delivery_confirmation_hash IS NULL
      OR v_assignment.delivery_confirmation_expires_at <= NOW()
      OR v_assignment.delivery_confirmation_attempts >= 5
      OR v_assignment.delivery_confirmation_hash IS DISTINCT FROM
          encode(digest(COALESCE(p_confirmation_code, ''), 'sha256'), 'hex') THEN
    UPDATE public.delivery_assignments
      SET delivery_confirmation_attempts = LEAST(delivery_confirmation_attempts + 1, 5),
          delivery_confirmation_hash = CASE
            WHEN delivery_confirmation_attempts + 1 >= 5 THEN NULL
            ELSE delivery_confirmation_hash
          END,
          updated_at = NOW()
      WHERE id = p_assignment_id;
    RETURN NULL;
  END IF;
  UPDATE public.delivery_assignments SET status = 'delivered',
      delivered_at = NOW(), delivery_confirmation_hash = NULL,
      delivery_confirmation_expires_at = NULL, updated_at = NOW()
    WHERE id = p_assignment_id RETURNING * INTO v_assignment;
  UPDATE public.orders SET status = 'completed', updated_at = NOW()
    WHERE id = v_assignment.order_id AND delivery_partner_id = auth.uid()
      AND status = 'out_for_delivery';
  IF NOT FOUND THEN RAISE EXCEPTION 'Assigned delivery order could not be completed.'; END IF;
  INSERT INTO public.notifications(
    recipient_id, entity_type, entity_id, notification_type, title, message, dedupe_key
  ) VALUES (
    v_assignment.student_id, 'order', v_assignment.order_id, 'delivery_completed',
    'Delivery completed', 'Your campus order was delivered.',
    'delivery_completed:' || v_assignment.id::TEXT
  ) ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;
  RETURN v_assignment;
END;
$$;

CREATE OR REPLACE FUNCTION public.reassign_delivery_assignment(
  p_assignment_id UUID,
  p_shop_id TEXT
)
RETURNS public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_assignment public.delivery_assignments%ROWTYPE;
  v_code TEXT;
  v_random BYTEA;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = auth.uid()
      AND (p.role = 'admin' OR
        (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = p_shop_id))) THEN
    RAISE EXCEPTION 'Only assigned shop staff can reassign delivery.';
  END IF;
  SELECT * INTO v_assignment FROM public.delivery_assignments
    WHERE id = p_assignment_id AND shop_id = p_shop_id FOR UPDATE;
  IF NOT FOUND OR v_assignment.status IN ('pickedUp', 'delivered') THEN
    RAISE EXCEPTION 'This delivery can no longer be reassigned.';
  END IF;
  v_random := gen_random_bytes(4);
  v_code := LPAD(((get_byte(v_random, 0)::BIGINT * 65536
      + get_byte(v_random, 1)::BIGINT * 256
      + get_byte(v_random, 2)::BIGINT) % 1000000)::TEXT, 6, '0');
  UPDATE public.delivery_assignments SET partner_id = NULL, status = 'offered',
      accepted_at = NULL, delivery_confirmation_hash = encode(digest(v_code, 'sha256'), 'hex'),
      delivery_confirmation_expires_at = NOW() + INTERVAL '24 hours',
      delivery_confirmation_attempts = 0,
      updated_at = NOW()
    WHERE id = p_assignment_id RETURNING * INTO v_assignment;
  INSERT INTO public.delivery_assignment_events(assignment_id, action, actor_id)
    VALUES (p_assignment_id, 'reoffered', auth.uid());
  INSERT INTO public.notifications(
    recipient_id, entity_type, entity_id, notification_type, title, message, dedupe_key
  ) VALUES (
    v_assignment.student_id, 'order', v_assignment.order_id, 'delivery_code',
    'Updated delivery verification code',
    'Share this code with your delivery partner at handoff: ' || v_code,
    'delivery_code:' || v_assignment.id::TEXT || ':' || v_assignment.updated_at::TEXT || ':' || NOW()::TEXT
  );
  RETURN v_assignment;
END;
$$;

CREATE OR REPLACE FUNCTION public.cancel_delivery_assignment(
  p_assignment_id UUID,
  p_shop_id TEXT
)
RETURNS public.delivery_assignments
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_assignment public.delivery_assignments%ROWTYPE;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = auth.uid()
      AND (p.role = 'admin' OR
        (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = p_shop_id))) THEN
    RAISE EXCEPTION 'Only assigned shop staff can cancel delivery.';
  END IF;
  SELECT * INTO v_assignment FROM public.delivery_assignments
    WHERE id = p_assignment_id AND shop_id = p_shop_id FOR UPDATE;
  IF NOT FOUND OR v_assignment.status IN ('pickedUp', 'delivered') THEN
    RAISE EXCEPTION 'Delivery cannot be cancelled after pickup.';
  END IF;
  UPDATE public.delivery_assignments SET status = 'cancelled',
      delivery_confirmation_hash = NULL, updated_at = NOW()
    WHERE id = p_assignment_id RETURNING * INTO v_assignment;
  UPDATE public.orders SET delivery_partner_id = NULL, updated_at = NOW()
    WHERE id = v_assignment.order_id;
  RETURN v_assignment;
END;
$$;

REVOKE ALL ON FUNCTION public.record_delivery_assignment_event() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.set_delivery_partner_availability(BOOLEAN) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.admin_set_delivery_partner_approval(UUID, BOOLEAN) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.create_delivery_offer(TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.list_available_delivery_assignments() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.list_my_delivery_assignments() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.get_student_delivery_assignment(UUID, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.list_shop_delivery_assignments(TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.accept_delivery_assignment(UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.reject_delivery_assignment(UUID, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.confirm_delivery_pickup(UUID) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.confirm_delivery_completion(UUID, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.reassign_delivery_assignment(UUID, TEXT) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.cancel_delivery_assignment(UUID, TEXT) FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.set_delivery_partner_availability(BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_delivery_partner_approval(UUID, BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_delivery_offer(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.list_available_delivery_assignments() TO authenticated;
GRANT EXECUTE ON FUNCTION public.list_my_delivery_assignments() TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_student_delivery_assignment(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.list_shop_delivery_assignments(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.accept_delivery_assignment(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reject_delivery_assignment(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.confirm_delivery_pickup(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.confirm_delivery_completion(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reassign_delivery_assignment(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cancel_delivery_assignment(UUID, TEXT) TO authenticated;

COMMIT;
