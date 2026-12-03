-- Personal student account profile fields and server-provisioned permanent KSCOS IDs.
-- Apply after 20261129_shop_order_acceptance.sql.
BEGIN;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS kscos_id TEXT,
  ADD COLUMN IF NOT EXISTS department TEXT,
  ADD COLUMN IF NOT EXISTS academic_year TEXT,
  ADD COLUMN IF NOT EXISTS delivery_address TEXT,
  ADD COLUMN IF NOT EXISTS avatar_url TEXT,
  ADD COLUMN IF NOT EXISTS preferences JSONB NOT NULL DEFAULT '{}'::jsonb;

UPDATE public.profiles
SET kscos_id = 'KSCOS-' || UPPER(REPLACE(id::TEXT, '-', ''))
WHERE kscos_id IS NULL;

ALTER TABLE public.profiles ALTER COLUMN kscos_id SET NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS profiles_kscos_id_unique
  ON public.profiles(kscos_id);

-- Authenticated users can edit only their profile fields. Column grants exclude
-- role, shop assignment, student ID, and permanent KSCOS ID.
GRANT UPDATE (full_name, phone_number, department, academic_year,
              delivery_address, avatar_url, preferences)
  ON public.profiles TO authenticated;

DROP POLICY IF EXISTS "Users update own editable profile" ON public.profiles;
CREATE POLICY "Users update own editable profile" ON public.profiles
  FOR UPDATE TO authenticated USING (id = auth.uid())
  WITH CHECK (id = auth.uid());

CREATE OR REPLACE FUNCTION public.provision_student_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_name TEXT;
BEGIN
  v_name := NULLIF(BTRIM(NEW.raw_user_meta_data->>'full_name'), '');
  IF v_name IS NULL THEN
    RAISE EXCEPTION 'A full name is required to create a KSCOS account.';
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
CREATE TRIGGER on_auth_user_created_kscos_profile
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.provision_student_profile();

REVOKE ALL ON FUNCTION public.provision_student_profile() FROM PUBLIC, anon, authenticated;

-- Profile photos are private and scoped to one authenticated user's UUID folder.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'kscos-profile-photos',
  'kscos-profile-photos',
  false,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO UPDATE
SET public = false,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "KSCOS users read own profile photo" ON storage.objects;
CREATE POLICY "KSCOS users read own profile photo"
  ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'kscos-profile-photos'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

DROP POLICY IF EXISTS "KSCOS users upload own profile photo" ON storage.objects;
CREATE POLICY "KSCOS users upload own profile photo"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'kscos-profile-photos'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

DROP POLICY IF EXISTS "KSCOS users update own profile photo" ON storage.objects;
CREATE POLICY "KSCOS users update own profile photo"
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'kscos-profile-photos'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  )
  WITH CHECK (
    bucket_id = 'kscos-profile-photos'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::text
  );

COMMIT;
