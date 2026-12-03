-- Short-lived authenticated student identity for linking a counter sale.
-- The token is issued only by the signed-in student's session and consumed only
-- by an authorized shop POS wrapper. Apply locally after 20261207/08; never auto-deploy.
BEGIN;

ALTER TABLE public.counter_transactions
  ADD COLUMN IF NOT EXISTS student_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL;
CREATE INDEX IF NOT EXISTS idx_counter_transactions_student_created
  ON public.counter_transactions(student_id, created_at DESC)
  WHERE student_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS public.counter_claim_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  token_digest TEXT NOT NULL UNIQUE CHECK (token_digest ~ '^[0-9a-f]{64}$'),
  expires_at TIMESTAMPTZ NOT NULL,
  consumed_at TIMESTAMPTZ,
  transaction_id UUID REFERENCES public.counter_transactions(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK ((consumed_at IS NULL AND transaction_id IS NULL)
      OR (consumed_at IS NOT NULL AND transaction_id IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS idx_counter_claim_tokens_student_expiry
  ON public.counter_claim_tokens(student_id, expires_at DESC);
ALTER TABLE public.counter_claim_tokens ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.counter_claim_tokens FROM PUBLIC, anon, authenticated;

DROP POLICY IF EXISTS "Students read linked counter transactions"
  ON public.counter_transactions;
CREATE POLICY "Students read linked counter transactions"
  ON public.counter_transactions FOR SELECT TO authenticated
  USING (student_id = auth.uid() AND EXISTS (
    SELECT 1 FROM public.profiles p
    JOIN auth.users u ON u.id = p.id
    WHERE p.id = auth.uid() AND p.role = 'student'
      AND u.email_confirmed_at IS NOT NULL
      AND lower(u.email) ~ '^[^@]+@kiot[.]ac[.]in$'
  ));

DROP POLICY IF EXISTS "Students read linked counter transaction items"
  ON public.counter_transaction_items;
CREATE POLICY "Students read linked counter transaction items"
  ON public.counter_transaction_items FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM public.counter_transactions t
    JOIN public.profiles p ON p.id = auth.uid()
    JOIN auth.users u ON u.id = p.id
    WHERE t.id = transaction_id AND t.student_id = auth.uid()
      AND p.role = 'student' AND u.email_confirmed_at IS NOT NULL
      AND lower(u.email) ~ '^[^@]+@kiot[.]ac[.]in$'
  ));

CREATE OR REPLACE FUNCTION public.create_counter_claim_token()
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, auth, pg_temp
AS $$
DECLARE
  v_student public.profiles%ROWTYPE;
  v_email TEXT;
  v_token TEXT;
  v_expires TIMESTAMPTZ := NOW() + INTERVAL '2 minutes';
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in with your KIOT account first.'; END IF;
  SELECT * INTO v_student FROM public.profiles WHERE id = auth.uid();
  SELECT email INTO v_email FROM auth.users
    WHERE id = auth.uid() AND email_confirmed_at IS NOT NULL;
  IF NOT FOUND OR v_email IS NULL OR v_student.role <> 'student'
    OR lower(v_email) !~ '^[^@]+@kiot[.]ac[.]in$' THEN
    RAISE EXCEPTION 'A verified KIOT student account is required.';
  END IF;
  DELETE FROM public.counter_claim_tokens
    WHERE student_id = auth.uid() AND (expires_at <= NOW() OR consumed_at IS NOT NULL);
  v_token := 'KSCOS-STUDENT-' || encode(gen_random_bytes(32), 'hex');
  INSERT INTO public.counter_claim_tokens(student_id, token_digest, expires_at)
  VALUES (auth.uid(), encode(digest(v_token, 'sha256'), 'hex'), v_expires);
  RETURN jsonb_build_object('token', v_token, 'expires_at', v_expires);
END;
$$;
REVOKE ALL ON FUNCTION public.create_counter_claim_token() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_counter_claim_token() TO authenticated;

CREATE OR REPLACE FUNCTION public.create_counter_cash_sale_for_student(
  p_shop_id TEXT,
  p_items JSONB,
  p_cash_received_confirmed BOOLEAN,
  p_idempotency_key TEXT,
  p_student_claim_token TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor public.profiles%ROWTYPE;
  v_claim public.counter_claim_tokens%ROWTYPE;
  v_result JSONB;
  v_transaction_id UUID;
  v_student_id UUID;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Sign in as authorized shop staff.'; END IF;
  SELECT * INTO v_actor FROM public.profiles WHERE id = auth.uid();
  IF NOT FOUND OR v_actor.role NOT IN ('admin','shop_owner','shop_employee')
    OR (v_actor.role <> 'admin' AND v_actor.assigned_shop_id IS DISTINCT FROM p_shop_id) THEN
    RAISE EXCEPTION 'This account cannot record sales for the selected shop.';
  END IF;
  IF p_student_claim_token IS NULL
    OR p_student_claim_token !~ '^KSCOS-STUDENT-[0-9a-f]{64}$' THEN
    RAISE EXCEPTION 'Scan a current student identity QR or record this as a walk-in sale.';
  END IF;
  SELECT * INTO v_claim FROM public.counter_claim_tokens
    WHERE token_digest = encode(digest(p_student_claim_token, 'sha256'), 'hex')
    FOR UPDATE;
  IF NOT FOUND OR v_claim.expires_at <= NOW() THEN
    RAISE EXCEPTION 'Student identity QR is invalid or expired.';
  END IF;
  -- Call the existing price/stock/idempotency transaction. Any subsequent link
  -- failure raises and rolls the entire call back atomically.
  v_result := public.create_counter_cash_sale(
    p_shop_id, p_items, p_cash_received_confirmed, p_idempotency_key
  );
  IF v_result->>'success' IS DISTINCT FROM 'true'
    OR v_result->>'status' IS DISTINCT FROM 'paid' THEN
    RAISE EXCEPTION 'The sale was not confirmed by the campus service.';
  END IF;
  v_transaction_id := (v_result->>'transaction_id')::UUID;
  v_student_id := v_claim.student_id;
  IF v_claim.consumed_at IS NOT NULL
    AND v_claim.transaction_id IS DISTINCT FROM v_transaction_id THEN
    RAISE EXCEPTION 'This student identity QR has already been used.';
  END IF;
  UPDATE public.counter_transactions
    SET student_id = v_student_id
    WHERE id = v_transaction_id AND shop_id = p_shop_id
      AND (student_id IS NULL OR student_id = v_student_id);
  IF NOT FOUND THEN
    RAISE EXCEPTION 'The transaction cannot be linked to this student.';
  END IF;
  UPDATE public.counter_claim_tokens
    SET consumed_at = COALESCE(consumed_at, NOW()),
        transaction_id = v_transaction_id
    WHERE id = v_claim.id;
  INSERT INTO public.audit_logs(user_id, event, metadata)
  VALUES (auth.uid(), 'counter_sale_linked_to_student',
    jsonb_build_object('transaction_id', v_transaction_id,
      'student_id', v_student_id, 'shop_id', p_shop_id));
  RETURN v_result || jsonb_build_object('student_linked', true);
END;
$$;
REVOKE ALL ON FUNCTION public.create_counter_cash_sale_for_student(TEXT, JSONB, BOOLEAN, TEXT, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_counter_cash_sale_for_student(TEXT, JSONB, BOOLEAN, TEXT, TEXT)
  TO authenticated;

COMMIT;
