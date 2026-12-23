BEGIN;
SET LOCAL lock_timeout='5s';

-- Keep all existing assessment rows, but allow a new assigned mentor to submit
-- their own assessment without replacing the previous mentor's record.
ALTER TABLE danh_gia_mentor
  DROP CONSTRAINT IF EXISTS danh_gia_mentor_dang_ky_thuc_tap_id_key;

CREATE UNIQUE INDEX IF NOT EXISTS uq_danh_gia_mentor_registration_mentor
  ON danh_gia_mentor(dang_ky_thuc_tap_id, can_bo_huong_dan_id);
CREATE INDEX IF NOT EXISTS ix_danh_gia_mentor_registration_history
  ON danh_gia_mentor(dang_ky_thuc_tap_id, ngay_gui DESC, id DESC);

COMMIT;
