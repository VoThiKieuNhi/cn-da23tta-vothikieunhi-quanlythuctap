BEGIN;
SET LOCAL lock_timeout='5s';

ALTER TABLE doanh_nghiep
  ADD COLUMN IF NOT EXISTS ma_so_thue varchar(30),
  ADD COLUMN IF NOT EXISTS website varchar(255),
  ADD COLUMN IF NOT EXISTS dang_hoat_dong boolean NOT NULL DEFAULT true;

ALTER TABLE can_bo_huong_dan
  ADD COLUMN IF NOT EXISTS nguoi_dung_id bigint REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS dang_hoat_dong boolean NOT NULL DEFAULT true;
CREATE UNIQUE INDEX IF NOT EXISTS uq_can_bo_huong_dan_nguoi_dung
  ON can_bo_huong_dan(nguoi_dung_id) WHERE nguoi_dung_id IS NOT NULL;

ALTER TABLE dang_ky_thuc_tap
  ALTER COLUMN doanh_nghiep_id DROP NOT NULL,
  ALTER COLUMN can_bo_huong_dan_id DROP NOT NULL,
  ADD COLUMN IF NOT EXISTS hinh_thuc varchar(30) NOT NULL DEFAULT 'DOANH_NGHIEP_LIEN_KET',
  ADD COLUMN IF NOT EXISTS trang_thai_kiem_duyet varchar(30),
  ADD COLUMN IF NOT EXISTS ten_doanh_nghiep_tu_tim varchar(200),
  ADD COLUMN IF NOT EXISTS dia_chi_doanh_nghiep_tu_tim text,
  ADD COLUMN IF NOT EXISTS lien_he_doanh_nghiep_tu_tim varchar(255),
  ADD COLUMN IF NOT EXISTS ten_nguoi_huong_dan_tu_tim varchar(150),
  ADD COLUMN IF NOT EXISTS chuc_vu_nguoi_huong_dan_tu_tim varchar(100),
  ADD COLUMN IF NOT EXISTS email_nguoi_huong_dan_tu_tim varchar(150),
  ADD COLUMN IF NOT EXISTS sdt_nguoi_huong_dan_tu_tim varchar(20),
  ADD COLUMN IF NOT EXISTS noi_dung_cong_viec_du_kien text,
  ADD COLUMN IF NOT EXISTS ten_file_xac_nhan varchar(255),
  ADD COLUMN IF NOT EXISTS duong_dan_file_xac_nhan varchar(500),
  ADD COLUMN IF NOT EXISTS ly_do_kiem_duyet text,
  ADD COLUMN IF NOT EXISTS nguoi_kiem_duyet_id bigint REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS ngay_kiem_duyet timestamp without time zone;
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='ck_dang_ky_hinh_thuc') THEN
    ALTER TABLE dang_ky_thuc_tap ADD CONSTRAINT ck_dang_ky_hinh_thuc
      CHECK (hinh_thuc IN ('DOANH_NGHIEP_LIEN_KET','TU_TIM_DOANH_NGHIEP')) NOT VALID;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname='ck_dang_ky_kiem_duyet') THEN
    ALTER TABLE dang_ky_thuc_tap ADD CONSTRAINT ck_dang_ky_kiem_duyet
      CHECK (trang_thai_kiem_duyet IS NULL OR trang_thai_kiem_duyet IN ('CHO_KIEM_DUYET','CAN_BO_SUNG','DA_DUYET','TU_CHOI')) NOT VALID;
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS tai_lieu_bieu_mau (
  id bigserial PRIMARY KEY,
  ten_tai_lieu varchar(255) NOT NULL,
  mo_ta text,
  loai_tai_lieu varchar(40) NOT NULL,
  doi_tuong varchar(30) NOT NULL DEFAULT 'SINH_VIEN',
  dot_thuc_tap_id bigint REFERENCES dot_thuc_tap(id) ON DELETE SET NULL,
  phien_ban integer NOT NULL DEFAULT 1 CHECK (phien_ban > 0),
  ten_file varchar(255) NOT NULL,
  duong_dan_file varchar(500) NOT NULL,
  cong_bo boolean NOT NULL DEFAULT false,
  nguoi_tao_id bigint REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  ngay_tao timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ngay_cap_nhat timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_tai_lieu_doi_tuong CHECK (doi_tuong IN ('SINH_VIEN','GIANG_VIEN','MENTOR','TAT_CA'))
);
CREATE INDEX IF NOT EXISTS ix_tai_lieu_cong_bo_loai ON tai_lieu_bieu_mau(cong_bo,loai_tai_lieu);

CREATE TABLE IF NOT EXISTS ho_so_tai_lieu_sinh_vien (
  id bigserial PRIMARY KEY,
  sinh_vien_id bigint NOT NULL REFERENCES sinh_vien(id) ON DELETE CASCADE,
  dot_thuc_tap_id bigint NOT NULL REFERENCES dot_thuc_tap(id) ON DELETE RESTRICT,
  dang_ky_thuc_tap_id bigint REFERENCES dang_ky_thuc_tap(id) ON DELETE SET NULL,
  tai_lieu_bieu_mau_id bigint REFERENCES tai_lieu_bieu_mau(id) ON DELETE SET NULL,
  loai_tai_lieu varchar(40) NOT NULL,
  ten_file varchar(255) NOT NULL,
  duong_dan_file varchar(500) NOT NULL,
  trang_thai varchar(30) NOT NULL DEFAULT 'DA_NOP',
  nguoi_kiem_tra_id bigint REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  nhan_xet text,
  ngay_nop timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ngay_cap_nhat timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_ho_so_tai_lieu_trang_thai CHECK (trang_thai IN ('CHUA_NOP','DA_NOP','CHO_KIEM_TRA','DA_DUYET','CAN_BO_SUNG','TU_CHOI'))
);
CREATE INDEX IF NOT EXISTS ix_ho_so_tai_lieu_sinh_vien ON ho_so_tai_lieu_sinh_vien(sinh_vien_id,dot_thuc_tap_id,ngay_nop DESC);

CREATE TABLE IF NOT EXISTS danh_gia_mentor (
  id bigserial PRIMARY KEY,
  dang_ky_thuc_tap_id bigint NOT NULL UNIQUE REFERENCES dang_ky_thuc_tap(id) ON DELETE CASCADE,
  can_bo_huong_dan_id bigint NOT NULL REFERENCES can_bo_huong_dan(id) ON DELETE RESTRICT,
  du_thao jsonb NOT NULL DEFAULT '{}'::jsonb,
  trang_thai varchar(20) NOT NULL DEFAULT 'DRAFT',
  cong_bo boolean NOT NULL DEFAULT false,
  nhan_xet_chung text,
  nguoi_gui_id bigint REFERENCES nguoi_dung(id) ON DELETE SET NULL,
  ngay_gui timestamp without time zone,
  ngay_tao timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ngay_cap_nhat timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_danh_gia_mentor_trang_thai CHECK (trang_thai IN ('DRAFT','SUBMITTED'))
);

COMMIT;
