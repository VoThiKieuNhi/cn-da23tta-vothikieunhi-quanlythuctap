BEGIN;
SET LOCAL lock_timeout = '5s';

-- One TVU catalog identity may only be provisioned once. Existing lecturer IDs,
-- student IDs and account emails already have unique constraints.
CREATE UNIQUE INDEX IF NOT EXISTS uq_giang_vien_danh_muc_id
  ON public.giang_vien (danh_muc_giang_vien_id)
  WHERE danh_muc_giang_vien_id IS NOT NULL;

-- Tax codes are compared without spaces, hyphens or case differences.
CREATE UNIQUE INDEX IF NOT EXISTS uq_doanh_nghiep_ma_so_thue_normalized
  ON public.doanh_nghiep (
    upper(replace(regexp_replace(btrim(COALESCE(ma_so_thue, '')), '[[:space:]]+', '', 'g'), '-', ''))
  )
  WHERE NULLIF(btrim(COALESCE(ma_so_thue, '')), '') IS NOT NULL;

-- A supervisor profile email is a unique identity, while a company may still
-- have any number of different supervisors.
CREATE UNIQUE INDEX IF NOT EXISTS uq_can_bo_huong_dan_email_lower
  ON public.can_bo_huong_dan (lower(btrim(email)))
  WHERE NULLIF(btrim(COALESCE(email, '')), '') IS NOT NULL;

CREATE OR REPLACE FUNCTION public.reject_duplicate_company_name()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  normalized_name text;
  normalized_tax text;
BEGIN
  normalized_name := lower(regexp_replace(btrim(NEW.ten_doanh_nghiep), '[[:space:]]+', ' ', 'g'));
  normalized_tax := NULLIF(upper(replace(regexp_replace(btrim(COALESCE(NEW.ma_so_thue, '')), '[[:space:]]+', '', 'g'), '-', '')), '');

  -- Serialize same-name writes so concurrent Admin requests cannot both pass
  -- the check. Distinct, non-empty tax IDs are treated as separate entities.
  PERFORM pg_advisory_xact_lock(hashtextextended('company-name:' || normalized_name, 0));

  IF EXISTS (
    SELECT 1
    FROM public.doanh_nghiep d
    WHERE lower(regexp_replace(btrim(d.ten_doanh_nghiep), '[[:space:]]+', ' ', 'g')) = normalized_name
      AND d.id IS DISTINCT FROM NEW.id
      AND (
        normalized_tax IS NULL
        OR NULLIF(upper(replace(regexp_replace(btrim(COALESCE(d.ma_so_thue, '')), '[[:space:]]+', '', 'g'), '-', '')), '') IS NULL
        OR upper(replace(regexp_replace(btrim(COALESCE(d.ma_so_thue, '')), '[[:space:]]+', '', 'g'), '-', '')) = normalized_tax
      )
  ) THEN
    RAISE unique_violation USING
      CONSTRAINT = 'uq_doanh_nghiep_ten_chuan_hoa',
      MESSAGE = 'Doanh nghiệp này đã có trong hệ thống.';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_reject_duplicate_company_name ON public.doanh_nghiep;
CREATE TRIGGER trg_reject_duplicate_company_name
  BEFORE INSERT OR UPDATE OF ten_doanh_nghiep, ma_so_thue
  ON public.doanh_nghiep
  FOR EACH ROW
  EXECUTE FUNCTION public.reject_duplicate_company_name();

COMMIT;
