BEGIN;
SET LOCAL lock_timeout='5s';

CREATE TABLE IF NOT EXISTS thong_bao_nguoi_dung (
  id bigserial PRIMARY KEY,
  nguoi_dung_id bigint NOT NULL REFERENCES nguoi_dung(id) ON DELETE CASCADE,
  loai varchar(60) NOT NULL,
  khoa_su_kien varchar(220) NOT NULL,
  tieu_de varchar(255) NOT NULL,
  noi_dung text NOT NULL,
  duong_dan varchar(500),
  ngay_tao timestamptz NOT NULL DEFAULT NOW(),
  ngay_doc timestamptz,
  CONSTRAINT uq_thong_bao_nguoi_dung_su_kien UNIQUE (nguoi_dung_id, loai, khoa_su_kien)
);

CREATE INDEX IF NOT EXISTS ix_thong_bao_nguoi_dung_chua_doc
  ON thong_bao_nguoi_dung(nguoi_dung_id, ngay_tao DESC)
  WHERE ngay_doc IS NULL;

COMMIT;
