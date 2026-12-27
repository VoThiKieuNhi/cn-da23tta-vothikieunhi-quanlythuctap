--
-- PostgreSQL database dump
--

\restrict bhy52u1qyLgbOyJqDQZ5nrorcPRfYBggIF78AJpGMTJj4d3BCPUeiat8I2qKooh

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
    CONSTRAINT bao_cao_thuc_tap_trang_thai_check CHECK (((trang_thai)::text = ANY (ARRAY[('DA_NOP'::character varying)::text, ('CAN_CHINH_SUA'::character varying)::text, ('DA_DUYET'::character varying)::text]))),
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
    dang_hoat_dong boolean DEFAULT true NOT NULL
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
    CONSTRAINT dang_ky_thuc_tap_trang_thai_check CHECK (((trang_thai)::text = ANY (ARRAY[('CHO_DUYET'::character varying)::text, ('DA_DUYET'::character varying)::text, ('TU_CHOI'::character varying)::text, ('DANG_THUC_TAP'::character varying)::text, ('HOAN_THANH'::character varying)::text])))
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
    CONSTRAINT ck_danh_gia_mentor_trang_thai CHECK (((trang_thai)::text = ANY (ARRAY[('DRAFT'::character varying)::text, ('SUBMITTED'::character varying)::text])))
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
    CONSTRAINT dot_thuc_tap_trang_thai_check CHECK (((trang_thai)::text = ANY (ARRAY[('SAP_MO'::character varying)::text, ('DANG_MO_DANG_KY'::character varying)::text, ('CHO_BAT_DAU'::character varying)::text, ('DANG_THUC_TAP'::character varying)::text, ('DA_KET_THUC'::character varying)::text])))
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
    CONSTRAINT ck_ho_so_tai_lieu_trang_thai CHECK (((trang_thai)::text = ANY (ARRAY[('CHUA_NOP'::character varying)::text, ('DA_NOP'::character varying)::text, ('CHO_KIEM_TRA'::character varying)::text, ('DA_DUYET'::character varying)::text, ('CAN_BO_SUNG'::character varying)::text, ('TU_CHOI'::character varying)::text])))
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
    CONSTRAINT ck_nguoi_dung_email_role CHECK ((((vai_tro)::text = 'MENTOR'::text) OR (((vai_tro)::text = 'SINH_VIEN'::text) AND (lower((email)::text) ~~ '%@st.tvu.edu.vn'::text)) OR (((vai_tro)::text = ANY (ARRAY[('ADMIN'::character varying)::text, ('GIANG_VIEN'::character varying)::text])) AND (lower((email)::text) ~~ '%@tvu.edu.vn'::text)))),
    CONSTRAINT ck_nguoi_dung_failed_login_attempts CHECK (((failed_login_attempts >= 0) AND (failed_login_attempts <= 10))),
    CONSTRAINT nguoi_dung_vai_tro_check CHECK (((vai_tro)::text = ANY (ARRAY[('ADMIN'::character varying)::text, ('SINH_VIEN'::character varying)::text, ('GIANG_VIEN'::character varying)::text, ('MENTOR'::character varying)::text])))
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
    CONSTRAINT ck_password_reset_resolution CHECK (((((trang_thai)::text = 'pending'::text) AND (ngay_xu_ly IS NULL) AND (admin_id IS NULL)) OR (((trang_thai)::text = ANY (ARRAY[('resolved'::character varying)::text, ('rejected'::character varying)::text])) AND (ngay_xu_ly IS NOT NULL) AND (admin_id IS NOT NULL)))),
    CONSTRAINT password_reset_requests_ghi_chu_check CHECK (((ghi_chu IS NULL) OR (char_length(ghi_chu) <= 1000))),
    CONSTRAINT password_reset_requests_trang_thai_check CHECK (((trang_thai)::text = ANY (ARRAY[('pending'::character varying)::text, ('resolved'::character varying)::text, ('rejected'::character varying)::text]))),
    CONSTRAINT password_reset_requests_vai_tro_check CHECK (((vai_tro)::text = ANY (ARRAY[('SINH_VIEN'::character varying)::text, ('GIANG_VIEN'::character varying)::text, ('MENTOR'::character varying)::text])))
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
    CONSTRAINT sinh_vien_gioi_tinh_check CHECK (((gioi_tinh)::text = ANY (ARRAY[('NAM'::character varying)::text, ('NU'::character varying)::text, ('KHAC'::character varying)::text])))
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
    CONSTRAINT ck_tai_lieu_doi_tuong CHECK (((doi_tuong)::text = ANY (ARRAY[('SINH_VIEN'::character varying)::text, ('GIANG_VIEN'::character varying)::text, ('MENTOR'::character varying)::text, ('TAT_CA'::character varying)::text]))),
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
    CONSTRAINT thong_bao_admin_da_doc_loai_check CHECK (((loai)::text = ANY (ARRAY[('REGISTRATION_PENDING'::character varying)::text, ('ASSIGNMENT_PENDING'::character varying)::text, ('INTERNSHIP_PERIOD_CLOSING'::character varying)::text, ('PASSWORD_RESET_REQUEST'::character varying)::text])))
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
-- Data for Name: bao_cao_thuc_tap; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.bao_cao_thuc_tap (id, dang_ky_thuc_tap_id, ten_bao_cao, ten_file, duong_dan_file, ngay_nop, trang_thai, ngay_tao, ngay_cap_nhat, nhan_xet_giang_vien, kich_thuoc_bytes) FROM stdin;
1	14	Báo cáo thực tập demo 1	bao-cao-demo-1.pdf	demo/attachments/report-1.pdf	2026-10-30 14:07:22.011602	DA_NOP	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
14	8	Báo cáo thực tập demo 14	bao-cao-demo-14.pdf	demo/attachments/report-14.pdf	2026-10-31 12:54:46.991328	CAN_CHINH_SUA	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	863
25	31	Báo cáo thực tập demo 25	bao-cao-demo-25.pdf	demo/attachments/report-25.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
2	15	Báo cáo thực tập demo 2	bao-cao-demo-2.pdf	demo/attachments/report-2.pdf	2026-10-30 14:07:22.011602	CAN_CHINH_SUA	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
3	16	Báo cáo thực tập demo 3	bao-cao-demo-3.pdf	demo/attachments/report-3.pdf	2026-10-30 14:07:22.011602	DA_NOP	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
4	17	Báo cáo thực tập demo 4	bao-cao-demo-4.pdf	demo/attachments/report-4.pdf	2026-10-30 14:07:22.011602	CAN_CHINH_SUA	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
5	18	Báo cáo thực tập demo 5	bao-cao-demo-5.pdf	demo/attachments/report-5.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
6	19	Báo cáo thực tập demo 6	bao-cao-demo-6.pdf	demo/attachments/report-6.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
7	20	Báo cáo thực tập demo 7	bao-cao-demo-7.pdf	demo/attachments/report-7.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
8	21	Báo cáo thực tập demo 8	bao-cao-demo-8.pdf	demo/attachments/report-8.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	863
10	4	Báo cáo thực tập demo 10	bao-cao-demo-10.pdf	demo/attachments/report-10.pdf	2026-10-31 12:54:46.991328	DA_NOP	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	863
11	5	Báo cáo thực tập demo 11	bao-cao-demo-11.pdf	demo/attachments/report-11.pdf	2026-10-31 12:54:46.991328	DA_NOP	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	863
12	6	Báo cáo thực tập demo 12	bao-cao-demo-12.pdf	demo/attachments/report-12.pdf	2026-10-31 12:54:46.991328	DA_NOP	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	863
13	7	Báo cáo thực tập demo 13	bao-cao-demo-13.pdf	demo/attachments/report-13.pdf	2026-10-31 12:54:46.991328	CAN_CHINH_SUA	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	863
15	9	Báo cáo thực tập demo 15	bao-cao-demo-15.pdf	demo/attachments/report-15.pdf	2026-10-31 12:54:46.991328	DA_DUYET	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	863
16	10	Báo cáo thực tập demo 16	bao-cao-demo-16.pdf	demo/attachments/report-16.pdf	2026-10-31 12:54:46.991328	DA_DUYET	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	863
24	30	Báo cáo thực tập demo 24	bao-cao-demo-24.pdf	demo/attachments/report-24.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
17	12	Báo cáo thực tập demo 17	bao-cao-demo-17.pdf	demo/attachments/report-17.pdf	2026-12-03 13:15:32.032748	DA_DUYET	2026-12-03 13:15:32.032748	2026-12-26 13:55:20.980624	\N	19428
26	32	Báo cáo thực tập demo 26	bao-cao-demo-26.pdf	demo/attachments/report-26.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
22	28	Báo cáo thực tập demo 22	bao-cao-demo-22.pdf	demo/attachments/report-22.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
45	51	Báo cáo thực tập demo 45	bao-cao-demo-45.pdf	demo/attachments/report-45.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
32	38	Báo cáo thực tập demo 32	bao-cao-demo-32.pdf	demo/attachments/report-32.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
52	58	Báo cáo thực tập demo 52	bao-cao-demo-52.pdf	demo/attachments/report-52.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
35	41	Báo cáo thực tập demo 35	bao-cao-demo-35.pdf	demo/attachments/report-35.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
55	61	Báo cáo thực tập demo 55	bao-cao-demo-55.pdf	demo/attachments/report-55.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
44	50	Báo cáo thực tập demo 44	bao-cao-demo-44.pdf	demo/attachments/report-44.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
33	39	Báo cáo thực tập demo 33	bao-cao-demo-33.pdf	demo/attachments/report-33.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
53	59	Báo cáo thực tập demo 53	bao-cao-demo-53.pdf	demo/attachments/report-53.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
46	52	Báo cáo thực tập demo 46	bao-cao-demo-46.pdf	demo/attachments/report-46.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
29	35	Báo cáo thực tập demo 29	bao-cao-demo-29.pdf	demo/attachments/report-29.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
49	55	Báo cáo thực tập demo 49	bao-cao-demo-49.pdf	demo/attachments/report-49.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
27	33	Báo cáo thực tập demo 27	bao-cao-demo-27.pdf	demo/attachments/report-27.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
47	53	Báo cáo thực tập demo 47	bao-cao-demo-47.pdf	demo/attachments/report-47.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
42	48	Báo cáo thực tập demo 42	bao-cao-demo-42.pdf	demo/attachments/report-42.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
34	40	Báo cáo thực tập demo 34	bao-cao-demo-34.pdf	demo/attachments/report-34.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
54	60	Báo cáo thực tập demo 54	bao-cao-demo-54.pdf	demo/attachments/report-54.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
20	26	Báo cáo thực tập demo 20	bao-cao-demo-20.pdf	demo/attachments/report-20.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
40	46	Báo cáo thực tập demo 40	bao-cao-demo-40.pdf	demo/attachments/report-40.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
30	36	Báo cáo thực tập demo 30	bao-cao-demo-30.pdf	demo/attachments/report-30.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
50	56	Báo cáo thực tập demo 50	bao-cao-demo-50.pdf	demo/attachments/report-50.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
31	37	Báo cáo thực tập demo 31	bao-cao-demo-31.pdf	demo/attachments/report-31.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
51	57	Báo cáo thực tập demo 51	bao-cao-demo-51.pdf	demo/attachments/report-51.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
28	34	Báo cáo thực tập demo 28	bao-cao-demo-28.pdf	demo/attachments/report-28.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
48	54	Báo cáo thực tập demo 48	bao-cao-demo-48.pdf	demo/attachments/report-48.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
18	24	Báo cáo thực tập demo 18	bao-cao-demo-18.pdf	demo/attachments/report-18.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
38	44	Báo cáo thực tập demo 38	bao-cao-demo-38.pdf	demo/attachments/report-38.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
21	27	Báo cáo thực tập demo 21	bao-cao-demo-21.pdf	demo/attachments/report-21.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
41	47	Báo cáo thực tập demo 41	bao-cao-demo-41.pdf	demo/attachments/report-41.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
36	42	Báo cáo thực tập demo 36	bao-cao-demo-36.pdf	demo/attachments/report-36.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
56	62	Báo cáo thực tập demo 56	bao-cao-demo-56.pdf	demo/attachments/report-56.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
37	43	Báo cáo thực tập demo 37	bao-cao-demo-37.pdf	demo/attachments/report-37.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
57	63	Báo cáo thực tập demo 57	bao-cao-demo-57.pdf	demo/attachments/report-57.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
19	25	Báo cáo thực tập demo 19	bao-cao-demo-19.pdf	demo/attachments/report-19.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
39	45	Báo cáo thực tập demo 39	bao-cao-demo-39.pdf	demo/attachments/report-39.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
23	29	Báo cáo thực tập demo 23	bao-cao-demo-23.pdf	demo/attachments/report-23.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
43	49	Báo cáo thực tập demo 43	bao-cao-demo-43.pdf	demo/attachments/report-43.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	788
\.


--
-- Data for Name: can_bo_huong_dan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.can_bo_huong_dan (id, doanh_nghiep_id, ho_ten, chuc_vu, email, so_dien_thoai, ngay_tao, ngay_cap_nhat, nguoi_dung_id, dang_hoat_dong) FROM stdin;
1	3	Cán bộ hướng dẫn Demo 001	\N	mentor.contact.0001@example.invalid	\N	2026-10-01 13:26:57.123048	2026-12-26 13:55:20.980624	\N	t
4	5	Cán bộ hướng dẫn Demo 004	Cán bộ hướng dẫn demo	mentor.contact.0004@example.invalid	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	\N	t
5	4	Cán bộ hướng dẫn Demo 005	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0005@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
6	5	Cán bộ hướng dẫn Demo 006	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0006@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
7	3	Cán bộ hướng dẫn Demo 007	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0007@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
8	6	Cán bộ hướng dẫn Demo 008	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0008@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
9	7	Cán bộ hướng dẫn Demo 009	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0009@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
10	8	Cán bộ hướng dẫn Demo 010	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0010@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
11	9	Cán bộ hướng dẫn Demo 011	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0011@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
12	10	Cán bộ hướng dẫn Demo 012	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0012@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
13	11	Cán bộ hướng dẫn Demo 013	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0013@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
14	12	Cán bộ hướng dẫn Demo 014	Cán bộ hướng dẫn DEMO (giả lập)	mentor.contact.0014@example.invalid	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	t
3	4	Cán bộ hướng dẫn Demo 003	Cán bộ hướng dẫn demo	mentor.contact.0003@example.invalid	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	47	t
17	13	Cán bộ hướng dẫn Demo 017	Trưởng nhóm hướng dẫn	mentor.contact.0017@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	167	t
18	14	Cán bộ hướng dẫn Demo 018	Chuyên viên hướng dẫn thực tập	mentor.contact.0018@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	168	t
19	15	Cán bộ hướng dẫn Demo 019	Kỹ sư hướng dẫn	mentor.contact.0019@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	169	t
20	16	Cán bộ hướng dẫn Demo 020	Chuyên viên hướng dẫn thực tập	mentor.contact.0020@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	170	t
21	17	Cán bộ hướng dẫn Demo 021	Trưởng nhóm hướng dẫn	mentor.contact.0021@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	171	t
22	18	Cán bộ hướng dẫn Demo 022	Chuyên viên hướng dẫn thực tập	mentor.contact.0022@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	172	t
23	19	Cán bộ hướng dẫn Demo 023	Kỹ sư hướng dẫn	mentor.contact.0023@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	173	t
24	20	Cán bộ hướng dẫn Demo 024	Chuyên viên hướng dẫn thực tập	mentor.contact.0024@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	174	t
25	21	Cán bộ hướng dẫn Demo 025	Trưởng nhóm hướng dẫn	mentor.contact.0025@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	175	t
26	22	Cán bộ hướng dẫn Demo 026	Chuyên viên hướng dẫn thực tập	mentor.contact.0026@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	176	t
27	23	Cán bộ hướng dẫn Demo 027	Kỹ sư hướng dẫn	mentor.contact.0027@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	177	t
28	24	Cán bộ hướng dẫn Demo 028	Chuyên viên hướng dẫn thực tập	mentor.contact.0028@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	178	t
29	25	Cán bộ hướng dẫn Demo 029	Trưởng nhóm hướng dẫn	mentor.contact.0029@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	179	t
30	26	Cán bộ hướng dẫn Demo 030	Chuyên viên hướng dẫn thực tập	mentor.contact.0030@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	180	t
31	27	Cán bộ hướng dẫn Demo 031	Kỹ sư hướng dẫn	mentor.contact.0031@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	181	t
32	13	Cán bộ hướng dẫn Demo 032	Chuyên viên hướng dẫn thực tập	mentor.contact.0032@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	182	t
33	14	Cán bộ hướng dẫn Demo 033	Trưởng nhóm hướng dẫn	mentor.contact.0033@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	183	t
34	15	Cán bộ hướng dẫn Demo 034	Chuyên viên hướng dẫn thực tập	mentor.contact.0034@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	184	t
35	16	Cán bộ hướng dẫn Demo 035	Kỹ sư hướng dẫn	mentor.contact.0035@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	185	t
36	17	Cán bộ hướng dẫn Demo 036	Chuyên viên hướng dẫn thực tập	mentor.contact.0036@example.invalid	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	186	t
\.


