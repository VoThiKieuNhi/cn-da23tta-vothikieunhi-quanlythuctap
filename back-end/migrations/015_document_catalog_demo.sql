BEGIN;
SET LOCAL lock_timeout='5s';

ALTER TABLE tai_lieu_bieu_mau
  ADD COLUMN IF NOT EXISTS ma_seed varchar(80),
  ADD COLUMN IF NOT EXISTS ngay_cong_bo timestamptz,
  ADD COLUMN IF NOT EXISTS kich_thuoc_bytes bigint;

CREATE UNIQUE INDEX IF NOT EXISTS uq_tai_lieu_bieu_mau_ma_seed
  ON tai_lieu_bieu_mau(ma_seed);

UPDATE tai_lieu_bieu_mau
SET ngay_cong_bo = COALESCE(ngay_cong_bo, ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh')
WHERE cong_bo = true AND ngay_cong_bo IS NULL;

COMMIT;
