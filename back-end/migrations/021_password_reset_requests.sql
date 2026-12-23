BEGIN;
SET LOCAL lock_timeout = '5s';

ALTER TABLE nguoi_dung
  ADD COLUMN IF NOT EXISTS must_change_password BOOLEAN NOT NULL DEFAULT false;

CREATE TABLE IF NOT EXISTS password_reset_requests (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES nguoi_dung(id),
  email VARCHAR(254) NOT NULL,
  vai_tro VARCHAR(20) NOT NULL CHECK (vai_tro IN ('SINH_VIEN', 'GIANG_VIEN', 'MENTOR')),
  trang_thai VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (trang_thai IN ('pending', 'resolved', 'rejected')),
  ngay_yeu_cau TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ngay_xu_ly TIMESTAMPTZ,
  admin_id BIGINT REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  ghi_chu TEXT CHECK (ghi_chu IS NULL OR char_length(ghi_chu) <= 1000),
  CONSTRAINT ck_password_reset_resolution CHECK (
    (trang_thai = 'pending' AND ngay_xu_ly IS NULL AND admin_id IS NULL)
    OR (trang_thai IN ('resolved', 'rejected') AND ngay_xu_ly IS NOT NULL AND admin_id IS NOT NULL)
  )
);

CREATE UNIQUE INDEX IF NOT EXISTS uq_password_reset_pending_user
  ON password_reset_requests (user_id) WHERE trang_thai = 'pending';
CREATE INDEX IF NOT EXISTS ix_password_reset_status_date
  ON password_reset_requests (trang_thai, ngay_yeu_cau DESC);
CREATE INDEX IF NOT EXISTS ix_password_reset_user_date
  ON password_reset_requests (user_id, ngay_yeu_cau DESC);

COMMIT;