--
-- Data for Name: dang_ky_thuc_tap; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dang_ky_thuc_tap (id, sinh_vien_id, dot_thuc_tap_id, doanh_nghiep_id, can_bo_huong_dan_id, vi_tri_thuc_tap, ngay_bat_dau, ngay_ket_thuc, trang_thai, ly_do_tu_choi, ngay_tao, ngay_cap_nhat, hinh_thuc, trang_thai_kiem_duyet, ten_doanh_nghiep_tu_tim, dia_chi_doanh_nghiep_tu_tim, lien_he_doanh_nghiep_tu_tim, ten_nguoi_huong_dan_tu_tim, chuc_vu_nguoi_huong_dan_tu_tim, email_nguoi_huong_dan_tu_tim, sdt_nguoi_huong_dan_tu_tim, noi_dung_cong_viec_du_kien, ten_file_xac_nhan, duong_dan_file_xac_nhan, ly_do_kiem_duyet, nguoi_kiem_duyet_id, ngay_kiem_duyet) FROM stdin;
39	38	7	13	32	Thực tập chuyên ngành Bảo vệ thực vật	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
23	1	5	10	12	Chuyên viên	2027-10-01	2027-11-30	DA_DUYET	\N	2026-10-31 10:53:08.465539	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
40	39	7	14	33	Thực tập chuyên ngành Nông nghiệp	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
41	40	7	15	34	Thực tập chuyên ngành Nuôi trồng thủy sản	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
42	41	7	16	35	Thực tập chuyên ngành Thú y	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
43	42	7	17	36	Thực tập chuyên ngành Logistics và Quản lý chuỗi cung ứng	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
44	43	8	13	17	Thực tập chuyên ngành Luật	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
45	44	8	14	18	Thực tập chuyên ngành Quản trị kinh doanh	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
46	45	8	15	19	Thực tập chuyên ngành Kế toán	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
1	1	2	3	1	232	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-01 13:27:59.39409	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
47	46	8	16	20	Thực tập chuyên ngành Kinh tế	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
2	2	2	4	3	Thực tập ngành Tài chính – Ngân hàng	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
48	47	8	17	21	Thực tập chuyên ngành Tài chính – Ngân hàng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
3	3	2	5	4	Thực tập ngành Công nghệ kỹ thuật điều khiển và tự động hóa	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
49	48	8	18	22	Thực tập chuyên ngành Quản trị văn phòng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
4	4	2	4	3	Thực tập ngành Kỹ thuật phục hồi chức năng	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
50	49	8	19	23	Thực tập chuyên ngành Quản lý nhà nước	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
5	5	2	5	4	Thực tập ngành Ngôn ngữ Anh	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
51	50	8	20	24	Thực tập chuyên ngành Thương mại điện tử	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
6	6	2	4	3	Thực tập ngành Quản trị dịch vụ du lịch và lữ hành	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
52	51	8	21	25	Thực tập chuyên ngành Âm nhạc học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
7	7	2	5	4	Thực tập ngành Ngôn ngữ Trung Quốc	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
53	52	8	22	26	Thực tập chuyên ngành Biểu diễn nhạc cụ truyền thống	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
54	53	8	23	27	Thực tập chuyên ngành Ngôn ngữ Anh	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
55	54	8	24	28	Thực tập chuyên ngành Ngôn ngữ Khmer	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
56	55	8	25	29	Thực tập chuyên ngành Ngôn ngữ Trung Quốc	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
57	56	8	26	30	Thực tập chuyên ngành Quản trị dịch vụ du lịch và lữ hành	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
11	11	5	5	4	Thực tập ngành Y học dự phòng	2027-10-01	2027-11-30	DA_DUYET	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
8	8	2	4	3	Thực tập ngành Nuôi trồng thủy sản	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
12	12	2	4	3	Thực tập ngành Thương mại điện tử	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
58	57	8	27	31	Thực tập chuyên ngành Văn hóa học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
13	13	2	5	4	Thực tập ngành Luật	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
9	9	2	5	4	Thực tập ngành Quản trị kinh doanh	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
14	14	2	4	3	Thực tập ngành Công nghệ kỹ thuật cơ điện tử	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
59	58	8	13	32	Thực tập chuyên ngành Y khoa	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
15	15	2	5	4	Thực tập ngành Kinh tế	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
10	10	2	4	3	Thực tập ngành Quản trị văn phòng	2026-10-11	2026-12-31	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
16	16	2	4	3	Thực tập ngành Biểu diễn nhạc cụ truyền thống	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
60	59	8	14	33	Thực tập chuyên ngành Răng – Hàm – Mặt	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
17	17	2	5	4	Thực tập ngành Công nghệ kỹ thuật hóa học	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
61	60	8	15	34	Thực tập chuyên ngành Điều dưỡng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
18	18	4	4	3	Thực tập ngành Hóa dược	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
19	19	4	5	4	Thực tập ngành Y tế công cộng	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
20	20	4	4	3	Thực tập ngành Quản lý nhà nước	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
21	21	4	5	4	Thực tập ngành Nông nghiệp	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
62	61	8	16	35	Thực tập chuyên ngành Y học dự phòng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
63	62	8	17	36	Thực tập chuyên ngành Kỹ thuật hình ảnh y học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
64	63	8	13	17	Thực tập chuyên ngành Kỹ thuật phục hồi chức năng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
65	64	8	14	18	Thực tập chuyên ngành Kỹ thuật xét nghiệm y học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
66	65	8	15	19	Thực tập chuyên ngành Y tế công cộng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
67	66	8	16	20	Thực tập chuyên ngành Dược học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
68	67	8	17	21	Thực tập chuyên ngành Hóa dược	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
69	68	9	18	22	Thực tập chuyên ngành Quản lý tài nguyên và môi trường	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
70	69	9	19	23	Thực tập chuyên ngành Quản lý thể dục thể thao	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-06 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
71	70	9	20	24	Thực tập chuyên ngành Công tác xã hội	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
72	71	9	21	25	Thực tập chuyên ngành Công nghệ kỹ thuật công trình xây dựng	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
73	72	9	22	26	Thực tập chuyên ngành Kỹ thuật xây dựng công trình giao thông	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
74	73	9	23	27	Thực tập chuyên ngành Công nghệ kỹ thuật điều khiển và tự động hóa	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
75	74	9	24	28	Thực tập chuyên ngành Công nghệ kỹ thuật điện, điện tử	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
76	75	9	25	29	Thực tập chuyên ngành Công nghệ kỹ thuật cơ khí	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
77	76	9	26	30	Thực tập chuyên ngành Công nghệ kỹ thuật ô tô	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
78	77	9	27	31	Thực tập chuyên ngành Công nghệ kỹ thuật hóa học	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
79	78	9	13	32	Thực tập chuyên ngành Công nghệ thông tin	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
80	79	9	14	33	Thực tập chuyên ngành Chính trị học	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
81	80	9	15	34	Thực tập chuyên ngành Công nghệ thực phẩm	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
100	99	10	14	33	Thực tập chuyên ngành Ngôn ngữ Trung Quốc	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
101	100	10	15	34	Thực tập chuyên ngành Quản trị dịch vụ du lịch và lữ hành	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
102	101	10	16	35	Thực tập chuyên ngành Văn hóa học	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
103	102	10	17	36	Thực tập chuyên ngành Y khoa	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
24	23	7	13	17	Thực tập chuyên ngành Quản lý thể dục thể thao	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
25	24	7	14	18	Thực tập chuyên ngành Công tác xã hội	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
26	25	7	15	19	Thực tập chuyên ngành Công nghệ kỹ thuật công trình xây dựng	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
27	26	7	16	20	Thực tập chuyên ngành Kỹ thuật xây dựng công trình giao thông	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
28	27	7	17	21	Thực tập chuyên ngành Công nghệ kỹ thuật điều khiển và tự động hóa	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
29	28	7	18	22	Thực tập chuyên ngành Công nghệ kỹ thuật điện, điện tử	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
30	29	7	19	23	Thực tập chuyên ngành Công nghệ kỹ thuật cơ khí	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
31	30	7	20	24	Thực tập chuyên ngành Công nghệ kỹ thuật cơ điện tử	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
32	31	7	21	25	Thực tập chuyên ngành Công nghệ kỹ thuật ô tô	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
33	32	7	22	26	Thực tập chuyên ngành Công nghệ kỹ thuật hóa học	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
34	33	7	23	27	Thực tập chuyên ngành Trí tuệ nhân tạo	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
35	34	7	24	28	Thực tập chuyên ngành Công nghệ thông tin	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
36	35	7	25	29	Thực tập chuyên ngành Chính trị học	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
37	36	7	26	30	Thực tập chuyên ngành Công nghệ thực phẩm	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
38	37	7	27	31	Thực tập chuyên ngành Công nghệ sinh học	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
82	81	9	16	35	Thực tập chuyên ngành Công nghệ sinh học	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
83	82	9	17	36	Thực tập chuyên ngành Bảo vệ thực vật	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
84	83	10	13	17	Thực tập chuyên ngành Nông nghiệp	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
85	84	10	14	18	Thực tập chuyên ngành Nuôi trồng thủy sản	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
86	85	10	15	19	Thực tập chuyên ngành Thú y	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
87	86	10	16	20	Thực tập chuyên ngành Logistics và Quản lý chuỗi cung ứng	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
88	87	10	17	21	Thực tập chuyên ngành Luật	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
89	88	10	18	22	Thực tập chuyên ngành Quản trị kinh doanh	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
90	89	10	19	23	Thực tập chuyên ngành Kế toán	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
91	90	10	20	24	Thực tập chuyên ngành Kinh tế	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
92	91	10	21	25	Thực tập chuyên ngành Tài chính – Ngân hàng	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
93	92	10	22	26	Thực tập chuyên ngành Quản trị văn phòng	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
94	93	10	23	27	Thực tập chuyên ngành Quản lý nhà nước	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
95	94	10	24	28	Thực tập chuyên ngành Thương mại điện tử	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
96	95	10	25	29	Thực tập chuyên ngành Âm nhạc học	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
97	96	10	26	30	Thực tập chuyên ngành Biểu diễn nhạc cụ truyền thống	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
98	97	10	27	31	Thực tập chuyên ngành Ngôn ngữ Anh	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
99	98	10	13	32	Thực tập chuyên ngành Ngôn ngữ Khmer	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-26 13:55:20.980624	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	Nội dung thực tập minh họa, không chứa thông tin cá nhân.	\N	\N	\N	\N	\N
\.


--
-- Data for Name: danh_gia_mentor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.danh_gia_mentor (id, dang_ky_thuc_tap_id, can_bo_huong_dan_id, du_thao, trang_thai, cong_bo, nhan_xet_chung, nguoi_gui_id, ngay_gui, ngay_tao, ngay_cap_nhat) FROM stdin;
1	24	17	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	167	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
2	25	18	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	168	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
3	26	19	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	169	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
4	27	20	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	170	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
5	28	21	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	171	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
6	29	22	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	172	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
7	30	23	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	173	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
8	31	24	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	174	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
9	32	25	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	175	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
10	33	26	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	176	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
11	34	27	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	177	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
12	35	28	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	178	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
13	36	29	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	179	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
14	37	30	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	180	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
15	38	31	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	181	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
16	39	32	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	182	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
17	40	33	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	183	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
18	41	34	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	184	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
19	42	35	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	185	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
20	43	36	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	186	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
21	44	17	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	167	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
22	45	18	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	168	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
23	46	19	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	169	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
24	47	20	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	170	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
25	48	21	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	171	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
26	49	22	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	172	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
27	50	23	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	173	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
28	51	24	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	174	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
29	52	25	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	175	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
30	53	26	{}	SUBMITTED	t	Đánh giá minh họa trong dữ liệu demo.	176	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
\.


--
-- Data for Name: danh_gia_thuc_tap; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.danh_gia_thuc_tap (id, dang_ky_thuc_tap_id, giang_vien_id, diem_chuyen_mon, diem_thai_do, diem_bao_cao, diem_tong, nhan_xet, ngay_danh_gia, ngay_tao, ngay_cap_nhat, cong_bo, nguoi_cong_bo_id, ngay_cong_bo) FROM stdin;
1	18	5	7.00	8.00	7.50	7.50	Nhận xét minh họa trong dữ liệu demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	t	\N	\N
2	19	5	7.50	8.00	7.50	7.67	Nhận xét minh họa trong dữ liệu demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	t	\N	\N
3	20	5	8.00	8.00	7.50	7.83	Nhận xét minh họa trong dữ liệu demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	t	\N	\N
4	21	5	8.50	8.00	7.50	8.00	Nhận xét minh họa trong dữ liệu demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	t	\N	\N
6	10	16	8.00	9.00	8.00	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	t	\N	\N
7	24	23	7.00	8.00	7.50	7.50	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
8	25	24	7.50	8.50	8.00	8.00	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
9	26	25	8.00	9.00	8.50	8.50	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
10	27	26	8.50	8.00	9.00	8.50	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
11	28	27	7.00	8.50	9.50	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
12	29	28	7.50	9.00	7.50	8.00	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
13	30	29	8.00	8.00	8.00	8.00	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
14	31	30	8.50	8.50	8.50	8.50	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
15	32	31	7.00	9.00	9.00	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
16	33	32	7.50	8.00	9.50	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
17	34	33	8.00	8.50	7.50	8.00	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
18	35	34	8.50	9.00	8.00	8.50	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
19	36	35	7.00	8.00	8.50	7.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
20	37	36	7.50	8.50	9.00	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
21	38	37	8.00	9.00	9.50	8.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
22	39	23	8.50	8.00	7.50	8.00	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
23	40	24	7.00	8.50	8.00	7.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
24	41	25	7.50	9.00	8.50	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
25	42	26	8.00	8.00	9.00	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
26	43	27	8.50	8.50	9.50	8.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
27	44	23	7.00	9.00	7.50	7.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
28	45	24	7.50	8.00	8.00	7.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
29	46	25	8.00	8.50	8.50	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
30	47	26	8.50	9.00	9.00	8.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
31	48	27	7.00	8.00	9.50	8.17	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
32	49	28	7.50	8.50	7.50	7.83	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
33	50	29	8.00	9.00	8.00	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
34	51	30	8.50	8.00	8.50	8.33	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
35	52	31	7.00	8.50	9.00	8.17	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
36	53	32	7.50	9.00	9.50	8.67	Nhận xét minh họa trong dữ liệu demo.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	t	1	2026-12-15 19:45:56.614016
\.


--
-- Data for Name: danh_muc_giang_vien_tvu; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.danh_muc_giang_vien_tvu (id, khoa_don_vi, ho_ten, hoc_vi, chuc_vu, linh_vuc, nguon_url, dang_hoat_dong, ngay_tao, ngay_cap_nhat) FROM stdin;
1	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 001	TS.	Trưởng khoa	Graph neural network; Social network analysis; Deep learning for smart city; AI	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
2	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 002	TS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
3	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 003	TS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
4	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 004	ThS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
5	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 005	ThS.	Phó Trưởng khoa	Điều khiển tắc nghẽn mạng; Mạng hướng nội dung; Mạng xã hội	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
60	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 060	TS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
6	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 006	TS.	Giảng viên	Thị giác máy tính; xử lý ảnh	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
7	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 007	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
8	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 008	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
9	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 009	ThS.	Giảng viên	Xử lý ngôn ngữ tự nhiên	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
10	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 010	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
11	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 011	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
12	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 012	ThS.	Giảng viên	Phát triển ứng dụng web mã nguồn mở; Hệ chuyên gia; Khai phá dữ liệu; Phân tích dữ liệu; Phân tích mạng xã hội	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
13	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 013	ThS.	Giảng viên	Công nghệ thông tin và ứng dụng	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
14	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 014	ThS.	Giảng viên	Hệ thống thông tin	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
15	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 015	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
16	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 016	ThS.	Giảng viên	Thị giác máy tính; xử lý ảnh	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
17	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 017	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
18	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 018	ThS.	Giảng viên	Lập trình di động; Điện toán đám mây; E-learning	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
19	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 019	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
20	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 020	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
21	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 021	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
22	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 022	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
23	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 023	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
24	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 024	ThS.	Giảng viên	Data hiding	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
25	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 025	TS.	Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
26	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 026	TS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
27	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 027	TS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
28	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 028	ThS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
29	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 029	ThS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
30	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 030	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
31	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 031	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
32	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 032	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
33	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 033	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
34	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 034	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
35	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 035	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
36	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 036	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
37	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 037	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
38	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 038	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
39	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 039	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
40	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 040	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
41	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 041	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
42	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 042	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
43	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 043	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
44	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 044	TS.	Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
45	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 045	TS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
46	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 046	TS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
47	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 047	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
48	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 048	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
49	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 049	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
50	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 050	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
51	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 051	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
52	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 052	TS.	Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
53	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 053	TS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
54	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 054	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
55	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 055	TS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
56	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 056	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
57	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 057	TS.	Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
58	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 058	TS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
59	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 059	ThS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
61	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 061	TS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
62	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 062	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
63	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 063	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
64	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 064	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
65	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 065	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
77	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 077	ThS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
78	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 078	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
79	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 079	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
80	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 080	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
81	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 081	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
82	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 082	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
83	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 083	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
84	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 084	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
85	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 085	KS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
86	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 086	KS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
66	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 066	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
67	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 067	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
68	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 068	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
69	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 069	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
70	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 070	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
71	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 071	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
72	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 072	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
73	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 073	ThS.	Giảng viên	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
74	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 074	TS.	Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
75	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 075	ThS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
76	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Giảng viên TVU tham khảo 076	ThS.	Phó Trưởng khoa	\N	\N	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
\.


--
-- Data for Name: doanh_nghiep; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.doanh_nghiep (id, ten_doanh_nghiep, dia_chi, so_dien_thoai, email, linh_vuc_hoat_dong, nguoi_dai_dien, ngay_tao, ngay_cap_nhat, ma_so_thue, website, dang_hoat_dong) FROM stdin;
12	Doanh nghiệp Demo 012	Địa chỉ minh họa, Việt Nam	\N	contact.0012@example.invalid	Phát triển phần mềm, AI, web/mobile, tư vấn và gia công phần mềm	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
4	Doanh nghiệp Demo 004	Địa chỉ minh họa, Việt Nam	\N	contact.0004@example.invalid	Phát triển phần mềm, dịch vụ CNTT, chuyển đổi số, gia công phần mềm	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
5	Doanh nghiệp Demo 005	Địa chỉ minh họa, Việt Nam	\N	contact.0005@example.invalid	Phát triển phần mềm, gia công phần mềm, AI, IoT, Fintech, Healthtech	\N	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
3	Doanh nghiệp Demo 003	Địa chỉ minh họa, Việt Nam	\N	contact.0003@example.invalid	Phát triển phần mềm, kỹ thuật phần mềm, Agile, dịch vụ công nghệ	\N	2026-10-01 13:23:06.431693	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
6	Doanh nghiệp Demo 006	Địa chỉ minh họa, Việt Nam	\N	contact.0006@example.invalid	Công nghệ số, nền tảng Internet, phần mềm, nội dung số, dịch vụ trực tuyến	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
7	Doanh nghiệp Demo 007	Địa chỉ minh họa, Việt Nam	\N	contact.0007@example.invalid	Tư vấn CNTT, phát triển phần mềm, chuyển đổi số, dịch vụ công nghệ	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
8	Doanh nghiệp Demo 008	Địa chỉ minh họa, Việt Nam	\N	contact.0008@example.invalid	Phát triển phần mềm, giải pháp kỹ thuật, CNTT doanh nghiệp, tự động hóa	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
9	Doanh nghiệp Demo 009	Địa chỉ minh họa, Việt Nam	\N	contact.0009@example.invalid	Dịch vụ CNTT, phát triển phần mềm, AI, Cloud, chuyển đổi số	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
10	Doanh nghiệp Demo 010	Địa chỉ minh họa, Việt Nam	\N	contact.0010@example.invalid	Phần mềm quản trị doanh nghiệp, kế toán, giáo dục, chuyển đổi số	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
11	Doanh nghiệp Demo 011	Địa chỉ minh họa, Việt Nam	\N	contact.0011@example.invalid	Công nghệ thông tin, điện tử viễn thông, R&D, nền tảng số, chuyển đổi số	\N	2026-10-21 20:53:36.416949	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
13	Doanh nghiệp Demo 013	Địa chỉ minh họa, Việt Nam	\N	contact.0013@example.invalid	Hóa chất chuyên dụng, mực in phun và vật liệu công nghệ	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
14	Doanh nghiệp Demo 014	Địa chỉ minh họa, Việt Nam	\N	contact.0014@example.invalid	Màng đa lớp dùng trong bao bì thực phẩm, dược phẩm và điện tử	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
15	Doanh nghiệp Demo 015	Địa chỉ minh họa, Việt Nam	\N	contact.0015@example.invalid	Đầu tư và phát triển công nghệ	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
16	Doanh nghiệp Demo 016	Địa chỉ minh họa, Việt Nam	\N	contact.0016@example.invalid	Công nghệ nông nghiệp, thủy sản và in công nghiệp	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
17	Doanh nghiệp Demo 017	Địa chỉ minh họa, Việt Nam	\N	contact.0017@example.invalid	Nông nghiệp công nghệ cao và phân bón thông minh	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
20	Doanh nghiệp Demo 020	Địa chỉ minh họa, Việt Nam	\N	contact.0020@example.invalid	Phát triển phần mềm và dịch vụ công nghệ	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
21	Doanh nghiệp Demo 021	Địa chỉ minh họa, Việt Nam	\N	contact.0021@example.invalid	Phát triển phần mềm và dịch vụ công nghệ thông tin	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
18	Doanh nghiệp Demo 018	Địa chỉ minh họa, Việt Nam	\N	contact.0018@example.invalid	Vật liệu bao bì, công nghệ đóng gói và thiết bị đóng gói thực phẩm	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
19	Doanh nghiệp Demo 019	Địa chỉ minh họa, Việt Nam	\N	contact.0019@example.invalid	Viễn thông, Internet và dịch vụ số	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
22	Doanh nghiệp Demo 022	Địa chỉ minh họa, Việt Nam	\N	contact.0022@example.invalid	Viễn thông, công nghệ số và công nghiệp công nghệ cao	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
23	Doanh nghiệp Demo 023	Địa chỉ minh họa, Việt Nam	\N	contact.0023@example.invalid	Viễn thông, công nghệ thông tin và dịch vụ số	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
24	Doanh nghiệp Demo 024	Địa chỉ minh họa, Việt Nam	\N	contact.0024@example.invalid	Dịch vụ công nghệ thông tin và tích hợp hệ thống	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
25	Doanh nghiệp Demo 025	Địa chỉ minh họa, Việt Nam	\N	contact.0025@example.invalid	Phần mềm, an ninh mạng và công nghệ số	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
27	Doanh nghiệp Demo 027	Địa chỉ minh họa, Việt Nam	\N	contact.0027@example.invalid	Giải pháp, sản phẩm và dịch vụ công nghệ thông tin	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
26	Doanh nghiệp Demo 026	Địa chỉ minh họa, Việt Nam	\N	contact.0026@example.invalid	Dịch vụ công nghệ thông tin và tư vấn chuyển đổi số	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	https://example.invalid	t
\.


