-- Run only against a disposable local Supabase database after applying all
-- migrations through 20261206_kiot_verified_email_auth.sql:
-- psql "$KSCOS_TEST_DATABASE_URL" -v ON_ERROR_STOP=1 -f supabase/tests/kiot_verified_email_auth.sql
-- This transaction rolls back every fixture.
BEGIN;

DO $test$
DECLARE
  v_unverified UUID := 'b0000000-0000-4000-8000-000000000001';
  v_verified UUID := 'b0000000-0000-4000-8000-000000000002';
  v_bad_domain UUID := 'b0000000-0000-4000-8000-000000000003';
  v_rejected BOOLEAN := FALSE;
  v_policy_count INTEGER;
BEGIN
  INSERT INTO auth.users (
    id, aud, role, email, encrypted_password, raw_app_meta_data,
    raw_user_meta_data, created_at, updated_at
  ) VALUES (
    v_unverified, 'authenticated', 'authenticated',
    'unverified-student@kiot.ac.in', '', '{}'::jsonb,
    '{"full_name":"Pending KIOT Student"}'::jsonb, NOW(), NOW()
  );

  IF EXISTS (SELECT 1 FROM public.profiles WHERE id = v_unverified) THEN
    RAISE EXCEPTION 'An unverified account received an active profile.';
  END IF;

  PERFORM set_config('request.jwt.claim.sub', v_unverified::text, TRUE);
  IF public.has_verified_kiot_email() THEN
    RAISE EXCEPTION 'An unverified KIOT address passed the verified-email check.';
  END IF;

  UPDATE auth.users
  SET email_confirmed_at = NOW()
  WHERE id = v_unverified;

  IF NOT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = v_unverified
      AND role = 'student'
      AND full_name = 'Pending KIOT Student'
  ) THEN
    RAISE EXCEPTION 'Email confirmation did not provision the server-owned student profile.';
  END IF;

  IF NOT public.has_verified_kiot_email() THEN
    RAISE EXCEPTION 'A verified KIOT address did not pass the email check.';
  END IF;

  INSERT INTO auth.users (
    id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at
  ) VALUES (
    v_verified, 'authenticated', 'authenticated',
    'confirmed-student@kiot.ac.in', '', NOW(), '{}'::jsonb,
    '{"full_name":"Confirmed KIOT Student"}'::jsonb, NOW(), NOW()
  );

  BEGIN
    INSERT INTO auth.users (
      id, aud, role, email, encrypted_password, email_confirmed_at,
      raw_app_meta_data, raw_user_meta_data, created_at, updated_at
    ) VALUES (
      v_bad_domain, 'authenticated', 'authenticated',
      'student@gmail.com', '', NOW(), '{}'::jsonb,
      '{"full_name":"Wrong Domain"}'::jsonb, NOW(), NOW()
    );
  EXCEPTION WHEN OTHERS THEN
    v_rejected := TRUE;
  END;

  IF NOT v_rejected THEN
    RAISE EXCEPTION 'A non-KIOT email was accepted by the auth trigger.';
  END IF;

  SELECT count(*) INTO v_policy_count
  FROM pg_policies
  WHERE schemaname = 'public'
    AND policyname = 'kiot_verified_account_required'
    AND tablename = 'profiles'
    AND permissive = 'RESTRICTIVE';

  IF v_policy_count <> 1 THEN
    RAISE EXCEPTION 'The restrictive verified-KIOT profile policy is missing.';
  END IF;
END;
$test$;

ROLLBACK;
