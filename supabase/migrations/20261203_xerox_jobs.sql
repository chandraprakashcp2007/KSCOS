-- Xerox document jobs. Review against live schema/migration history before applying.
BEGIN;

INSERT INTO storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
VALUES ('xerox-documents', 'xerox-documents', FALSE, 52428800, ARRAY['application/pdf'])
ON CONFLICT (id) DO UPDATE
SET public = FALSE,
    file_size_limit = 52428800,
    allowed_mime_types = ARRAY['application/pdf'];

CREATE TABLE IF NOT EXISTS public.xerox_jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES public.profiles(id),
  shop_id TEXT NOT NULL DEFAULT 'shop_xerox_centre' REFERENCES public.shops(id),
  document_path TEXT NOT NULL UNIQUE,
  file_name TEXT NOT NULL,
  page_count INT NOT NULL CHECK (page_count BETWEEN 1 AND 1000),
  page_range_start INT,
  page_range_end INT,
  selected_page_count INT NOT NULL CHECK (selected_page_count BETWEEN 1 AND 1000),
  copies INT NOT NULL CHECK (copies BETWEEN 1 AND 50),
  paper_size TEXT NOT NULL CHECK (paper_size IN ('A4', 'A3', 'Legal')),
  gsm_quality TEXT NOT NULL CHECK (gsm_quality IN ('75 GSM (Standard)', '80 GSM (Executive)', '100 GSM (Thesis Bond)')),
  is_color BOOLEAN NOT NULL DEFAULT FALSE,
  is_duplex BOOLEAN NOT NULL DEFAULT FALSE,
  binding TEXT NOT NULL CHECK (binding IN ('None', 'Corner Stapled', 'Spiral Comb Binding', 'Hardbound Golden Embossed')),
  lamination TEXT NOT NULL CHECK (lamination IN ('None', 'Transparent Cover', 'Thermal Lamination')),
  total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'accepted', 'processing', 'ready', 'rejected', 'collected', 'cancelled')),
  idempotency_key TEXT NOT NULL,
  request_fingerprint TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(student_id, idempotency_key),
  CHECK (
    (page_range_start IS NULL AND page_range_end IS NULL)
    OR (page_range_start BETWEEN 1 AND page_count
        AND page_range_end BETWEEN page_range_start AND page_count)
  )
);
ALTER TABLE public.xerox_jobs DROP CONSTRAINT IF EXISTS xerox_jobs_status_check;
ALTER TABLE public.xerox_jobs ADD CONSTRAINT xerox_jobs_status_check
  CHECK (status IN ('pending', 'accepted', 'processing', 'ready', 'rejected', 'collected', 'cancelled'));

CREATE INDEX IF NOT EXISTS idx_xerox_jobs_student_created
  ON public.xerox_jobs(student_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_xerox_jobs_shop_status_created
  ON public.xerox_jobs(shop_id, status, created_at);

CREATE TABLE IF NOT EXISTS public.xerox_job_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID NOT NULL REFERENCES public.xerox_jobs(id) ON DELETE CASCADE,
  from_status TEXT,
  to_status TEXT NOT NULL,
  actor_id UUID REFERENCES public.profiles(id),
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_xerox_job_events_job_created
  ON public.xerox_job_events(job_id, created_at);

ALTER TABLE public.xerox_jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.xerox_job_events ENABLE ROW LEVEL SECURITY;
GRANT SELECT ON public.xerox_jobs, public.xerox_job_events TO authenticated;

DROP POLICY IF EXISTS "Students and Xerox owners read authorized jobs" ON public.xerox_jobs;
CREATE POLICY "Students and Xerox owners read authorized jobs" ON public.xerox_jobs
FOR SELECT TO authenticated
USING (
  student_id = auth.uid()
  OR EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = auth.uid()
      AND (p.role = 'admin'
        OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = shop_id))
  )
);

DROP POLICY IF EXISTS "Authorized users read Xerox job history" ON public.xerox_job_events;
CREATE POLICY "Authorized users read Xerox job history" ON public.xerox_job_events
FOR SELECT TO authenticated
USING (EXISTS (
  SELECT 1 FROM public.xerox_jobs j WHERE j.id = job_id
));

DROP POLICY IF EXISTS "Students upload their private Xerox PDFs" ON storage.objects;
CREATE POLICY "Students upload their private Xerox PDFs" ON storage.objects
FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'xerox-documents'
  AND (storage.foldername(name))[1] = auth.uid()::TEXT
);

DROP POLICY IF EXISTS "Students can retry their private Xerox PDF upload" ON storage.objects;
CREATE POLICY "Students can retry their private Xerox PDF upload" ON storage.objects
FOR UPDATE TO authenticated
USING (
  bucket_id = 'xerox-documents'
  AND (storage.foldername(name))[1] = auth.uid()::TEXT
)
WITH CHECK (
  bucket_id = 'xerox-documents'
  AND (storage.foldername(name))[1] = auth.uid()::TEXT
);

