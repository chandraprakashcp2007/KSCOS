-- Add student notifications for lifecycle transitions not yet covered by the
-- existing order RPCs. Existing notification rows, RLS, and status history are
-- reused; this migration does not create a second event or notification store.
-- Apply after 20261203_xerox_jobs.sql after reviewing remote migration history.
BEGIN;

CREATE OR REPLACE FUNCTION public.notify_student_of_order_lifecycle_transition()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_notification_type TEXT;
  v_title TEXT;
  v_message TEXT;
BEGIN
  -- A student recipient must remain the original order owner. Do not emit an
  -- event if a privileged data repair changes ownership in the same update.
  IF OLD.student_id IS DISTINCT FROM NEW.student_id
     OR OLD.status IS NOT DISTINCT FROM NEW.status THEN
    RETURN NEW;
  END IF;

  IF OLD.status = 'ready_for_pickup'
     AND NEW.status = 'out_for_delivery'
     AND NEW.is_delivery THEN
    v_notification_type := 'delivery_started';
    v_title := 'Delivery started';
    v_message := 'Your order from ' || NEW.shop_name || ' is on the way.';
  ELSIF OLD.status = 'pending_acceptance'
     AND NEW.status = 'cancelled' THEN
    v_notification_type := 'order_cancelled';
    v_title := 'Order request cancelled';
    v_message := 'Your order request to ' || NEW.shop_name || ' was cancelled.';
  ELSE
    -- Accepted, rejected, expired, preparing, ready, and completed transitions
    -- already insert student notifications in their authoritative RPCs.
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
    NEW.student_id,
    'order',
    NEW.id,
    v_notification_type,
    v_title,
    v_message,
    v_notification_type || ':' || NEW.id
  )
  ON CONFLICT (recipient_id, dedupe_key) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS orders_notify_student_lifecycle_transition
  ON public.orders;
CREATE TRIGGER orders_notify_student_lifecycle_transition
AFTER UPDATE OF status ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.notify_student_of_order_lifecycle_transition();

REVOKE ALL ON FUNCTION public.notify_student_of_order_lifecycle_transition()
  FROM PUBLIC, anon, authenticated;

COMMIT;
