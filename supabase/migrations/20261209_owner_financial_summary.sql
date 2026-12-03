-- Shop-scoped, server-calculated owner financial summary.
-- Local only: review migration history and run on disposable PostgreSQL before deployment.
BEGIN;

CREATE OR REPLACE FUNCTION public.owner_financial_summary(
  p_shop_id TEXT,
  p_from TIMESTAMPTZ,
  p_to TIMESTAMPTZ
) RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_result JSONB;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Sign in to view shop financials.';
  END IF;
  IF p_shop_id IS NULL OR length(trim(p_shop_id)) = 0
    OR p_from IS NULL OR p_to IS NULL OR p_to <= p_from
    OR p_to - p_from > INTERVAL '93 days' THEN
    RAISE EXCEPTION 'The report range is invalid (maximum 93 days).';
  END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('shop_owner','shop_employee','admin')
    OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM p_shop_id) THEN
    RAISE EXCEPTION 'This account cannot view financials for this shop.';
  END IF;

  WITH order_rows AS (
    SELECT o.id, o.status, o.payment_method, o.payment_status,
      o.total_amount::NUMERIC AS amount,
      COALESCE(o.refund_amount, 0)::NUMERIC AS refund_amount,
      o.refund_status, o.created_at
    FROM public.orders o
    WHERE o.shop_id = p_shop_id AND o.created_at >= p_from AND o.created_at < p_to
  ),
  counter_rows AS (
    SELECT c.id, c.payment_status, c.amount::NUMERIC AS amount, c.created_at
    FROM public.counter_transactions c
    WHERE c.shop_id = p_shop_id AND c.created_at >= p_from AND c.created_at < p_to
  ),
  totals AS (
    SELECT
      (SELECT COUNT(*) FROM order_rows) AS order_count,
      (SELECT COUNT(*) FROM counter_rows) AS counter_sale_count,
      (SELECT COUNT(*) FROM order_rows WHERE status = 'cancelled') AS cancelled_count,
      (SELECT COALESCE(SUM(amount),0) FROM order_rows WHERE payment_status = 'paid') +
      (SELECT COALESCE(SUM(amount),0) FROM counter_rows WHERE payment_status = 'paid') AS gross_sales,
      (SELECT COALESCE(SUM(amount),0) FROM order_rows WHERE payment_status = 'paid'
          AND payment_method IN ('cash_at_pickup','cash_at_counter')) +
      (SELECT COALESCE(SUM(amount),0) FROM counter_rows WHERE payment_status = 'paid') AS cash_sales,
      (SELECT COALESCE(SUM(amount),0) FROM order_rows WHERE payment_status = 'paid'
          AND payment_method = 'online') AS online_sales,
      (SELECT COALESCE(SUM(refund_amount),0) FROM order_rows WHERE refund_status = 'processed') +
      (SELECT COALESCE(SUM(amount),0) FROM counter_rows WHERE payment_status = 'refunded') AS refunds,
      (SELECT COUNT(*) FROM order_rows WHERE refund_status = 'pending') AS pending_refunds,
      (SELECT COUNT(*) FROM order_rows WHERE status IN ('pending_acceptance','accepted','preparing','ready_for_pickup','out_for_delivery')) AS active_orders
  )
  SELECT jsonb_build_object(
    'shop_id', p_shop_id,
    'from', p_from,
    'to', p_to,
    'order_count', order_count,
    'counter_sale_count', counter_sale_count,
    'cancelled_count', cancelled_count,
    'gross_sales', gross_sales,
    'cash_sales', cash_sales,
    'online_sales', online_sales,
    'refunds', refunds,
    'net_sales', gross_sales - refunds,
    'average_order_value', CASE WHEN order_count + counter_sale_count = 0 THEN 0
      ELSE gross_sales / (order_count + counter_sale_count) END,
    'pending_refunds', pending_refunds,
    'active_orders', active_orders
  ) INTO v_result FROM totals;

  RETURN v_result;
END;
$$;

REVOKE ALL ON FUNCTION public.owner_financial_summary(TEXT, TIMESTAMPTZ, TIMESTAMPTZ)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.owner_financial_summary(TEXT, TIMESTAMPTZ, TIMESTAMPTZ)
  TO authenticated;

COMMIT;
