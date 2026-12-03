-- Run on a disposable local Supabase database only, after the ordered migrations
-- through 20261208_pickup_qr_preview.sql have been applied.
-- From the project root:
-- psql "$KSCOS_TEST_DATABASE_URL" -v ON_ERROR_STOP=1 -f supabase/tests/cash_counter_qr.sql
-- Requires ordered migrations through 20261210_student_counter_claims.sql.
BEGIN;

DO $test$
DECLARE
  v_owner UUID := 'b0000000-0000-4000-8000-000000000001';
  v_student UUID := 'b0000000-0000-4000-8000-000000000002';
  v_shop TEXT := 'test-cash-qr-shop';
  v_item TEXT := 'test-cash-qr-item';
  v_sale_one JSONB;
  v_sale_two JSONB;
  v_order_token TEXT;
  v_order_result JSONB;
  v_preview JSONB;
  v_scan JSONB;
  v_duplicate JSONB;
  v_claim JSONB;
  v_linked_sale JSONB;
  v_claim_token TEXT;
  v_linked_transaction UUID;
  v_claim_reuse_failed BOOLEAN := FALSE;
  v_order TEXT := 'test-cash-pickup-order';
  v_failed_order TEXT := 'test-cash-unpaid-order';
  v_failed BOOLEAN := FALSE;
