-- Database integration test. Use only a disposable local Supabase DB with Auth,
-- Storage, and extensions initialized; bare PostgreSQL lacks those dependencies.
-- Apply these migrations in filename order before running the test:
-- 20261127_kscos_schema.sql, 20261129_shop_order_acceptance.sql,
-- 20261130_inventory_operations.sql, 20261130_personal_accounts.sql,
-- 20261201_order_pickup_lifecycle.sql, 20261202_delivery_assignments.sql,
-- 20261203_xerox_jobs.sql, 20261204_order_lifecycle_notifications.sql,
-- 20261205_delivery_lifecycle_notifications.sql,
-- 20261206_kiot_verified_email_auth.sql.
-- From the project root, set KSCOS_TEST_DATABASE_URL to the disposable local DB
-- connection string, then run:
-- psql "$KSCOS_TEST_DATABASE_URL" -v ON_ERROR_STOP=1 -f supabase/tests/order_lifecycle_notifications.sql
-- The outer transaction rolls back fixtures and the temporary check constraint.
BEGIN;

DO $test$
DECLARE
  v_student UUID := 'a0000000-0000-4000-8000-000000000001';
  v_other_student UUID := 'a0000000-0000-4000-8000-000000000002';
  v_shop_actor UUID := 'a0000000-0000-4000-8000-000000000003';
  v_delivery_partner UUID := 'a0000000-0000-4000-8000-000000000004';
  v_delivery_order TEXT := 'test-notify-delivery-001';
  v_cancelled_order TEXT := 'test-notify-cancelled-001';
  v_failed_order TEXT := 'test-notify-failed-001';
  v_expired_order TEXT := 'test-notify-expired-001';
  v_rejected_order TEXT := 'test-notify-rejected-001';
  v_changed_owner_order TEXT := 'test-notify-owner-change-001';
  v_standard_order TEXT := 'test-notify-standard-flow-001';
  v_notification_failure_order TEXT := 'test-notify-insert-failure-001';
  v_assignment UUID;
  v_failure_assignment UUID;
  v_failure_state TEXT;
  v_reassigned_code TEXT;
  v_reassigned_code_after TEXT;
  v_reassigned_at TIMESTAMPTZ;
  v_reassigned_at_after TIMESTAMPTZ;
  v_reoffer_event_number BIGINT;
  v_cancel_event_number BIGINT;
  v_result JSONB;
  v_failed BOOLEAN;
  v_type TEXT;
  v_count INTEGER;