--
-- Data for Name: dot_thuc_tap; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dot_thuc_tap (id, hoc_ky, nam_hoc, ngay_bat_dau_dang_ky, ngay_ket_thuc_dang_ky, ngay_bat_dau_thuc_tap, ngay_ket_thuc_thuc_tap, trang_thai, ngay_tao, ngay_cap_nhat) FROM stdin;
1	Học kỳ 1	2026-2027	2026-09-30 00:00:00+07	2026-10-10 23:59:59.999+07	2026-10-10	2026-11-20	DANG_MO_DANG_KY	2026-09-30 08:15:41.491622	2026-09-30 08:15:41.491622
5	Học kỳ 1	2027-2028	2026-10-21 20:32:45.953+07	2027-09-24 17:00:00+07	2027-10-01	2027-11-30	DANG_MO_DANG_KY	2026-10-21 20:33:45.953406	2026-10-21 20:33:45.953406
2	Học kỳ 1	2026-2027	2026-09-30 00:00:00+07	2026-10-10 23:59:59.999+07	2026-10-11	2026-12-31	SAP_MO	2026-09-30 08:27:08.641471	2026-12-15 22:32:18.086978
4	Học kỳ 1	2026-2027	2026-09-30 14:31:00+07	2026-10-04 14:29:00+07	2026-10-05	2026-10-18	DANG_THUC_TAP	2026-09-30 14:30:44.83281	2026-12-15 22:32:18.086978
7	Học kỳ 2	2025-2026	2026-05-09 08:00:00+07	2026-06-08 17:00:00+07	2026-06-18	2026-09-06	DA_KET_THUC	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978
8	Học kỳ 1	2026-2027	2026-10-06 08:00:00+07	2026-11-10 17:00:00+07	2026-11-20	2027-02-18	DANG_THUC_TAP	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978
9	Học kỳ 2	2026-2027	2026-09-06 08:00:00+07	2026-10-01 17:00:00+07	2027-03-05	2027-05-24	CHO_BAT_DAU	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978
10	Học kỳ 2	2026-2027	2026-12-10 08:00:00+07	2026-12-27 17:00:00+07	2027-06-13	2027-09-01	DANG_MO_DANG_KY	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978
11	Học kỳ 1	2027-2028	2027-09-11 08:00:00+07	2027-10-06 17:00:00+07	2027-11-30	2028-02-18	SAP_MO	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978
\.


--
-- Data for Name: dot_thuc_tap_nganh; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dot_thuc_tap_nganh (id, dot_thuc_tap_id, nganh_hoc_id) FROM stdin;
\.


--
-- Data for Name: giang_vien; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.giang_vien (id, nguoi_dung_id, ma_giang_vien, ho_ten, so_dien_thoai, bo_mon, hoc_vi, ngay_tao, ngay_cap_nhat, danh_muc_giang_vien_id, chuc_vu, linh_vuc, ngay_sinh, gioi_tinh) FROM stdin;
4	6	DEMO-GV-0004	Giảng viên Demo 004	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	1	\N	\N	\N	\N
3	5	DEMO-GV-0003	Giảng viên Demo 003	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	74	Trưởng khoa	\N	\N	\N
5	7	DEMO-GV-0005	Giảng viên Demo 005	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	25	Trưởng khoa	\N	\N	\N
6	8	DEMO-GV-0006	Giảng viên Demo 006	\N	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	44	Trưởng khoa	\N	\N	\N
7	9	DEMO-GV-0007	Giảng viên Demo 007	\N	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	52	Trưởng khoa	\N	\N	\N
8	10	DEMO-GV-0008	Giảng viên Demo 008	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	57	Trưởng khoa	\N	\N	\N
9	11	DEMO-GV-0009	Giảng viên Demo 009	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	75	Phó Trưởng khoa	\N	\N	\N
10	12	DEMO-GV-0010	Giảng viên Demo 010	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	2	Phó Trưởng khoa	\N	\N	\N
11	13	DEMO-GV-0011	Giảng viên Demo 011	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	26	Phó Trưởng khoa	\N	\N	\N
12	14	DEMO-GV-0012	Giảng viên Demo 012	\N	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	45	Phó Trưởng khoa	\N	\N	\N
13	15	DEMO-GV-0013	Giảng viên Demo 013	\N	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	53	Giảng viên	\N	\N	\N
14	16	DEMO-GV-0014	Giảng viên Demo 014	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	58	Phó Trưởng khoa	\N	\N	\N
15	17	DEMO-GV-0015	Giảng viên Demo 015	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	76	Phó Trưởng khoa	\N	\N	\N
16	18	DEMO-GV-0016	Giảng viên Demo 016	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	3	\N	\N	\N	\N
17	19	DEMO-GV-0017	Giảng viên Demo 017	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	27	Phó Trưởng khoa	\N	\N	\N
18	20	DEMO-GV-0018	Giảng viên Demo 018	\N	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	46	Phó Trưởng khoa	\N	\N	\N
19	21	DEMO-GV-0019	Giảng viên Demo 019	\N	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	54	Giảng viên	\N	\N	\N
20	22	DEMO-GV-0020	Giảng viên Demo 020	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	59	Phó Trưởng khoa	\N	\N	\N
23	152	DEMO-GV-0023	Giảng viên Demo 023	\N	Khoa Công nghệ thông tin	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Công nghệ phần mềm	\N	\N
24	153	DEMO-GV-0024	Giảng viên Demo 024	\N	Khoa Cơ khí - Động lực	TS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên chính	Cơ khí chế tạo	\N	\N
25	154	DEMO-GV-0025	Giảng viên Demo 025	\N	Khoa Điện - Điện tử	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Kỹ thuật điện	\N	\N
26	155	DEMO-GV-0026	Giảng viên Demo 026	\N	Khoa Kỹ thuật hóa học	TS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên chính	Công nghệ hóa học	\N	\N
27	156	DEMO-GV-0027	Giảng viên Demo 027	\N	Khoa Môi trường	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Kỹ thuật môi trường	\N	\N
28	157	DEMO-GV-0028	Giảng viên Demo 028	\N	Khoa Xây dựng	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Kỹ thuật xây dựng	\N	\N
29	158	DEMO-GV-0029	Giảng viên Demo 029	\N	Khoa Kinh tế	TS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên chính	Kinh tế phát triển	\N	\N
30	159	DEMO-GV-0030	Giảng viên Demo 030	\N	Khoa Kế toán	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Kế toán doanh nghiệp	\N	\N
31	160	DEMO-GV-0031	Giảng viên Demo 031	\N	Khoa Quản trị kinh doanh	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Quản trị doanh nghiệp	\N	\N
32	161	DEMO-GV-0032	Giảng viên Demo 032	\N	Khoa Ngoại ngữ	TS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên chính	Ngôn ngữ Anh	\N	\N
33	162	DEMO-GV-0033	Giảng viên Demo 033	\N	Khoa Luật	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Luật kinh tế	\N	\N
34	163	DEMO-GV-0034	Giảng viên Demo 034	\N	Khoa Điều dưỡng	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Điều dưỡng	\N	\N
35	164	DEMO-GV-0035	Giảng viên Demo 035	\N	Khoa Dược	TS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên chính	Dược học	\N	\N
36	165	DEMO-GV-0036	Giảng viên Demo 036	\N	Khoa Nông nghiệp	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Nông học	\N	\N
1	3	DEMO-GV-0001	Giảng viên Demo 001	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	ThS.	2026-09-28 09:43:42.805269	2026-12-26 13:55:20.980624	72	\N	\N	\N	\N
2	4	DEMO-GV-0002	Giảng viên Demo 002	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 14:48:52.999354	2026-12-26 13:55:20.980624	43	\N	\N	\N	\N
21	23	DEMO-GV-0021	Giảng viên Demo 021	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	77	\N	\N	\N	\N
22	24	DEMO-GV-0022	Giảng viên Demo 022	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	4	\N	\N	\N	\N
37	166	DEMO-GV-0037	Giảng viên Demo 037	\N	Khoa Thủy sản	ThS.	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	Giảng viên	Nuôi trồng thủy sản	\N	\N
\.


--
-- Data for Name: ho_so_tai_lieu_sinh_vien; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ho_so_tai_lieu_sinh_vien (id, sinh_vien_id, dot_thuc_tap_id, dang_ky_thuc_tap_id, tai_lieu_bieu_mau_id, loai_tai_lieu, ten_file, duong_dan_file, trang_thai, nguoi_kiem_tra_id, nhan_xet, ngay_nop, ngay_cap_nhat) FROM stdin;
\.


--
-- Data for Name: lop_hoc; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.lop_hoc (id, ma_lop, nganh_id, khoa_nhap_hoc, dang_hoat_dong, ghi_chu, nguon, ngay_tao, ngay_cap_nhat) FROM stdin;
4	DA24CXH	2	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
5	DA25CXH	2	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
6	DA24XD	4	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
7	DA25XD	4	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
8	DA24XDGT	5	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
9	DA25XDGT	5	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
1	DA24QLTD	1	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
2	DA25QLTDA	1	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
3	DA25QLTDB	1	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
10	DA24DT	6	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
11	DA25DT	6	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
12	DA24KDA	7	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
13	DA24KDB	7	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
14	DA24KDC	7	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
15	DA25KDA	7	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
16	DA25KDB	7	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
17	DA25KDC	7	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
18	DA24CK	8	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
19	DA25CK	8	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
20	DA25CDT	9	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
21	DA24CNOTA	10	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
22	DA24CNOTB	10	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
23	DA25CNOTA	10	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
24	DA25CNOTB	10	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
25	DA24HH	11	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
26	DA25HH	11	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
27	DA25TTNT	12	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
28	DA24TTA	13	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
29	DA24TTB	13	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
30	DA24TTC	13	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
31	DA24TTD	13	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
32	DA25TTA	13	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
33	DA25TTB	13	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
34	DA25TTC	13	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
35	DA25TTD	13	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
36	DA25TT_EIP	13	2025	t	Có chương trình tích hợp tiếng Anh: DA25TT_EIP	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
37	DA24CTH	14	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
38	DA25CTH	14	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
39	DA24CNTP	15	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
40	DA25CNTP	15	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
41	DA24CNSH	16	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
42	DA25CNSH	16	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
43	DA24BVTV	17	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
44	DA25BVTV	17	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
45	DA24NN	18	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
46	DA25NN	18	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
47	DA24TS	19	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
48	DA25TS	19	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
49	DA24TYA	20	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
50	DA24TYB	20	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
51	DA24TYC	20	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
52	DA25TYA	20	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
53	DA25TYB	20	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
54	DA25TYC	20	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
55	DA24LQLC	22	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
56	DA25LQLC	22	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
57	DA24LA	23	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
58	DA24LB	23	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
59	DA24LC	23	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
60	DA25LA	23	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
61	DA25LB	23	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
62	DA25LC	23	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
63	DA24QKDA	24	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
64	DA24QKDB	24	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
65	DA25QKDA	24	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
66	DA25QKDB	24	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
67	DA25QKDC	24	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
68	DA24KTA	25	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
69	DA24KTB	25	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
70	DA25KTA	25	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
71	DA25KTB	25	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
72	DA24K	26	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
73	DA25K	26	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
74	DA24TCNHA	27	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
75	DA24TCNHB	27	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
76	DA25TCNHA	27	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
77	DA25TCNHB	27	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
78	DA24QV	28	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
79	DA25QVA	28	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
80	DA25QVB	28	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
81	DA25QVC	28	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
82	DA24QLNN	29	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
83	DA25QLNNA	29	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
84	DA25QLNNB	29	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
85	DA24TMDT	30	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
86	DA25TMDT	30	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
87	DA24ANH	31	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
88	DA25ANH	31	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
89	DA24NCT	32	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
90	DA25NCT	32	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
91	DA24NNAA	33	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
92	DA24NNAB	33	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
93	DA24NNAC	33	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
94	DA24NNAD	33	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
95	DA24NNAE	33	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
96	DA25NNAA	33	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
97	DA25NNAB	33	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
98	DA25NNAC	33	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
99	DA25NNAD	33	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
100	DA25NNAE	33	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
101	DA24NNK	34	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
102	DA25NNKA	34	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
103	DA25NNKB	34	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
104	DA24NNTQ	35	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
105	DA25NNTQ	35	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
106	DA24QDL	36	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
107	DA25QDLA	36	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
108	DA25QDLB	36	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
109	DA24VH	37	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
110	DA25VH	37	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
111	DA24YKA	38	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
112	DA24YKB	38	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
113	DA24YKC	38	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
114	DA24YKD	38	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
115	DA24YKE	38	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
116	DA25YKA	38	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
117	DA25YKB	38	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
118	DA25YKC	38	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
119	DA25YKD	38	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
120	DA25YKE	38	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
121	DA24RHMA	39	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
122	DA24RHMB	39	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
123	DA25RHMA	39	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
124	DA25RHMB	39	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
125	DA24DDA	40	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
126	DA24DDB	40	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
127	DA24DDC	40	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
128	DA24DDD	40	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
129	DA25DDA	40	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
130	DA25DDB	40	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
131	DA25DDC	40	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
132	DA25DDD	40	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
133	DA25DDE	40	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
134	DA24YHDP	41	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
135	DA25YHDP	41	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
136	DA24KTHY	42	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
137	DA25KTHY	42	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
138	DA24PHCNA	43	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
139	DA24PHCNB	43	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
140	DA25PHCNA	43	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
141	DA25PHCNB	43	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
142	DA24XYHA	44	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
143	DA24XYHB	44	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
144	DA25XYHA	44	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
145	DA25XYHB	44	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
146	DA24YTC	45	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
147	DA25YTC	45	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
148	DA24DA	46	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
149	DA24DB	46	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
150	DA24DC	46	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
151	DA25D	46	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
152	DA24HD	47	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
153	DA25HD	47	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
154	DA25KTMT	48	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
155	DA24QLTN	49	2024	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
156	DA25QLTN	49	2025	t	\N	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
157	DA23TTA	13	2023	t	Bổ sung từ thông tin người dùng cung cấp; cần đối chiếu nguồn TVU nếu dùng làm dữ liệu chính thức.	\N	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
158	DA23TTB	13	2023	t	Bổ sung từ thông tin người dùng cung cấp; cần đối chiếu nguồn TVU nếu dùng làm dữ liệu chính thức.	\N	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
159	DA23TTC	13	2023	t	Bổ sung từ thông tin người dùng cung cấp; cần đối chiếu nguồn TVU nếu dùng làm dữ liệu chính thức.	\N	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
\.


