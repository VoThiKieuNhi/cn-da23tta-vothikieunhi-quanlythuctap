--
-- PostgreSQL database dump
--

\restrict bLwxZI7Qk9zglu38JDkmjGCtJMIEvgrgXqStKKXDnldTyfPqxnd4pRwptGN8koM

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: cap_nhat_thoi_gian(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cap_nhat_thoi_gian() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.ngay_cap_nhat = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


--
-- Name: reject_duplicate_company_name(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.reject_duplicate_company_name() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  normalized_name text;
  normalized_tax text;
BEGIN
  normalized_name := lower(regexp_replace(btrim(NEW.ten_doanh_nghiep), '[[:space:]]+', ' ', 'g'));
  normalized_tax := NULLIF(upper(replace(regexp_replace(btrim(COALESCE(NEW.ma_so_thue, '')), '[[:space:]]+', '', 'g'), '-', '')), '');

  -- Serialize same-name writes so concurrent Admin requests cannot both pass
  -- the check. Distinct, non-empty tax IDs are treated as separate entities.
  PERFORM pg_advisory_xact_lock(hashtextextended('company-name:' || normalized_name, 0));

  IF EXISTS (
    SELECT 1
    FROM public.doanh_nghiep d
    WHERE lower(regexp_replace(btrim(d.ten_doanh_nghiep), '[[:space:]]+', ' ', 'g')) = normalized_name
      AND d.id IS DISTINCT FROM NEW.id
      AND (
        normalized_tax IS NULL
        OR NULLIF(upper(replace(regexp_replace(btrim(COALESCE(d.ma_so_thue, '')), '[[:space:]]+', '', 'g'), '-', '')), '') IS NULL
        OR upper(replace(regexp_replace(btrim(COALESCE(d.ma_so_thue, '')), '[[:space:]]+', '', 'g'), '-', '')) = normalized_tax
      )
  ) THEN
    RAISE unique_violation USING
      CONSTRAINT = 'uq_doanh_nghiep_ten_chuan_hoa',
      MESSAGE = 'Doanh nghiệp này đã có trong hệ thống.';
  END IF;

  RETURN NEW;
END;
$$;


--
-- Name: validate_registration_company_mentor(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_registration_company_mentor() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  mentor_company_id bigint;
  mentor_active boolean;
  account_role text;
  account_active boolean;
BEGIN
  IF NEW.can_bo_huong_dan_id IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT cb.doanh_nghiep_id,cb.dang_hoat_dong,nd.vai_tro,nd.dang_hoat_dong
  INTO mentor_company_id,mentor_active,account_role,account_active
  FROM public.can_bo_huong_dan cb
  JOIN public.nguoi_dung nd ON nd.id=cb.nguoi_dung_id
  WHERE cb.id=NEW.can_bo_huong_dan_id
  FOR SHARE OF cb,nd;

  IF NOT FOUND
    OR NEW.doanh_nghiep_id IS NULL
    OR mentor_company_id<>NEW.doanh_nghiep_id
    OR mentor_active IS DISTINCT FROM true
    OR account_role IS DISTINCT FROM 'MENTOR'
    OR account_active IS DISTINCT FROM true
  THEN
    RAISE EXCEPTION 'The assigned Mentor must be an active Mentor account belonging to the registration company.'
      USING ERRCODE='23514',CONSTRAINT='ck_dang_ky_active_company_mentor';
  END IF;

  RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: bao_cao_thuc_tap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bao_cao_thuc_tap (
    id bigint NOT NULL,
    dang_ky_thuc_tap_id bigint NOT NULL,
    ten_bao_cao character varying(255) NOT NULL,
    ten_file character varying(255) NOT NULL,
    duong_dan_file text NOT NULL,
    ngay_nop timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    trang_thai character varying(30) DEFAULT 'DA_NOP'::character varying NOT NULL,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    nhan_xet_giang_vien text,
    kich_thuoc_bytes bigint,
    CONSTRAINT bao_cao_thuc_tap_trang_thai_check CHECK (((trang_thai)::text = ANY ((ARRAY['DA_NOP'::character varying, 'CAN_CHINH_SUA'::character varying, 'DA_DUYET'::character varying])::text[]))),
    CONSTRAINT ck_bao_cao_kich_thuoc_bytes CHECK (((kich_thuoc_bytes IS NULL) OR (kich_thuoc_bytes >= 0)))
);


--
-- Name: bao_cao_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.bao_cao_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bao_cao_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.bao_cao_thuc_tap_id_seq OWNED BY public.bao_cao_thuc_tap.id;


--
-- Name: can_bo_huong_dan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.can_bo_huong_dan (
    id bigint NOT NULL,
    doanh_nghiep_id bigint NOT NULL,
    ho_ten character varying(150) NOT NULL,
    chuc_vu character varying(100),
    email character varying(150),
    so_dien_thoai character varying(20),
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    nguoi_dung_id bigint,
    dang_hoat_dong boolean DEFAULT true NOT NULL,
    la_mac_dinh boolean DEFAULT false NOT NULL
);


--
-- Name: can_bo_huong_dan_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.can_bo_huong_dan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: can_bo_huong_dan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.can_bo_huong_dan_id_seq OWNED BY public.can_bo_huong_dan.id;


--
-- Name: dang_ky_thuc_tap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dang_ky_thuc_tap (
    id bigint NOT NULL,
    sinh_vien_id bigint NOT NULL,
    dot_thuc_tap_id bigint NOT NULL,
    doanh_nghiep_id bigint,
    can_bo_huong_dan_id bigint,
    vi_tri_thuc_tap character varying(200),
    ngay_bat_dau date NOT NULL,
    ngay_ket_thuc date NOT NULL,
    trang_thai character varying(30) DEFAULT 'CHO_DUYET'::character varying NOT NULL,
    ly_do_tu_choi text,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    hinh_thuc character varying(30) DEFAULT 'DOANH_NGHIEP_LIEN_KET'::character varying NOT NULL,
    trang_thai_kiem_duyet character varying(30),
    ten_doanh_nghiep_tu_tim character varying(200),
    dia_chi_doanh_nghiep_tu_tim text,
    lien_he_doanh_nghiep_tu_tim character varying(255),
    ten_nguoi_huong_dan_tu_tim character varying(150),
    chuc_vu_nguoi_huong_dan_tu_tim character varying(100),
    email_nguoi_huong_dan_tu_tim character varying(150),
    sdt_nguoi_huong_dan_tu_tim character varying(20),
    noi_dung_cong_viec_du_kien text,
    ten_file_xac_nhan character varying(255),
    duong_dan_file_xac_nhan character varying(500),
    ly_do_kiem_duyet text,
    nguoi_kiem_duyet_id bigint,
    ngay_kiem_duyet timestamp without time zone,
    CONSTRAINT ck_dang_ky_ngay CHECK ((ngay_bat_dau <= ngay_ket_thuc)),
    CONSTRAINT dang_ky_thuc_tap_trang_thai_check CHECK (((trang_thai)::text = ANY ((ARRAY['CHO_DUYET'::character varying, 'DA_DUYET'::character varying, 'TU_CHOI'::character varying, 'DANG_THUC_TAP'::character varying, 'HOAN_THANH'::character varying])::text[])))
);


--
-- Name: dang_ky_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dang_ky_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dang_ky_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dang_ky_thuc_tap_id_seq OWNED BY public.dang_ky_thuc_tap.id;


--
-- Name: danh_gia_mentor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.danh_gia_mentor (
    id bigint NOT NULL,
    dang_ky_thuc_tap_id bigint NOT NULL,
    can_bo_huong_dan_id bigint NOT NULL,
    du_thao jsonb DEFAULT '{}'::jsonb NOT NULL,
    trang_thai character varying(20) DEFAULT 'DRAFT'::character varying NOT NULL,
    cong_bo boolean DEFAULT false NOT NULL,
    nhan_xet_chung text,
    nguoi_gui_id bigint,
    ngay_gui timestamp without time zone,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_danh_gia_mentor_trang_thai CHECK (((trang_thai)::text = ANY ((ARRAY['DRAFT'::character varying, 'SUBMITTED'::character varying])::text[])))
);


--
-- Name: danh_gia_mentor_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.danh_gia_mentor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: danh_gia_mentor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.danh_gia_mentor_id_seq OWNED BY public.danh_gia_mentor.id;


--
-- Name: danh_gia_thuc_tap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.danh_gia_thuc_tap (
    id bigint NOT NULL,
    dang_ky_thuc_tap_id bigint NOT NULL,
    giang_vien_id bigint NOT NULL,
    diem_chuyen_mon numeric(4,2),
    diem_thai_do numeric(4,2),
    diem_bao_cao numeric(4,2),
    diem_tong numeric(4,2),
    nhan_xet text,
    ngay_danh_gia timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    cong_bo boolean DEFAULT false NOT NULL,
    nguoi_cong_bo_id bigint,
    ngay_cong_bo timestamp without time zone,
    CONSTRAINT danh_gia_thuc_tap_diem_bao_cao_check CHECK (((diem_bao_cao >= (0)::numeric) AND (diem_bao_cao <= (10)::numeric))),
    CONSTRAINT danh_gia_thuc_tap_diem_chuyen_mon_check CHECK (((diem_chuyen_mon >= (0)::numeric) AND (diem_chuyen_mon <= (10)::numeric))),
    CONSTRAINT danh_gia_thuc_tap_diem_thai_do_check CHECK (((diem_thai_do >= (0)::numeric) AND (diem_thai_do <= (10)::numeric))),
    CONSTRAINT danh_gia_thuc_tap_diem_tong_check CHECK (((diem_tong >= (0)::numeric) AND (diem_tong <= (10)::numeric)))
);


--
-- Name: danh_gia_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.danh_gia_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: danh_gia_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.danh_gia_thuc_tap_id_seq OWNED BY public.danh_gia_thuc_tap.id;


--
-- Name: danh_muc_giang_vien_tvu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.danh_muc_giang_vien_tvu (
    id bigint NOT NULL,
    khoa_don_vi character varying(255) NOT NULL,
    ho_ten character varying(255) NOT NULL,
    hoc_vi character varying(50),
    chuc_vu character varying(120),
    linh_vuc text,
    nguon_url text,
    dang_hoat_dong boolean DEFAULT true NOT NULL,
    ngay_tao timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: danh_muc_giang_vien_tvu_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.danh_muc_giang_vien_tvu_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: danh_muc_giang_vien_tvu_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.danh_muc_giang_vien_tvu_id_seq OWNED BY public.danh_muc_giang_vien_tvu.id;


--
-- Name: doanh_nghiep; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.doanh_nghiep (
    id bigint NOT NULL,
    ten_doanh_nghiep character varying(200) NOT NULL,
    dia_chi text NOT NULL,
    so_dien_thoai character varying(20),
    email character varying(150),
    linh_vuc_hoat_dong character varying(200),
    nguoi_dai_dien character varying(150),
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ma_so_thue character varying(30),
    website character varying(255),
    dang_hoat_dong boolean DEFAULT true NOT NULL
);


--
-- Name: doanh_nghiep_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.doanh_nghiep_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: doanh_nghiep_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.doanh_nghiep_id_seq OWNED BY public.doanh_nghiep.id;


--
-- Name: dot_thuc_tap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dot_thuc_tap (
    id bigint NOT NULL,
    hoc_ky character varying(30) NOT NULL,
    nam_hoc character varying(30) NOT NULL,
    ngay_bat_dau_dang_ky timestamp with time zone NOT NULL,
    ngay_ket_thuc_dang_ky timestamp with time zone NOT NULL,
    ngay_bat_dau_thuc_tap date NOT NULL,
    ngay_ket_thuc_thuc_tap date NOT NULL,
    trang_thai character varying(30) DEFAULT 'SAP_MO'::character varying NOT NULL,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_dot_ngay_dang_ky CHECK ((ngay_bat_dau_dang_ky <= ngay_ket_thuc_dang_ky)),
    CONSTRAINT ck_dot_ngay_thuc_tap CHECK ((ngay_bat_dau_thuc_tap <= ngay_ket_thuc_thuc_tap)),
    CONSTRAINT dot_thuc_tap_trang_thai_check CHECK (((trang_thai)::text = ANY ((ARRAY['SAP_MO'::character varying, 'DANG_MO_DANG_KY'::character varying, 'CHO_BAT_DAU'::character varying, 'DANG_THUC_TAP'::character varying, 'DA_KET_THUC'::character varying])::text[])))
);


--
-- Name: dot_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dot_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dot_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dot_thuc_tap_id_seq OWNED BY public.dot_thuc_tap.id;


--
-- Name: dot_thuc_tap_nganh; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dot_thuc_tap_nganh (
    id bigint NOT NULL,
    dot_thuc_tap_id bigint NOT NULL,
    nganh_hoc_id bigint NOT NULL
);


--
-- Name: TABLE dot_thuc_tap_nganh; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.dot_thuc_tap_nganh IS 'Không có dòng cho một đợt nghĩa là áp dụng tất cả ngành.';


--
-- Name: dot_thuc_tap_nganh_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dot_thuc_tap_nganh_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dot_thuc_tap_nganh_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dot_thuc_tap_nganh_id_seq OWNED BY public.dot_thuc_tap_nganh.id;


--
-- Name: giang_vien; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.giang_vien (
    id bigint NOT NULL,
    nguoi_dung_id bigint NOT NULL,
    ma_giang_vien character varying(30) NOT NULL,
    ho_ten character varying(150) NOT NULL,
    so_dien_thoai character varying(20),
    bo_mon character varying(150),
    hoc_vi character varying(100),
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    danh_muc_giang_vien_id bigint,
    chuc_vu character varying(120),
    linh_vuc text,
    ngay_sinh date,
    gioi_tinh character varying(10)
);


--
-- Name: giang_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.giang_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: giang_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.giang_vien_id_seq OWNED BY public.giang_vien.id;


--
-- Name: ho_so_tai_lieu_sinh_vien; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ho_so_tai_lieu_sinh_vien (
    id bigint NOT NULL,
    sinh_vien_id bigint NOT NULL,
    dot_thuc_tap_id bigint NOT NULL,
    dang_ky_thuc_tap_id bigint,
    tai_lieu_bieu_mau_id bigint,
    loai_tai_lieu character varying(40) NOT NULL,
    ten_file character varying(255) NOT NULL,
    duong_dan_file character varying(500) NOT NULL,
    trang_thai character varying(30) DEFAULT 'DA_NOP'::character varying NOT NULL,
    nguoi_kiem_tra_id bigint,
    nhan_xet text,
    ngay_nop timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_ho_so_tai_lieu_trang_thai CHECK (((trang_thai)::text = ANY ((ARRAY['CHUA_NOP'::character varying, 'DA_NOP'::character varying, 'CHO_KIEM_TRA'::character varying, 'DA_DUYET'::character varying, 'CAN_BO_SUNG'::character varying, 'TU_CHOI'::character varying])::text[])))
);


--
-- Name: ho_so_tai_lieu_sinh_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ho_so_tai_lieu_sinh_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ho_so_tai_lieu_sinh_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ho_so_tai_lieu_sinh_vien_id_seq OWNED BY public.ho_so_tai_lieu_sinh_vien.id;


--
-- Name: lop_hoc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lop_hoc (
    id bigint NOT NULL,
    ma_lop character varying(50) NOT NULL,
    nganh_id bigint NOT NULL,
    khoa_nhap_hoc smallint,
    dang_hoat_dong boolean DEFAULT true NOT NULL,
    ghi_chu text,
    nguon text,
    ngay_tao timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: lop_hoc_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lop_hoc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lop_hoc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lop_hoc_id_seq OWNED BY public.lop_hoc.id;


--
-- Name: ma_mssv_nganh; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ma_mssv_nganh (
    id bigint NOT NULL,
    nganh_id bigint NOT NULL,
    khoa_nhap_hoc smallint NOT NULL,
    prefix_mssv character varying(4) NOT NULL,
    xac_minh boolean DEFAULT false NOT NULL,
    ghi_chu text,
    nguon text,
    ngay_tao timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT ck_prefix_mssv_4_so CHECK (((prefix_mssv)::text ~ '^\d{4}$'::text))
);


--
-- Name: ma_mssv_nganh_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ma_mssv_nganh_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ma_mssv_nganh_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ma_mssv_nganh_id_seq OWNED BY public.ma_mssv_nganh.id;


--
-- Name: nganh_hoc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.nganh_hoc (
    id bigint NOT NULL,
    ma_nganh character varying(20) NOT NULL,
    ten_nganh character varying(255) NOT NULL,
    nhom_nganh character varying(255),
    ma_viet_tat_lop character varying(50),
    prefix_mssv_mac_dinh character varying(4),
    ghi_chu_lop text,
    ghi_chu_mssv text,
    nguon_lop text,
    nguon_mssv text,
    dang_hoat_dong boolean DEFAULT true NOT NULL,
    ngay_tao timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: nganh_hoc_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.nganh_hoc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: nganh_hoc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.nganh_hoc_id_seq OWNED BY public.nganh_hoc.id;


--
-- Name: nguoi_dung; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.nguoi_dung (
    id bigint NOT NULL,
    email character varying(150) NOT NULL,
    mat_khau_hash character varying(255) NOT NULL,
    vai_tro character varying(20) NOT NULL,
    dang_hoat_dong boolean DEFAULT true NOT NULL,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    must_change_password boolean DEFAULT false NOT NULL,
    failed_login_attempts smallint DEFAULT 0 NOT NULL,
    login_locked_until timestamp with time zone,
    CONSTRAINT ck_nguoi_dung_email_role CHECK ((((vai_tro)::text = 'MENTOR'::text) OR (((vai_tro)::text = 'SINH_VIEN'::text) AND (lower((email)::text) ~~ '%@st.tvu.edu.vn'::text)) OR (((vai_tro)::text = ANY ((ARRAY['ADMIN'::character varying, 'GIANG_VIEN'::character varying])::text[])) AND (lower((email)::text) ~~ '%@tvu.edu.vn'::text)))),
    CONSTRAINT ck_nguoi_dung_failed_login_attempts CHECK (((failed_login_attempts >= 0) AND (failed_login_attempts <= 10))),
    CONSTRAINT nguoi_dung_vai_tro_check CHECK (((vai_tro)::text = ANY ((ARRAY['ADMIN'::character varying, 'SINH_VIEN'::character varying, 'GIANG_VIEN'::character varying, 'MENTOR'::character varying])::text[])))
);


--
-- Name: nguoi_dung_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.nguoi_dung_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: nguoi_dung_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.nguoi_dung_id_seq OWNED BY public.nguoi_dung.id;


--
-- Name: password_reset_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_reset_requests (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    email character varying(254) NOT NULL,
    vai_tro character varying(20) NOT NULL,
    trang_thai character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    ngay_yeu_cau timestamp with time zone DEFAULT now() NOT NULL,
    ngay_xu_ly timestamp with time zone,
    admin_id bigint,
    ghi_chu text,
    CONSTRAINT ck_password_reset_resolution CHECK (((((trang_thai)::text = 'pending'::text) AND (ngay_xu_ly IS NULL) AND (admin_id IS NULL)) OR (((trang_thai)::text = ANY ((ARRAY['resolved'::character varying, 'rejected'::character varying])::text[])) AND (ngay_xu_ly IS NOT NULL) AND (admin_id IS NOT NULL)))),
    CONSTRAINT password_reset_requests_ghi_chu_check CHECK (((ghi_chu IS NULL) OR (char_length(ghi_chu) <= 1000))),
    CONSTRAINT password_reset_requests_trang_thai_check CHECK (((trang_thai)::text = ANY ((ARRAY['pending'::character varying, 'resolved'::character varying, 'rejected'::character varying])::text[]))),
    CONSTRAINT password_reset_requests_vai_tro_check CHECK (((vai_tro)::text = ANY ((ARRAY['SINH_VIEN'::character varying, 'GIANG_VIEN'::character varying, 'MENTOR'::character varying])::text[])))
);


--
-- Name: password_reset_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.password_reset_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: password_reset_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.password_reset_requests_id_seq OWNED BY public.password_reset_requests.id;


--
-- Name: phan_cong_giang_vien; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.phan_cong_giang_vien (
    id bigint NOT NULL,
    dang_ky_thuc_tap_id bigint NOT NULL,
    giang_vien_id bigint NOT NULL,
    ngay_phan_cong timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ghi_chu text
);


--
-- Name: phan_cong_giang_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.phan_cong_giang_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: phan_cong_giang_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.phan_cong_giang_vien_id_seq OWNED BY public.phan_cong_giang_vien.id;


--
-- Name: sinh_vien; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sinh_vien (
    id bigint NOT NULL,
    nguoi_dung_id bigint NOT NULL,
    ma_sinh_vien character varying(30) NOT NULL,
    ho_ten character varying(150) NOT NULL,
    ngay_sinh date,
    gioi_tinh character varying(10),
    so_dien_thoai character varying(20),
    lop character varying(50),
    nganh character varying(150),
    khoa_hoc character varying(50),
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT sinh_vien_gioi_tinh_check CHECK (((gioi_tinh)::text = ANY ((ARRAY['NAM'::character varying, 'NU'::character varying, 'KHAC'::character varying])::text[])))
);


--
-- Name: sinh_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sinh_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sinh_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sinh_vien_id_seq OWNED BY public.sinh_vien.id;


--
-- Name: tai_lieu_bieu_mau; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tai_lieu_bieu_mau (
    id bigint NOT NULL,
    ten_tai_lieu character varying(255) NOT NULL,
    mo_ta text,
    loai_tai_lieu character varying(40) NOT NULL,
    doi_tuong character varying(30) DEFAULT 'SINH_VIEN'::character varying NOT NULL,
    dot_thuc_tap_id bigint,
    phien_ban integer DEFAULT 1 NOT NULL,
    ten_file character varying(255) NOT NULL,
    duong_dan_file character varying(500) NOT NULL,
    cong_bo boolean DEFAULT false NOT NULL,
    nguoi_tao_id bigint,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ma_seed character varying(80),
    ngay_cong_bo timestamp with time zone,
    kich_thuoc_bytes bigint,
    CONSTRAINT ck_tai_lieu_doi_tuong CHECK (((doi_tuong)::text = ANY ((ARRAY['SINH_VIEN'::character varying, 'GIANG_VIEN'::character varying, 'MENTOR'::character varying, 'TAT_CA'::character varying])::text[]))),
    CONSTRAINT tai_lieu_bieu_mau_phien_ban_check CHECK ((phien_ban > 0))
);


--
-- Name: tai_lieu_bieu_mau_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tai_lieu_bieu_mau_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tai_lieu_bieu_mau_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tai_lieu_bieu_mau_id_seq OWNED BY public.tai_lieu_bieu_mau.id;


--
-- Name: thong_bao_admin_da_doc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.thong_bao_admin_da_doc (
    nguoi_dung_id bigint NOT NULL,
    loai character varying(40) NOT NULL,
    tham_chieu_id bigint NOT NULL,
    ngay_doc timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT thong_bao_admin_da_doc_loai_check CHECK (((loai)::text = ANY ((ARRAY['REGISTRATION_PENDING'::character varying, 'ASSIGNMENT_PENDING'::character varying, 'INTERNSHIP_PERIOD_CLOSING'::character varying, 'PASSWORD_RESET_REQUEST'::character varying])::text[])))
);


--
-- Name: thong_bao_nguoi_dung; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.thong_bao_nguoi_dung (
    id bigint NOT NULL,
    nguoi_dung_id bigint NOT NULL,
    loai character varying(60) NOT NULL,
    khoa_su_kien character varying(220) NOT NULL,
    tieu_de character varying(255) NOT NULL,
    noi_dung text NOT NULL,
    duong_dan character varying(500),
    ngay_tao timestamp with time zone DEFAULT now() NOT NULL,
    ngay_doc timestamp with time zone
);


--
-- Name: thong_bao_nguoi_dung_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.thong_bao_nguoi_dung_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: thong_bao_nguoi_dung_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.thong_bao_nguoi_dung_id_seq OWNED BY public.thong_bao_nguoi_dung.id;


--
-- Name: tien_do_thuc_tap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tien_do_thuc_tap (
    id bigint NOT NULL,
    dang_ky_thuc_tap_id bigint NOT NULL,
    so_tuan integer NOT NULL,
    tieu_de character varying(200) NOT NULL,
    noi_dung text NOT NULL,
    ngay_bao_cao date DEFAULT CURRENT_DATE NOT NULL,
    nhan_xet_giang_vien text,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ngay_cap_nhat timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    nhan_xet_mentor text,
    nguoi_nhan_xet_mentor_id bigint,
    ngay_nhan_xet_mentor timestamp without time zone,
    CONSTRAINT tien_do_thuc_tap_so_tuan_check CHECK ((so_tuan > 0))
);


--
-- Name: tien_do_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tien_do_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tien_do_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tien_do_thuc_tap_id_seq OWNED BY public.tien_do_thuc_tap.id;


--
-- Name: bao_cao_thuc_tap id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bao_cao_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.bao_cao_thuc_tap_id_seq'::regclass);


--
-- Name: can_bo_huong_dan id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.can_bo_huong_dan ALTER COLUMN id SET DEFAULT nextval('public.can_bo_huong_dan_id_seq'::regclass);


--
-- Name: dang_ky_thuc_tap id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.dang_ky_thuc_tap_id_seq'::regclass);


--
-- Name: danh_gia_mentor id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_mentor ALTER COLUMN id SET DEFAULT nextval('public.danh_gia_mentor_id_seq'::regclass);


--
-- Name: danh_gia_thuc_tap id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.danh_gia_thuc_tap_id_seq'::regclass);


--
-- Name: danh_muc_giang_vien_tvu id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_muc_giang_vien_tvu ALTER COLUMN id SET DEFAULT nextval('public.danh_muc_giang_vien_tvu_id_seq'::regclass);


--
-- Name: doanh_nghiep id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doanh_nghiep ALTER COLUMN id SET DEFAULT nextval('public.doanh_nghiep_id_seq'::regclass);


--
-- Name: dot_thuc_tap id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.dot_thuc_tap_id_seq'::regclass);


--
-- Name: dot_thuc_tap_nganh id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh ALTER COLUMN id SET DEFAULT nextval('public.dot_thuc_tap_nganh_id_seq'::regclass);


--
-- Name: giang_vien id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.giang_vien ALTER COLUMN id SET DEFAULT nextval('public.giang_vien_id_seq'::regclass);


--
-- Name: ho_so_tai_lieu_sinh_vien id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien ALTER COLUMN id SET DEFAULT nextval('public.ho_so_tai_lieu_sinh_vien_id_seq'::regclass);


--
-- Name: lop_hoc id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lop_hoc ALTER COLUMN id SET DEFAULT nextval('public.lop_hoc_id_seq'::regclass);


--
-- Name: ma_mssv_nganh id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ma_mssv_nganh ALTER COLUMN id SET DEFAULT nextval('public.ma_mssv_nganh_id_seq'::regclass);


--
-- Name: nganh_hoc id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nganh_hoc ALTER COLUMN id SET DEFAULT nextval('public.nganh_hoc_id_seq'::regclass);


--
-- Name: nguoi_dung id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nguoi_dung ALTER COLUMN id SET DEFAULT nextval('public.nguoi_dung_id_seq'::regclass);


--
-- Name: password_reset_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_requests ALTER COLUMN id SET DEFAULT nextval('public.password_reset_requests_id_seq'::regclass);


--
-- Name: phan_cong_giang_vien id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phan_cong_giang_vien ALTER COLUMN id SET DEFAULT nextval('public.phan_cong_giang_vien_id_seq'::regclass);


--
-- Name: sinh_vien id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sinh_vien ALTER COLUMN id SET DEFAULT nextval('public.sinh_vien_id_seq'::regclass);


--
-- Name: tai_lieu_bieu_mau id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau ALTER COLUMN id SET DEFAULT nextval('public.tai_lieu_bieu_mau_id_seq'::regclass);


--
-- Name: thong_bao_nguoi_dung id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung ALTER COLUMN id SET DEFAULT nextval('public.thong_bao_nguoi_dung_id_seq'::regclass);


--
-- Name: tien_do_thuc_tap id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tien_do_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.tien_do_thuc_tap_id_seq'::regclass);


--
-- Name: bao_cao_thuc_tap bao_cao_thuc_tap_dang_ky_thuc_tap_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bao_cao_thuc_tap
    ADD CONSTRAINT bao_cao_thuc_tap_dang_ky_thuc_tap_id_key UNIQUE (dang_ky_thuc_tap_id);


--
-- Name: bao_cao_thuc_tap bao_cao_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bao_cao_thuc_tap
    ADD CONSTRAINT bao_cao_thuc_tap_pkey PRIMARY KEY (id);


--
-- Name: can_bo_huong_dan can_bo_huong_dan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT can_bo_huong_dan_pkey PRIMARY KEY (id);


--
-- Name: dang_ky_thuc_tap ck_dang_ky_hinh_thuc; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.dang_ky_thuc_tap
    ADD CONSTRAINT ck_dang_ky_hinh_thuc CHECK (((hinh_thuc)::text = ANY ((ARRAY['DOANH_NGHIEP_LIEN_KET'::character varying, 'TU_TIM_DOANH_NGHIEP'::character varying])::text[]))) NOT VALID;


--
-- Name: dang_ky_thuc_tap ck_dang_ky_kiem_duyet; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.dang_ky_thuc_tap
    ADD CONSTRAINT ck_dang_ky_kiem_duyet CHECK (((trang_thai_kiem_duyet IS NULL) OR ((trang_thai_kiem_duyet)::text = ANY ((ARRAY['CHO_KIEM_DUYET'::character varying, 'CAN_BO_SUNG'::character varying, 'DA_DUYET'::character varying, 'TU_CHOI'::character varying])::text[])))) NOT VALID;


--
-- Name: dang_ky_thuc_tap dang_ky_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT dang_ky_thuc_tap_pkey PRIMARY KEY (id);


--
-- Name: danh_gia_mentor danh_gia_mentor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_pkey PRIMARY KEY (id);


--
-- Name: danh_gia_thuc_tap danh_gia_thuc_tap_dang_ky_thuc_tap_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT danh_gia_thuc_tap_dang_ky_thuc_tap_id_key UNIQUE (dang_ky_thuc_tap_id);


--
-- Name: danh_gia_thuc_tap danh_gia_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT danh_gia_thuc_tap_pkey PRIMARY KEY (id);


--
-- Name: danh_muc_giang_vien_tvu danh_muc_giang_vien_tvu_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_muc_giang_vien_tvu
    ADD CONSTRAINT danh_muc_giang_vien_tvu_pkey PRIMARY KEY (id);


--
-- Name: doanh_nghiep doanh_nghiep_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.doanh_nghiep
    ADD CONSTRAINT doanh_nghiep_pkey PRIMARY KEY (id);


--
-- Name: dot_thuc_tap_nganh dot_thuc_tap_nganh_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT dot_thuc_tap_nganh_pkey PRIMARY KEY (id);


--
-- Name: dot_thuc_tap dot_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap
    ADD CONSTRAINT dot_thuc_tap_pkey PRIMARY KEY (id);


--
-- Name: giang_vien giang_vien_ma_giang_vien_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_ma_giang_vien_key UNIQUE (ma_giang_vien);


--
-- Name: giang_vien giang_vien_nguoi_dung_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_nguoi_dung_id_key UNIQUE (nguoi_dung_id);


--
-- Name: giang_vien giang_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_pkey PRIMARY KEY (id);


--
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_pkey PRIMARY KEY (id);


--
-- Name: lop_hoc lop_hoc_ma_lop_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lop_hoc
    ADD CONSTRAINT lop_hoc_ma_lop_key UNIQUE (ma_lop);


--
-- Name: lop_hoc lop_hoc_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lop_hoc
    ADD CONSTRAINT lop_hoc_pkey PRIMARY KEY (id);


--
-- Name: ma_mssv_nganh ma_mssv_nganh_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ma_mssv_nganh
    ADD CONSTRAINT ma_mssv_nganh_pkey PRIMARY KEY (id);


--
-- Name: nganh_hoc nganh_hoc_ma_nganh_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nganh_hoc
    ADD CONSTRAINT nganh_hoc_ma_nganh_key UNIQUE (ma_nganh);


--
-- Name: nganh_hoc nganh_hoc_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nganh_hoc
    ADD CONSTRAINT nganh_hoc_pkey PRIMARY KEY (id);


--
-- Name: nguoi_dung nguoi_dung_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nguoi_dung
    ADD CONSTRAINT nguoi_dung_email_key UNIQUE (email);


--
-- Name: nguoi_dung nguoi_dung_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.nguoi_dung
    ADD CONSTRAINT nguoi_dung_pkey PRIMARY KEY (id);


--
-- Name: password_reset_requests password_reset_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_requests
    ADD CONSTRAINT password_reset_requests_pkey PRIMARY KEY (id);


--
-- Name: phan_cong_giang_vien phan_cong_giang_vien_dang_ky_thuc_tap_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT phan_cong_giang_vien_dang_ky_thuc_tap_id_key UNIQUE (dang_ky_thuc_tap_id);


--
-- Name: phan_cong_giang_vien phan_cong_giang_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT phan_cong_giang_vien_pkey PRIMARY KEY (id);


--
-- Name: sinh_vien sinh_vien_ma_sinh_vien_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_ma_sinh_vien_key UNIQUE (ma_sinh_vien);


--
-- Name: sinh_vien sinh_vien_nguoi_dung_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_nguoi_dung_id_key UNIQUE (nguoi_dung_id);


--
-- Name: sinh_vien sinh_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_pkey PRIMARY KEY (id);


--
-- Name: tai_lieu_bieu_mau tai_lieu_bieu_mau_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau
    ADD CONSTRAINT tai_lieu_bieu_mau_pkey PRIMARY KEY (id);


--
-- Name: thong_bao_admin_da_doc thong_bao_admin_da_doc_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.thong_bao_admin_da_doc
    ADD CONSTRAINT thong_bao_admin_da_doc_pkey PRIMARY KEY (nguoi_dung_id, loai, tham_chieu_id);


--
-- Name: thong_bao_nguoi_dung thong_bao_nguoi_dung_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung
    ADD CONSTRAINT thong_bao_nguoi_dung_pkey PRIMARY KEY (id);


--
-- Name: tien_do_thuc_tap tien_do_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT tien_do_thuc_tap_pkey PRIMARY KEY (id);


--
-- Name: can_bo_huong_dan uq_can_bo_doanh_nghiep; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT uq_can_bo_doanh_nghiep UNIQUE (id, doanh_nghiep_id);


--
-- Name: danh_muc_giang_vien_tvu uq_dm_giang_vien_tvu; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_muc_giang_vien_tvu
    ADD CONSTRAINT uq_dm_giang_vien_tvu UNIQUE (ho_ten, khoa_don_vi);


--
-- Name: dot_thuc_tap_nganh uq_dot_thuc_tap_nganh; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT uq_dot_thuc_tap_nganh UNIQUE (dot_thuc_tap_id, nganh_hoc_id);


--
-- Name: dot_thuc_tap uq_dot_thuc_tap_schedule; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap
    ADD CONSTRAINT uq_dot_thuc_tap_schedule UNIQUE (hoc_ky, nam_hoc, ngay_bat_dau_thuc_tap, ngay_ket_thuc_thuc_tap);


--
-- Name: ma_mssv_nganh uq_ma_mssv_nganh; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ma_mssv_nganh
    ADD CONSTRAINT uq_ma_mssv_nganh UNIQUE (nganh_id, khoa_nhap_hoc, prefix_mssv);


--
-- Name: dang_ky_thuc_tap uq_sinh_vien_dot; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT uq_sinh_vien_dot UNIQUE (sinh_vien_id, dot_thuc_tap_id);


--
-- Name: thong_bao_nguoi_dung uq_thong_bao_nguoi_dung_su_kien; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung
    ADD CONSTRAINT uq_thong_bao_nguoi_dung_su_kien UNIQUE (nguoi_dung_id, loai, khoa_su_kien);


--
-- Name: tien_do_thuc_tap uq_tien_do_tuan; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT uq_tien_do_tuan UNIQUE (dang_ky_thuc_tap_id, so_tuan);


--
-- Name: idx_can_bo_doanh_nghiep; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_can_bo_doanh_nghiep ON public.can_bo_huong_dan USING btree (doanh_nghiep_id);


--
-- Name: idx_dang_ky_can_bo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dang_ky_can_bo ON public.dang_ky_thuc_tap USING btree (can_bo_huong_dan_id);


--
-- Name: idx_dang_ky_doanh_nghiep; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dang_ky_doanh_nghiep ON public.dang_ky_thuc_tap USING btree (doanh_nghiep_id);


--
-- Name: idx_dang_ky_dot; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dang_ky_dot ON public.dang_ky_thuc_tap USING btree (dot_thuc_tap_id);


--
-- Name: idx_dang_ky_sinh_vien; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dang_ky_sinh_vien ON public.dang_ky_thuc_tap USING btree (sinh_vien_id);


--
-- Name: idx_dang_ky_trang_thai; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dang_ky_trang_thai ON public.dang_ky_thuc_tap USING btree (trang_thai);


--
-- Name: idx_danh_gia_giang_vien; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_danh_gia_giang_vien ON public.danh_gia_thuc_tap USING btree (giang_vien_id);


--
-- Name: idx_dm_gv_khoa; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dm_gv_khoa ON public.danh_muc_giang_vien_tvu USING btree (khoa_don_vi);


--
-- Name: idx_dm_gv_ten; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dm_gv_ten ON public.danh_muc_giang_vien_tvu USING btree (ho_ten);


--
-- Name: idx_giang_vien_nguoi_dung; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_giang_vien_nguoi_dung ON public.giang_vien USING btree (nguoi_dung_id);


--
-- Name: idx_lop_hoc_khoa; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lop_hoc_khoa ON public.lop_hoc USING btree (khoa_nhap_hoc);


--
-- Name: idx_lop_hoc_nganh; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lop_hoc_nganh ON public.lop_hoc USING btree (nganh_id);


--
-- Name: idx_mssv_prefix; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mssv_prefix ON public.ma_mssv_nganh USING btree (prefix_mssv, khoa_nhap_hoc);


--
-- Name: idx_nganh_hoc_nhom; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_nganh_hoc_nhom ON public.nganh_hoc USING btree (nhom_nganh);


--
-- Name: idx_nganh_hoc_ten; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_nganh_hoc_ten ON public.nganh_hoc USING btree (ten_nganh);


--
-- Name: idx_nguoi_dung_login_locked_until; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_nguoi_dung_login_locked_until ON public.nguoi_dung USING btree (login_locked_until) WHERE (login_locked_until IS NOT NULL);


--
-- Name: idx_phan_cong_giang_vien; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_phan_cong_giang_vien ON public.phan_cong_giang_vien USING btree (giang_vien_id);


--
-- Name: idx_sinh_vien_nguoi_dung; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sinh_vien_nguoi_dung ON public.sinh_vien USING btree (nguoi_dung_id);


--
-- Name: idx_tien_do_dang_ky; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tien_do_dang_ky ON public.tien_do_thuc_tap USING btree (dang_ky_thuc_tap_id);


--
-- Name: ix_danh_gia_mentor_registration_history; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_danh_gia_mentor_registration_history ON public.danh_gia_mentor USING btree (dang_ky_thuc_tap_id, ngay_gui DESC, id DESC);


--
-- Name: ix_ho_so_tai_lieu_sinh_vien; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_ho_so_tai_lieu_sinh_vien ON public.ho_so_tai_lieu_sinh_vien USING btree (sinh_vien_id, dot_thuc_tap_id, ngay_nop DESC);


--
-- Name: ix_password_reset_status_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_password_reset_status_date ON public.password_reset_requests USING btree (trang_thai, ngay_yeu_cau DESC);


--
-- Name: ix_password_reset_user_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_password_reset_user_date ON public.password_reset_requests USING btree (user_id, ngay_yeu_cau DESC);


--
-- Name: ix_tai_lieu_cong_bo_loai; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_tai_lieu_cong_bo_loai ON public.tai_lieu_bieu_mau USING btree (cong_bo, loai_tai_lieu);


--
-- Name: ix_thong_bao_nguoi_dung_chua_doc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_thong_bao_nguoi_dung_chua_doc ON public.thong_bao_nguoi_dung USING btree (nguoi_dung_id, ngay_tao DESC) WHERE (ngay_doc IS NULL);


--
-- Name: uq_can_bo_huong_dan_default_company; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_can_bo_huong_dan_default_company ON public.can_bo_huong_dan USING btree (doanh_nghiep_id) WHERE (la_mac_dinh = true);


--
-- Name: uq_can_bo_huong_dan_email_lower; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_can_bo_huong_dan_email_lower ON public.can_bo_huong_dan USING btree (lower(btrim((email)::text))) WHERE (NULLIF(btrim((COALESCE(email, ''::character varying))::text), ''::text) IS NOT NULL);


--
-- Name: uq_can_bo_huong_dan_id_company; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_can_bo_huong_dan_id_company ON public.can_bo_huong_dan USING btree (id, doanh_nghiep_id);


--
-- Name: uq_can_bo_huong_dan_nguoi_dung; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_can_bo_huong_dan_nguoi_dung ON public.can_bo_huong_dan USING btree (nguoi_dung_id) WHERE (nguoi_dung_id IS NOT NULL);


--
-- Name: uq_danh_gia_mentor_registration_mentor; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_danh_gia_mentor_registration_mentor ON public.danh_gia_mentor USING btree (dang_ky_thuc_tap_id, can_bo_huong_dan_id);


--
-- Name: uq_doanh_nghiep_ma_so_thue_normalized; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_doanh_nghiep_ma_so_thue_normalized ON public.doanh_nghiep USING btree (upper(replace(regexp_replace(btrim((COALESCE(ma_so_thue, ''::character varying))::text), '[[:space:]]+'::text, ''::text, 'g'::text), '-'::text, ''::text))) WHERE (NULLIF(btrim((COALESCE(ma_so_thue, ''::character varying))::text), ''::text) IS NOT NULL);


--
-- Name: uq_giang_vien_danh_muc_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_giang_vien_danh_muc_id ON public.giang_vien USING btree (danh_muc_giang_vien_id) WHERE (danh_muc_giang_vien_id IS NOT NULL);


--
-- Name: uq_nguoi_dung_email_lower; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_nguoi_dung_email_lower ON public.nguoi_dung USING btree (lower((email)::text));


--
-- Name: uq_password_reset_pending_user; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_password_reset_pending_user ON public.password_reset_requests USING btree (user_id) WHERE ((trang_thai)::text = 'pending'::text);


--
-- Name: uq_tai_lieu_bieu_mau_ma_seed; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_tai_lieu_bieu_mau_ma_seed ON public.tai_lieu_bieu_mau USING btree (ma_seed);


--
-- Name: bao_cao_thuc_tap trg_bao_cao_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_bao_cao_cap_nhat BEFORE UPDATE ON public.bao_cao_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: can_bo_huong_dan trg_can_bo_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_can_bo_cap_nhat BEFORE UPDATE ON public.can_bo_huong_dan FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: dang_ky_thuc_tap trg_dang_ky_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_dang_ky_cap_nhat BEFORE UPDATE ON public.dang_ky_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: danh_gia_thuc_tap trg_danh_gia_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_danh_gia_cap_nhat BEFORE UPDATE ON public.danh_gia_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: doanh_nghiep trg_doanh_nghiep_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_doanh_nghiep_cap_nhat BEFORE UPDATE ON public.doanh_nghiep FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: dot_thuc_tap trg_dot_thuc_tap_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_dot_thuc_tap_cap_nhat BEFORE UPDATE ON public.dot_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: giang_vien trg_giang_vien_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_giang_vien_cap_nhat BEFORE UPDATE ON public.giang_vien FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: nguoi_dung trg_nguoi_dung_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_nguoi_dung_cap_nhat BEFORE UPDATE ON public.nguoi_dung FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: doanh_nghiep trg_reject_duplicate_company_name; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_reject_duplicate_company_name BEFORE INSERT OR UPDATE OF ten_doanh_nghiep, ma_so_thue ON public.doanh_nghiep FOR EACH ROW EXECUTE FUNCTION public.reject_duplicate_company_name();


--
-- Name: sinh_vien trg_sinh_vien_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sinh_vien_cap_nhat BEFORE UPDATE ON public.sinh_vien FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: tien_do_thuc_tap trg_tien_do_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_tien_do_cap_nhat BEFORE UPDATE ON public.tien_do_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: dang_ky_thuc_tap trg_validate_registration_company_mentor; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validate_registration_company_mentor BEFORE INSERT OR UPDATE OF can_bo_huong_dan_id, doanh_nghiep_id ON public.dang_ky_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.validate_registration_company_mentor();


--
-- Name: can_bo_huong_dan can_bo_huong_dan_nguoi_dung_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT can_bo_huong_dan_nguoi_dung_id_fkey FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- Name: dang_ky_thuc_tap dang_ky_thuc_tap_nguoi_kiem_duyet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT dang_ky_thuc_tap_nguoi_kiem_duyet_id_fkey FOREIGN KEY (nguoi_kiem_duyet_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- Name: danh_gia_mentor danh_gia_mentor_can_bo_huong_dan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_can_bo_huong_dan_id_fkey FOREIGN KEY (can_bo_huong_dan_id) REFERENCES public.can_bo_huong_dan(id) ON DELETE RESTRICT;


--
-- Name: danh_gia_mentor danh_gia_mentor_dang_ky_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_dang_ky_thuc_tap_id_fkey FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE CASCADE;


--
-- Name: danh_gia_mentor danh_gia_mentor_nguoi_gui_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_nguoi_gui_id_fkey FOREIGN KEY (nguoi_gui_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- Name: danh_gia_thuc_tap danh_gia_thuc_tap_nguoi_cong_bo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT danh_gia_thuc_tap_nguoi_cong_bo_id_fkey FOREIGN KEY (nguoi_cong_bo_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- Name: dot_thuc_tap_nganh dot_thuc_tap_nganh_dot_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT dot_thuc_tap_nganh_dot_thuc_tap_id_fkey FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE CASCADE;


--
-- Name: dot_thuc_tap_nganh dot_thuc_tap_nganh_nganh_hoc_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT dot_thuc_tap_nganh_nganh_hoc_id_fkey FOREIGN KEY (nganh_hoc_id) REFERENCES public.nganh_hoc(id) ON DELETE RESTRICT;


--
-- Name: bao_cao_thuc_tap fk_bao_cao_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bao_cao_thuc_tap
    ADD CONSTRAINT fk_bao_cao_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- Name: can_bo_huong_dan fk_can_bo_doanh_nghiep; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT fk_can_bo_doanh_nghiep FOREIGN KEY (doanh_nghiep_id) REFERENCES public.doanh_nghiep(id) ON DELETE RESTRICT;


--
-- Name: dang_ky_thuc_tap fk_dang_ky_can_bo_doanh_nghiep; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_can_bo_doanh_nghiep FOREIGN KEY (can_bo_huong_dan_id, doanh_nghiep_id) REFERENCES public.can_bo_huong_dan(id, doanh_nghiep_id) ON DELETE RESTRICT;


--
-- Name: dang_ky_thuc_tap fk_dang_ky_can_bo_same_company; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_can_bo_same_company FOREIGN KEY (can_bo_huong_dan_id, doanh_nghiep_id) REFERENCES public.can_bo_huong_dan(id, doanh_nghiep_id);


--
-- Name: dang_ky_thuc_tap fk_dang_ky_doanh_nghiep; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_doanh_nghiep FOREIGN KEY (doanh_nghiep_id) REFERENCES public.doanh_nghiep(id) ON DELETE RESTRICT;


--
-- Name: dang_ky_thuc_tap fk_dang_ky_dot; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_dot FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE RESTRICT;


--
-- Name: dang_ky_thuc_tap fk_dang_ky_sinh_vien; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_sinh_vien FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE RESTRICT;


--
-- Name: danh_gia_thuc_tap fk_danh_gia_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT fk_danh_gia_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- Name: danh_gia_thuc_tap fk_danh_gia_giang_vien; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT fk_danh_gia_giang_vien FOREIGN KEY (giang_vien_id) REFERENCES public.giang_vien(id) ON DELETE RESTRICT;


--
-- Name: giang_vien fk_giang_vien_nguoi_dung; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT fk_giang_vien_nguoi_dung FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE RESTRICT;


--
-- Name: phan_cong_giang_vien fk_phan_cong_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT fk_phan_cong_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- Name: phan_cong_giang_vien fk_phan_cong_giang_vien; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT fk_phan_cong_giang_vien FOREIGN KEY (giang_vien_id) REFERENCES public.giang_vien(id) ON DELETE RESTRICT;


--
-- Name: sinh_vien fk_sinh_vien_nguoi_dung; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT fk_sinh_vien_nguoi_dung FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE RESTRICT;


--
-- Name: tien_do_thuc_tap fk_tien_do_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT fk_tien_do_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- Name: giang_vien giang_vien_danh_muc_giang_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_danh_muc_giang_vien_id_fkey FOREIGN KEY (danh_muc_giang_vien_id) REFERENCES public.danh_muc_giang_vien_tvu(id) ON DELETE RESTRICT;


--
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_dang_ky_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_dang_ky_thuc_tap_id_fkey FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE SET NULL;


--
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_dot_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_dot_thuc_tap_id_fkey FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE RESTRICT;


--
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_nguoi_kiem_tra_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_nguoi_kiem_tra_id_fkey FOREIGN KEY (nguoi_kiem_tra_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_sinh_vien_id_fkey FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_tai_lieu_bieu_mau_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_tai_lieu_bieu_mau_id_fkey FOREIGN KEY (tai_lieu_bieu_mau_id) REFERENCES public.tai_lieu_bieu_mau(id) ON DELETE SET NULL;


--
-- Name: lop_hoc lop_hoc_nganh_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lop_hoc
    ADD CONSTRAINT lop_hoc_nganh_id_fkey FOREIGN KEY (nganh_id) REFERENCES public.nganh_hoc(id) ON DELETE RESTRICT;


--
-- Name: ma_mssv_nganh ma_mssv_nganh_nganh_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ma_mssv_nganh
    ADD CONSTRAINT ma_mssv_nganh_nganh_id_fkey FOREIGN KEY (nganh_id) REFERENCES public.nganh_hoc(id) ON DELETE CASCADE;


--
-- Name: password_reset_requests password_reset_requests_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_requests
    ADD CONSTRAINT password_reset_requests_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- Name: password_reset_requests password_reset_requests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_requests
    ADD CONSTRAINT password_reset_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.nguoi_dung(id);


--
-- Name: tai_lieu_bieu_mau tai_lieu_bieu_mau_dot_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau
    ADD CONSTRAINT tai_lieu_bieu_mau_dot_thuc_tap_id_fkey FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE SET NULL;


--
-- Name: tai_lieu_bieu_mau tai_lieu_bieu_mau_nguoi_tao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau
    ADD CONSTRAINT tai_lieu_bieu_mau_nguoi_tao_id_fkey FOREIGN KEY (nguoi_tao_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- Name: thong_bao_admin_da_doc thong_bao_admin_da_doc_nguoi_dung_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.thong_bao_admin_da_doc
    ADD CONSTRAINT thong_bao_admin_da_doc_nguoi_dung_id_fkey FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE CASCADE;


--
-- Name: thong_bao_nguoi_dung thong_bao_nguoi_dung_nguoi_dung_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung
    ADD CONSTRAINT thong_bao_nguoi_dung_nguoi_dung_id_fkey FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE CASCADE;


--
-- Name: tien_do_thuc_tap tien_do_thuc_tap_nguoi_nhan_xet_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT tien_do_thuc_tap_nguoi_nhan_xet_mentor_id_fkey FOREIGN KEY (nguoi_nhan_xet_mentor_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict bLwxZI7Qk9zglu38JDkmjGCtJMIEvgrgXqStKKXDnldTyfPqxnd4pRwptGN8koM

