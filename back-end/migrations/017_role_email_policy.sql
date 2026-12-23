BEGIN;
SET LOCAL lock_timeout='5s';

CREATE UNIQUE INDEX IF NOT EXISTS uq_nguoi_dung_email_lower
  ON nguoi_dung (lower(email));

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid='nguoi_dung'::regclass
      AND conname='ck_nguoi_dung_email_role'
  ) THEN
    ALTER TABLE nguoi_dung
      ADD CONSTRAINT ck_nguoi_dung_email_role
      CHECK (
        (vai_tro='MENTOR')
        OR (vai_tro='SINH_VIEN' AND lower(email) LIKE '%@st.tvu.edu.vn')
        OR (vai_tro IN ('ADMIN','GIANG_VIEN') AND lower(email) LIKE '%@tvu.edu.vn')
      ) NOT VALID;
  END IF;
END $$;

ALTER TABLE nguoi_dung VALIDATE CONSTRAINT ck_nguoi_dung_email_role;

COMMIT;
