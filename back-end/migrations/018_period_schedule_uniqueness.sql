BEGIN;
SET LOCAL lock_timeout='5s';

DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.dot_thuc_tap
    GROUP BY hoc_ky, nam_hoc, ngay_bat_dau_thuc_tap, ngay_ket_thuc_thuc_tap
    HAVING COUNT(*) > 1
  ) THEN
    RAISE EXCEPTION 'Duplicate semester/year and internship date ranges exist; period uniqueness migration aborted.';
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid='public.dot_thuc_tap'::regclass AND conname='uq_dot_thuc_tap'
  ) THEN
    ALTER TABLE public.dot_thuc_tap DROP CONSTRAINT uq_dot_thuc_tap;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid='public.dot_thuc_tap'::regclass AND conname='uq_dot_thuc_tap_schedule'
  ) THEN
    ALTER TABLE public.dot_thuc_tap
      ADD CONSTRAINT uq_dot_thuc_tap_schedule
      UNIQUE (hoc_ky, nam_hoc, ngay_bat_dau_thuc_tap, ngay_ket_thuc_thuc_tap);
  END IF;
END $$;

COMMIT;