DROP POLICY IF EXISTS "Students and assigned Xerox staff read private PDFs" ON storage.objects;
CREATE POLICY "Students and assigned Xerox staff read private PDFs" ON storage.objects
FOR SELECT TO authenticated
USING (
  bucket_id = 'xerox-documents'
  AND (
    (storage.foldername(name))[1] = auth.uid()::TEXT
    OR EXISTS (
      SELECT 1 FROM public.xerox_jobs j
      JOIN public.profiles p ON p.id = auth.uid()
      WHERE j.document_path = name
        AND (p.role = 'admin'
          OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = j.shop_id))
    )
  )
);

CREATE OR REPLACE FUNCTION public.create_xerox_job(
  p_student_id UUID,
  p_document_path TEXT,
  p_file_name TEXT,
  p_page_count INT,
  p_page_range_start INT,
  p_page_range_end INT,
  p_copies INT,
  p_paper_size TEXT,
  p_gsm_quality TEXT,
  p_is_color BOOLEAN,
  p_is_duplex BOOLEAN,
  p_binding TEXT,
  p_lamination TEXT,
  p_idempotency_key TEXT
)
RETURNS JSONB
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_job public.xerox_jobs%ROWTYPE;
  v_pages INT;
  v_rate NUMERIC(10,2);
  v_binding NUMERIC(10,2);
  v_lamination NUMERIC(10,2);
  v_total NUMERIC(10,2);
  v_fingerprint TEXT;
BEGIN
  IF auth.uid() IS NULL OR auth.uid() <> p_student_id
     OR NOT EXISTS (
       SELECT 1 FROM public.profiles
       WHERE id = auth.uid() AND role = 'student'
     ) THEN
    RAISE EXCEPTION 'An authenticated student account is required.';
  END IF;
  IF p_document_path IS NULL
     OR split_part(p_document_path, '/', 1) <> auth.uid()::TEXT
     OR NOT EXISTS (
       SELECT 1 FROM storage.objects
       WHERE bucket_id = 'xerox-documents' AND name = p_document_path
     ) THEN
    RAISE EXCEPTION 'The private PDF upload could not be verified.';
  END IF;
  IF p_file_name IS NULL OR length(trim(p_file_name)) = 0
     OR lower(right(trim(p_file_name), 4)) <> '.pdf'
     OR p_page_count NOT BETWEEN 1 AND 1000
     OR p_copies NOT BETWEEN 1 AND 50
     OR length(p_idempotency_key) NOT BETWEEN 1 AND 128 THEN
    RAISE EXCEPTION 'The Xerox job request is invalid.';
  END IF;
  IF (p_page_range_start IS NULL) <> (p_page_range_end IS NULL) THEN
    RAISE EXCEPTION 'Provide both page range bounds or neither.';
  END IF;
  IF p_page_range_start IS NULL THEN
    v_pages := p_page_count;
  ELSE
    IF p_page_range_start < 1 OR p_page_range_end < p_page_range_start
       OR p_page_range_end > p_page_count THEN
      RAISE EXCEPTION 'The requested page range is invalid.';
    END IF;
    v_pages := p_page_range_end - p_page_range_start + 1;
  END IF;
  IF p_paper_size NOT IN ('A4', 'A3', 'Legal')
     OR p_gsm_quality NOT IN ('75 GSM (Standard)', '80 GSM (Executive)', '100 GSM (Thesis Bond)')
     OR p_binding NOT IN ('None', 'Corner Stapled', 'Spiral Comb Binding', 'Hardbound Golden Embossed')
     OR p_lamination NOT IN ('None', 'Transparent Cover', 'Thermal Lamination') THEN
    RAISE EXCEPTION 'The print configuration contains unsupported options.';
  END IF;

  v_fingerprint := encode(digest(jsonb_build_object(
    'document_path', p_document_path,
    'file_name', p_file_name,
    'page_count', p_page_count,
    'page_range_start', p_page_range_start,
    'page_range_end', p_page_range_end,
    'copies', p_copies,
    'paper_size', p_paper_size,
    'gsm_quality', p_gsm_quality,
    'is_color', p_is_color,
    'is_duplex', p_is_duplex,
    'binding', p_binding,
    'lamination', p_lamination
  )::TEXT, 'sha256'), 'hex');

  PERFORM pg_advisory_xact_lock(hashtextextended(auth.uid()::TEXT || ':' || p_idempotency_key, 0));
  SELECT * INTO v_job FROM public.xerox_jobs
    WHERE student_id = auth.uid() AND idempotency_key = p_idempotency_key;
  IF FOUND THEN
    IF v_job.request_fingerprint <> v_fingerprint THEN
      RAISE EXCEPTION 'This idempotency key was already used for another print request.';
    END IF;
    RETURN to_jsonb(v_job);
  END IF;

  v_rate := CASE WHEN p_is_color THEN 10.00 ELSE 2.00 END;
  IF p_paper_size = 'A3' THEN v_rate := v_rate * 1.8; END IF;
  IF p_gsm_quality = '80 GSM (Executive)' THEN v_rate := v_rate + 0.50; END IF;
  IF p_gsm_quality = '100 GSM (Thesis Bond)' THEN v_rate := v_rate + 1.50; END IF;
  IF p_is_duplex THEN v_rate := v_rate * 0.85; END IF;
  v_binding := CASE p_binding
    WHEN 'Corner Stapled' THEN 2.00
    WHEN 'Spiral Comb Binding' THEN 25.00
    WHEN 'Hardbound Golden Embossed' THEN 90.00
    ELSE 0.00 END;
  v_lamination := CASE p_lamination
    WHEN 'Transparent Cover' THEN 12.00
    WHEN 'Thermal Lamination' THEN 25.00
    ELSE 0.00 END;
  v_total := round(v_rate * v_pages * p_copies + (v_binding + v_lamination) * p_copies, 2);

  INSERT INTO public.xerox_jobs(
    student_id, document_path, file_name, page_count,
    page_range_start, page_range_end, selected_page_count, copies,
    paper_size, gsm_quality, is_color, is_duplex, binding, lamination,
    total_amount, idempotency_key, request_fingerprint
  ) VALUES (
    auth.uid(), p_document_path, trim(p_file_name), p_page_count,
    p_page_range_start, p_page_range_end, v_pages, p_copies,
    p_paper_size, p_gsm_quality, p_is_color, p_is_duplex, p_binding, p_lamination,
    v_total, p_idempotency_key, v_fingerprint
  ) RETURNING * INTO v_job;
  INSERT INTO public.xerox_job_events(job_id, to_status, actor_id)
    VALUES (v_job.id, 'pending', auth.uid());
  RETURN to_jsonb(v_job);
