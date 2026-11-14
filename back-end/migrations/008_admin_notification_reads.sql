BEGIN;
CREATE TABLE IF NOT EXISTS thong_bao_admin_da_doc (
  nguoi_dung_id bigint NOT NULL REFERENCES nguoi_dung(id) ON DELETE CASCADE,
  loai varchar(40) NOT NULL CHECK (loai IN ('REGISTRATION_PENDING','ASSIGNMENT_PENDING','INTERNSHIP_PERIOD_CLOSING')),
  tham_chieu_id bigint NOT NULL,
  ngay_doc timestamptz NOT NULL DEFAULT NOW(),
  PRIMARY KEY (nguoi_dung_id, loai, tham_chieu_id)
);
COMMIT;
