BEGIN;
SET LOCAL lock_timeout='5s';

ALTER TABLE bao_cao_thuc_tap
  ADD COLUMN IF NOT EXISTS kich_thuoc_bytes bigint;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid='bao_cao_thuc_tap'::regclass AND conname='ck_bao_cao_kich_thuoc_bytes'
  ) THEN
    ALTER TABLE bao_cao_thuc_tap ADD CONSTRAINT ck_bao_cao_kich_thuoc_bytes
      CHECK (kich_thuoc_bytes IS NULL OR kich_thuoc_bytes >= 0) NOT VALID;
  END IF;
END $$;

ALTER TABLE bao_cao_thuc_tap VALIDATE CONSTRAINT ck_bao_cao_kich_thuoc_bytes;

COMMIT;