END;
$$;

CREATE OR REPLACE FUNCTION public.advance_xerox_job(
  p_job_id UUID,
  p_next_status TEXT,
  p_reason TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_job public.xerox_jobs%ROWTYPE;
  v_previous_status TEXT;
  v_allowed BOOLEAN := FALSE;
BEGIN
  SELECT * INTO v_job FROM public.xerox_jobs WHERE id = p_job_id FOR UPDATE;
  IF NOT FOUND OR NOT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = auth.uid()
      AND (p.role = 'admin'
        OR (p.role IN ('shop_owner', 'shop_employee') AND p.assigned_shop_id = v_job.shop_id))
  ) THEN
    RAISE EXCEPTION 'This account cannot update the Xerox job.';
  END IF;
  v_allowed := (v_job.status = 'pending' AND p_next_status IN ('accepted', 'rejected'))
    OR (v_job.status = 'accepted' AND p_next_status IN ('processing', 'rejected'))
    OR (v_job.status = 'processing' AND p_next_status IN ('ready', 'rejected'))
    OR (v_job.status = 'ready' AND p_next_status = 'collected');
  IF NOT v_allowed THEN RAISE EXCEPTION 'This Xerox status transition is not allowed.'; END IF;
  v_previous_status := v_job.status;

  UPDATE public.xerox_jobs SET status = p_next_status, updated_at = NOW()
    WHERE id = p_job_id RETURNING * INTO v_job;
  INSERT INTO public.xerox_job_events(job_id, from_status, to_status, actor_id, reason)
    VALUES (p_job_id, v_previous_status, p_next_status,
      auth.uid(), NULLIF(LEFT(TRIM(p_reason), 300), ''));
  RETURN to_jsonb(v_job);
END;
$$;

CREATE OR REPLACE FUNCTION public.cancel_xerox_job(p_job_id UUID)
RETURNS JSONB
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_job public.xerox_jobs%ROWTYPE;
BEGIN
  SELECT * INTO v_job FROM public.xerox_jobs WHERE id = p_job_id FOR UPDATE;
  IF NOT FOUND OR auth.uid() IS NULL
     OR v_job.student_id IS DISTINCT FROM auth.uid()
     OR v_job.status <> 'pending' THEN
    RAISE EXCEPTION 'Only your submitted, unaccepted Xerox job can be cancelled.';
  END IF;
  UPDATE public.xerox_jobs
    SET status = 'cancelled', updated_at = NOW()
    WHERE id = p_job_id RETURNING * INTO v_job;
  INSERT INTO public.xerox_job_events(job_id, from_status, to_status, actor_id, reason)
    VALUES (p_job_id, 'pending', 'cancelled', auth.uid(), 'Cancelled by student');
  RETURN to_jsonb(v_job);
END;
$$;

REVOKE ALL ON FUNCTION public.create_xerox_job(UUID, TEXT, TEXT, INT, INT, INT, INT, TEXT, TEXT, BOOLEAN, BOOLEAN, TEXT, TEXT, TEXT)
  FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.advance_xerox_job(UUID, TEXT, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_xerox_job(UUID, TEXT, TEXT, INT, INT, INT, INT, TEXT, TEXT, BOOLEAN, BOOLEAN, TEXT, TEXT, TEXT)
  TO authenticated;
GRANT EXECUTE ON FUNCTION public.advance_xerox_job(UUID, TEXT, TEXT)
  TO authenticated;
REVOKE ALL ON FUNCTION public.cancel_xerox_job(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.cancel_xerox_job(UUID) TO authenticated;

COMMIT;