--
-- Data for Name: ma_mssv_nganh; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ma_mssv_nganh (id, nganh_id, khoa_nhap_hoc, prefix_mssv, xac_minh, ghi_chu, nguon, ngay_tao, ngay_cap_nhat) FROM stdin;
88	32	2023	1155	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
1	1	2023	1178	t	Đã đối chiếu	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
2	1	2024	1178	t	Đã đối chiếu	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
3	1	2025	1178	t	Đã đối chiếu	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
4	2	2023	1151	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
5	2	2024	1151	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
6	2	2025	1151	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
7	4	2023	1117	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
8	4	2024	1117	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
9	4	2025	1117	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
10	5	2023	1168	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
11	5	2024	1168	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
12	5	2025	1168	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
13	6	2023	1152	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-kinh-doanh-tvu-onschool/phu-luc-1-nguyen-kien-trung/115165162	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
14	6	2024	1152	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-kinh-doanh-tvu-onschool/phu-luc-1-nguyen-kien-trung/115165162	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
15	6	2025	1152	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-kinh-doanh-tvu-onschool/phu-luc-1-nguyen-kien-trung/115165162	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
16	7	2023	1121	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
17	7	2024	1121	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
19	8	2023	1118	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
18	7	2025	1121	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
20	8	2024	1118	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
21	8	2025	1118	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
22	9	2023	1196	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
23	9	2024	1196	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
24	9	2025	1196	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
25	10	2023	1180	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
26	10	2024	1180	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
27	10	2025	1180	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
28	11	2023	1126	t	Đã đối chiếu	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
29	11	2024	1126	t	Đã đối chiếu	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
30	11	2025	1126	t	Đã đối chiếu	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
31	12	2023	1195	t	Đã đối chiếu	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
32	12	2024	1195	t	Đã đối chiếu	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
33	12	2025	1195	t	Đã đối chiếu	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
34	13	2023	1101	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-quan-he-kh/bao-cao-tuan-2-thiet-ke-co-so-du-lieu-he-thong-dat-phong-da23ttd/164106797	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
35	13	2024	1101	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-quan-he-kh/bao-cao-tuan-2-thiet-ke-co-so-du-lieu-he-thong-dat-phong-da23ttd/164106797	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
36	13	2025	1101	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-quan-he-kh/bao-cao-tuan-2-thiet-ke-co-so-du-lieu-he-thong-dat-phong-da23ttd/164106797	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
37	14	2023	1165	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
38	14	2024	1165	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
39	14	2025	1165	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
40	15	2023	1162	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
41	15	2024	1162	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
42	15	2025	1162	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
43	16	2023	1177	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
44	16	2024	1177	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
45	16	2025	1177	t	Đã đối chiếu	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
46	17	2023	1115	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
47	17	2024	1115	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
48	17	2025	1115	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
49	18	2023	1147	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
50	18	2024	1147	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
51	18	2025	1147	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
52	19	2023	1103	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
53	19	2024	1103	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
54	19	2025	1103	t	Đã đối chiếu	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
55	20	2023	1113	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
56	20	2024	1113	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
57	20	2025	1113	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
58	22	2023	1192	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
59	22	2024	1192	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
60	22	2025	1192	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
61	23	2023	1141	t	Đã đối chiếu; mã lớp có nhiều nhánh	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
62	23	2024	1141	t	Đã đối chiếu; mã lớp có nhiều nhánh	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
63	23	2025	1141	t	Đã đối chiếu; mã lớp có nhiều nhánh	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
64	24	2023	1122	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
65	24	2024	1122	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
66	24	2025	1122	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
67	25	2023	1119	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
68	25	2024	1119	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
69	25	2025	1119	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
70	26	2023	1146	t	Đã đối chiếu	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
71	26	2024	1146	t	Đã đối chiếu	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
72	26	2025	1146	t	Đã đối chiếu	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
73	27	2023	1145	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
74	27	2024	1145	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
75	27	2025	1145	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
76	28	2023	1109	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
77	28	2024	1109	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
78	28	2025	1109	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
79	29	2023	1174	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
80	29	2024	1174	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
81	29	2025	1174	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
82	30	2023	1176	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
83	30	2024	1176	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
84	30	2025	1176	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
85	31	2023	1171	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
86	31	2024	1171	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
87	31	2025	1171	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
89	32	2024	1155	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
90	32	2025	1155	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
91	33	2023	1104	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
92	33	2024	1104	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
93	33	2025	1104	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
94	34	2023	1148	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
95	34	2024	1148	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
96	34	2025	1148	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
97	35	2023	1187	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
98	35	2024	1187	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
99	35	2025	1187	t	Đã đối chiếu	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
100	36	2023	1166	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
101	36	2024	1166	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
102	36	2025	1166	t	Đã đối chiếu	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
103	37	2023	1125	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
104	37	2024	1125	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
105	37	2025	1125	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
106	38	2023	1160	t	Đã đối chiếu	https://www.scribd.com/document/971926940/Da23yka-n1-1-1-t%E1%BB%95-3-%C6%B0u-Nh%C6%B0%E1%BB%A3c-%C4%90i%E1%BB%83m-C%E1%BB%A7a-%C4%90%C6%B0%E1%BB%9Dng-Tiem-B%E1%BA%AFp	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
107	38	2024	1160	t	Đã đối chiếu	https://www.scribd.com/document/971926940/Da23yka-n1-1-1-t%E1%BB%95-3-%C6%B0u-Nh%C6%B0%E1%BB%A3c-%C4%90i%E1%BB%83m-C%E1%BB%A7a-%C4%90%C6%B0%E1%BB%9Dng-Tiem-B%E1%BA%AFp	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
108	38	2025	1160	t	Đã đối chiếu	https://www.scribd.com/document/971926940/Da23yka-n1-1-1-t%E1%BB%95-3-%C6%B0u-Nh%C6%B0%E1%BB%A3c-%C4%90i%E1%BB%83m-C%E1%BB%A7a-%C4%90%C6%B0%E1%BB%9Dng-Tiem-B%E1%BA%AFp	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
109	39	2023	1164	t	Đã đối chiếu	https://www.scribd.com/document/1023168829/Danh-Sach-%C4%90a-K%C3%BD-12-Mar-2026-14-23-40-1-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
110	39	2024	1164	t	Đã đối chiếu	https://www.scribd.com/document/1023168829/Danh-Sach-%C4%90a-K%C3%BD-12-Mar-2026-14-23-40-1-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
111	39	2025	1164	t	Đã đối chiếu	https://www.scribd.com/document/1023168829/Danh-Sach-%C4%90a-K%C3%BD-12-Mar-2026-14-23-40-1-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
112	40	2023	1154	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
113	40	2024	1154	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
114	40	2025	1154	t	Đã đối chiếu	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
115	41	2023	1183	t	Đã đối chiếu	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
116	41	2024	1183	t	Đã đối chiếu	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
117	41	2025	1183	t	Đã đối chiếu	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
118	42	2023	1184	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
119	42	2024	1184	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
120	42	2025	1184	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
121	43	2023	1173	t	Đã đối chiếu	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
122	43	2024	1173	t	Đã đối chiếu	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
123	43	2025	1173	t	Đã đối chiếu	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
124	44	2023	1153	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
125	44	2024	1153	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
126	44	2025	1153	t	Đã đối chiếu	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
127	45	2023	1161	t	Đã đối chiếu	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
128	45	2024	1161	t	Đã đối chiếu	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
129	45	2025	1161	t	Đã đối chiếu	https://www.scribd.com/document/1071301957/2026-05-27-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
130	46	2023	1156	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
131	46	2024	1156	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
132	46	2025	1156	t	Đã đối chiếu	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
133	47	2023	1188	t	Đã đối chiếu; khóa 23 có tài liệu xuất hiện thêm 112623xxx	https://www.scribd.com/document/1070700988/SHGK-Truong-Y-Duoc	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
134	47	2023	1126	t	Đã đối chiếu; khóa 23 có tài liệu xuất hiện thêm 112623xxx	https://www.scribd.com/document/1070700988/SHGK-Truong-Y-Duoc	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
135	47	2024	1188	t	Đã đối chiếu; khóa 23 có tài liệu xuất hiện thêm 112623xxx	https://www.scribd.com/document/1070700988/SHGK-Truong-Y-Duoc	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
136	47	2025	1188	t	Đã đối chiếu; khóa 23 có tài liệu xuất hiện thêm 112623xxx	https://www.scribd.com/document/1070700988/SHGK-Truong-Y-Duoc	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
137	49	2023	1191	t	Đã đối chiếu	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
138	49	2024	1191	t	Đã đối chiếu	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
139	49	2025	1191	t	Đã đối chiếu	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
\.


--
-- Data for Name: nganh_hoc; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.nganh_hoc (id, ma_nganh, ten_nganh, nhom_nganh, ma_viet_tat_lop, prefix_mssv_mac_dinh, ghi_chu_lop, ghi_chu_mssv, nguon_lop, nguon_mssv, dang_hoat_dong, ngay_tao, ngay_cap_nhat) FROM stdin;
12	7480107	Trí tuệ nhân tạo	Kỹ thuật – Công nghệ	TTNT	1195	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
13	7480201	Công nghệ thông tin	Kỹ thuật – Công nghệ	TT	1101	Có chương trình tích hợp tiếng Anh: DA25TT_EIP	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-quan-he-kh/bao-cao-tuan-2-thiet-ke-co-so-du-lieu-he-thong-dat-phong-da23ttd/164106797	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
14	7310201	Chính trị học	Lý luận chính trị	CTH	1165	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
15	7540101	Công nghệ thực phẩm	Nông nghiệp – Sinh học – Thủy sản	CNTP	1162	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
16	7420201	Công nghệ sinh học	Nông nghiệp – Sinh học – Thủy sản	CNSH	1177	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
17	7620112	Bảo vệ thực vật	Nông nghiệp – Sinh học – Thủy sản	BVTV	1115	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
18	7620101	Nông nghiệp	Nông nghiệp – Sinh học – Thủy sản	NN	1147	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
19	7620301	Nuôi trồng thủy sản	Nông nghiệp – Sinh học – Thủy sản	TS	1103	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
20	7640101	Thú y	Nông nghiệp – Sinh học – Thủy sản	TY	1113	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
21	7519002	Công nghệ nông nghiệp	Nông nghiệp – Sinh học – Thủy sản	\N	\N	Ngành mới 2026; chưa xác minh mã lớp DA26	Ngành mới 2026	\N	https://tuyensinh.tvu.edu.vn/nganh-cong-nghe-nong-nghiep/	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
22	7510605	Logistics và Quản lý chuỗi cung ứng	Kinh tế – Luật – Logistics – Quản trị	LQLC	1192	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
23	7380101	Luật	Kinh tế – Luật – Logistics – Quản trị	L	1141	\N	Đã đối chiếu; mã lớp có nhiều nhánh	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1071301957/2026-05-27-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
24	7340101	Quản trị kinh doanh	Kinh tế – Luật – Logistics – Quản trị	QKD	1122	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
25	7340301	Kế toán	Kinh tế – Luật – Logistics – Quản trị	KT	1119	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
26	7310101	Kinh tế	Kinh tế – Luật – Logistics – Quản trị	K	1146	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
27	7340201	Tài chính – Ngân hàng	Kinh tế – Luật – Logistics – Quản trị	TCNH	1145	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
28	7340406	Quản trị văn phòng	Kinh tế – Luật – Logistics – Quản trị	QV	1109	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
29	7310205	Quản lý nhà nước	Kinh tế – Luật – Logistics – Quản trị	QLNN	1174	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
30	7340122	Thương mại điện tử	Kinh tế – Luật – Logistics – Quản trị	TMDT	1176	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
31	7210201	Âm nhạc học	Ngôn ngữ – Văn hóa – Nghệ thuật – Du lịch	ANH	1171	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
34	7220106	Ngôn ngữ Khmer	Ngôn ngữ – Văn hóa – Nghệ thuật – Du lịch	NNK	1148	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
35	7220204	Ngôn ngữ Trung Quốc	Ngôn ngữ – Văn hóa – Nghệ thuật – Du lịch	NNTQ	1187	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/11/Tms.-Thong-bao-KQ-trung-tuyen-HB-HKH-Thuong-gia-Dai-Loan-tai-Viet-Nam-2025.pdf	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
36	7810103	Quản trị dịch vụ du lịch và lữ hành	Ngôn ngữ – Văn hóa – Nghệ thuật – Du lịch	QDL	1166	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
37	7229040	Văn hóa học	Ngôn ngữ – Văn hóa – Nghệ thuật – Du lịch	VH	1125	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
38	7720101	Y khoa	Khoa học sức khỏe – Y Dược	YK	1160	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/971926940/Da23yka-n1-1-1-t%E1%BB%95-3-%C6%B0u-Nh%C6%B0%E1%BB%A3c-%C4%90i%E1%BB%83m-C%E1%BB%A7a-%C4%90%C6%B0%E1%BB%9Dng-Tiem-B%E1%BA%AFp	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
39	7720501	Răng – Hàm – Mặt	Khoa học sức khỏe – Y Dược	RHM	1164	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1023168829/Danh-Sach-%C4%90a-K%C3%BD-12-Mar-2026-14-23-40-1-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
40	7720301	Điều dưỡng	Khoa học sức khỏe – Y Dược	DD	1154	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
41	7720110	Y học dự phòng	Khoa học sức khỏe – Y Dược	YHDP	1183	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
42	7720602	Kỹ thuật hình ảnh y học	Khoa học sức khỏe – Y Dược	KTHY	1184	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
43	7720603	Kỹ thuật phục hồi chức năng	Khoa học sức khỏe – Y Dược	PHCN	1173	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/872525853/Danh-Sach-C%E1%BB%95-V%C5%A9-Bong-%C4%90a-02032025	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
44	7720601	Kỹ thuật xét nghiệm y học	Khoa học sức khỏe – Y Dược	XYH	1153	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
45	7720701	Y tế công cộng	Khoa học sức khỏe – Y Dược	YTC	1161	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1071301957/2026-05-27-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
46	7720201	Dược học	Khoa học sức khỏe – Y Dược	D	1156	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
47	7720203	Hóa dược	Khoa học sức khỏe – Y Dược	HD	1188	\N	Đã đối chiếu; khóa 23 có tài liệu xuất hiện thêm 112623xxx	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1070700988/SHGK-Truong-Y-Duoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
48	7520320	Kỹ thuật môi trường	Môi trường – Tài nguyên	KTMT	\N	\N	Chưa đủ dữ liệu công khai để kết luận prefix	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://cet.tvu.edu.vn/index.php/tuyen-sinh/thongbao-tuyensinh/xac-nhan-nhap-hoc-va-lam-thu-tuc-nhap-hoc-doi-voi-thi-sinh-trung-tuyen-dh-he-cq-dot-1-nam-2026	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
49	7850101	Quản lý tài nguyên và môi trường	Môi trường – Tài nguyên	QLTN	1191	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1071302050/DA24LDS-114124024-Le-Qui-Xuan-Dang-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
1	7810301	Quản lý thể dục thể thao	Xã hội – Tâm lý – Thể thao	QLTD	1178	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1071301782/GKYT-2-7-%C4%90%E1%BA%A1i-H%E1%BB%99i-Th%E1%BB%83-D%E1%BB%A5c-Th%E1%BB%83-Thao-Ph%C6%B0%E1%BB%9Dng-Long-%C4%90%E1%BB%A9c	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
2	7760101	Công tác xã hội	Xã hội – Tâm lý – Thể thao	CXH	1151	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.studocu.vn/vn/document/tra-vinh-university/ngon-ngu-hoc/danh-sach-sinh-vien-tham-gia-hoat-dong-truyen-phong-chong-ma-tuy-dh-tra-vinh/155712409	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
3	7310401	Tâm lý học	Xã hội – Tâm lý – Thể thao	\N	\N	Ngành mới 2026; chưa xác minh mã lớp DA26	Ngành mới 2026	\N	https://tuyensinh.tvu.edu.vn/	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
4	7510102	Công nghệ kỹ thuật công trình xây dựng	Kỹ thuật – Công nghệ	XD	1117	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/truong-dai-hoc-tra-vinh/danh-sach-tham-gia-ra-quan-ve-sinh-ntvt-21/140618029	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
5	7580205	Kỹ thuật xây dựng công trình giao thông	Kỹ thuật – Công nghệ	XDGT	1168	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/802308532/DS-A-ia-n-form9-16-2024-DS-Tham-gia-chuong-trinh-van-nghe-chao-doan-tan-SV	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
6	7510303	Công nghệ kỹ thuật điều khiển và tự động hóa	Kỹ thuật – Công nghệ	DT	1152	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.studocu.vn/vn/document/truong-dai-hoc-tra-vinh/quan-tri-kinh-doanh-tvu-onschool/phu-luc-1-nguyen-kien-trung/115165162	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
7	7510301	Công nghệ kỹ thuật điện, điện tử	Kỹ thuật – Công nghệ	KD	1121	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914540/Dssv-Tham-Du-Cong-Bo-Dhtv-pdf-145928-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
8	7510201	Công nghệ kỹ thuật cơ khí	Kỹ thuật – Công nghệ	CK	1118	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
9	7510203	Công nghệ kỹ thuật cơ điện tử	Kỹ thuật – Công nghệ	CDT	1196	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
10	7510205	Công nghệ kỹ thuật ô tô	Kỹ thuật – Công nghệ	CNOT	1180	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914533/Dssv-Tham-Du-Le-Phat-Dong-Sh-Chinh-Tri-pdf-15147-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
11	7510401	Công nghệ kỹ thuật hóa học	Kỹ thuật – Công nghệ	HH	1126	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1071301957/2026-05-27-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
32	7210210	Biểu diễn nhạc cụ truyền thống	Ngôn ngữ – Văn hóa – Nghệ thuật – Du lịch	NCT	1155	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://www.scribd.com/document/1077914535/shgk-truong-claska-pdf-15434-1	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
33	7220201	Ngôn ngữ Anh	Ngôn ngữ – Văn hóa – Nghệ thuật – Du lịch	NNA	1104	\N	Đã đối chiếu	https://daotao.tvu.edu.vn/images/thongbao/2025/12.THONG_BAO_SO_15_VE_VIEC_DANG_KY_HOC_PHAN_HOC_KY_2_NAM_HOC_2025-2026.pdf	https://ctsv.tvu.edu.vn/wp-content/uploads/2025/10/Thong-bao-Trung-tuyen-Hoc-bong-tai-tro-Fondation-Dela-Cheneliere-2025-2026.pdf	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
\.