BEGIN
  INSERT INTO auth.users(
    id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at
  ) VALUES
    (v_owner, 'authenticated', 'authenticated', 'cash-owner@kiot.ac.in',
      '', NOW(), '{}'::jsonb, '{"full_name":"Cash Owner"}'::jsonb, NOW(), NOW()),
    (v_student, 'authenticated', 'authenticated', 'cash-student@kiot.ac.in',
      '', NOW(), '{}'::jsonb, '{"full_name":"Cash Student"}'::jsonb, NOW(), NOW());

  INSERT INTO public.shops(id, name, type, location, timing, banner_url)
  VALUES(v_shop, 'Cash Test Shop', 'mainFoodCourt', 'Test', 'Test', '');
  UPDATE public.profiles SET role = 'shop_owner', assigned_shop_id = v_shop WHERE id = v_owner;

  INSERT INTO public.menu_items(id, shop_id, name, description, price, category, image_url)
  VALUES(v_item, v_shop, 'Test item', '', 12.50, 'Test', '');
  INSERT INTO public.shop_inventory(menu_item_id, shop_id, quantity)
  VALUES(v_item, v_shop, 10);

  INSERT INTO public.orders(
    id, shop_id, shop_name, student_id, student_name, total_amount,
    pickup_token, status, is_delivery, payment_method, payment_status
  ) VALUES
    (v_order, v_shop, 'Cash Test Shop', v_student, 'Cash Student', 25,
      repeat('c', 64), 'ready_for_pickup', FALSE, 'cash_at_pickup', 'pending'),
    (v_failed_order, v_shop, 'Cash Test Shop', v_student, 'Cash Student', 25,
      repeat('d', 64), 'pending_acceptance', FALSE, 'cash_at_pickup', 'pending');

  PERFORM set_config('request.jwt.claim.sub', v_owner::TEXT, TRUE);

  BEGIN
    PERFORM public.confirm_order_cash_payment(v_failed_order);
  EXCEPTION WHEN OTHERS THEN
    v_failed := TRUE;
  END;
  IF NOT v_failed OR EXISTS(
    SELECT 1 FROM public.orders
    WHERE id = v_failed_order AND (payment_status <> 'pending' OR pickup_activated_at IS NOT NULL)
  ) THEN
    RAISE EXCEPTION 'Unready order incorrectly activated a pickup pass.';
  END IF;

  v_order_result := public.confirm_order_cash_payment(v_order);
  IF v_order_result->>'status' <> 'paid' THEN
    RAISE EXCEPTION 'Ready cash pickup order was not confirmed.';
  END IF;
  SELECT pickup_token INTO v_order_token FROM public.orders WHERE id = v_order;
  IF length(v_order_token) <> 64 OR NOT EXISTS(
    SELECT 1 FROM public.orders WHERE id = v_order AND payment_status = 'paid'
      AND pickup_activated_at IS NOT NULL AND cash_confirmed_by = v_owner
  ) THEN RAISE EXCEPTION 'Paid order has no authorized active QR.'; END IF;
  v_preview := public.preview_pickup_qr(v_shop, v_order_token);
  IF v_preview->>'status' <> 'valid'
    OR v_preview->>'transaction_id' <> v_order
    OR jsonb_array_length(v_preview->'items') = 0 THEN
    RAISE EXCEPTION 'Authorized order QR preview is missing receipt details.';
  END IF;

  v_sale_one := public.create_counter_cash_sale(
    v_shop, jsonb_build_array(jsonb_build_object('menu_item_id', v_item, 'quantity', 2)),
    TRUE, 'cash-test-sale-one'
  );
  v_sale_two := public.create_counter_cash_sale(
    v_shop, jsonb_build_array(jsonb_build_object('menu_item_id', v_item, 'quantity', 1)),
    TRUE, 'cash-test-sale-two'
  );
  IF v_sale_one->>'success' <> 'true' OR v_sale_two->>'success' <> 'true'
    OR (v_sale_one->>'amount')::NUMERIC <> 25
    OR v_sale_one->>'qr_token' = v_sale_two->>'qr_token' THEN
    RAISE EXCEPTION 'Cash sale did not produce correctly priced unique receipts.';
  END IF;
  v_preview := public.preview_pickup_qr(v_shop, v_sale_one->>'qr_token');
  IF v_preview->>'status' <> 'valid'
    OR v_preview->>'transaction_id' <> v_sale_one->>'transaction_id'
    OR (v_preview->>'amount')::NUMERIC <> 25 THEN
    RAISE EXCEPTION 'Counter QR preview did not return the paid transaction receipt.';
  END IF;

  v_duplicate := public.create_counter_cash_sale(
    v_shop, jsonb_build_array(jsonb_build_object('menu_item_id', v_item, 'quantity', 2)),
    TRUE, 'cash-test-sale-one'
  );
  IF v_duplicate->>'status' <> 'duplicate_request' THEN
    RAISE EXCEPTION 'Duplicate request was not rejected.';
  END IF;
  IF (SELECT quantity FROM public.shop_inventory WHERE menu_item_id = v_item) <> 7 THEN
    RAISE EXCEPTION 'Counter sales did not decrement stock exactly once per sale.';
  END IF;

  v_scan := public.redeem_counter_sale_qr(v_shop, v_sale_one->>'qr_token');
  IF v_scan->>'status' <> 'redeemed' THEN RAISE EXCEPTION 'New counter QR was not redeemable.'; END IF;
  v_scan := public.redeem_counter_sale_qr(v_shop, v_sale_one->>'qr_token');
  IF v_scan->>'status' <> 'already_redeemed' THEN RAISE EXCEPTION 'Counter QR replay was accepted.'; END IF;

  v_scan := public.redeem_pickup_token(v_shop, v_order_token);
  IF v_scan->>'status' <> 'redeemed' THEN RAISE EXCEPTION 'Paid pickup pass was not redeemable.'; END IF;
  v_scan := public.redeem_pickup_token(v_shop, v_order_token);
  IF v_scan->>'status' <> 'already_redeemed' THEN RAISE EXCEPTION 'Order QR replay was accepted.'; END IF;

  PERFORM set_config('request.jwt.claim.sub', v_student::TEXT, TRUE);
  v_claim := public.create_counter_claim_token();
  v_claim_token := v_claim->>'token';
  IF v_claim_token !~ '^KSCOS-STUDENT-[0-9a-f]{64}$'
    OR (v_claim->>'expires_at')::TIMESTAMPTZ <= NOW() THEN
    RAISE EXCEPTION 'Student identity QR is malformed or expired.';
  END IF;

  PERFORM set_config('request.jwt.claim.sub', v_owner::TEXT, TRUE);
  v_linked_sale := public.create_counter_cash_sale_for_student(
    v_shop, jsonb_build_array(jsonb_build_object('menu_item_id', v_item, 'quantity', 1)),
    TRUE, 'cash-linked-student-sale', v_claim_token
  );
  v_linked_transaction := (v_linked_sale->>'transaction_id')::UUID;
  IF v_linked_sale->>'student_linked' <> 'true' OR NOT EXISTS (
    SELECT 1 FROM public.counter_transactions
    WHERE id = v_linked_transaction AND student_id = v_student AND shop_id = v_shop
  ) THEN
    RAISE EXCEPTION 'Counter sale was not linked to the authenticated student token.';
  END IF;

  BEGIN
    PERFORM public.create_counter_cash_sale_for_student(
      v_shop, jsonb_build_array(jsonb_build_object('menu_item_id', v_item, 'quantity', 1)),
      TRUE, 'cash-linked-student-sale-replay', v_claim_token
    );
  EXCEPTION WHEN OTHERS THEN
    v_claim_reuse_failed := TRUE;
  END;
  IF NOT v_claim_reuse_failed THEN
    RAISE EXCEPTION 'Consumed student identity QR was reused.';
  END IF;
END;
$test$;

ROLLBACK;
