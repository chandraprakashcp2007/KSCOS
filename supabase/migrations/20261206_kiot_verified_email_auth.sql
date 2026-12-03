-- KIOT-only authenticated access and deferred student profile activation.
-- Apply after all existing KSCOS migrations, including 20261205_delivery_lifecycle_notifications.sql.
-- This migration has not been applied.
BEGIN;

CREATE OR REPLACE FUNCTION public.has_verified_kiot_email()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = pg_catalog
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM auth.users AS account
    WHERE account.id = auth.uid()
      AND account.email_confirmed_at IS NOT NULL
      AND account.email ~* '^[^@[:space:]]+@kiot[.]ac[.]in$'
  );
$$;

REVOKE ALL ON FUNCTION public.has_verified_kiot_email() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.has_verified_kiot_email() TO authenticated;

-- A restrictive policy is combined with every permissive policy, so existing
-- shop/role policies remain in force while non-KIOT or unverified sessions
-- cannot access authenticated public-schema rows.
DO $$
DECLARE
  relation RECORD;
BEGIN
  FOR relation IN
    SELECT ns.nspname AS schema_name, cls.relname AS table_name
    FROM pg_class AS cls
    JOIN pg_namespace AS ns ON ns.oid = cls.relnamespace
    WHERE ns.nspname = 'public'
      AND cls.relkind IN ('r', 'p')
      AND cls.relrowsecurity
  LOOP
    EXECUTE format(
      'DROP POLICY IF EXISTS %I ON %I.%I',
      'kiot_verified_account_required',
      relation.schema_name,
      relation.table_name
    );
    EXECUTE format(
      'CREATE POLICY %I ON %I.%I AS RESTRICTIVE FOR ALL TO authenticated USING (public.has_verified_kiot_email()) WITH CHECK (public.has_verified_kiot_email())',
      'kiot_verified_account_required',
      relation.schema_name,
      relation.table_name
    );
  END LOOP;
END;
$$;

CREATE OR REPLACE FUNCTION public.enforce_kiot_auth_email()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
  IF NEW.email IS NULL
     OR length(NEW.email) > 254
     OR NEW.email !~* '^[^@[:space:]]+@kiot[.]ac[.]in$' THEN
    RAISE EXCEPTION 'A valid @kiot.ac.in email address is required.';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS enforce_kiot_auth_email ON auth.users;
CREATE TRIGGER enforce_kiot_auth_email
BEFORE INSERT OR UPDATE OF email ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.enforce_kiot_auth_email();

CREATE OR REPLACE FUNCTION public.provision_student_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_name TEXT;
BEGIN
  IF NEW.email_confirmed_at IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.email IS NULL
     OR NEW.email !~* '^[^@[:space:]]+@kiot[.]ac[.]in$' THEN
    RAISE EXCEPTION 'A verified @kiot.ac.in email address is required.';
  END IF;

  v_name := NULLIF(BTRIM(NEW.raw_user_meta_data->>'full_name'), '');
  IF v_name IS NULL OR length(v_name) < 2 OR length(v_name) > 100 THEN
    RAISE EXCEPTION 'A valid full name is required to create a KSCOS account.';
  END IF;

  INSERT INTO public.profiles (id, role, full_name, kscos_id)
  VALUES (
    NEW.id,
    'student',
    v_name,
    'KSCOS-' || UPPER(REPLACE(NEW.id::TEXT, '-', ''))
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created_kscos_profile ON auth.users;
DROP TRIGGER IF EXISTS on_auth_user_verified_kscos_profile ON auth.users;

CREATE TRIGGER on_auth_user_created_kscos_profile
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.provision_student_profile();

CREATE TRIGGER on_auth_user_verified_kscos_profile
AFTER UPDATE OF email_confirmed_at ON auth.users
FOR EACH ROW
WHEN (OLD.email_confirmed_at IS DISTINCT FROM NEW.email_confirmed_at)
EXECUTE FUNCTION public.provision_student_profile();

REVOKE ALL ON FUNCTION public.enforce_kiot_auth_email() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.provision_student_profile() FROM PUBLIC, anon, authenticated;

COMMIT;