--
-- Data for Name: nguoi_dung; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.nguoi_dung (id, email, mat_khau_hash, vai_tro, dang_hoat_dong, ngay_tao, ngay_cap_nhat, must_change_password, failed_login_attempts, login_locked_until) FROM stdin;
25	demo.student.0025@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
26	demo.student.0026@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
27	demo.student.0027@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
177	demo.mentor.0177@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
178	demo.mentor.0178@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
179	demo.mentor.0179@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
180	demo.mentor.0180@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
182	demo.mentor.0182@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
183	demo.mentor.0183@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
184	demo.mentor.0184@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
185	demo.mentor.0185@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
186	demo.mentor.0186@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
2	demo.student.0002@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-09-28 07:58:00.520143	2026-12-26 13:55:20.980624	f	0	\N
35	demo.student.0035@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
1	demo.admin.0001@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	ADMIN	t	2026-09-25 23:05:13.002279	2026-12-26 13:55:20.980624	f	0	\N
28	demo.student.0028@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
111	demo.student.0111@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
112	demo.student.0112@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
113	demo.student.0113@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
114	demo.student.0114@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
115	demo.student.0115@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
116	demo.student.0116@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
117	demo.student.0117@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
118	demo.student.0118@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
119	demo.student.0119@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
120	demo.student.0120@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
63	demo.student.0063@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
56	demo.student.0056@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
57	demo.student.0057@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
58	demo.student.0058@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
59	demo.student.0059@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
60	demo.student.0060@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
61	demo.student.0061@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
62	demo.student.0062@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
64	demo.student.0064@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
65	demo.student.0065@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
66	demo.student.0066@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
67	demo.student.0067@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
68	demo.student.0068@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
69	demo.student.0069@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
70	demo.student.0070@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
71	demo.student.0071@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
87	demo.student.0087@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
88	demo.student.0088@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
89	demo.student.0089@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
90	demo.student.0090@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
91	demo.student.0091@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
92	demo.student.0092@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
93	demo.student.0093@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
94	demo.student.0094@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
95	demo.student.0095@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
96	demo.student.0096@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
97	demo.student.0097@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
98	demo.student.0098@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
99	demo.student.0099@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
100	demo.student.0100@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
101	demo.student.0101@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
152	demo.lecturer.0152@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
153	demo.lecturer.0153@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
154	demo.lecturer.0154@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
155	demo.lecturer.0155@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
29	demo.student.0029@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
30	demo.student.0030@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
31	demo.student.0031@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
32	demo.student.0032@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
33	demo.student.0033@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
34	demo.student.0034@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
36	demo.student.0036@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
37	demo.student.0037@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
38	demo.student.0038@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
39	demo.student.0039@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
40	demo.student.0040@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
41	demo.student.0041@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
42	demo.student.0042@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
43	demo.student.0043@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
44	demo.student.0044@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
45	demo.student.0045@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-10-22 13:44:32.792076	2026-12-26 13:55:20.980624	f	0	\N
52	demo.student.0052@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
53	demo.student.0053@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
54	demo.student.0054@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
55	demo.student.0055@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
74	demo.student.0074@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
75	demo.student.0075@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
76	demo.student.0076@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
77	demo.student.0077@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
78	demo.student.0078@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
79	demo.student.0079@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
80	demo.student.0080@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
81	demo.student.0081@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
82	demo.student.0082@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
83	demo.student.0083@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
84	demo.student.0084@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
85	demo.student.0085@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
86	demo.student.0086@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
102	demo.student.0102@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
103	demo.student.0103@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
104	demo.student.0104@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
105	demo.student.0105@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
106	demo.student.0106@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
107	demo.student.0107@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
108	demo.student.0108@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
109	demo.student.0109@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
110	demo.student.0110@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
123	demo.student.0123@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
124	demo.student.0124@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
125	demo.student.0125@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
126	demo.student.0126@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
127	demo.student.0127@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
121	demo.student.0121@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
3	demo.lecturer.0003@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-09-28 09:43:42.805269	2026-12-26 13:55:20.980624	f	0	\N
151	demo.student.0151@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
122	demo.student.0122@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
128	demo.student.0128@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
129	demo.student.0129@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
130	demo.student.0130@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
131	demo.student.0131@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
132	demo.student.0132@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
134	demo.student.0134@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
135	demo.student.0135@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
136	demo.student.0136@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
137	demo.student.0137@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
138	demo.student.0138@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
139	demo.student.0139@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
140	demo.student.0140@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
141	demo.student.0141@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
142	demo.student.0142@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
143	demo.student.0143@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
144	demo.student.0144@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
145	demo.student.0145@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
146	demo.student.0146@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
147	demo.student.0147@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
148	demo.student.0148@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
13	demo.lecturer.0013@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
149	demo.student.0149@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
150	demo.student.0150@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
4	demo.lecturer.0004@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 14:48:52.999354	2026-12-26 13:55:20.980624	f	0	\N
14	demo.lecturer.0014@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
72	demo.student.0072@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
73	demo.student.0073@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
5	demo.lecturer.0005@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
7	demo.lecturer.0007@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
8	demo.lecturer.0008@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
9	demo.lecturer.0009@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
10	demo.lecturer.0010@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
11	demo.lecturer.0011@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
12	demo.lecturer.0012@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
15	demo.lecturer.0015@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
47	demo.mentor.0047@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-05 13:01:38.605199	2026-12-26 13:55:20.980624	f	0	\N
6	demo.lecturer.0006@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
19	demo.lecturer.0019@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
173	demo.mentor.0173@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
16	demo.lecturer.0016@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
17	demo.lecturer.0017@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
18	demo.lecturer.0018@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
20	demo.lecturer.0020@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
21	demo.lecturer.0021@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
22	demo.lecturer.0022@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
156	demo.lecturer.0156@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
157	demo.lecturer.0157@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
158	demo.lecturer.0158@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
159	demo.lecturer.0159@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
160	demo.lecturer.0160@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
161	demo.lecturer.0161@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
162	demo.lecturer.0162@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
163	demo.lecturer.0163@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
164	demo.lecturer.0164@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
165	demo.lecturer.0165@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
166	demo.lecturer.0166@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
133	demo.student.0133@st.tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
23	demo.lecturer.0023@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
24	demo.lecturer.0024@tvu.edu.vn	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624	f	0	\N
167	demo.mentor.0167@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
168	demo.mentor.0168@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
169	demo.mentor.0169@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
170	demo.mentor.0170@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
171	demo.mentor.0171@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
181	demo.mentor.0181@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
172	demo.mentor.0172@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
174	demo.mentor.0174@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
175	demo.mentor.0175@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
176	demo.mentor.0176@example.invalid	$2b$10$RGeYJ3sqpbewyc7dsH1Oj.jzhVSHmsjct8FJpX8/Je1JPDgqxU2tK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	f	0	\N
\.


--
-- Data for Name: password_reset_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.password_reset_requests (id, user_id, email, vai_tro, trang_thai, ngay_yeu_cau, ngay_xu_ly, admin_id, ghi_chu) FROM stdin;
1	47	demo.mentor.0047@example.invalid	MENTOR	resolved	2026-12-23 13:05:19.830276+07	2026-12-23 13:06:12.965652+07	1	\N
2	151	demo.student.0151@st.tvu.edu.vn	SINH_VIEN	resolved	2026-12-25 09:47:21.456708+07	2026-12-25 09:48:19.484161+07	1	\N
4	25	demo.student.0025@st.tvu.edu.vn	SINH_VIEN	pending	2026-12-24 09:54:49.350134+07	\N	\N	\N
5	26	demo.student.0026@st.tvu.edu.vn	SINH_VIEN	pending	2026-12-23 09:54:49.350134+07	\N	\N	\N
6	3	demo.lecturer.0003@tvu.edu.vn	GIANG_VIEN	pending	2026-12-22 09:54:49.350134+07	\N	\N	\N
7	4	demo.lecturer.0004@tvu.edu.vn	GIANG_VIEN	pending	2026-12-21 09:54:49.350134+07	\N	\N	\N
8	167	demo.mentor.0167@example.invalid	MENTOR	pending	2026-12-20 09:54:49.350134+07	\N	\N	\N
9	27	demo.student.0027@st.tvu.edu.vn	SINH_VIEN	resolved	2026-12-18 09:54:49.350134+07	2026-12-19 09:54:49.350134+07	1	\N
10	5	demo.lecturer.0005@tvu.edu.vn	GIANG_VIEN	resolved	2026-12-16 09:54:49.350134+07	2026-12-17 09:54:49.350134+07	1	\N
11	168	demo.mentor.0168@example.invalid	MENTOR	resolved	2026-12-14 09:54:49.350134+07	2026-12-15 09:54:49.350134+07	1	\N
12	28	demo.student.0028@st.tvu.edu.vn	SINH_VIEN	rejected	2026-12-12 09:54:49.350134+07	2026-12-13 09:54:49.350134+07	1	\N
3	2	demo.student.0002@st.tvu.edu.vn	SINH_VIEN	resolved	2026-12-24 21:54:49.350134+07	2026-12-25 09:59:48.620455+07	1	\N
\.


--
-- Data for Name: phan_cong_giang_vien; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.phan_cong_giang_vien (id, dang_ky_thuc_tap_id, giang_vien_id, ngay_phan_cong, ghi_chu) FROM stdin;
6	11	3	2026-10-30 14:07:22.011602	\N
7	12	4	2026-10-11 00:00:00	\N
8	13	4	2026-10-11 00:00:00	\N
9	14	4	2026-10-11 00:00:00	\N
10	15	4	2026-10-11 00:00:00	\N
11	16	4	2026-10-11 00:00:00	\N
12	17	5	2026-10-11 00:00:00	\N
13	18	5	2026-10-05 00:00:00	\N
14	19	5	2026-10-05 00:00:00	\N
15	20	5	2026-10-05 00:00:00	\N
16	21	5	2026-10-05 00:00:00	\N
1	1	16	2026-10-31 12:54:46.991328	\N
30	2	16	2026-10-31 12:54:46.991328	\N
31	3	16	2026-10-31 12:54:46.991328	\N
32	4	16	2026-10-31 12:54:46.991328	\N
33	5	16	2026-10-31 12:54:46.991328	\N
34	6	16	2026-10-31 12:54:46.991328	\N
2	7	16	2026-10-31 12:54:46.991328	\N
3	8	16	2026-10-31 12:54:46.991328	\N
4	9	16	2026-10-31 12:54:46.991328	\N
5	10	16	2026-10-31 12:54:46.991328	\N
29	23	16	2026-10-31 22:54:27.714669	\N
35	24	23	2026-12-15 19:45:56.614016	\N
36	25	24	2026-12-15 19:45:56.614016	\N
37	26	25	2026-12-15 19:45:56.614016	\N
38	27	26	2026-12-15 19:45:56.614016	\N
39	28	27	2026-12-15 19:45:56.614016	\N
40	29	28	2026-12-15 19:45:56.614016	\N
41	30	29	2026-12-15 19:45:56.614016	\N
42	31	30	2026-12-15 19:45:56.614016	\N
43	32	31	2026-12-15 19:45:56.614016	\N
44	33	32	2026-12-15 19:45:56.614016	\N
45	34	33	2026-12-15 19:45:56.614016	\N
46	35	34	2026-12-15 19:45:56.614016	\N
47	36	35	2026-12-15 19:45:56.614016	\N
48	37	36	2026-12-15 19:45:56.614016	\N
49	38	37	2026-12-15 19:45:56.614016	\N
50	39	23	2026-12-15 19:45:56.614016	\N
51	40	24	2026-12-15 19:45:56.614016	\N
52	41	25	2026-12-15 19:45:56.614016	\N
53	42	26	2026-12-15 19:45:56.614016	\N
54	43	27	2026-12-15 19:45:56.614016	\N
55	44	23	2026-12-15 19:45:56.614016	\N
56	45	24	2026-12-15 19:45:56.614016	\N
57	46	25	2026-12-15 19:45:56.614016	\N
58	47	26	2026-12-15 19:45:56.614016	\N
59	48	27	2026-12-15 19:45:56.614016	\N
60	49	28	2026-12-15 19:45:56.614016	\N
61	50	29	2026-12-15 19:45:56.614016	\N
62	51	30	2026-12-15 19:45:56.614016	\N
63	52	31	2026-12-15 19:45:56.614016	\N
64	53	32	2026-12-15 19:45:56.614016	\N
65	54	33	2026-12-15 19:45:56.614016	\N
66	55	34	2026-12-15 19:45:56.614016	\N
67	56	35	2026-12-15 19:45:56.614016	\N
68	57	36	2026-12-15 19:45:56.614016	\N
69	58	37	2026-12-15 19:45:56.614016	\N
70	59	29	2026-12-15 19:45:56.614016	\N
71	60	30	2026-12-15 19:45:56.614016	\N
72	61	31	2026-12-15 19:45:56.614016	\N
73	62	32	2026-12-15 19:45:56.614016	\N
74	63	33	2026-12-15 19:45:56.614016	\N
75	64	34	2026-12-15 19:45:56.614016	\N
76	65	35	2026-12-15 19:45:56.614016	\N
77	66	36	2026-12-15 19:45:56.614016	\N
78	67	37	2026-12-15 19:45:56.614016	\N
79	68	23	2026-12-15 19:45:56.614016	\N
80	69	24	2026-12-15 19:45:56.614016	\N
81	70	25	2026-12-15 19:45:56.614016	\N
82	71	26	2026-12-15 19:45:56.614016	\N
83	72	27	2026-12-15 19:45:56.614016	\N
84	73	28	2026-12-15 19:45:56.614016	\N
85	74	29	2026-12-15 19:45:56.614016	\N
86	75	30	2026-12-15 19:45:56.614016	\N
87	76	31	2026-12-15 19:45:56.614016	\N
88	77	32	2026-12-15 19:45:56.614016	\N
89	78	33	2026-12-15 19:45:56.614016	\N
90	79	34	2026-12-15 19:45:56.614016	\N
91	80	35	2026-12-15 19:45:56.614016	\N
92	81	36	2026-12-15 19:45:56.614016	\N
93	82	37	2026-12-15 19:45:56.614016	\N
94	83	23	2026-12-15 19:45:56.614016	\N
\.