BEGIN
  INSERT INTO auth.users (
    id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at
  ) VALUES
    (v_student, 'authenticated', 'authenticated', 'lifecycle-student@kiot.ac.in',
     '', NOW(), '{}'::jsonb, '{"full_name":"Lifecycle Student"}'::jsonb, NOW(), NOW()),
    (v_other_student, 'authenticated', 'authenticated', 'lifecycle-other@kiot.ac.in',
     '', NOW(), '{}'::jsonb, '{"full_name":"Other Student"}'::jsonb, NOW(), NOW()),
    (v_shop_actor, 'authenticated', 'authenticated', 'lifecycle-owner@kiot.ac.in',
     '', NOW(), '{}'::jsonb, '{"full_name":"Lifecycle Owner"}'::jsonb, NOW(), NOW()),
    (v_delivery_partner, 'authenticated', 'authenticated', 'lifecycle-partner@kiot.ac.in',
     '', NOW(), '{}'::jsonb, '{"full_name":"Lifecycle Partner"}'::jsonb, NOW(), NOW());

  INSERT INTO public.shops (
    id, name, type, location, timing, banner_url
  ) VALUES (
    'test-notify-shop', 'Notification Test Shop', 'mainFoodCourt',
    'Test', 'Always closed', ''
  );

  UPDATE public.profiles
    SET role = 'shop_owner', assigned_shop_id = 'test-notify-shop'
    WHERE id = v_shop_actor;
  UPDATE public.profiles
    SET role = 'delivery_partner', delivery_is_approved = TRUE,
        delivery_is_available = TRUE
    WHERE id = v_delivery_partner;

  INSERT INTO public.orders (
    id, shop_id, shop_name, student_id, student_name,
    total_amount, pickup_token, status, is_delivery
  ) VALUES
    (v_delivery_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, 'test-notify-token-delivery',
     'ready_for_pickup', TRUE),
    (v_cancelled_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, 'test-notify-token-cancelled',
     'pending_acceptance', FALSE),
    (v_failed_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, 'test-notify-token-failed',
     'accepted', FALSE),
    (v_expired_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, 'test-notify-token-expired',
     'pending_acceptance', FALSE),
    (v_rejected_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, 'test-notify-token-rejected',
     'pending_acceptance', FALSE),
    (v_changed_owner_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, 'test-notify-token-owner-change',
     'ready_for_pickup', TRUE),
    (v_standard_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, REPEAT('b', 64),
     'pending_acceptance', FALSE),
    (v_notification_failure_order, 'test-notify-shop', 'Notification Test Shop',
     v_student, 'Lifecycle Student', 10, 'test-notify-token-failure',
     'ready_for_pickup', TRUE);
  UPDATE public.orders
    SET response_deadline_at = NOW() - INTERVAL '1 minute'
    WHERE id = v_expired_order;

  -- Exercise the real delivery pickup RPC. Its committed status transition is
  -- the notification source; a same-status retry must not create another row.
  INSERT INTO public.delivery_assignments (
    order_id, shop_id, student_id, partner_id, status,
    delivery_confirmation_hash, delivery_confirmation_expires_at
  ) VALUES (
    v_delivery_order, 'test-notify-shop', v_student, v_delivery_partner, 'accepted',
    encode(digest('123456', 'sha256'), 'hex'), NOW() + INTERVAL '24 hours'
  ) RETURNING id INTO v_assignment;
  INSERT INTO public.delivery_assignments (
    order_id, shop_id, student_id, partner_id, status
  ) VALUES (
    v_notification_failure_order, 'test-notify-shop', v_student,
    v_delivery_partner, 'accepted'
  ) RETURNING id INTO v_failure_assignment;

  PERFORM set_config('request.jwt.claim.sub', v_delivery_partner::TEXT, TRUE);
  PERFORM public.confirm_delivery_pickup(v_assignment);
  UPDATE public.orders SET status = 'out_for_delivery'
    WHERE id = v_delivery_order;

  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_student
      AND entity_type = 'order'
      AND entity_id = v_delivery_order
      AND notification_type = 'delivery_started';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Expected one idempotent delivery-start notification, got %.', v_count;
  END IF;

  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_other_student AND entity_id = v_delivery_order;
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'Delivery notification leaked to a different student.';
  END IF;

  -- Invalid delivery confirmation does not notify; valid confirmation does,
  -- and retrying after completion is rejected without adding another notice.
  PERFORM public.confirm_delivery_completion(v_assignment, '000000');
  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_student
      AND entity_id = v_delivery_order
      AND notification_type = 'delivery_completed';
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'An invalid delivery confirmation created a notification.';
  END IF;
  PERFORM public.confirm_delivery_completion(v_assignment, '123456');
  v_failed := FALSE;
  BEGIN
    PERFORM public.confirm_delivery_completion(v_assignment, '123456');
  EXCEPTION WHEN OTHERS THEN
    v_failed := TRUE;
  END;
  IF NOT v_failed THEN
    RAISE EXCEPTION 'A completed delivery retry was unexpectedly accepted.';
  END IF;
  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_student
      AND entity_type = 'order'
      AND entity_id = v_delivery_order
      AND notification_type = 'delivery_completed';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Expected one delivery completion notification, got %.', v_count;
  END IF;

  -- Delivered assignments cannot be cancelled and a failed attempt adds no row.
  PERFORM set_config('request.jwt.claim.sub', v_shop_actor::TEXT, TRUE);
  v_failed := FALSE;
  BEGIN
    PERFORM public.cancel_delivery_assignment(v_assignment, 'test-notify-shop');
  EXCEPTION WHEN OTHERS THEN
    v_failed := TRUE;
  END;
  IF NOT v_failed THEN
    RAISE EXCEPTION 'A delivered assignment was unexpectedly cancelled.';
  END IF;
  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_student
      AND entity_id = v_delivery_order
      AND notification_type = 'delivery_cancelled';
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'A rejected delivery cancellation created a notification.';
  END IF;

  PERFORM set_config('request.jwt.claim.sub', v_delivery_partner::TEXT, TRUE);

  -- A notification insert failure must roll back the status change and
  -- assignment update in the same transaction.
  EXECUTE 'ALTER TABLE public.notifications ADD CONSTRAINT test_reject_delivery_notice CHECK (notification_type <> ''delivery_started'' OR entity_id <> ''' || v_notification_failure_order || ''')';
  v_failed := FALSE;
  BEGIN
    PERFORM public.confirm_delivery_pickup(v_failure_assignment);
  EXCEPTION WHEN check_violation THEN
    v_failed := TRUE;
  END;
  EXECUTE 'ALTER TABLE public.notifications DROP CONSTRAINT test_reject_delivery_notice';
  IF NOT v_failed THEN
    RAISE EXCEPTION 'The simulated notification insert failure did not abort pickup.';
  END IF;

  SELECT o.status, a.status INTO v_failure_state, v_type
    FROM public.orders o
    JOIN public.delivery_assignments a ON a.order_id = o.id
    WHERE o.id = v_notification_failure_order;
  IF v_failure_state <> 'ready_for_pickup' OR v_type <> 'accepted' THEN
    RAISE EXCEPTION 'Notification failure did not roll back the lifecycle transition.';
  END IF;
  SELECT COUNT(*) INTO v_count FROM public.notifications
    WHERE entity_id = v_notification_failure_order
      AND notification_type = 'delivery_started';
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'A failed notification insert left a partial notification.';
  END IF;

  -- Reassignment delivers one fresh verification code. A retry while the offer
  -- is already open returns the same assignment without rotating the code.
  PERFORM set_config('request.jwt.claim.sub', v_shop_actor::TEXT, TRUE);
  PERFORM public.reassign_delivery_assignment(v_failure_assignment, 'test-notify-shop');
  SELECT delivery_confirmation_hash, updated_at
    INTO v_reassigned_code, v_reassigned_at
    FROM public.delivery_assignments WHERE id = v_failure_assignment;
  PERFORM public.reassign_delivery_assignment(v_failure_assignment, 'test-notify-shop');
  SELECT delivery_confirmation_hash, updated_at
    INTO v_reassigned_code_after, v_reassigned_at_after
    FROM public.delivery_assignments WHERE id = v_failure_assignment;
  IF v_reassigned_code IS DISTINCT FROM v_reassigned_code_after
     OR v_reassigned_at IS DISTINCT FROM v_reassigned_at_after THEN
    RAISE EXCEPTION 'A reassignment retry rotated the active delivery code.';
  END IF;
  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_student
      AND entity_type = 'order'
      AND entity_id = v_notification_failure_order
      AND notification_type = 'delivery_code';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Expected one idempotent reassignment notification, got %.', v_count;
  END IF;

  -- Cancellation emits one student event keyed by its append-only event number;
  -- repeated cancellation and a later reoffer can be distinguished safely.
  PERFORM public.cancel_delivery_assignment(v_failure_assignment, 'test-notify-shop');
  PERFORM public.cancel_delivery_assignment(v_failure_assignment, 'test-notify-shop');
  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_student
      AND entity_type = 'order'
      AND entity_id = v_notification_failure_order
      AND notification_type = 'delivery_cancelled';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Expected one delivery cancellation notification, got %.', v_count;
  END IF;
  SELECT MIN(event_number) INTO v_reoffer_event_number
    FROM public.delivery_assignment_events
    WHERE assignment_id = v_failure_assignment AND action = 'reoffered';
  SELECT MIN(event_number) INTO v_cancel_event_number
    FROM public.delivery_assignment_events
    WHERE assignment_id = v_failure_assignment AND action = 'cancelled';
  IF v_reoffer_event_number IS NULL OR v_cancel_event_number <= v_reoffer_event_number THEN
    RAISE EXCEPTION 'Delivery assignment history is not ordered by event number.';
  END IF;

  -- Existing RPCs persist accepted, preparing, ready and pickup-completed
  -- notifications in the same transaction as their validated transitions.
  PERFORM set_config('request.jwt.claim.sub', v_shop_actor::TEXT, TRUE);
  v_result := public.decide_order_request(v_standard_order, 'accepted', NULL);
  IF v_result->>'success' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'Order acceptance did not succeed.';
  END IF;
  PERFORM public.advance_order_status(v_standard_order, 'preparing');
  PERFORM public.advance_order_status(v_standard_order, 'ready_for_pickup');

  v_failed := FALSE;
  BEGIN
    PERFORM public.advance_order_status(v_standard_order, 'preparing');
  EXCEPTION WHEN OTHERS THEN
    v_failed := TRUE;
  END;
  IF NOT v_failed THEN
    RAISE EXCEPTION 'An invalid lifecycle transition was accepted.';
  END IF;

  v_result := public.redeem_pickup_token('test-notify-shop', REPEAT('b', 64));
  IF v_result->>'success' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'Authorized pickup completion did not succeed.';
  END IF;

  FOREACH v_type IN ARRAY ARRAY[
    'order_accepted', 'preparing', 'ready_for_pickup', 'order_completed'
  ] LOOP
    SELECT COUNT(*) INTO v_count
      FROM public.notifications
      WHERE recipient_id = v_student
        AND entity_type = 'order'
        AND entity_id = v_standard_order
        AND notification_type = v_type;
    IF v_count <> 1 THEN
      RAISE EXCEPTION 'Expected one % notification, got %.', v_type, v_count;
    END IF;
  END LOOP;

  -- Replaying the acceptance RPC fails after the state transition and preserves
  -- the already-created notification history.
  v_failed := FALSE;
  BEGIN
    PERFORM public.decide_order_request(v_standard_order, 'accepted', NULL);
  EXCEPTION WHEN OTHERS THEN
    v_failed := TRUE;
  END;
  IF NOT v_failed THEN
    RAISE EXCEPTION 'A repeated acceptance transition was not rejected.';
  END IF;

  -- Timeout expiry and explicit shop rejection are real transitions with one
  -- student notification each; failed retries do not append another row.
  v_result := public.decide_order_request(v_expired_order, 'accepted', NULL);
  IF v_result->>'success' IS DISTINCT FROM 'false'
     OR v_result->>'status' IS DISTINCT FROM 'expired' THEN
    RAISE EXCEPTION 'Expired order did not resolve to its expired state.';
  END IF;
  v_failed := FALSE;
  BEGIN
    PERFORM public.decide_order_request(v_expired_order, 'accepted', NULL);
  EXCEPTION WHEN OTHERS THEN
    v_failed := TRUE;
  END;
  IF NOT v_failed THEN
    RAISE EXCEPTION 'An expired order accepted a repeated decision.';
  END IF;
  v_result := public.decide_order_request(v_rejected_order, 'rejected', 'Item unavailable');
  IF v_result->>'success' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'A valid shop rejection did not succeed.';
  END IF;
  FOREACH v_type IN ARRAY ARRAY['order_expired', 'order_rejected'] LOOP
    SELECT COUNT(*) INTO v_count
      FROM public.notifications
      WHERE recipient_id = v_student
        AND entity_type = 'order'
        AND entity_id = CASE WHEN v_type = 'order_expired'
                             THEN v_expired_order ELSE v_rejected_order END
        AND notification_type = v_type;
    IF v_count <> 1 THEN
      RAISE EXCEPTION 'Expected one % notification, got %.', v_type, v_count;
    END IF;
  END LOOP;

  -- The authenticated student can cancel only their own pending order. The new
  -- trigger writes the student's history row in the same transaction.
  PERFORM set_config('request.jwt.claim.sub', v_student::TEXT, TRUE);
  v_result := public.cancel_student_order(v_cancelled_order);
  IF v_result->>'success' IS DISTINCT FROM 'true' THEN
    RAISE EXCEPTION 'Student cancellation did not succeed.';
  END IF;
  v_result := public.cancel_student_order(v_cancelled_order);
  IF v_result->>'success' IS DISTINCT FROM 'false' THEN
    RAISE EXCEPTION 'Repeated cancellation unexpectedly changed the order.';
  END IF;

  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE recipient_id = v_student
      AND entity_type = 'order'
      AND entity_id = v_cancelled_order
      AND notification_type = 'order_cancelled';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Expected one cancellation notification, got %.', v_count;
  END IF;

  -- Unsupported/failed transitions do not create student notifications.
  UPDATE public.orders SET status = 'failed' WHERE id = v_failed_order;
  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE entity_id = v_failed_order
      AND recipient_id IN (v_student, v_other_student);
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'A failed transition created a notification.';
  END IF;

  -- A privileged ownership repair must not emit an event to either account.
  UPDATE public.orders
    SET student_id = v_other_student, status = 'out_for_delivery'
    WHERE id = v_changed_owner_order;
  SELECT COUNT(*) INTO v_count
    FROM public.notifications
    WHERE entity_id = v_changed_owner_order
      AND recipient_id IN (v_student, v_other_student);
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'An ownership-changing update created a notification.';
  END IF;

  -- The existing history trigger keeps a row for each successful status change.
  SELECT COUNT(*) INTO v_count
    FROM public.order_status_events
    WHERE order_id IN (
      v_delivery_order, v_cancelled_order, v_standard_order,
      v_expired_order, v_rejected_order
    );
  IF v_count <> 9 THEN
    RAISE EXCEPTION 'Expected nine preserved lifecycle history rows, got %.', v_count;
  END IF;
END;
$test$;

-- Exercise notification recipient policies as an authenticated student role.
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub', 'a0000000-0000-4000-8000-000000000001', TRUE);
DO $rls$
DECLARE
  v_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM public.notifications
    WHERE recipient_id = 'a0000000-0000-4000-8000-000000000001';
  IF v_count = 0 THEN
    RAISE EXCEPTION 'The recipient could not read their own notifications.';
  END IF;

  SELECT COUNT(*) INTO v_count FROM public.notifications
    WHERE recipient_id = 'a0000000-0000-4000-8000-000000000002';
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'Notification RLS exposed another student''s rows.';
  END IF;

  UPDATE public.notifications SET read_at = NOW()
    WHERE recipient_id = 'a0000000-0000-4000-8000-000000000001'
      AND entity_id = 'test-notify-delivery-001'
      AND notification_type = 'delivery_started'
      AND read_at IS NULL;
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Recipient could not mark their own notification read.';
  END IF;

  UPDATE public.notifications SET read_at = NOW()
    WHERE recipient_id = 'a0000000-0000-4000-8000-000000000002';
  GET DIAGNOSTICS v_count = ROW_COUNT;
  IF v_count <> 0 THEN
    RAISE EXCEPTION 'Recipient updated another student''s notifications.';
  END IF;
END;
$rls$;
RESET ROLE;

ROLLBACK;
