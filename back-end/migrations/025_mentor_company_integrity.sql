BEGIN;
SET LOCAL lock_timeout = '5s';

DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.dang_ky_thuc_tap dk
    JOIN public.can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
    WHERE dk.can_bo_huong_dan_id IS NOT NULL
      AND (dk.doanh_nghiep_id IS NULL OR cb.doanh_nghiep_id<>dk.doanh_nghiep_id)
  ) THEN
    RAISE EXCEPTION 'Existing internship registrations contain cross-company Mentor assignments; migration stopped without changing data.';
  END IF;
END $$;

CREATE UNIQUE INDEX IF NOT EXISTS uq_can_bo_huong_dan_id_company
  ON public.can_bo_huong_dan(id,doanh_nghiep_id);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid='public.dang_ky_thuc_tap'::regclass
      AND conname='fk_dang_ky_can_bo_same_company'
  ) THEN
    ALTER TABLE public.dang_ky_thuc_tap
      ADD CONSTRAINT fk_dang_ky_can_bo_same_company
      FOREIGN KEY (can_bo_huong_dan_id,doanh_nghiep_id)
      REFERENCES public.can_bo_huong_dan(id,doanh_nghiep_id)
      NOT VALID;
  END IF;
END $$;

ALTER TABLE public.dang_ky_thuc_tap
  VALIDATE CONSTRAINT fk_dang_ky_can_bo_same_company;

CREATE OR REPLACE FUNCTION public.validate_registration_company_mentor()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  mentor_company_id bigint;
  mentor_active boolean;
  account_role text;
  account_active boolean;
BEGIN
  IF NEW.can_bo_huong_dan_id IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT cb.doanh_nghiep_id,cb.dang_hoat_dong,nd.vai_tro,nd.dang_hoat_dong
  INTO mentor_company_id,mentor_active,account_role,account_active
  FROM public.can_bo_huong_dan cb
  JOIN public.nguoi_dung nd ON nd.id=cb.nguoi_dung_id
  WHERE cb.id=NEW.can_bo_huong_dan_id
  FOR SHARE OF cb,nd;

  IF NOT FOUND
    OR NEW.doanh_nghiep_id IS NULL
    OR mentor_company_id<>NEW.doanh_nghiep_id
    OR mentor_active IS DISTINCT FROM true
    OR account_role IS DISTINCT FROM 'MENTOR'
    OR account_active IS DISTINCT FROM true
  THEN
    RAISE EXCEPTION 'The assigned Mentor must be an active Mentor account belonging to the registration company.'
      USING ERRCODE='23514',CONSTRAINT='ck_dang_ky_active_company_mentor';
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validate_registration_company_mentor
  ON public.dang_ky_thuc_tap;
CREATE TRIGGER trg_validate_registration_company_mentor
  BEFORE INSERT OR UPDATE OF can_bo_huong_dan_id,doanh_nghiep_id
  ON public.dang_ky_thuc_tap
  FOR EACH ROW
  EXECUTE FUNCTION public.validate_registration_company_mentor();

COMMIT;