--
-- Data for Name: sinh_vien; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sinh_vien (id, nguoi_dung_id, ma_sinh_vien, ho_ten, ngay_sinh, gioi_tinh, so_dien_thoai, lop, nganh, khoa_hoc, ngay_tao, ngay_cap_nhat) FROM stdin;
1	2	900000001	Sinh viên Demo 001	2002-02-02	\N	\N	DEMO-02	CNTT	23	2026-09-28 07:58:00.520143	2026-12-26 13:55:20.980624
22	45	900000022	Sinh viên Demo 022	2002-11-23	\N	\N	DEMO-07	Công nghệ thông tin	2023	2026-10-22 13:44:32.792076	2026-12-26 13:55:20.980624
122	151	900000122	Sinh viên Demo 122	2004-03-15	\N	\N	DEMO-03	Quản trị văn phòng	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
2	25	900000002	Sinh viên Demo 002	2003-03-03	\N	\N	DEMO-03	Tài chính – Ngân hàng	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
3	26	900000003	Sinh viên Demo 003	2004-04-04	\N	\N	DEMO-04	Công nghệ kỹ thuật điều khiển và tự động hóa	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
4	27	900000004	Sinh viên Demo 004	2005-05-05	\N	\N	DEMO-05	Kỹ thuật phục hồi chức năng	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
5	28	900000005	Sinh viên Demo 005	2006-06-06	\N	\N	DEMO-06	Ngôn ngữ Anh	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
6	29	900000006	Sinh viên Demo 006	2007-07-07	\N	\N	DEMO-07	Quản trị dịch vụ du lịch và lữ hành	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
7	30	900000007	Sinh viên Demo 007	2001-08-08	\N	\N	DEMO-08	Ngôn ngữ Trung Quốc	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
8	31	900000008	Sinh viên Demo 008	2002-09-09	\N	\N	DEMO-01	Nuôi trồng thủy sản	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
9	32	900000009	Sinh viên Demo 009	2003-10-10	\N	\N	DEMO-02	Quản trị kinh doanh	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
10	33	900000010	Sinh viên Demo 010	2004-11-11	\N	\N	DEMO-03	Quản trị văn phòng	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
11	34	900000011	Sinh viên Demo 011	2005-12-12	\N	\N	DEMO-04	Y học dự phòng	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
12	35	900000012	Sinh viên Demo 012	2006-01-13	\N	\N	DEMO-05	Thương mại điện tử	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
13	36	900000013	Sinh viên Demo 013	2007-02-14	\N	\N	DEMO-06	Luật	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
14	37	900000014	Sinh viên Demo 014	2001-03-15	\N	\N	DEMO-07	Công nghệ kỹ thuật cơ điện tử	2025	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
15	38	900000015	Sinh viên Demo 015	2002-04-16	\N	\N	DEMO-08	Kinh tế	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
16	39	900000016	Sinh viên Demo 016	2003-05-17	\N	\N	DEMO-01	Biểu diễn nhạc cụ truyền thống	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
17	40	900000017	Sinh viên Demo 017	2004-06-18	\N	\N	DEMO-02	Công nghệ kỹ thuật hóa học	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
18	41	900000018	Sinh viên Demo 018	2005-07-19	\N	\N	DEMO-03	Hóa dược	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
19	42	900000019	Sinh viên Demo 019	2006-08-20	\N	\N	DEMO-04	Y tế công cộng	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
20	43	900000020	Sinh viên Demo 020	2007-09-21	\N	\N	DEMO-05	Quản lý nhà nước	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
21	44	900000021	Sinh viên Demo 021	2001-10-22	\N	\N	DEMO-06	Nông nghiệp	2024	2026-10-21 20:33:45.953406	2026-12-26 13:55:20.980624
23	52	900000023	Sinh viên Demo 023	2003-12-24	\N	\N	DEMO-08	Quản lý thể dục thể thao	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
30	59	900000030	Sinh viên Demo 030	2003-07-04	\N	\N	DEMO-07	Công nghệ kỹ thuật cơ điện tử	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
37	66	900000037	Sinh viên Demo 037	2003-02-11	\N	\N	DEMO-06	Công nghệ sinh học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
40	69	900000040	Sinh viên Demo 040	2006-05-14	\N	\N	DEMO-01	Nuôi trồng thủy sản	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
50	79	900000050	Sinh viên Demo 050	2002-03-24	\N	\N	DEMO-03	Thương mại điện tử	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
57	86	900000057	Sinh viên Demo 057	2002-10-04	\N	\N	DEMO-02	Văn hóa học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
60	89	900000060	Sinh viên Demo 060	2005-01-07	\N	\N	DEMO-05	Điều dưỡng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
70	99	900000070	Sinh viên Demo 070	2001-11-17	\N	\N	DEMO-07	Công tác xã hội	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
77	106	900000077	Sinh viên Demo 077	2001-06-24	\N	\N	DEMO-06	Công nghệ kỹ thuật hóa học	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
83	112	900000083	Sinh viên Demo 083	2007-12-03	\N	\N	DEMO-04	Nông nghiệp	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
84	113	900000084	Sinh viên Demo 084	2001-01-04	\N	\N	DEMO-05	Nuôi trồng thủy sản	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
85	114	900000085	Sinh viên Demo 085	2002-02-05	\N	\N	DEMO-06	Thú y	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
86	115	900000086	Sinh viên Demo 086	2003-03-06	\N	\N	DEMO-07	Logistics và Quản lý chuỗi cung ứng	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
87	116	900000087	Sinh viên Demo 087	2004-04-07	\N	\N	DEMO-08	Luật	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
88	117	900000088	Sinh viên Demo 088	2005-05-08	\N	\N	DEMO-01	Quản trị kinh doanh	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
89	118	900000089	Sinh viên Demo 089	2006-06-09	\N	\N	DEMO-02	Kế toán	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
90	119	900000090	Sinh viên Demo 090	2007-07-10	\N	\N	DEMO-03	Kinh tế	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
91	120	900000091	Sinh viên Demo 091	2001-08-11	\N	\N	DEMO-04	Tài chính – Ngân hàng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
92	121	900000092	Sinh viên Demo 092	2002-09-12	\N	\N	DEMO-05	Quản trị văn phòng	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
93	122	900000093	Sinh viên Demo 093	2003-10-13	\N	\N	DEMO-06	Quản lý nhà nước	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
94	123	900000094	Sinh viên Demo 094	2004-11-14	\N	\N	DEMO-07	Thương mại điện tử	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
95	124	900000095	Sinh viên Demo 095	2005-12-15	\N	\N	DEMO-08	Âm nhạc học	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
24	53	900000024	Sinh viên Demo 024	2004-01-25	\N	\N	DEMO-01	Công tác xã hội	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
25	54	900000025	Sinh viên Demo 025	2005-02-26	\N	\N	DEMO-02	Công nghệ kỹ thuật công trình xây dựng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
26	55	900000026	Sinh viên Demo 026	2006-03-27	\N	\N	DEMO-03	Kỹ thuật xây dựng công trình giao thông	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
27	56	900000027	Sinh viên Demo 027	2007-04-01	\N	\N	DEMO-04	Công nghệ kỹ thuật điều khiển và tự động hóa	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
28	57	900000028	Sinh viên Demo 028	2001-05-02	\N	\N	DEMO-05	Công nghệ kỹ thuật điện, điện tử	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
29	58	900000029	Sinh viên Demo 029	2002-06-03	\N	\N	DEMO-06	Công nghệ kỹ thuật cơ khí	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
31	60	900000031	Sinh viên Demo 031	2004-08-05	\N	\N	DEMO-08	Công nghệ kỹ thuật ô tô	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
32	61	900000032	Sinh viên Demo 032	2005-09-06	\N	\N	DEMO-01	Công nghệ kỹ thuật hóa học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
33	62	900000033	Sinh viên Demo 033	2006-10-07	\N	\N	DEMO-02	Trí tuệ nhân tạo	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
34	63	900000034	Sinh viên Demo 034	2007-11-08	\N	\N	DEMO-03	Công nghệ thông tin	2023	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
35	64	900000035	Sinh viên Demo 035	2001-12-09	\N	\N	DEMO-04	Chính trị học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
36	65	900000036	Sinh viên Demo 036	2002-01-10	\N	\N	DEMO-05	Công nghệ thực phẩm	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
38	67	900000038	Sinh viên Demo 038	2004-03-12	\N	\N	DEMO-07	Bảo vệ thực vật	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
39	68	900000039	Sinh viên Demo 039	2005-04-13	\N	\N	DEMO-08	Nông nghiệp	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
41	70	900000041	Sinh viên Demo 041	2007-06-15	\N	\N	DEMO-02	Thú y	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
42	71	900000042	Sinh viên Demo 042	2001-07-16	\N	\N	DEMO-03	Logistics và Quản lý chuỗi cung ứng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
43	72	900000043	Sinh viên Demo 043	2002-08-17	\N	\N	DEMO-04	Luật	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
44	73	900000044	Sinh viên Demo 044	2003-09-18	\N	\N	DEMO-05	Quản trị kinh doanh	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
45	74	900000045	Sinh viên Demo 045	2004-10-19	\N	\N	DEMO-06	Kế toán	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
46	75	900000046	Sinh viên Demo 046	2005-11-20	\N	\N	DEMO-07	Kinh tế	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
47	76	900000047	Sinh viên Demo 047	2006-12-21	\N	\N	DEMO-08	Tài chính – Ngân hàng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
48	77	900000048	Sinh viên Demo 048	2007-01-22	\N	\N	DEMO-01	Quản trị văn phòng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
49	78	900000049	Sinh viên Demo 049	2001-02-23	\N	\N	DEMO-02	Quản lý nhà nước	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
51	80	900000051	Sinh viên Demo 051	2003-04-25	\N	\N	DEMO-04	Âm nhạc học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
52	81	900000052	Sinh viên Demo 052	2004-05-26	\N	\N	DEMO-05	Biểu diễn nhạc cụ truyền thống	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
53	82	900000053	Sinh viên Demo 053	2005-06-27	\N	\N	DEMO-06	Ngôn ngữ Anh	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
54	83	900000054	Sinh viên Demo 054	2006-07-01	\N	\N	DEMO-07	Ngôn ngữ Khmer	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
55	84	900000055	Sinh viên Demo 055	2007-08-02	\N	\N	DEMO-08	Ngôn ngữ Trung Quốc	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
56	85	900000056	Sinh viên Demo 056	2001-09-03	\N	\N	DEMO-01	Quản trị dịch vụ du lịch và lữ hành	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
58	87	900000058	Sinh viên Demo 058	2003-11-05	\N	\N	DEMO-03	Y khoa	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
59	88	900000059	Sinh viên Demo 059	2004-12-06	\N	\N	DEMO-04	Răng – Hàm – Mặt	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
61	90	900000061	Sinh viên Demo 061	2006-02-08	\N	\N	DEMO-06	Y học dự phòng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
62	91	900000062	Sinh viên Demo 062	2007-03-09	\N	\N	DEMO-07	Kỹ thuật hình ảnh y học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
63	92	900000063	Sinh viên Demo 063	2001-04-10	\N	\N	DEMO-08	Kỹ thuật phục hồi chức năng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
64	93	900000064	Sinh viên Demo 064	2002-05-11	\N	\N	DEMO-01	Kỹ thuật xét nghiệm y học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
65	94	900000065	Sinh viên Demo 065	2003-06-12	\N	\N	DEMO-02	Y tế công cộng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
66	95	900000066	Sinh viên Demo 066	2004-07-13	\N	\N	DEMO-03	Dược học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
67	96	900000067	Sinh viên Demo 067	2005-08-14	\N	\N	DEMO-04	Hóa dược	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
68	97	900000068	Sinh viên Demo 068	2006-09-15	\N	\N	DEMO-05	Quản lý tài nguyên và môi trường	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
69	98	900000069	Sinh viên Demo 069	2007-10-16	\N	\N	DEMO-06	Quản lý thể dục thể thao	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
71	100	900000071	Sinh viên Demo 071	2002-12-18	\N	\N	DEMO-08	Công nghệ kỹ thuật công trình xây dựng	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
72	101	900000072	Sinh viên Demo 072	2003-01-19	\N	\N	DEMO-01	Kỹ thuật xây dựng công trình giao thông	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
73	102	900000073	Sinh viên Demo 073	2004-02-20	\N	\N	DEMO-02	Công nghệ kỹ thuật điều khiển và tự động hóa	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
74	103	900000074	Sinh viên Demo 074	2005-03-21	\N	\N	DEMO-03	Công nghệ kỹ thuật điện, điện tử	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
75	104	900000075	Sinh viên Demo 075	2006-04-22	\N	\N	DEMO-04	Công nghệ kỹ thuật cơ khí	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
76	105	900000076	Sinh viên Demo 076	2007-05-23	\N	\N	DEMO-05	Công nghệ kỹ thuật ô tô	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
78	107	900000078	Sinh viên Demo 078	2002-07-25	\N	\N	DEMO-07	Công nghệ thông tin	2023	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
79	108	900000079	Sinh viên Demo 079	2003-08-26	\N	\N	DEMO-08	Chính trị học	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
80	109	900000080	Sinh viên Demo 080	2004-09-27	\N	\N	DEMO-01	Công nghệ thực phẩm	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
81	110	900000081	Sinh viên Demo 081	2005-10-01	\N	\N	DEMO-02	Công nghệ sinh học	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
82	111	900000082	Sinh viên Demo 082	2006-11-02	\N	\N	DEMO-03	Bảo vệ thực vật	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
96	125	900000096	Sinh viên Demo 096	2006-01-16	\N	\N	DEMO-01	Biểu diễn nhạc cụ truyền thống	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
97	126	900000097	Sinh viên Demo 097	2007-02-17	\N	\N	DEMO-02	Ngôn ngữ Anh	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
98	127	900000098	Sinh viên Demo 098	2001-03-18	\N	\N	DEMO-03	Ngôn ngữ Khmer	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
99	128	900000099	Sinh viên Demo 099	2002-04-19	\N	\N	DEMO-04	Ngôn ngữ Trung Quốc	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
100	129	900000100	Sinh viên Demo 100	2003-05-20	\N	\N	DEMO-05	Quản trị dịch vụ du lịch và lữ hành	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
101	130	900000101	Sinh viên Demo 101	2004-06-21	\N	\N	DEMO-06	Văn hóa học	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
102	131	900000102	Sinh viên Demo 102	2005-07-22	\N	\N	DEMO-07	Y khoa	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
103	132	900000103	Sinh viên Demo 103	2006-08-23	\N	\N	DEMO-08	Răng – Hàm – Mặt	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
104	133	900000104	Sinh viên Demo 104	2007-09-24	\N	\N	DEMO-01	Điều dưỡng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
105	134	900000105	Sinh viên Demo 105	2001-10-25	\N	\N	DEMO-02	Y học dự phòng	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
106	135	900000106	Sinh viên Demo 106	2002-11-26	\N	\N	DEMO-03	Kỹ thuật hình ảnh y học	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
107	136	900000107	Sinh viên Demo 107	2003-12-27	\N	\N	DEMO-04	Kỹ thuật phục hồi chức năng	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
108	137	900000108	Sinh viên Demo 108	2004-01-01	\N	\N	DEMO-05	Kỹ thuật xét nghiệm y học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
109	138	900000109	Sinh viên Demo 109	2005-02-02	\N	\N	DEMO-06	Y tế công cộng	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
110	139	900000110	Sinh viên Demo 110	2006-03-03	\N	\N	DEMO-07	Dược học	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
111	140	900000111	Sinh viên Demo 111	2007-04-04	\N	\N	DEMO-08	Hóa dược	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
112	141	900000112	Sinh viên Demo 112	2001-05-05	\N	\N	DEMO-01	Quản lý tài nguyên và môi trường	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
113	142	900000113	Sinh viên Demo 113	2002-06-06	\N	\N	DEMO-02	Quản lý thể dục thể thao	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
114	143	900000114	Sinh viên Demo 114	2003-07-07	\N	\N	DEMO-03	Công nghệ kỹ thuật điện, điện tử	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
115	144	900000115	Sinh viên Demo 115	2004-08-08	\N	\N	DEMO-04	Công nghệ kỹ thuật ô tô	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
116	145	900000116	Sinh viên Demo 116	2005-09-09	\N	\N	DEMO-05	Công nghệ thông tin	2023	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
117	146	900000117	Sinh viên Demo 117	2006-10-10	\N	\N	DEMO-06	Thú y	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
118	147	900000118	Sinh viên Demo 118	2007-11-11	\N	\N	DEMO-07	Luật	2024	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
119	148	900000119	Sinh viên Demo 119	2001-12-12	\N	\N	DEMO-08	Quản trị kinh doanh	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
120	149	900000120	Sinh viên Demo 120	2002-01-13	\N	\N	DEMO-01	Kế toán	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
121	150	900000121	Sinh viên Demo 121	2003-02-14	\N	\N	DEMO-02	Tài chính – Ngân hàng	2025	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624
\.


--
-- Data for Name: tai_lieu_bieu_mau; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tai_lieu_bieu_mau (id, ten_tai_lieu, mo_ta, loai_tai_lieu, doi_tuong, dot_thuc_tap_id, phien_ban, ten_file, duong_dan_file, cong_bo, nguoi_tao_id, ngay_tao, ngay_cap_nhat, ma_seed, ngay_cong_bo, kich_thuoc_bytes) FROM stdin;
1	Biểu mẫu demo 1	Biểu mẫu tham khảo phục vụ demo hệ thống.	DON_XIN_THUC_TAP	SINH_VIEN	\N	1	bieu-mau-demo-1.docx	demo/forms/form-1.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_DON_XIN_THUC_TAP	2026-12-14 13:45:15.94349+07	2901
2	Biểu mẫu demo 2	Biểu mẫu tham khảo phục vụ demo hệ thống.	PHIEU_DANG_KY	SINH_VIEN	\N	1	bieu-mau-demo-2.docx	demo/forms/form-2.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_PHIEU_DANG_KY	2026-12-14 13:45:15.94349+07	2888
3	Biểu mẫu demo 3	Biểu mẫu tham khảo phục vụ demo hệ thống.	GIAY_GIOI_THIEU	SINH_VIEN	\N	1	bieu-mau-demo-3.docx	demo/forms/form-3.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_GIAY_GIOI_THIEU	2026-12-14 13:45:15.94349+07	2876
4	Biểu mẫu demo 4	Biểu mẫu tham khảo phục vụ demo hệ thống.	GIAY_TIEP_NHAN	SINH_VIEN	\N	1	bieu-mau-demo-4.docx	demo/forms/form-4.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_GIAY_TIEP_NHAN	2026-12-14 13:45:15.94349+07	2802
5	Biểu mẫu demo 5	Biểu mẫu tham khảo phục vụ demo hệ thống.	KE_HOACH	SINH_VIEN	\N	1	bieu-mau-demo-5.docx	demo/forms/form-5.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_KE_HOACH	2026-12-14 13:45:15.94349+07	2904
6	Biểu mẫu demo 6	Biểu mẫu tham khảo phục vụ demo hệ thống.	NHAT_KY	SINH_VIEN	\N	1	bieu-mau-demo-6.docx	demo/forms/form-6.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_NHAT_KY	2026-12-14 13:45:15.94349+07	2695
7	Biểu mẫu demo 7	Biểu mẫu tham khảo phục vụ demo hệ thống.	DE_CUONG	SINH_VIEN	\N	1	bieu-mau-demo-7.docx	demo/forms/form-7.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_DE_CUONG	2026-12-14 13:45:15.94349+07	2920
8	Biểu mẫu demo 8	Biểu mẫu tham khảo phục vụ demo hệ thống.	BAO_CAO_CUOI_KY	SINH_VIEN	\N	1	bieu-mau-demo-8.docx	demo/forms/form-8.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_BAO_CAO_CUOI_KY	2026-12-14 13:45:15.94349+07	3038
9	Biểu mẫu demo 9	Biểu mẫu tham khảo phục vụ demo hệ thống.	NHAN_XET_DOANH_NGHIEP	SINH_VIEN	\N	1	bieu-mau-demo-9.docx	demo/forms/form-9.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_NHAN_XET_DOANH_NGHIEP	2026-12-14 13:45:15.94349+07	2860
10	Biểu mẫu demo 10	Biểu mẫu tham khảo phục vụ demo hệ thống.	PHIEU_DANH_GIA	SINH_VIEN	\N	1	bieu-mau-demo-10.docx	demo/forms/form-10.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_PHIEU_DANH_GIA	2026-12-14 13:45:15.94349+07	2854
11	Biểu mẫu demo 11	Biểu mẫu tham khảo phục vụ demo hệ thống.	XAC_NHAN_HOAN_THANH	SINH_VIEN	\N	1	bieu-mau-demo-11.docx	demo/forms/form-11.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_XAC_NHAN_HOAN_THANH	2026-12-14 13:45:15.94349+07	2752
\.


--
-- Data for Name: thong_bao_admin_da_doc; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.thong_bao_admin_da_doc (nguoi_dung_id, loai, tham_chieu_id, ngay_doc) FROM stdin;
1	PASSWORD_RESET_REQUEST	1	2026-12-23 13:05:47.360168+07
1	REGISTRATION_PENDING	84	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	85	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	86	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	87	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	88	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	89	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	90	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	91	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	92	2026-12-23 13:12:56.312723+07
1	REGISTRATION_PENDING	93	2026-12-23 13:12:56.312723+07
1	INTERNSHIP_PERIOD_CLOSING	10	2026-12-25 09:47:43.693829+07
1	PASSWORD_RESET_REQUEST	2	2026-12-25 09:47:48.400931+07
\.


