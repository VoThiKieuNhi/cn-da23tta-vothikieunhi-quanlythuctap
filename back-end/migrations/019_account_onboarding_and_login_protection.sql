BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE giang_vien
  ADD COLUMN IF NOT EXISTS ngay_sinh DATE,
  ADD COLUMN IF NOT EXISTS gioi_tinh VARCHAR(10);

ALTER TABLE nguoi_dung
  ADD COLUMN IF NOT EXISTS must_change_password BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS failed_login_attempts SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS login_locked_until TIMESTAMPTZ;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid='public.nguoi_dung'::regclass AND conname='ck_nguoi_dung_failed_login_attempts') THEN
    ALTER TABLE nguoi_dung ADD CONSTRAINT ck_nguoi_dung_failed_login_attempts CHECK (failed_login_attempts BETWEEN 0 AND 10) NOT VALID;
  END IF;
END $$;

ALTER TABLE nguoi_dung VALIDATE CONSTRAINT ck_nguoi_dung_failed_login_attempts;

CREATE INDEX IF NOT EXISTS idx_nguoi_dung_login_locked_until
  ON nguoi_dung (login_locked_until) WHERE login_locked_until IS NOT NULL;

COMMIT;
