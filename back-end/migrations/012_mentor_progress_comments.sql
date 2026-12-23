BEGIN;
SET LOCAL lock_timeout='5s';

ALTER TABLE tien_do_thuc_tap
  ADD COLUMN IF NOT EXISTS nhan_xet_mentor text,
  ADD COLUMN IF NOT EXISTS nguoi_nhan_xet_mentor_id bigint REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS ngay_nhan_xet_mentor timestamp without time zone;

COMMIT;