--
-- Data for Name: thong_bao_nguoi_dung; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.thong_bao_nguoi_dung (id, nguoi_dung_id, loai, khoa_su_kien, tieu_de, noi_dung, duong_dan, ngay_tao, ngay_doc) FROM stdin;
607	176	SYSTEM	dataset-v1-mentor-assignment-53	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
1484	1	REGISTRATION_PENDING	87	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-10 09:00:00+07	\N
1485	1	REGISTRATION_PENDING	88	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-10 09:00:00+07	\N
1486	1	REGISTRATION_PENDING	89	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-10 09:00:00+07	\N
1487	1	REGISTRATION_PENDING	90	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-10 09:00:00+07	\N
1488	1	REGISTRATION_PENDING	91	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-11 09:00:00+07	\N
1489	1	REGISTRATION_PENDING	92	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-11 09:00:00+07	\N
1490	1	REGISTRATION_PENDING	93	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-11 09:00:00+07	\N
674	88	SYSTEM	dataset-v1-report-60	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
1336	161	SYSTEM	dataset-v1-assignment-62	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1338	162	SYSTEM	dataset-v1-assignment-63	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1340	163	SYSTEM	dataset-v1-assignment-64	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1342	164	SYSTEM	dataset-v1-assignment-65	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1344	165	SYSTEM	dataset-v1-assignment-66	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1346	166	SYSTEM	dataset-v1-assignment-67	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1348	152	SYSTEM	dataset-v1-assignment-68	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1350	153	SYSTEM	dataset-v1-assignment-69	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1352	154	SYSTEM	dataset-v1-assignment-70	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1354	155	SYSTEM	dataset-v1-assignment-71	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1356	156	SYSTEM	dataset-v1-assignment-72	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1	2	LECTURER_FEEDBACK	progress:22:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-10-31 12:54:46.991328+07	\N
2	2	LECTURER_ASSIGNED	assignment:29:2026-10-31 22:54:27.714669	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-10-31 22:54:27.714669+07	\N
3	2	LECTURER_ASSIGNED	assignment:1:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-10-31 12:54:46.991328+07	\N
10	47	MENTOR_STUDENT_ASSIGNED	registration:2:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
11	47	MENTOR_STUDENT_ASSIGNED	registration:4:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
12	47	MENTOR_STUDENT_ASSIGNED	registration:6:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
13	47	MENTOR_STUDENT_ASSIGNED	registration:8:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
14	47	MENTOR_STUDENT_ASSIGNED	registration:12:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
15	47	MENTOR_STUDENT_ASSIGNED	registration:14:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
16	47	MENTOR_STUDENT_ASSIGNED	registration:10:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
17	47	MENTOR_STUDENT_ASSIGNED	registration:16:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
18	47	MENTOR_STUDENT_ASSIGNED	registration:18:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
19	47	MENTOR_STUDENT_ASSIGNED	registration:20:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
20	47	MENTOR_PROGRESS	progress:24:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
21	47	MENTOR_PROGRESS	progress:25:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
22	47	MENTOR_PROGRESS	progress:28:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
23	47	MENTOR_PROGRESS	progress:29:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
24	47	MENTOR_PROGRESS	progress:32:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
25	47	MENTOR_PROGRESS	progress:33:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
26	47	MENTOR_PROGRESS	progress:36:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
27	47	MENTOR_PROGRESS	progress:37:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
28	47	MENTOR_PROGRESS	progress:1:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
29	47	MENTOR_PROGRESS	progress:2:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
30	47	MENTOR_PROGRESS	progress:5:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
31	47	MENTOR_PROGRESS	progress:6:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
32	47	MENTOR_PROGRESS	progress:40:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
33	47	MENTOR_PROGRESS	progress:41:2026-10-31 12:54:46.991328	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
34	47	MENTOR_PROGRESS	progress:9:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
35	47	MENTOR_PROGRESS	progress:10:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
36	47	MENTOR_PROGRESS	progress:13:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
37	47	MENTOR_PROGRESS	progress:14:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
38	47	MENTOR_PROGRESS	progress:17:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
39	47	MENTOR_PROGRESS	progress:18:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
398	52	SYSTEM	dataset-v1-student-welcome-117824001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
399	53	SYSTEM	dataset-v1-student-welcome-115124001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
400	54	SYSTEM	dataset-v1-student-welcome-111724001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
401	55	SYSTEM	dataset-v1-student-welcome-116824001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
141	1	LECTURER_CAPACITY	16:2	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/assignments	2026-12-14 14:05:39.704849+07	2026-12-14 14:05:39.704849+07
413	67	SYSTEM	dataset-v1-student-welcome-111524001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
414	68	SYSTEM	dataset-v1-student-welcome-114724001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
415	69	SYSTEM	dataset-v1-student-welcome-110324001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
416	70	SYSTEM	dataset-v1-student-welcome-111324001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
417	71	SYSTEM	dataset-v1-student-welcome-119224001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
3177	63	LECTURER_FEEDBACK	progress:89:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-12-15 19:45:56.614016+07	\N
183	35	LECTURER_FEEDBACK	progress:1:2026-12-03 13:14:14.729993	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-12-03 13:14:14.729993+07	2026-12-14 14:11:37.280326+07
184	35	LECTURER_ASSIGNED	assignment:7:2026-10-11 00:00:00	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-10-11 00:00:00+07	2026-12-14 14:11:42.558513+07
197	6	REPORT_SUBMITTED	report:1:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/reports	2026-10-30 14:07:22.011602+07	\N
198	6	REPORT_SUBMITTED	report:3:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/reports	2026-10-30 14:07:22.011602+07	\N
199	6	REPORT_SUBMITTED	report:17:2026-12-03 13:15:32.032748	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/reports	2026-12-03 13:15:32.032748+07	\N
200	6	PROGRESS_SUBMITTED	progress:1:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
201	6	PROGRESS_SUBMITTED	progress:2:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
202	6	PROGRESS_SUBMITTED	progress:3:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
203	6	PROGRESS_SUBMITTED	progress:4:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
204	6	PROGRESS_SUBMITTED	progress:5:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
205	6	PROGRESS_SUBMITTED	progress:6:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
206	6	PROGRESS_SUBMITTED	progress:7:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
207	6	PROGRESS_SUBMITTED	progress:8:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
208	6	PROGRESS_SUBMITTED	progress:9:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
209	6	PROGRESS_SUBMITTED	progress:10:2026-10-30 14:07:22.011602	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
3178	63	MENTOR_FEEDBACK	mentor-progress:89:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-07-09 16:00:00+07	\N
3179	63	EVALUATION_PUBLISHED	evaluation:18:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
3180	63	LECTURER_ASSIGNED	assignment:46:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-12-15 19:45:56.614016+07	\N
348	35	LECTURER_FEEDBACK	progress:2:2026-12-14 14:13:17.479733	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/progress	2026-12-14 14:13:17.479733+07	\N
349	35	REPORT_REVIEW	report:17:DA_DUYET:2026-12-15 14:37:28.738628	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 14:37:28.738628+07	\N
418	72	SYSTEM	dataset-v1-student-welcome-114124001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
419	73	SYSTEM	dataset-v1-student-welcome-112224001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
420	74	SYSTEM	dataset-v1-student-welcome-111924001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
421	75	SYSTEM	dataset-v1-student-welcome-114624001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
422	76	SYSTEM	dataset-v1-student-welcome-114524001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
423	77	SYSTEM	dataset-v1-student-welcome-110924001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
424	78	SYSTEM	dataset-v1-student-welcome-117424001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
425	79	SYSTEM	dataset-v1-student-welcome-117624001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
426	80	SYSTEM	dataset-v1-student-welcome-117124001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
427	81	SYSTEM	dataset-v1-student-welcome-115524001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
428	82	SYSTEM	dataset-v1-student-welcome-110424001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
429	83	SYSTEM	dataset-v1-student-welcome-114824001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
430	84	SYSTEM	dataset-v1-student-welcome-118724001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
431	85	SYSTEM	dataset-v1-student-welcome-116624001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
432	86	SYSTEM	dataset-v1-student-welcome-112524001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
433	87	SYSTEM	dataset-v1-student-welcome-116024001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
434	88	SYSTEM	dataset-v1-student-welcome-116424001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
435	89	SYSTEM	dataset-v1-student-welcome-115424001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
436	90	SYSTEM	dataset-v1-student-welcome-118324001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
437	91	SYSTEM	dataset-v1-student-welcome-118424001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
438	92	SYSTEM	dataset-v1-student-welcome-117324001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
439	93	SYSTEM	dataset-v1-student-welcome-115324001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
440	94	SYSTEM	dataset-v1-student-welcome-116124001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
441	95	SYSTEM	dataset-v1-student-welcome-115624001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
442	96	SYSTEM	dataset-v1-student-welcome-118824001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
443	97	SYSTEM	dataset-v1-student-welcome-119124001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
444	98	SYSTEM	dataset-v1-student-welcome-117825001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
445	99	SYSTEM	dataset-v1-student-welcome-115125001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
446	100	SYSTEM	dataset-v1-student-welcome-111725001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
447	101	SYSTEM	dataset-v1-student-welcome-116825001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
448	102	SYSTEM	dataset-v1-student-welcome-115225001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
449	103	SYSTEM	dataset-v1-student-welcome-112124002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
450	104	SYSTEM	dataset-v1-student-welcome-111825001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
451	105	SYSTEM	dataset-v1-student-welcome-118024002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
452	106	SYSTEM	dataset-v1-student-welcome-112625001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
453	107	SYSTEM	dataset-v1-student-welcome-110123002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
454	108	SYSTEM	dataset-v1-student-welcome-116525001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
455	109	SYSTEM	dataset-v1-student-welcome-116225001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
456	110	SYSTEM	dataset-v1-student-welcome-117725001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
457	111	SYSTEM	dataset-v1-student-welcome-111525001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
458	112	SYSTEM	dataset-v1-student-welcome-114725001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
459	113	SYSTEM	dataset-v1-student-welcome-110325001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
460	114	SYSTEM	dataset-v1-student-welcome-111324002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
461	115	SYSTEM	dataset-v1-student-welcome-119225001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
462	116	SYSTEM	dataset-v1-student-welcome-114124002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
463	117	SYSTEM	dataset-v1-student-welcome-112224002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
464	118	SYSTEM	dataset-v1-student-welcome-111924002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
465	119	SYSTEM	dataset-v1-student-welcome-114625001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
466	120	SYSTEM	dataset-v1-student-welcome-114524002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
467	121	SYSTEM	dataset-v1-student-welcome-110925001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
468	122	SYSTEM	dataset-v1-student-welcome-117425001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
469	123	SYSTEM	dataset-v1-student-welcome-117625001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
470	124	SYSTEM	dataset-v1-student-welcome-117125001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
471	125	SYSTEM	dataset-v1-student-welcome-115525001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
472	126	SYSTEM	dataset-v1-student-welcome-110424002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
473	127	SYSTEM	dataset-v1-student-welcome-114825001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
474	128	SYSTEM	dataset-v1-student-welcome-118725001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
475	129	SYSTEM	dataset-v1-student-welcome-116625001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
476	130	SYSTEM	dataset-v1-student-welcome-112525001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
477	131	SYSTEM	dataset-v1-student-welcome-116024002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
478	132	SYSTEM	dataset-v1-student-welcome-116424002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
479	133	SYSTEM	dataset-v1-student-welcome-115424002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
480	134	SYSTEM	dataset-v1-student-welcome-118325001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
481	135	SYSTEM	dataset-v1-student-welcome-118425001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
482	136	SYSTEM	dataset-v1-student-welcome-117324002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
483	137	SYSTEM	dataset-v1-student-welcome-115324002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
484	138	SYSTEM	dataset-v1-student-welcome-116125001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
485	139	SYSTEM	dataset-v1-student-welcome-115624002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
486	140	SYSTEM	dataset-v1-student-welcome-118825001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
487	141	SYSTEM	dataset-v1-student-welcome-119125001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
488	142	SYSTEM	dataset-v1-student-welcome-117825002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
489	143	SYSTEM	dataset-v1-student-welcome-112124003	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
490	144	SYSTEM	dataset-v1-student-welcome-118025001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
491	145	SYSTEM	dataset-v1-student-welcome-110123003	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
492	146	SYSTEM	dataset-v1-student-welcome-111324003	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
493	147	SYSTEM	dataset-v1-student-welcome-114124003	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
494	148	SYSTEM	dataset-v1-student-welcome-112225001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
495	149	SYSTEM	dataset-v1-student-welcome-111925001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
496	150	SYSTEM	dataset-v1-student-welcome-114525001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
497	151	SYSTEM	dataset-v1-student-welcome-110925002	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
498	52	SYSTEM	dataset-v1-registration-24	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
499	53	SYSTEM	dataset-v1-registration-25	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
500	54	SYSTEM	dataset-v1-registration-26	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
501	55	SYSTEM	dataset-v1-registration-27	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
502	56	SYSTEM	dataset-v1-registration-28	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
503	57	SYSTEM	dataset-v1-registration-29	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
504	58	SYSTEM	dataset-v1-registration-30	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
505	59	SYSTEM	dataset-v1-registration-31	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
506	60	SYSTEM	dataset-v1-registration-32	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
507	61	SYSTEM	dataset-v1-registration-33	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
508	62	SYSTEM	dataset-v1-registration-34	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
509	63	SYSTEM	dataset-v1-registration-35	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
510	64	SYSTEM	dataset-v1-registration-36	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
511	65	SYSTEM	dataset-v1-registration-37	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
512	66	SYSTEM	dataset-v1-registration-38	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
513	67	SYSTEM	dataset-v1-registration-39	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
514	68	SYSTEM	dataset-v1-registration-40	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
515	69	SYSTEM	dataset-v1-registration-41	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
516	70	SYSTEM	dataset-v1-registration-42	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
517	71	SYSTEM	dataset-v1-registration-43	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
518	72	SYSTEM	dataset-v1-registration-44	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
519	73	SYSTEM	dataset-v1-registration-45	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
520	74	SYSTEM	dataset-v1-registration-46	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
521	75	SYSTEM	dataset-v1-registration-47	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
522	76	SYSTEM	dataset-v1-registration-48	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
523	77	SYSTEM	dataset-v1-registration-49	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
524	78	SYSTEM	dataset-v1-registration-50	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
525	79	SYSTEM	dataset-v1-registration-51	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
526	80	SYSTEM	dataset-v1-registration-52	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
527	81	SYSTEM	dataset-v1-registration-53	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
528	82	SYSTEM	dataset-v1-registration-54	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
529	83	SYSTEM	dataset-v1-registration-55	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
530	84	SYSTEM	dataset-v1-registration-56	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
531	85	SYSTEM	dataset-v1-registration-57	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
532	86	SYSTEM	dataset-v1-registration-58	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
533	87	SYSTEM	dataset-v1-registration-59	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
534	88	SYSTEM	dataset-v1-registration-60	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
535	89	SYSTEM	dataset-v1-registration-61	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
536	90	SYSTEM	dataset-v1-registration-62	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
537	91	SYSTEM	dataset-v1-registration-63	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
538	92	SYSTEM	dataset-v1-registration-64	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
539	93	SYSTEM	dataset-v1-registration-65	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
540	94	SYSTEM	dataset-v1-registration-66	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
541	95	SYSTEM	dataset-v1-registration-67	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
542	96	SYSTEM	dataset-v1-registration-68	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
543	97	SYSTEM	dataset-v1-registration-69	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
544	98	SYSTEM	dataset-v1-registration-70	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
545	99	SYSTEM	dataset-v1-registration-71	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
546	100	SYSTEM	dataset-v1-registration-72	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
547	101	SYSTEM	dataset-v1-registration-73	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
548	102	SYSTEM	dataset-v1-registration-74	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
549	103	SYSTEM	dataset-v1-registration-75	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
550	104	SYSTEM	dataset-v1-registration-76	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
551	105	SYSTEM	dataset-v1-registration-77	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
552	106	SYSTEM	dataset-v1-registration-78	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
553	107	SYSTEM	dataset-v1-registration-79	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
554	108	SYSTEM	dataset-v1-registration-80	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
555	109	SYSTEM	dataset-v1-registration-81	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
556	110	SYSTEM	dataset-v1-registration-82	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
557	111	SYSTEM	dataset-v1-registration-83	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
558	112	SYSTEM	dataset-v1-registration-84	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
559	113	SYSTEM	dataset-v1-registration-85	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
560	114	SYSTEM	dataset-v1-registration-86	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
561	115	SYSTEM	dataset-v1-registration-87	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
562	116	SYSTEM	dataset-v1-registration-88	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
563	117	SYSTEM	dataset-v1-registration-89	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
564	118	SYSTEM	dataset-v1-registration-90	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
565	119	SYSTEM	dataset-v1-registration-91	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
566	120	SYSTEM	dataset-v1-registration-92	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
567	121	SYSTEM	dataset-v1-registration-93	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
568	122	SYSTEM	dataset-v1-registration-94	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
569	123	SYSTEM	dataset-v1-registration-95	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
570	124	SYSTEM	dataset-v1-registration-96	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
571	125	SYSTEM	dataset-v1-registration-97	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
572	126	SYSTEM	dataset-v1-registration-98	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
573	127	SYSTEM	dataset-v1-registration-99	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
574	128	SYSTEM	dataset-v1-registration-100	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
575	129	SYSTEM	dataset-v1-registration-101	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
576	130	SYSTEM	dataset-v1-registration-102	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
577	131	SYSTEM	dataset-v1-registration-103	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
578	167	SYSTEM	dataset-v1-mentor-assignment-24	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
579	168	SYSTEM	dataset-v1-mentor-assignment-25	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
580	169	SYSTEM	dataset-v1-mentor-assignment-26	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
581	170	SYSTEM	dataset-v1-mentor-assignment-27	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
582	171	SYSTEM	dataset-v1-mentor-assignment-28	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
583	172	SYSTEM	dataset-v1-mentor-assignment-29	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
584	173	SYSTEM	dataset-v1-mentor-assignment-30	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
585	174	SYSTEM	dataset-v1-mentor-assignment-31	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
586	175	SYSTEM	dataset-v1-mentor-assignment-32	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
587	176	SYSTEM	dataset-v1-mentor-assignment-33	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
588	177	SYSTEM	dataset-v1-mentor-assignment-34	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
589	178	SYSTEM	dataset-v1-mentor-assignment-35	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
590	179	SYSTEM	dataset-v1-mentor-assignment-36	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
591	180	SYSTEM	dataset-v1-mentor-assignment-37	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
592	181	SYSTEM	dataset-v1-mentor-assignment-38	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
593	182	SYSTEM	dataset-v1-mentor-assignment-39	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
594	183	SYSTEM	dataset-v1-mentor-assignment-40	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
595	184	SYSTEM	dataset-v1-mentor-assignment-41	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
596	185	SYSTEM	dataset-v1-mentor-assignment-42	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
597	186	SYSTEM	dataset-v1-mentor-assignment-43	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
598	167	SYSTEM	dataset-v1-mentor-assignment-44	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
599	168	SYSTEM	dataset-v1-mentor-assignment-45	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
600	169	SYSTEM	dataset-v1-mentor-assignment-46	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
601	170	SYSTEM	dataset-v1-mentor-assignment-47	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
602	171	SYSTEM	dataset-v1-mentor-assignment-48	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
603	172	SYSTEM	dataset-v1-mentor-assignment-49	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
604	173	SYSTEM	dataset-v1-mentor-assignment-50	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
605	174	SYSTEM	dataset-v1-mentor-assignment-51	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
606	175	SYSTEM	dataset-v1-mentor-assignment-52	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
608	177	SYSTEM	dataset-v1-mentor-assignment-54	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
609	178	SYSTEM	dataset-v1-mentor-assignment-55	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
610	179	SYSTEM	dataset-v1-mentor-assignment-56	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
611	180	SYSTEM	dataset-v1-mentor-assignment-57	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
612	181	SYSTEM	dataset-v1-mentor-assignment-58	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
613	182	SYSTEM	dataset-v1-mentor-assignment-59	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
614	183	SYSTEM	dataset-v1-mentor-assignment-60	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
615	184	SYSTEM	dataset-v1-mentor-assignment-61	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
616	185	SYSTEM	dataset-v1-mentor-assignment-62	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
617	186	SYSTEM	dataset-v1-mentor-assignment-63	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
618	167	SYSTEM	dataset-v1-mentor-assignment-64	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
619	168	SYSTEM	dataset-v1-mentor-assignment-65	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
620	169	SYSTEM	dataset-v1-mentor-assignment-66	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
621	170	SYSTEM	dataset-v1-mentor-assignment-67	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
622	171	SYSTEM	dataset-v1-mentor-assignment-68	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
623	172	SYSTEM	dataset-v1-mentor-assignment-69	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
624	173	SYSTEM	dataset-v1-mentor-assignment-70	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
625	174	SYSTEM	dataset-v1-mentor-assignment-71	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
626	175	SYSTEM	dataset-v1-mentor-assignment-72	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
627	176	SYSTEM	dataset-v1-mentor-assignment-73	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
628	177	SYSTEM	dataset-v1-mentor-assignment-74	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
629	178	SYSTEM	dataset-v1-mentor-assignment-75	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
630	179	SYSTEM	dataset-v1-mentor-assignment-76	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
631	180	SYSTEM	dataset-v1-mentor-assignment-77	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
632	181	SYSTEM	dataset-v1-mentor-assignment-78	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
633	182	SYSTEM	dataset-v1-mentor-assignment-79	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
634	183	SYSTEM	dataset-v1-mentor-assignment-80	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
635	184	SYSTEM	dataset-v1-mentor-assignment-81	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
636	185	SYSTEM	dataset-v1-mentor-assignment-82	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
637	186	SYSTEM	dataset-v1-mentor-assignment-83	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
638	52	SYSTEM	dataset-v1-report-24	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
639	53	SYSTEM	dataset-v1-report-25	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
640	54	SYSTEM	dataset-v1-report-26	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
641	55	SYSTEM	dataset-v1-report-27	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
642	56	SYSTEM	dataset-v1-report-28	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
643	57	SYSTEM	dataset-v1-report-29	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
644	58	SYSTEM	dataset-v1-report-30	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
645	59	SYSTEM	dataset-v1-report-31	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
646	60	SYSTEM	dataset-v1-report-32	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
647	61	SYSTEM	dataset-v1-report-33	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
648	62	SYSTEM	dataset-v1-report-34	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
649	63	SYSTEM	dataset-v1-report-35	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
650	64	SYSTEM	dataset-v1-report-36	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
651	65	SYSTEM	dataset-v1-report-37	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
652	66	SYSTEM	dataset-v1-report-38	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
653	67	SYSTEM	dataset-v1-report-39	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
654	68	SYSTEM	dataset-v1-report-40	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
655	69	SYSTEM	dataset-v1-report-41	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
656	70	SYSTEM	dataset-v1-report-42	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
657	71	SYSTEM	dataset-v1-report-43	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
658	72	SYSTEM	dataset-v1-report-44	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
659	73	SYSTEM	dataset-v1-report-45	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
660	74	SYSTEM	dataset-v1-report-46	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
661	75	SYSTEM	dataset-v1-report-47	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
662	76	SYSTEM	dataset-v1-report-48	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
663	77	SYSTEM	dataset-v1-report-49	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
664	78	SYSTEM	dataset-v1-report-50	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
665	79	SYSTEM	dataset-v1-report-51	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
666	80	SYSTEM	dataset-v1-report-52	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
667	81	SYSTEM	dataset-v1-report-53	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
668	82	SYSTEM	dataset-v1-report-54	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
669	83	SYSTEM	dataset-v1-report-55	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
670	84	SYSTEM	dataset-v1-report-56	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
671	85	SYSTEM	dataset-v1-report-57	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
672	86	SYSTEM	dataset-v1-report-58	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
673	87	SYSTEM	dataset-v1-report-59	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
675	89	SYSTEM	dataset-v1-report-61	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
676	90	SYSTEM	dataset-v1-report-62	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
677	91	SYSTEM	dataset-v1-report-63	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/reports	2026-12-15 19:45:56.614016+07	\N
678	52	SYSTEM	dataset-v1-lecturer-evaluation-24	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
679	52	SYSTEM	dataset-v1-mentor-evaluation-24	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
680	53	SYSTEM	dataset-v1-lecturer-evaluation-25	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
681	53	SYSTEM	dataset-v1-mentor-evaluation-25	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
682	54	SYSTEM	dataset-v1-lecturer-evaluation-26	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
683	54	SYSTEM	dataset-v1-mentor-evaluation-26	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
684	55	SYSTEM	dataset-v1-lecturer-evaluation-27	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
685	55	SYSTEM	dataset-v1-mentor-evaluation-27	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
686	56	SYSTEM	dataset-v1-lecturer-evaluation-28	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
687	56	SYSTEM	dataset-v1-mentor-evaluation-28	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
688	57	SYSTEM	dataset-v1-lecturer-evaluation-29	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
689	57	SYSTEM	dataset-v1-mentor-evaluation-29	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
690	58	SYSTEM	dataset-v1-lecturer-evaluation-30	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
691	58	SYSTEM	dataset-v1-mentor-evaluation-30	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
692	59	SYSTEM	dataset-v1-lecturer-evaluation-31	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
693	59	SYSTEM	dataset-v1-mentor-evaluation-31	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
694	60	SYSTEM	dataset-v1-lecturer-evaluation-32	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
695	60	SYSTEM	dataset-v1-mentor-evaluation-32	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
696	61	SYSTEM	dataset-v1-lecturer-evaluation-33	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
697	61	SYSTEM	dataset-v1-mentor-evaluation-33	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
698	62	SYSTEM	dataset-v1-lecturer-evaluation-34	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
699	62	SYSTEM	dataset-v1-mentor-evaluation-34	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
700	63	SYSTEM	dataset-v1-lecturer-evaluation-35	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
701	63	SYSTEM	dataset-v1-mentor-evaluation-35	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
702	64	SYSTEM	dataset-v1-lecturer-evaluation-36	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
703	64	SYSTEM	dataset-v1-mentor-evaluation-36	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
704	65	SYSTEM	dataset-v1-lecturer-evaluation-37	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
705	65	SYSTEM	dataset-v1-mentor-evaluation-37	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
706	66	SYSTEM	dataset-v1-lecturer-evaluation-38	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
707	66	SYSTEM	dataset-v1-mentor-evaluation-38	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
708	67	SYSTEM	dataset-v1-lecturer-evaluation-39	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
709	67	SYSTEM	dataset-v1-mentor-evaluation-39	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
710	68	SYSTEM	dataset-v1-lecturer-evaluation-40	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
711	68	SYSTEM	dataset-v1-mentor-evaluation-40	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
712	69	SYSTEM	dataset-v1-lecturer-evaluation-41	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
713	69	SYSTEM	dataset-v1-mentor-evaluation-41	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
714	70	SYSTEM	dataset-v1-lecturer-evaluation-42	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
715	70	SYSTEM	dataset-v1-mentor-evaluation-42	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
716	71	SYSTEM	dataset-v1-lecturer-evaluation-43	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
717	71	SYSTEM	dataset-v1-mentor-evaluation-43	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
718	72	SYSTEM	dataset-v1-lecturer-evaluation-44	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
719	72	SYSTEM	dataset-v1-mentor-evaluation-44	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
720	73	SYSTEM	dataset-v1-lecturer-evaluation-45	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
721	73	SYSTEM	dataset-v1-mentor-evaluation-45	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
722	74	SYSTEM	dataset-v1-lecturer-evaluation-46	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
723	74	SYSTEM	dataset-v1-mentor-evaluation-46	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
724	75	SYSTEM	dataset-v1-lecturer-evaluation-47	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
725	75	SYSTEM	dataset-v1-mentor-evaluation-47	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
726	76	SYSTEM	dataset-v1-lecturer-evaluation-48	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
727	76	SYSTEM	dataset-v1-mentor-evaluation-48	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
728	77	SYSTEM	dataset-v1-lecturer-evaluation-49	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
729	77	SYSTEM	dataset-v1-mentor-evaluation-49	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
730	78	SYSTEM	dataset-v1-lecturer-evaluation-50	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
731	78	SYSTEM	dataset-v1-mentor-evaluation-50	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
732	79	SYSTEM	dataset-v1-lecturer-evaluation-51	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
733	79	SYSTEM	dataset-v1-mentor-evaluation-51	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
734	80	SYSTEM	dataset-v1-lecturer-evaluation-52	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
735	80	SYSTEM	dataset-v1-mentor-evaluation-52	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
736	81	SYSTEM	dataset-v1-lecturer-evaluation-53	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
737	81	SYSTEM	dataset-v1-mentor-evaluation-53	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
738	1	SYSTEM	dataset-v1-dataset-summary	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	\N	2026-12-15 19:45:56.614016+07	\N
1260	152	SYSTEM	dataset-v1-assignment-24	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1262	153	SYSTEM	dataset-v1-assignment-25	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1264	154	SYSTEM	dataset-v1-assignment-26	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1266	155	SYSTEM	dataset-v1-assignment-27	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1268	156	SYSTEM	dataset-v1-assignment-28	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1270	157	SYSTEM	dataset-v1-assignment-29	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1272	158	SYSTEM	dataset-v1-assignment-30	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1274	159	SYSTEM	dataset-v1-assignment-31	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1276	160	SYSTEM	dataset-v1-assignment-32	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1278	161	SYSTEM	dataset-v1-assignment-33	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1280	162	SYSTEM	dataset-v1-assignment-34	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1282	163	SYSTEM	dataset-v1-assignment-35	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1284	164	SYSTEM	dataset-v1-assignment-36	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1286	165	SYSTEM	dataset-v1-assignment-37	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1288	166	SYSTEM	dataset-v1-assignment-38	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1290	152	SYSTEM	dataset-v1-assignment-39	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1292	153	SYSTEM	dataset-v1-assignment-40	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1294	154	SYSTEM	dataset-v1-assignment-41	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1296	155	SYSTEM	dataset-v1-assignment-42	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1298	156	SYSTEM	dataset-v1-assignment-43	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1300	152	SYSTEM	dataset-v1-assignment-44	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1302	153	SYSTEM	dataset-v1-assignment-45	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1304	154	SYSTEM	dataset-v1-assignment-46	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1306	155	SYSTEM	dataset-v1-assignment-47	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1308	156	SYSTEM	dataset-v1-assignment-48	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1310	157	SYSTEM	dataset-v1-assignment-49	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1312	158	SYSTEM	dataset-v1-assignment-50	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1314	159	SYSTEM	dataset-v1-assignment-51	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1316	160	SYSTEM	dataset-v1-assignment-52	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1318	161	SYSTEM	dataset-v1-assignment-53	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1320	162	SYSTEM	dataset-v1-assignment-54	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1322	163	SYSTEM	dataset-v1-assignment-55	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1324	164	SYSTEM	dataset-v1-assignment-56	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1326	165	SYSTEM	dataset-v1-assignment-57	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1328	166	SYSTEM	dataset-v1-assignment-58	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1330	158	SYSTEM	dataset-v1-assignment-59	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1332	159	SYSTEM	dataset-v1-assignment-60	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1334	160	SYSTEM	dataset-v1-assignment-61	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1358	157	SYSTEM	dataset-v1-assignment-73	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1360	158	SYSTEM	dataset-v1-assignment-74	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1362	159	SYSTEM	dataset-v1-assignment-75	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1364	160	SYSTEM	dataset-v1-assignment-76	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1366	161	SYSTEM	dataset-v1-assignment-77	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1368	162	SYSTEM	dataset-v1-assignment-78	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1370	163	SYSTEM	dataset-v1-assignment-79	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1372	164	SYSTEM	dataset-v1-assignment-80	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1374	165	SYSTEM	dataset-v1-assignment-81	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1376	166	SYSTEM	dataset-v1-assignment-82	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1378	152	SYSTEM	dataset-v1-assignment-83	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
3181	173	MENTOR_STUDENT_ASSIGNED	registration:50:2026-12-15 21:09:42.430057	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3182	173	MENTOR_STUDENT_ASSIGNED	registration:70:2026-12-15 21:09:42.430057	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3183	173	MENTOR_STUDENT_ASSIGNED	registration:30:2026-12-15 21:09:42.430057	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3184	173	MENTOR_STUDENT_ASSIGNED	registration:90:2026-12-15 21:09:42.430057	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3185	173	MENTOR_PROGRESS	progress:146:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3186	173	MENTOR_PROGRESS	progress:147:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3187	173	MENTOR_PROGRESS	progress:148:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3188	173	MENTOR_PROGRESS	progress:149:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3189	173	MENTOR_PROGRESS	progress:66:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3190	173	MENTOR_PROGRESS	progress:67:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3191	173	MENTOR_PROGRESS	progress:68:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3192	173	MENTOR_PROGRESS	progress:69:2026-12-15 19:45:56.614016	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/mentor/students	2026-12-15 19:45:56.614016+07	\N
402	56	SYSTEM	dataset-v1-student-welcome-115224001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
403	57	SYSTEM	dataset-v1-student-welcome-112124001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
404	58	SYSTEM	dataset-v1-student-welcome-111824001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
405	59	SYSTEM	dataset-v1-student-welcome-119625001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
406	60	SYSTEM	dataset-v1-student-welcome-118024001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
407	61	SYSTEM	dataset-v1-student-welcome-112624001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
408	62	SYSTEM	dataset-v1-student-welcome-119525001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
409	63	SYSTEM	dataset-v1-student-welcome-110123001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
410	64	SYSTEM	dataset-v1-student-welcome-116524001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
411	65	SYSTEM	dataset-v1-student-welcome-116224001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
412	66	SYSTEM	dataset-v1-student-welcome-117724001	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
1481	1	REGISTRATION_PENDING	84	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-10 09:00:00+07	\N
1482	1	REGISTRATION_PENDING	85	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-10 09:00:00+07	\N
1483	1	REGISTRATION_PENDING	86	Thông báo demo	Nội dung thông báo minh họa, không chứa thông tin cá nhân.	/admin/registrations	2026-12-10 09:00:00+07	\N
\.


