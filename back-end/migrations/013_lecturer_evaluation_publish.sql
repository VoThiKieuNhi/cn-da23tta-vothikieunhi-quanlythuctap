BEGIN;
SET LOCAL lock_timeout='5s';

ALTER TABLE danh_gia_thuc_tap
  ADD COLUMN IF NOT EXISTS nguoi_cong_bo_id bigint REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS ngay_cong_bo timestamp without time zone;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='danh_gia_thuc_tap' AND column_name='cong_bo'
  ) THEN
    -- Existing results stay visible; only evaluations created after this migration need publication.
    ALTER TABLE danh_gia_thuc_tap ADD COLUMN cong_bo boolean NOT NULL DEFAULT true;
    ALTER TABLE danh_gia_thuc_tap ALTER COLUMN cong_bo SET DEFAULT false;
  END IF;
END $$;

COMMIT;
