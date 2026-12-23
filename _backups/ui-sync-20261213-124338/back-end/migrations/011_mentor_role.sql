BEGIN;
SET LOCAL lock_timeout='5s';

ALTER TABLE nguoi_dung
  DROP CONSTRAINT IF EXISTS nguoi_dung_vai_tro_check;

ALTER TABLE nguoi_dung
  ADD CONSTRAINT nguoi_dung_vai_tro_check
  CHECK (vai_tro IN ('ADMIN', 'SINH_VIEN', 'GIANG_VIEN', 'MENTOR')) NOT VALID;

ALTER TABLE nguoi_dung
  VALIDATE CONSTRAINT nguoi_dung_vai_tro_check;

COMMIT;