--
-- Data for Name: tien_do_thuc_tap; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.tien_do_thuc_tap (id, dang_ky_thuc_tap_id, so_tuan, tieu_de, noi_dung, ngay_bao_cao, nhan_xet_giang_vien, ngay_tao, ngay_cap_nhat, nhan_xet_mentor, nguoi_nhan_xet_mentor_id, ngay_nhan_xet_mentor) FROM stdin;
10	16	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
11	17	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
12	17	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
13	18	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-11	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
14	18	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
15	19	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-11	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
16	19	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
17	20	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-11	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
18	20	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
19	21	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-11	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
3	13	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
4	13	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
5	14	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
6	14	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
7	15	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
8	15	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
9	16	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
20	21	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
1	12	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
22	1	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
23	1	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
24	2	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
25	2	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
26	3	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
27	3	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
28	4	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
29	4	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
30	5	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
31	5	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
32	6	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
2	12	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-12-26 13:55:20.980624	\N	\N	\N
33	6	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
34	7	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
35	7	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
36	8	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
37	8	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
38	9	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
39	9	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
40	10	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-17	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
41	10	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-12-26 13:55:20.980624	\N	\N	\N
42	24	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
43	24	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
44	24	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
45	24	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	167	2026-07-09 16:00:00
46	25	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
47	25	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
48	25	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
49	25	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	168	2026-07-09 16:00:00
50	26	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
51	26	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
52	26	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
53	26	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	169	2026-07-09 16:00:00
54	27	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
55	27	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
56	27	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
57	27	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	170	2026-07-09 16:00:00
58	28	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
59	28	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
60	28	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
61	28	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	171	2026-07-09 16:00:00
62	29	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
63	29	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
64	29	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
65	29	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	172	2026-07-09 16:00:00
66	30	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
67	30	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
68	30	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
69	30	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	173	2026-07-09 16:00:00
70	31	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
71	31	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
72	31	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
73	31	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	174	2026-07-09 16:00:00
74	32	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
75	32	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
76	32	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
77	32	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	175	2026-07-09 16:00:00
78	33	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
79	33	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
80	33	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
81	33	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	176	2026-07-09 16:00:00
82	34	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
83	34	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
84	34	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
85	34	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	177	2026-07-09 16:00:00
86	35	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
87	35	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
88	35	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
89	35	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	178	2026-07-09 16:00:00
90	36	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
91	36	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
92	36	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
93	36	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	179	2026-07-09 16:00:00
94	37	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
95	37	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
96	37	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
97	37	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	180	2026-07-09 16:00:00
98	38	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
99	38	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
100	38	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
101	38	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	181	2026-07-09 16:00:00
102	39	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
103	39	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
104	39	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
128	45	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
105	39	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	182	2026-07-09 16:00:00
106	40	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
107	40	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
108	40	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
109	40	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	183	2026-07-09 16:00:00
110	41	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
111	41	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
112	41	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
113	41	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	184	2026-07-09 16:00:00
114	42	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
115	42	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
116	42	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
117	42	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	185	2026-07-09 16:00:00
118	43	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
119	43	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
120	43	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
121	43	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-07-09	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	186	2026-07-09 16:00:00
122	44	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
123	44	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
124	44	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
125	44	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	167	2026-12-11 16:00:00
126	45	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
127	45	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
129	45	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	168	2026-12-11 16:00:00
130	46	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
131	46	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
132	46	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
133	46	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	169	2026-12-11 16:00:00
134	47	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
135	47	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
136	47	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
137	47	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	170	2026-12-11 16:00:00
138	48	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
139	48	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
140	48	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
141	48	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	171	2026-12-11 16:00:00
142	49	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
143	49	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
144	49	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
145	49	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	172	2026-12-11 16:00:00
146	50	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
147	50	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
148	50	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
149	50	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	173	2026-12-11 16:00:00
150	51	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
151	51	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
152	51	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
153	51	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	174	2026-12-11 16:00:00
154	52	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
155	52	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
156	52	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
157	52	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	175	2026-12-11 16:00:00
158	53	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
159	53	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
160	53	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
161	53	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	176	2026-12-11 16:00:00
162	54	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
163	54	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
164	54	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
165	54	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	177	2026-12-11 16:00:00
166	55	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
167	55	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
168	55	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
169	55	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	178	2026-12-11 16:00:00
170	56	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
171	56	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
172	56	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
173	56	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	179	2026-12-11 16:00:00
174	57	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
175	57	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
176	57	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
177	57	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	180	2026-12-11 16:00:00
178	58	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
179	58	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
180	58	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
181	58	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	181	2026-12-11 16:00:00
182	59	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
183	59	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
184	59	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
185	59	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	182	2026-12-11 16:00:00
186	60	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
187	60	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
188	60	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
189	60	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	183	2026-12-11 16:00:00
190	61	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
191	61	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
192	61	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
193	61	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	184	2026-12-11 16:00:00
194	62	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
195	62	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
196	62	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
197	62	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	185	2026-12-11 16:00:00
198	63	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
199	63	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
200	63	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
201	63	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	186	2026-12-11 16:00:00
202	64	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
203	64	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
204	64	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
205	64	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	167	2026-12-11 16:00:00
206	65	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
207	65	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
208	65	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
209	65	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	168	2026-12-11 16:00:00
210	66	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
211	66	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
212	66	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
213	66	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	169	2026-12-11 16:00:00
214	67	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
215	67	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
216	67	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
217	67	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	170	2026-12-11 16:00:00
218	68	1	Nhật ký demo tuần 1	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
219	68	2	Nhật ký demo tuần 2	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
220	68	3	Nhật ký demo tuần 3	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	\N	\N
221	68	4	Nhật ký demo tuần 4	Nội dung tiến độ minh họa phục vụ demo hệ thống.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-26 13:55:20.980624	\N	171	2026-12-11 16:00:00
\.


--
-- Name: bao_cao_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.bao_cao_thuc_tap_id_seq', 57, true);


--
-- Name: can_bo_huong_dan_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.can_bo_huong_dan_id_seq', 37, true);


--
-- Name: dang_ky_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dang_ky_thuc_tap_id_seq', 103, true);


--
-- Name: danh_gia_mentor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.danh_gia_mentor_id_seq', 30, true);


--
-- Name: danh_gia_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.danh_gia_thuc_tap_id_seq', 36, true);


--
-- Name: danh_muc_giang_vien_tvu_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.danh_muc_giang_vien_tvu_id_seq', 344, true);


--
-- Name: doanh_nghiep_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.doanh_nghiep_id_seq', 27, true);


--
-- Name: dot_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dot_thuc_tap_id_seq', 11, true);


--
-- Name: dot_thuc_tap_nganh_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dot_thuc_tap_nganh_id_seq', 1, false);


--
-- Name: giang_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.giang_vien_id_seq', 39, true);


--
-- Name: ho_so_tai_lieu_sinh_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ho_so_tai_lieu_sinh_vien_id_seq', 1, false);


--
-- Name: lop_hoc_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lop_hoc_id_seq', 636, true);


--
-- Name: ma_mssv_nganh_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ma_mssv_nganh_id_seq', 556, true);


--
-- Name: nganh_hoc_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.nganh_hoc_id_seq', 196, true);


--
-- Name: nguoi_dung_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.nguoi_dung_id_seq', 191, true);


--
-- Name: password_reset_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.password_reset_requests_id_seq', 12, true);


--
-- Name: phan_cong_giang_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.phan_cong_giang_vien_id_seq', 94, true);


--
-- Name: sinh_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sinh_vien_id_seq', 124, true);


--
-- Name: tai_lieu_bieu_mau_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tai_lieu_bieu_mau_id_seq', 11, true);


--
-- Name: thong_bao_nguoi_dung_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.thong_bao_nguoi_dung_id_seq', 5597, true);


--
-- Name: tien_do_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.tien_do_thuc_tap_id_seq', 221, true);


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
    ADD CONSTRAINT ck_dang_ky_hinh_thuc CHECK (((hinh_thuc)::text = ANY (ARRAY[('DOANH_NGHIEP_LIEN_KET'::character varying)::text, ('TU_TIM_DOANH_NGHIEP'::character varying)::text]))) NOT VALID;


--
-- Name: dang_ky_thuc_tap ck_dang_ky_kiem_duyet; Type: CHECK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE public.dang_ky_thuc_tap
    ADD CONSTRAINT ck_dang_ky_kiem_duyet CHECK (((trang_thai_kiem_duyet IS NULL) OR ((trang_thai_kiem_duyet)::text = ANY (ARRAY[('CHO_KIEM_DUYET'::character varying)::text, ('CAN_BO_SUNG'::character varying)::text, ('DA_DUYET'::character varying)::text, ('TU_CHOI'::character varying)::text])))) NOT VALID;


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
-- Name: uq_can_bo_huong_dan_nguoi_dung; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_can_bo_huong_dan_nguoi_dung ON public.can_bo_huong_dan USING btree (nguoi_dung_id) WHERE (nguoi_dung_id IS NOT NULL);


--
-- Name: uq_danh_gia_mentor_registration_mentor; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_danh_gia_mentor_registration_mentor ON public.danh_gia_mentor USING btree (dang_ky_thuc_tap_id, can_bo_huong_dan_id);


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
-- Name: sinh_vien trg_sinh_vien_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sinh_vien_cap_nhat BEFORE UPDATE ON public.sinh_vien FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- Name: tien_do_thuc_tap trg_tien_do_cap_nhat; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_tien_do_cap_nhat BEFORE UPDATE ON public.tien_do_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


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

\unrestrict bhy52u1qyLgbOyJqDQZ5nrorcPRfYBggIF78AJpGMTJj4d3BCPUeiat8I2qKooh

