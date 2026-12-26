--
-- PostgreSQL database dump
--

\restrict E0xggR2MAMOQShXv09VFsyEagk94mQ5Spng88JqbtKj92Be1PbY4l8G0KJjSyIj

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

-- Started on 2026-12-26 09:45:31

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
-- TOC entry 262 (class 1255 OID 16618)
-- Name: cap_nhat_thoi_gian(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.cap_nhat_thoi_gian() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.ngay_cap_nhat = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.cap_nhat_thoi_gian() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 238 (class 1259 OID 16559)
-- Name: bao_cao_thuc_tap; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.bao_cao_thuc_tap OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16558)
-- Name: bao_cao_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.bao_cao_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.bao_cao_thuc_tap_id_seq OWNER TO postgres;

--
-- TOC entry 5310 (class 0 OID 0)
-- Dependencies: 237
-- Name: bao_cao_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.bao_cao_thuc_tap_id_seq OWNED BY public.bao_cao_thuc_tap.id;


--
-- TOC entry 228 (class 1259 OID 16450)
-- Name: can_bo_huong_dan; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.can_bo_huong_dan OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16449)
-- Name: can_bo_huong_dan_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.can_bo_huong_dan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.can_bo_huong_dan_id_seq OWNER TO postgres;

--
-- TOC entry 5311 (class 0 OID 0)
-- Dependencies: 227
-- Name: can_bo_huong_dan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.can_bo_huong_dan_id_seq OWNED BY public.can_bo_huong_dan.id;


--
-- TOC entry 232 (class 1259 OID 16481)
-- Name: dang_ky_thuc_tap; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.dang_ky_thuc_tap OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16480)
-- Name: dang_ky_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dang_ky_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dang_ky_thuc_tap_id_seq OWNER TO postgres;

--
-- TOC entry 5312 (class 0 OID 0)
-- Dependencies: 231
-- Name: dang_ky_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dang_ky_thuc_tap_id_seq OWNED BY public.dang_ky_thuc_tap.id;


--
-- TOC entry 257 (class 1259 OID 32999)
-- Name: danh_gia_mentor; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.danh_gia_mentor OWNER TO postgres;

--
-- TOC entry 256 (class 1259 OID 32998)
-- Name: danh_gia_mentor_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.danh_gia_mentor_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.danh_gia_mentor_id_seq OWNER TO postgres;

--
-- TOC entry 5313 (class 0 OID 0)
-- Dependencies: 256
-- Name: danh_gia_mentor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.danh_gia_mentor_id_seq OWNED BY public.danh_gia_mentor.id;


--
-- TOC entry 240 (class 1259 OID 16580)
-- Name: danh_gia_thuc_tap; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.danh_gia_thuc_tap OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16579)
-- Name: danh_gia_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.danh_gia_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.danh_gia_thuc_tap_id_seq OWNER TO postgres;

--
-- TOC entry 5314 (class 0 OID 0)
-- Dependencies: 239
-- Name: danh_gia_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.danh_gia_thuc_tap_id_seq OWNED BY public.danh_gia_thuc_tap.id;


--
-- TOC entry 248 (class 1259 OID 16698)
-- Name: danh_muc_giang_vien_tvu; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.danh_muc_giang_vien_tvu OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 16697)
-- Name: danh_muc_giang_vien_tvu_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.danh_muc_giang_vien_tvu_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.danh_muc_giang_vien_tvu_id_seq OWNER TO postgres;

--
-- TOC entry 5315 (class 0 OID 0)
-- Dependencies: 247
-- Name: danh_muc_giang_vien_tvu_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.danh_muc_giang_vien_tvu_id_seq OWNED BY public.danh_muc_giang_vien_tvu.id;


--
-- TOC entry 226 (class 1259 OID 16439)
-- Name: doanh_nghiep; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.doanh_nghiep OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16438)
-- Name: doanh_nghiep_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.doanh_nghiep_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.doanh_nghiep_id_seq OWNER TO postgres;

--
-- TOC entry 5316 (class 0 OID 0)
-- Dependencies: 225
-- Name: doanh_nghiep_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.doanh_nghiep_id_seq OWNED BY public.doanh_nghiep.id;


--
-- TOC entry 230 (class 1259 OID 16466)
-- Name: dot_thuc_tap; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.dot_thuc_tap OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16465)
-- Name: dot_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dot_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dot_thuc_tap_id_seq OWNER TO postgres;

--
-- TOC entry 5317 (class 0 OID 0)
-- Dependencies: 229
-- Name: dot_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dot_thuc_tap_id_seq OWNED BY public.dot_thuc_tap.id;


--
-- TOC entry 250 (class 1259 OID 24578)
-- Name: dot_thuc_tap_nganh; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dot_thuc_tap_nganh (
    id bigint NOT NULL,
    dot_thuc_tap_id bigint NOT NULL,
    nganh_hoc_id bigint NOT NULL
);


ALTER TABLE public.dot_thuc_tap_nganh OWNER TO postgres;

--
-- TOC entry 5318 (class 0 OID 0)
-- Dependencies: 250
-- Name: TABLE dot_thuc_tap_nganh; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.dot_thuc_tap_nganh IS 'Không có dòng cho một đợt nghĩa là áp dụng tất cả ngành.';


--
-- TOC entry 249 (class 1259 OID 24577)
-- Name: dot_thuc_tap_nganh_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.dot_thuc_tap_nganh_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dot_thuc_tap_nganh_id_seq OWNER TO postgres;

--
-- TOC entry 5319 (class 0 OID 0)
-- Dependencies: 249
-- Name: dot_thuc_tap_nganh_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.dot_thuc_tap_nganh_id_seq OWNED BY public.dot_thuc_tap_nganh.id;


--
-- TOC entry 224 (class 1259 OID 16421)
-- Name: giang_vien; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.giang_vien OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16420)
-- Name: giang_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.giang_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.giang_vien_id_seq OWNER TO postgres;

--
-- TOC entry 5320 (class 0 OID 0)
-- Dependencies: 223
-- Name: giang_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.giang_vien_id_seq OWNED BY public.giang_vien.id;


--
-- TOC entry 255 (class 1259 OID 32960)
-- Name: ho_so_tai_lieu_sinh_vien; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.ho_so_tai_lieu_sinh_vien OWNER TO postgres;

--
-- TOC entry 254 (class 1259 OID 32959)
-- Name: ho_so_tai_lieu_sinh_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ho_so_tai_lieu_sinh_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ho_so_tai_lieu_sinh_vien_id_seq OWNER TO postgres;

--
-- TOC entry 5321 (class 0 OID 0)
-- Dependencies: 254
-- Name: ho_so_tai_lieu_sinh_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ho_so_tai_lieu_sinh_vien_id_seq OWNED BY public.ho_so_tai_lieu_sinh_vien.id;


--
-- TOC entry 244 (class 1259 OID 16659)
-- Name: lop_hoc; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.lop_hoc OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 16658)
-- Name: lop_hoc_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.lop_hoc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.lop_hoc_id_seq OWNER TO postgres;

--
-- TOC entry 5322 (class 0 OID 0)
-- Dependencies: 243
-- Name: lop_hoc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.lop_hoc_id_seq OWNED BY public.lop_hoc.id;


--
-- TOC entry 246 (class 1259 OID 16678)
-- Name: ma_mssv_nganh; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.ma_mssv_nganh OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 16677)
-- Name: ma_mssv_nganh_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ma_mssv_nganh_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ma_mssv_nganh_id_seq OWNER TO postgres;

--
-- TOC entry 5323 (class 0 OID 0)
-- Dependencies: 245
-- Name: ma_mssv_nganh_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ma_mssv_nganh_id_seq OWNED BY public.ma_mssv_nganh.id;


--
-- TOC entry 242 (class 1259 OID 16645)
-- Name: nganh_hoc; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.nganh_hoc OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 16644)
-- Name: nganh_hoc_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.nganh_hoc_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.nganh_hoc_id_seq OWNER TO postgres;

--
-- TOC entry 5324 (class 0 OID 0)
-- Dependencies: 241
-- Name: nganh_hoc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.nganh_hoc_id_seq OWNED BY public.nganh_hoc.id;


--
-- TOC entry 220 (class 1259 OID 16389)
-- Name: nguoi_dung; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.nguoi_dung OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16388)
-- Name: nguoi_dung_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.nguoi_dung_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.nguoi_dung_id_seq OWNER TO postgres;

--
-- TOC entry 5325 (class 0 OID 0)
-- Dependencies: 219
-- Name: nguoi_dung_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.nguoi_dung_id_seq OWNED BY public.nguoi_dung.id;


--
-- TOC entry 261 (class 1259 OID 33935)
-- Name: password_reset_requests; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.password_reset_requests OWNER TO postgres;

--
-- TOC entry 260 (class 1259 OID 33934)
-- Name: password_reset_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.password_reset_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.password_reset_requests_id_seq OWNER TO postgres;

--
-- TOC entry 5326 (class 0 OID 0)
-- Dependencies: 260
-- Name: password_reset_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.password_reset_requests_id_seq OWNED BY public.password_reset_requests.id;


--
-- TOC entry 234 (class 1259 OID 16517)
-- Name: phan_cong_giang_vien; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.phan_cong_giang_vien (
    id bigint NOT NULL,
    dang_ky_thuc_tap_id bigint NOT NULL,
    giang_vien_id bigint NOT NULL,
    ngay_phan_cong timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ghi_chu text
);


ALTER TABLE public.phan_cong_giang_vien OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16516)
-- Name: phan_cong_giang_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.phan_cong_giang_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.phan_cong_giang_vien_id_seq OWNER TO postgres;

--
-- TOC entry 5327 (class 0 OID 0)
-- Dependencies: 233
-- Name: phan_cong_giang_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.phan_cong_giang_vien_id_seq OWNED BY public.phan_cong_giang_vien.id;


--
-- TOC entry 222 (class 1259 OID 16402)
-- Name: sinh_vien; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.sinh_vien OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16401)
-- Name: sinh_vien_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.sinh_vien_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.sinh_vien_id_seq OWNER TO postgres;

--
-- TOC entry 5328 (class 0 OID 0)
-- Dependencies: 221
-- Name: sinh_vien_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.sinh_vien_id_seq OWNED BY public.sinh_vien.id;


--
-- TOC entry 253 (class 1259 OID 32933)
-- Name: tai_lieu_bieu_mau; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.tai_lieu_bieu_mau OWNER TO postgres;

--
-- TOC entry 252 (class 1259 OID 32932)
-- Name: tai_lieu_bieu_mau_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tai_lieu_bieu_mau_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tai_lieu_bieu_mau_id_seq OWNER TO postgres;

--
-- TOC entry 5329 (class 0 OID 0)
-- Dependencies: 252
-- Name: tai_lieu_bieu_mau_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tai_lieu_bieu_mau_id_seq OWNED BY public.tai_lieu_bieu_mau.id;


--
-- TOC entry 251 (class 1259 OID 24624)
-- Name: thong_bao_admin_da_doc; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.thong_bao_admin_da_doc (
    nguoi_dung_id bigint NOT NULL,
    loai character varying(40) NOT NULL,
    tham_chieu_id bigint NOT NULL,
    ngay_doc timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT thong_bao_admin_da_doc_loai_check CHECK (((loai)::text = ANY ((ARRAY['REGISTRATION_PENDING'::character varying, 'ASSIGNMENT_PENDING'::character varying, 'INTERNSHIP_PERIOD_CLOSING'::character varying, 'PASSWORD_RESET_REQUEST'::character varying])::text[])))
);


ALTER TABLE public.thong_bao_admin_da_doc OWNER TO postgres;

--
-- TOC entry 259 (class 1259 OID 33046)
-- Name: thong_bao_nguoi_dung; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.thong_bao_nguoi_dung OWNER TO postgres;

--
-- TOC entry 258 (class 1259 OID 33045)
-- Name: thong_bao_nguoi_dung_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.thong_bao_nguoi_dung_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.thong_bao_nguoi_dung_id_seq OWNER TO postgres;

--
-- TOC entry 5330 (class 0 OID 0)
-- Dependencies: 258
-- Name: thong_bao_nguoi_dung_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.thong_bao_nguoi_dung_id_seq OWNED BY public.thong_bao_nguoi_dung.id;


--
-- TOC entry 236 (class 1259 OID 16539)
-- Name: tien_do_thuc_tap; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.tien_do_thuc_tap OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16538)
-- Name: tien_do_thuc_tap_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tien_do_thuc_tap_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tien_do_thuc_tap_id_seq OWNER TO postgres;

--
-- TOC entry 5331 (class 0 OID 0)
-- Dependencies: 235
-- Name: tien_do_thuc_tap_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tien_do_thuc_tap_id_seq OWNED BY public.tien_do_thuc_tap.id;


--
-- TOC entry 4884 (class 2604 OID 16562)
-- Name: bao_cao_thuc_tap id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bao_cao_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.bao_cao_thuc_tap_id_seq'::regclass);


--
-- TOC entry 4865 (class 2604 OID 16453)
-- Name: can_bo_huong_dan id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.can_bo_huong_dan ALTER COLUMN id SET DEFAULT nextval('public.can_bo_huong_dan_id_seq'::regclass);


--
-- TOC entry 4873 (class 2604 OID 16484)
-- Name: dang_ky_thuc_tap id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.dang_ky_thuc_tap_id_seq'::regclass);


--
-- TOC entry 4922 (class 2604 OID 33002)
-- Name: danh_gia_mentor id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_mentor ALTER COLUMN id SET DEFAULT nextval('public.danh_gia_mentor_id_seq'::regclass);


--
-- TOC entry 4889 (class 2604 OID 16583)
-- Name: danh_gia_thuc_tap id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.danh_gia_thuc_tap_id_seq'::regclass);


--
-- TOC entry 4906 (class 2604 OID 16701)
-- Name: danh_muc_giang_vien_tvu id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_muc_giang_vien_tvu ALTER COLUMN id SET DEFAULT nextval('public.danh_muc_giang_vien_tvu_id_seq'::regclass);


--
-- TOC entry 4861 (class 2604 OID 16442)
-- Name: doanh_nghiep id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doanh_nghiep ALTER COLUMN id SET DEFAULT nextval('public.doanh_nghiep_id_seq'::regclass);


--
-- TOC entry 4869 (class 2604 OID 16469)
-- Name: dot_thuc_tap id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.dot_thuc_tap_id_seq'::regclass);


--
-- TOC entry 4910 (class 2604 OID 24581)
-- Name: dot_thuc_tap_nganh id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh ALTER COLUMN id SET DEFAULT nextval('public.dot_thuc_tap_nganh_id_seq'::regclass);


--
-- TOC entry 4858 (class 2604 OID 16424)
-- Name: giang_vien id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien ALTER COLUMN id SET DEFAULT nextval('public.giang_vien_id_seq'::regclass);


--
-- TOC entry 4918 (class 2604 OID 32963)
-- Name: ho_so_tai_lieu_sinh_vien id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien ALTER COLUMN id SET DEFAULT nextval('public.ho_so_tai_lieu_sinh_vien_id_seq'::regclass);


--
-- TOC entry 4898 (class 2604 OID 16662)
-- Name: lop_hoc id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lop_hoc ALTER COLUMN id SET DEFAULT nextval('public.lop_hoc_id_seq'::regclass);


--
-- TOC entry 4902 (class 2604 OID 16681)
-- Name: ma_mssv_nganh id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ma_mssv_nganh ALTER COLUMN id SET DEFAULT nextval('public.ma_mssv_nganh_id_seq'::regclass);


--
-- TOC entry 4894 (class 2604 OID 16648)
-- Name: nganh_hoc id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nganh_hoc ALTER COLUMN id SET DEFAULT nextval('public.nganh_hoc_id_seq'::regclass);


--
-- TOC entry 4849 (class 2604 OID 16392)
-- Name: nguoi_dung id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nguoi_dung ALTER COLUMN id SET DEFAULT nextval('public.nguoi_dung_id_seq'::regclass);


--
-- TOC entry 4930 (class 2604 OID 33938)
-- Name: password_reset_requests id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_requests ALTER COLUMN id SET DEFAULT nextval('public.password_reset_requests_id_seq'::regclass);


--
-- TOC entry 4878 (class 2604 OID 16520)
-- Name: phan_cong_giang_vien id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phan_cong_giang_vien ALTER COLUMN id SET DEFAULT nextval('public.phan_cong_giang_vien_id_seq'::regclass);


--
-- TOC entry 4855 (class 2604 OID 16405)
-- Name: sinh_vien id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien ALTER COLUMN id SET DEFAULT nextval('public.sinh_vien_id_seq'::regclass);


--
-- TOC entry 4912 (class 2604 OID 32936)
-- Name: tai_lieu_bieu_mau id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau ALTER COLUMN id SET DEFAULT nextval('public.tai_lieu_bieu_mau_id_seq'::regclass);


--
-- TOC entry 4928 (class 2604 OID 33049)
-- Name: thong_bao_nguoi_dung id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung ALTER COLUMN id SET DEFAULT nextval('public.thong_bao_nguoi_dung_id_seq'::regclass);


--
-- TOC entry 4880 (class 2604 OID 16542)
-- Name: tien_do_thuc_tap id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tien_do_thuc_tap ALTER COLUMN id SET DEFAULT nextval('public.tien_do_thuc_tap_id_seq'::regclass);


--
-- TOC entry 5281 (class 0 OID 16559)
-- Dependencies: 238
-- Data for Name: bao_cao_thuc_tap; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.bao_cao_thuc_tap (id, dang_ky_thuc_tap_id, ten_bao_cao, ten_file, duong_dan_file, ngay_nop, trang_thai, ngay_tao, ngay_cap_nhat, nhan_xet_giang_vien, kich_thuoc_bytes) FROM stdin;
14	8	Báo cáo thực tập demo 8	bao-cao-demo-diemhanh.pdf	reports/report_8_1793426087386_471e49c8-4d33-4a28-bed2-128431cf5bb8.pdf	2026-10-31 12:54:46.991328	CAN_CHINH_SUA	2026-10-31 12:54:46.991328	2026-12-14 14:30:11.595984	Bổ sung minh chứng và kết quả công việc.	863
25	31	Báo cáo thực tập - Bùi Minh Anh	Bao_cao_thuc_tap_119625001.pdf	reports/report_31_1797338807947_d18505b9-8b05-42ca-9a8b-02bb44117303.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
1	14	Báo cáo thực tập demo 13	bao-cao-demo.pdf	reports/report_14_1793344042745_67daef20-0073-4423-bd68-bb49f7908ba2.pdf	2026-10-30 14:07:22.011602	DA_NOP	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.562654	\N	863
2	15	Báo cáo thực tập demo 14	bao-cao-demo.pdf	reports/report_15_1793344042767_f0f15437-7728-4310-b912-d26bcc580c08.pdf	2026-10-30 14:07:22.011602	CAN_CHINH_SUA	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.573628	Bổ sung kết quả công việc và minh chứng.	863
3	16	Báo cáo thực tập demo 15	bao-cao-demo.pdf	reports/report_16_1793344042783_54b53040-5693-4633-9e2c-a819d46f520c.pdf	2026-10-30 14:07:22.011602	DA_NOP	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.576343	\N	863
4	17	Báo cáo thực tập demo 16	bao-cao-demo.pdf	reports/report_17_1793344042798_ae21b943-792c-46b6-bd93-f7059b644ae5.pdf	2026-10-30 14:07:22.011602	CAN_CHINH_SUA	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.578552	Bổ sung kết quả công việc và minh chứng.	863
5	18	Báo cáo thực tập demo 17	bao-cao-demo.pdf	reports/report_18_1793344042810_8e5477bd-c678-4805-a879-73cc137e77ce.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.580348	Báo cáo đạt yêu cầu.	863
6	19	Báo cáo thực tập demo 18	bao-cao-demo.pdf	reports/report_19_1793344042830_ab99fa21-9587-4e72-aaee-6e5445270f25.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.582029	Báo cáo đạt yêu cầu.	863
7	20	Báo cáo thực tập demo 19	bao-cao-demo.pdf	reports/report_20_1793344042845_f9ea3087-ebbc-4d1c-a485-083b55b5e51a.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.584032	Báo cáo đạt yêu cầu.	863
8	21	Báo cáo thực tập demo 20	bao-cao-demo.pdf	reports/report_21_1793344042866_ae970b60-c6d2-43e2-9f27-ae2c39b9dbf1.pdf	2026-10-30 14:07:22.011602	DA_DUYET	2026-10-30 14:07:22.011602	2026-12-14 14:30:11.58592	Báo cáo đạt yêu cầu.	863
10	4	Báo cáo thực tập demo 4	bao-cao-demo-diemhanh.pdf	reports/report_4_1793426087288_2b15f09b-c0ea-4aeb-a730-6639affb587d.pdf	2026-10-31 12:54:46.991328	DA_NOP	2026-10-31 12:54:46.991328	2026-12-14 14:30:11.587872	\N	863
11	5	Báo cáo thực tập demo 5	bao-cao-demo-diemhanh.pdf	reports/report_5_1793426087314_7db1a15d-79d0-4b27-910f-ce3a047ff138.pdf	2026-10-31 12:54:46.991328	DA_NOP	2026-10-31 12:54:46.991328	2026-12-14 14:30:11.589471	\N	863
12	6	Báo cáo thực tập demo 6	bao-cao-demo-diemhanh.pdf	reports/report_6_1793426087339_eda50356-6e8b-412d-9240-b8d11326dba6.pdf	2026-10-31 12:54:46.991328	DA_NOP	2026-10-31 12:54:46.991328	2026-12-14 14:30:11.591527	\N	863
13	7	Báo cáo thực tập demo 7	bao-cao-demo-diemhanh.pdf	reports/report_7_1793426087364_72d30099-2492-4f7f-ab32-69e51b3d9d2e.pdf	2026-10-31 12:54:46.991328	CAN_CHINH_SUA	2026-10-31 12:54:46.991328	2026-12-14 14:30:11.594065	Bổ sung minh chứng và kết quả công việc.	863
15	9	Báo cáo thực tập demo 9	bao-cao-demo-diemhanh.pdf	reports/report_9_1793426087411_93a53607-ea48-457b-95c7-2b48c8f8b1dd.pdf	2026-10-31 12:54:46.991328	DA_DUYET	2026-10-31 12:54:46.991328	2026-12-14 14:30:11.597363	Báo cáo đạt yêu cầu.	863
16	10	Báo cáo thực tập demo 10	bao-cao-demo-diemhanh.pdf	reports/report_10_1793426087432_e1eb888b-a7ff-447a-b5bd-65162d1d8290.pdf	2026-10-31 12:54:46.991328	DA_DUYET	2026-10-31 12:54:46.991328	2026-12-14 14:30:11.598633	Báo cáo đạt yêu cầu.	863
24	30	Báo cáo thực tập - Đặng Minh Anh	Bao_cao_thuc_tap_111824001.pdf	reports/report_30_1797338807945_dbfa0ea8-39ca-46c4-9462-cf42e8e2419f.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
17	12	baocaothuctap	🎤 Nội dung thuyết trình.docx	reports/report_12_1796278532055_8b9f82f7-d941-4faf-858f-c115045766e7.docx	2026-12-03 13:15:32.032748	DA_DUYET	2026-12-03 13:15:32.032748	2026-12-15 14:37:28.738628	\N	19428
26	32	Báo cáo thực tập - Đỗ Minh Anh	Bao_cao_thuc_tap_118024001.pdf	reports/report_32_1797338807949_a17ac0f0-5cfe-4dfb-b610-f420d6bcf46a.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
22	28	Báo cáo thực tập - Huỳnh Minh Anh	Bao_cao_thuc_tap_115224001.pdf	reports/report_28_1797338807939_a970de8a-a661-4488-9796-1fbda897ce2a.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
45	51	Báo cáo thực tập - Bùi Ngọc Anh	Bao_cao_thuc_tap_117624001.pdf	reports/report_51_1797338808002_2459271f-0258-4e44-b0e7-570dfd435323.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
32	38	Báo cáo thực tập - Cao Minh Anh	Bao_cao_thuc_tap_117724001.pdf	reports/report_38_1797338807967_d47a5e5a-164b-4300-a74d-88f74dacefe9.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
52	58	Báo cáo thực tập - Cao Ngọc Anh	Bao_cao_thuc_tap_112524001.pdf	reports/report_58_1797338808023_62ee6efe-1c46-4518-b2f8-be65f56bc618.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
35	41	Báo cáo thực tập - Châu Minh Anh	Bao_cao_thuc_tap_110324001.pdf	reports/report_41_1797338807974_50d09327-f863-4ad0-b5cd-8a1f44033c00.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
55	61	Báo cáo thực tập - Châu Ngọc Anh	Bao_cao_thuc_tap_115424001.pdf	reports/report_61_1797338808032_9298feef-f426-4b20-ab9f-4f76118ef6ee.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
44	50	Báo cáo thực tập - Đặng Ngọc Anh	Bao_cao_thuc_tap_117424001.pdf	reports/report_50_1797338807999_2cd52ee4-92bf-43ee-92ef-13ef0af818cb.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
33	39	Báo cáo thực tập - Đinh Minh Anh	Bao_cao_thuc_tap_111524001.pdf	reports/report_39_1797338807970_de444e75-e415-46ca-a4c7-2ce41d945366.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
53	59	Báo cáo thực tập - Đinh Ngọc Anh	Bao_cao_thuc_tap_116024001.pdf	reports/report_59_1797338808026_00fe52df-681c-4914-bb9f-0691ed289648.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
46	52	Báo cáo thực tập - Đỗ Ngọc Anh	Bao_cao_thuc_tap_117124001.pdf	reports/report_52_1797338808005_ee55d95c-cf65-4ae4-b500-84df82fde697.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
29	35	Báo cáo thực tập - Dương Minh Anh	Bao_cao_thuc_tap_110123001.pdf	reports/report_35_1797338807959_115b6a9f-95af-41ce-bb2f-aebd6697f54f.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
49	55	Báo cáo thực tập - Dương Ngọc Anh	Bao_cao_thuc_tap_114824001.pdf	reports/report_55_1797338808014_704accd3-27d0-4945-9365-4a1f57beca8e.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
27	33	Báo cáo thực tập - Hồ Minh Anh	Bao_cao_thuc_tap_112624001.pdf	reports/report_33_1797338807952_1a89b6e0-cbc9-4d2a-99c7-350d55deb82e.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
47	53	Báo cáo thực tập - Hồ Ngọc Anh	Bao_cao_thuc_tap_115524001.pdf	reports/report_53_1797338808008_3e777232-fff4-42f0-8120-ae2ef9de8ecd.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
42	48	Báo cáo thực tập - Huỳnh Ngọc Anh	Bao_cao_thuc_tap_114524001.pdf	reports/report_48_1797338807993_70464562-da08-4135-ad6d-a353ecaeeadd.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
34	40	Báo cáo thực tập - Lâm Minh Anh	Bao_cao_thuc_tap_114724001.pdf	reports/report_40_1797338807972_17a4337d-307b-4901-8be8-56c6f59645e3.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
54	60	Báo cáo thực tập - Lâm Ngọc Anh	Bao_cao_thuc_tap_116424001.pdf	reports/report_60_1797338808029_ef0cc55e-0ea9-4594-bcc2-cf604787e7be.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
20	26	Báo cáo thực tập - Lê Minh Anh	Bao_cao_thuc_tap_111724001.pdf	reports/report_26_1797338807934_cadcb7ee-15e4-49d8-8c1d-2d807047a0a9.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
40	46	Báo cáo thực tập - Lê Ngọc Anh	Bao_cao_thuc_tap_111924001.pdf	reports/report_46_1797338807988_416c3846-1417-43ca-81fc-ebcad82a95fe.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
30	36	Báo cáo thực tập - Lý Minh Anh	Bao_cao_thuc_tap_116524001.pdf	reports/report_36_1797338807962_ee6c6f28-0efa-42c4-8c59-e00330243587.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
50	56	Báo cáo thực tập - Lý Ngọc Anh	Bao_cao_thuc_tap_118724001.pdf	reports/report_56_1797338808017_25d3fa2d-ac1f-4d7d-8d8b-db19012427e5.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
31	37	Báo cáo thực tập - Mai Minh Anh	Bao_cao_thuc_tap_116224001.pdf	reports/report_37_1797338807964_d8cc0412-0ab0-4f59-bb10-6e49d76a1bb0.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
51	57	Báo cáo thực tập - Mai Ngọc Anh	Bao_cao_thuc_tap_116624001.pdf	reports/report_57_1797338808020_169c9d81-bdbc-426c-ab54-4af18f05420c.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
28	34	Báo cáo thực tập - Ngô Minh Anh	Bao_cao_thuc_tap_119525001.pdf	reports/report_34_1797338807956_c5e357a3-a53b-4774-821c-4b962b28a622.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
48	54	Báo cáo thực tập - Ngô Ngọc Anh	Bao_cao_thuc_tap_110424001.pdf	reports/report_54_1797338808011_95953baf-5333-4ebd-8e76-baf01e2a860c.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
18	24	Báo cáo thực tập - Nguyễn Minh Anh	Bao_cao_thuc_tap_117824001.pdf	reports/report_24_1797338807925_c27df3f1-6502-46ad-b5aa-0dc4a45f36cd.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
38	44	Báo cáo thực tập - Nguyễn Ngọc Anh	Bao_cao_thuc_tap_114124001.pdf	reports/report_44_1797338807982_94d81db4-be5b-45d7-b96f-063636e07300.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
21	27	Báo cáo thực tập - Phạm Minh Anh	Bao_cao_thuc_tap_116824001.pdf	reports/report_27_1797338807937_8aff8885-ef05-44b0-b891-27881a4f999d.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
41	47	Báo cáo thực tập - Phạm Ngọc Anh	Bao_cao_thuc_tap_114624001.pdf	reports/report_47_1797338807991_20e68b34-5361-4e52-a92e-d8c11f081d25.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
36	42	Báo cáo thực tập - Tạ Minh Anh	Bao_cao_thuc_tap_111324001.pdf	reports/report_42_1797338807977_d9841c33-ecfe-447b-a762-ba505ef7d815.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
56	62	Báo cáo thực tập - Tạ Ngọc Anh	Bao_cao_thuc_tap_118324001.pdf	reports/report_62_1797338808035_e88f5300-00a1-4994-b49f-a4db2857907b.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
37	43	Báo cáo thực tập - Tăng Minh Anh	Bao_cao_thuc_tap_119224001.pdf	reports/report_43_1797338807979_df08f7dd-574a-48e8-9f48-0879d935150b.pdf	2026-07-23 15:00:00	DA_NOP	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	\N	788
57	63	Báo cáo thực tập - Tăng Ngọc Anh	Bao_cao_thuc_tap_118424001.pdf	reports/report_63_1797338808039_e78f7451-c2b6-4a83-982e-621c8569df5d.pdf	2026-12-25 15:00:00	CAN_CHINH_SUA	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Vui lòng bổ sung phần kết quả và minh chứng công việc.	788
19	25	Báo cáo thực tập - Trần Minh Anh	Bao_cao_thuc_tap_115124001.pdf	reports/report_25_1797338807931_e4e1cba1-d423-436d-beb0-35a86f9057db.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
39	45	Báo cáo thực tập - Trần Ngọc Anh	Bao_cao_thuc_tap_112224001.pdf	reports/report_45_1797338807985_ff6ee57d-fdbd-41ec-a8b1-85dfdb89db30.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
23	29	Báo cáo thực tập - Võ Minh Anh	Bao_cao_thuc_tap_112124001.pdf	reports/report_29_1797338807942_f0e918c1-c905-49cb-b4e7-a5df970f6289.pdf	2026-07-23 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
43	49	Báo cáo thực tập - Võ Ngọc Anh	Bao_cao_thuc_tap_110924001.pdf	reports/report_49_1797338807996_c3f025bf-3fcb-4539-b452-2ec6de30691c.pdf	2026-12-25 15:00:00	DA_DUYET	2026-12-15 19:45:56.614016	2026-12-15 21:09:42.430057	Báo cáo đạt yêu cầu trong bộ dữ liệu mô phỏng.	788
\.


--
-- TOC entry 5271 (class 0 OID 16450)
-- Dependencies: 228
-- Data for Name: can_bo_huong_dan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.can_bo_huong_dan (id, doanh_nghiep_id, ho_ten, chuc_vu, email, so_dien_thoai, ngay_tao, ngay_cap_nhat, nguoi_dung_id, dang_hoat_dong) FROM stdin;
1	3	hhi	\N	\N	\N	2026-10-01 13:26:57.123048	2026-10-01 13:26:57.123048	\N	t
4	5	Trần Minh Long	Cán bộ hướng dẫn demo	huongdan.demo2@example.com	\N	2026-10-21 20:33:45.953406	2026-10-21 20:33:45.953406	\N	t
5	4	Nguyễn Minh An	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company1.demo@example.com	0900000001	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
6	5	Trần Thanh Bình	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company2.demo@example.com	0900000002	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
7	3	Lê Ngọc Châu	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company3.demo@example.com	0900000003	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
8	6	Phạm Hải Dương	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company4.demo@example.com	0900000004	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
9	7	Võ Minh Đức	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company5.demo@example.com	0900000005	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
10	8	Đặng Thu Hà	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company6.demo@example.com	0900000006	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
11	9	Bùi Gia Huy	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company7.demo@example.com	0900000007	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
12	10	Đỗ Ngọc Lan	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company8.demo@example.com	0900000008	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
13	11	Hồ Tuấn Minh	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company9.demo@example.com	0900000009	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
14	12	Dương Thanh Nam	Cán bộ hướng dẫn DEMO (giả lập)	huongdan.company10.demo@example.com	0900000010	2026-10-21 20:53:36.416949	2026-10-21 20:53:36.416949	\N	t
3	4	Nguyễn Văn Hòa	Cán bộ hướng dẫn demo	huongdan.demo1@example.com	\N	2026-10-21 20:33:45.953406	2026-12-05 13:01:38.605199	47	t
17	13	Bùi Tuấn Thành	Trưởng nhóm hướng dẫn	nguyen.minh.khoi@mentor.example.test	0327158064	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	167	t
18	14	Lâm Gia Chi	Chuyên viên hướng dẫn thực tập	tran.ngoc.anh@mentor.example.test	0334916275	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	168	t
19	15	Lê Tuấn Sơn	Kỹ sư hướng dẫn	le.quoc.hung@mentor.example.test	0346281937	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	169	t
20	16	Hồ Tuấn Lợi	Chuyên viên hướng dẫn thực tập	pham.thu.ha@mentor.example.test	0359074216	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	170	t
21	17	Thạch Gia Loan	Trưởng nhóm hướng dẫn	vo.thanh.dat@mentor.example.test	0363581742	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	171	t
22	18	Phạm Đình Cường	Chuyên viên hướng dẫn thực tập	dang.bao.ngoc@mentor.example.test	0376205938	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	172	t
23	19	Ngô Đình Duy	Kỹ sư hướng dẫn	bui.minh.quan@mentor.example.test	0381746205	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	173	t
24	20	Kim Nhã Diệp	Chuyên viên hướng dẫn thực tập	do.thanh.thao@mentor.example.test	0395028174	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	174	t
25	21	Võ Đình Bằng	Trưởng nhóm hướng dẫn	ho.gia.bao@mentor.example.test	0708193642	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	175	t
26	22	Dương Đình Long	Chuyên viên hướng dẫn thực tập	duong.khanh.linh@mentor.example.test	0762498135	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	176	t
27	23	Sơn Nhã Tâm	Kỹ sư hướng dẫn	nguyen.tuan.kiet@mentor.example.test	0775016284	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	177	t
28	24	Huỳnh Đình Bảo	Chuyên viên hướng dẫn thực tập	tran.hai.yen@mentor.example.test	0783169402	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	178	t
29	25	Lý Đình Hiếu	Trưởng nhóm hướng dẫn	le.minh.phuc@mentor.example.test	0796241853	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	179	t
30	26	Châu Nhã Phương	Chuyên viên hướng dẫn thực tập	pham.ngoc.diep@mentor.example.test	0819375026	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	180	t
31	27	Phan Đình Kiệt	Kỹ sư hướng dẫn	vo.nhat.nam@mentor.example.test	0824706319	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	181	t
32	13	Trương Chí Tài	Chuyên viên hướng dẫn thực tập	dang.hoai.an@mentor.example.test	0831857294	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	182	t
33	14	Nguyễn Hồng Hương	Trưởng nhóm hướng dẫn	bui.thanh.tam@mentor.example.test	0847263501	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	183	t
34	15	Đặng Chí Quân	Chuyên viên hướng dẫn thực tập	huynh.quoc.viet@mentor.example.test	0853109746	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	184	t
35	16	Đỗ Chí Nghĩa	Kỹ sư hướng dẫn	phan.ngoc.han@mentor.example.test	0865942173	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	185	t
36	17	Trần Hồng Ngân	Chuyên viên hướng dẫn thực tập	lam.duc.hoa@mentor.example.test	0882037615	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	186	t
\.


--
-- TOC entry 5275 (class 0 OID 16481)
-- Dependencies: 232
-- Data for Name: dang_ky_thuc_tap; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dang_ky_thuc_tap (id, sinh_vien_id, dot_thuc_tap_id, doanh_nghiep_id, can_bo_huong_dan_id, vi_tri_thuc_tap, ngay_bat_dau, ngay_ket_thuc, trang_thai, ly_do_tu_choi, ngay_tao, ngay_cap_nhat, hinh_thuc, trang_thai_kiem_duyet, ten_doanh_nghiep_tu_tim, dia_chi_doanh_nghiep_tu_tim, lien_he_doanh_nghiep_tu_tim, ten_nguoi_huong_dan_tu_tim, chuc_vu_nguoi_huong_dan_tu_tim, email_nguoi_huong_dan_tu_tim, sdt_nguoi_huong_dan_tu_tim, noi_dung_cong_viec_du_kien, ten_file_xac_nhan, duong_dan_file_xac_nhan, ly_do_kiem_duyet, nguoi_kiem_duyet_id, ngay_kiem_duyet) FROM stdin;
39	38	7	13	32	Thực tập chuyên ngành Bảo vệ thực vật	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
23	1	5	10	12	Chuyên viên	2027-10-01	2027-11-30	DA_DUYET	\N	2026-10-31 10:53:08.465539	2026-10-31 10:59:02.081729	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
40	39	7	14	33	Thực tập chuyên ngành Nông nghiệp	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
41	40	7	15	34	Thực tập chuyên ngành Nuôi trồng thủy sản	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
42	41	7	16	35	Thực tập chuyên ngành Thú y	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
43	42	7	17	36	Thực tập chuyên ngành Logistics và Quản lý chuỗi cung ứng	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
44	43	8	13	17	Thực tập chuyên ngành Luật	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
45	44	8	14	18	Thực tập chuyên ngành Quản trị kinh doanh	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
46	45	8	15	19	Thực tập chuyên ngành Kế toán	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
1	1	2	3	1	232	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-01 13:27:59.39409	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
47	46	8	16	20	Thực tập chuyên ngành Kinh tế	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
2	2	2	4	3	Thực tập ngành Tài chính – Ngân hàng	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
48	47	8	17	21	Thực tập chuyên ngành Tài chính – Ngân hàng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
3	3	2	5	4	Thực tập ngành Công nghệ kỹ thuật điều khiển và tự động hóa	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
49	48	8	18	22	Thực tập chuyên ngành Quản trị văn phòng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
4	4	2	4	3	Thực tập ngành Kỹ thuật phục hồi chức năng	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
50	49	8	19	23	Thực tập chuyên ngành Quản lý nhà nước	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
5	5	2	5	4	Thực tập ngành Ngôn ngữ Anh	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
51	50	8	20	24	Thực tập chuyên ngành Thương mại điện tử	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
6	6	2	4	3	Thực tập ngành Quản trị dịch vụ du lịch và lữ hành	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
52	51	8	21	25	Thực tập chuyên ngành Âm nhạc học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
7	7	2	5	4	Thực tập ngành Ngôn ngữ Trung Quốc	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
53	52	8	22	26	Thực tập chuyên ngành Biểu diễn nhạc cụ truyền thống	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
54	53	8	23	27	Thực tập chuyên ngành Ngôn ngữ Anh	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
55	54	8	24	28	Thực tập chuyên ngành Ngôn ngữ Khmer	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
56	55	8	25	29	Thực tập chuyên ngành Ngôn ngữ Trung Quốc	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
57	56	8	26	30	Thực tập chuyên ngành Quản trị dịch vụ du lịch và lữ hành	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
11	11	5	5	4	Thực tập ngành Y học dự phòng	2027-10-01	2027-11-30	DA_DUYET	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
8	8	2	4	3	Thực tập ngành Nuôi trồng thủy sản	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
12	12	2	4	3	Thực tập ngành Thương mại điện tử	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
58	57	8	27	31	Thực tập chuyên ngành Văn hóa học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
13	13	2	5	4	Thực tập ngành Luật	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
9	9	2	5	4	Thực tập ngành Quản trị kinh doanh	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
14	14	2	4	3	Thực tập ngành Công nghệ kỹ thuật cơ điện tử	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
59	58	8	13	32	Thực tập chuyên ngành Y khoa	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
15	15	2	5	4	Thực tập ngành Kinh tế	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
10	10	2	4	3	Thực tập ngành Quản trị văn phòng	2026-10-11	2026-12-31	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-10-31 12:54:46.991328	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
16	16	2	4	3	Thực tập ngành Biểu diễn nhạc cụ truyền thống	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
60	59	8	14	33	Thực tập chuyên ngành Răng – Hàm – Mặt	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
17	17	2	5	4	Thực tập ngành Công nghệ kỹ thuật hóa học	2026-10-11	2026-12-31	DANG_THUC_TAP	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
61	60	8	15	34	Thực tập chuyên ngành Điều dưỡng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
18	18	4	4	3	Thực tập ngành Hóa dược	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
19	19	4	5	4	Thực tập ngành Y tế công cộng	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
20	20	4	4	3	Thực tập ngành Quản lý nhà nước	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
21	21	4	5	4	Thực tập ngành Nông nghiệp	2026-10-05	2026-10-18	HOAN_THANH	\N	2026-10-21 20:33:45.953406	2026-10-30 14:07:22.011602	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
62	61	8	16	35	Thực tập chuyên ngành Y học dự phòng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
63	62	8	17	36	Thực tập chuyên ngành Kỹ thuật hình ảnh y học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
64	63	8	13	17	Thực tập chuyên ngành Kỹ thuật phục hồi chức năng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
65	64	8	14	18	Thực tập chuyên ngành Kỹ thuật xét nghiệm y học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
66	65	8	15	19	Thực tập chuyên ngành Y tế công cộng	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
67	66	8	16	20	Thực tập chuyên ngành Dược học	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
68	67	8	17	21	Thực tập chuyên ngành Hóa dược	2026-11-20	2027-02-18	DANG_THUC_TAP	\N	2026-10-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
69	68	9	18	22	Thực tập chuyên ngành Quản lý tài nguyên và môi trường	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
70	69	9	19	23	Thực tập chuyên ngành Quản lý thể dục thể thao	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-06 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
71	70	9	20	24	Thực tập chuyên ngành Công tác xã hội	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
72	71	9	21	25	Thực tập chuyên ngành Công nghệ kỹ thuật công trình xây dựng	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
73	72	9	22	26	Thực tập chuyên ngành Kỹ thuật xây dựng công trình giao thông	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
74	73	9	23	27	Thực tập chuyên ngành Công nghệ kỹ thuật điều khiển và tự động hóa	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
75	74	9	24	28	Thực tập chuyên ngành Công nghệ kỹ thuật điện, điện tử	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
76	75	9	25	29	Thực tập chuyên ngành Công nghệ kỹ thuật cơ khí	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
77	76	9	26	30	Thực tập chuyên ngành Công nghệ kỹ thuật ô tô	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-07 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
78	77	9	27	31	Thực tập chuyên ngành Công nghệ kỹ thuật hóa học	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
79	78	9	13	32	Thực tập chuyên ngành Công nghệ thông tin	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
80	79	9	14	33	Thực tập chuyên ngành Chính trị học	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
81	80	9	15	34	Thực tập chuyên ngành Công nghệ thực phẩm	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
100	99	10	14	33	Thực tập chuyên ngành Ngôn ngữ Trung Quốc	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
101	100	10	15	34	Thực tập chuyên ngành Quản trị dịch vụ du lịch và lữ hành	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
102	101	10	16	35	Thực tập chuyên ngành Văn hóa học	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
103	102	10	17	36	Thực tập chuyên ngành Y khoa	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
24	23	7	13	17	Thực tập chuyên ngành Quản lý thể dục thể thao	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
25	24	7	14	18	Thực tập chuyên ngành Công tác xã hội	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
26	25	7	15	19	Thực tập chuyên ngành Công nghệ kỹ thuật công trình xây dựng	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
27	26	7	16	20	Thực tập chuyên ngành Kỹ thuật xây dựng công trình giao thông	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
28	27	7	17	21	Thực tập chuyên ngành Công nghệ kỹ thuật điều khiển và tự động hóa	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
29	28	7	18	22	Thực tập chuyên ngành Công nghệ kỹ thuật điện, điện tử	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
30	29	7	19	23	Thực tập chuyên ngành Công nghệ kỹ thuật cơ khí	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-09 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
31	30	7	20	24	Thực tập chuyên ngành Công nghệ kỹ thuật cơ điện tử	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
32	31	7	21	25	Thực tập chuyên ngành Công nghệ kỹ thuật ô tô	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
33	32	7	22	26	Thực tập chuyên ngành Công nghệ kỹ thuật hóa học	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
34	33	7	23	27	Thực tập chuyên ngành Trí tuệ nhân tạo	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
35	34	7	24	28	Thực tập chuyên ngành Công nghệ thông tin	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
36	35	7	25	29	Thực tập chuyên ngành Chính trị học	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
37	36	7	26	30	Thực tập chuyên ngành Công nghệ thực phẩm	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
38	37	7	27	31	Thực tập chuyên ngành Công nghệ sinh học	2026-06-18	2026-09-06	HOAN_THANH	\N	2026-05-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
82	81	9	16	35	Thực tập chuyên ngành Công nghệ sinh học	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
83	82	9	17	36	Thực tập chuyên ngành Bảo vệ thực vật	2027-03-05	2027-05-24	DA_DUYET	\N	2026-09-08 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
84	83	10	13	17	Thực tập chuyên ngành Nông nghiệp	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
85	84	10	14	18	Thực tập chuyên ngành Nuôi trồng thủy sản	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
86	85	10	15	19	Thực tập chuyên ngành Thú y	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
87	86	10	16	20	Thực tập chuyên ngành Logistics và Quản lý chuỗi cung ứng	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
88	87	10	17	21	Thực tập chuyên ngành Luật	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
89	88	10	18	22	Thực tập chuyên ngành Quản trị kinh doanh	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
90	89	10	19	23	Thực tập chuyên ngành Kế toán	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-10 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
91	90	10	20	24	Thực tập chuyên ngành Kinh tế	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
92	91	10	21	25	Thực tập chuyên ngành Tài chính – Ngân hàng	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
93	92	10	22	26	Thực tập chuyên ngành Quản trị văn phòng	2027-06-13	2027-09-01	CHO_DUYET	\N	2026-12-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
94	93	10	23	27	Thực tập chuyên ngành Quản lý nhà nước	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
95	94	10	24	28	Thực tập chuyên ngành Thương mại điện tử	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
96	95	10	25	29	Thực tập chuyên ngành Âm nhạc học	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
97	96	10	26	30	Thực tập chuyên ngành Biểu diễn nhạc cụ truyền thống	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-11 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
98	97	10	27	31	Thực tập chuyên ngành Ngôn ngữ Anh	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
99	98	10	13	32	Thực tập chuyên ngành Ngôn ngữ Khmer	2027-06-13	2027-09-01	TU_CHOI	\N	2026-12-12 09:00:00	2026-12-15 21:09:42.430057	DOANH_NGHIEP_LIEN_KET	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
\.


--
-- TOC entry 5300 (class 0 OID 32999)
-- Dependencies: 257
-- Data for Name: danh_gia_mentor; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.danh_gia_mentor (id, dang_ky_thuc_tap_id, can_bo_huong_dan_id, du_thao, trang_thai, cong_bo, nhan_xet_chung, nguoi_gui_id, ngay_gui, ngay_tao, ngay_cap_nhat) FROM stdin;
1	24	17	{"chuyenCan": 8, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	167	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
2	25	18	{"chuyenCan": 9, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	168	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
3	26	19	{"chuyenCan": 10, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 9, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	169	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
4	27	20	{"chuyenCan": 8, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 10, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	170	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
5	28	21	{"chuyenCan": 9, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	171	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
6	29	22	{"chuyenCan": 10, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	172	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
7	30	23	{"chuyenCan": 8, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 9, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	173	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
8	31	24	{"chuyenCan": 9, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 10, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	174	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
9	32	25	{"chuyenCan": 10, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	175	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
10	33	26	{"chuyenCan": 8, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	176	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
11	34	27	{"chuyenCan": 9, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 9, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	177	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
12	35	28	{"chuyenCan": 10, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 10, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	178	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
13	36	29	{"chuyenCan": 8, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	179	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
14	37	30	{"chuyenCan": 9, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	180	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
15	38	31	{"chuyenCan": 10, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 9, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	181	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
16	39	32	{"chuyenCan": 8, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 10, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	182	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
17	40	33	{"chuyenCan": 9, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	183	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
18	41	34	{"chuyenCan": 10, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	184	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
19	42	35	{"chuyenCan": 8, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 9, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	185	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
20	43	36	{"chuyenCan": 9, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 10, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	186	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
21	44	17	{"chuyenCan": 10, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	167	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
22	45	18	{"chuyenCan": 8, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	168	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
23	46	19	{"chuyenCan": 9, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 9, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	169	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
24	47	20	{"chuyenCan": 10, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 10, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	170	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
25	48	21	{"chuyenCan": 8, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	171	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
26	49	22	{"chuyenCan": 9, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	172	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
27	50	23	{"chuyenCan": 10, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 9, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	173	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
28	51	24	{"chuyenCan": 8, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 10, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	174	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
29	52	25	{"chuyenCan": 9, "lamViecNhom": 8, "thaiDoLamViec": 8, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 7, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	175	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
30	53	26	{"chuyenCan": 10, "lamViecNhom": 9, "thaiDoLamViec": 9, "kyNangGiaoTiep": 8, "kyNangChuyenMon": 8, "hoanThanhCongViec": 8, "tinhThanTrachNhiem": 8}	SUBMITTED	t	Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập. Đánh giá mô phỏng.	176	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016
\.


--
-- TOC entry 5283 (class 0 OID 16580)
-- Dependencies: 240
-- Data for Name: danh_gia_thuc_tap; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.danh_gia_thuc_tap (id, dang_ky_thuc_tap_id, giang_vien_id, diem_chuyen_mon, diem_thai_do, diem_bao_cao, diem_tong, nhan_xet, ngay_danh_gia, ngay_tao, ngay_cap_nhat, cong_bo, nguoi_cong_bo_id, ngay_cong_bo) FROM stdin;
1	18	5	7.00	8.00	7.50	7.50	Hoàn thành yêu cầu thực tập; kết quả minh họa cho bộ demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-05 13:10:18.208079	t	\N	\N
2	19	5	7.50	8.00	7.50	7.67	Hoàn thành yêu cầu thực tập; kết quả minh họa cho bộ demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-05 13:10:18.208079	t	\N	\N
3	20	5	8.00	8.00	7.50	7.83	Hoàn thành yêu cầu thực tập; kết quả minh họa cho bộ demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-05 13:10:18.208079	t	\N	\N
4	21	5	8.50	8.00	7.50	8.00	Hoàn thành yêu cầu thực tập; kết quả minh họa cho bộ demo.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	2026-12-05 13:10:18.208079	t	\N	\N
6	10	16	8.00	9.00	8.00	8.33	Kết quả demo: hoàn thành yêu cầu thực tập.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	2026-12-05 13:10:18.208079	t	\N	\N
7	24	23	7.00	8.00	7.50	7.50	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
8	25	24	7.50	8.50	8.00	8.00	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
9	26	25	8.00	9.00	8.50	8.50	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
10	27	26	8.50	8.00	9.00	8.50	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
11	28	27	7.00	8.50	9.50	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
12	29	28	7.50	9.00	7.50	8.00	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
13	30	29	8.00	8.00	8.00	8.00	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
14	31	30	8.50	8.50	8.50	8.50	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
15	32	31	7.00	9.00	9.00	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
16	33	32	7.50	8.00	9.50	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
17	34	33	8.00	8.50	7.50	8.00	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
18	35	34	8.50	9.00	8.00	8.50	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
19	36	35	7.00	8.00	8.50	7.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
20	37	36	7.50	8.50	9.00	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
21	38	37	8.00	9.00	9.50	8.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
22	39	23	8.50	8.00	7.50	8.00	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
23	40	24	7.00	8.50	8.00	7.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
24	41	25	7.50	9.00	8.50	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
25	42	26	8.00	8.00	9.00	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
26	43	27	8.50	8.50	9.50	8.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
27	44	23	7.00	9.00	7.50	7.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
28	45	24	7.50	8.00	8.00	7.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
29	46	25	8.00	8.50	8.50	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
30	47	26	8.50	9.00	9.00	8.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
31	48	27	7.00	8.00	9.50	8.17	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
32	49	28	7.50	8.50	7.50	7.83	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
33	50	29	8.00	9.00	8.00	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
34	51	30	8.50	8.00	8.50	8.33	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
35	52	31	7.00	8.50	9.00	8.17	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
36	53	32	7.50	9.00	9.50	8.67	Hoàn thành các mục tiêu học tập; dữ liệu đánh giá mô phỏng phục vụ kiểm thử.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	t	1	2026-12-15 19:45:56.614016
\.


--
-- TOC entry 5291 (class 0 OID 16698)
-- Dependencies: 248
-- Data for Name: danh_muc_giang_vien_tvu; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.danh_muc_giang_vien_tvu (id, khoa_don_vi, ho_ten, hoc_vi, chuc_vu, linh_vuc, nguon_url, dang_hoat_dong, ngay_tao, ngay_cap_nhat) FROM stdin;
1	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Nhứt Lam	TS.	Trưởng khoa	Graph neural network; Social network analysis; Deep learning for smart city; AI	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
2	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Thạch Kọng Saoane	TS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
3	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Trần Diễm Hạnh	TS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
4	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Bá Nhiệm	ThS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
5	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Lê Phong Dũ	ThS.	Phó Trưởng khoa	Điều khiển tắc nghẽn mạng; Mạng hướng nội dung; Mạng xã hội	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
6	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Đoàn Phước Miền	TS.	Giảng viên	Thị giác máy tính; xử lý ảnh	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
7	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Võ Thành C	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
8	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Trịnh Quốc Việt	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
9	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Trần Văn Nam	ThS.	Giảng viên	Xử lý ngôn ngữ tự nhiên	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
10	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Trầm Hoàng Nam	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
11	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Phan Thị Phương Nam	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
12	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Phạm Thị Trúc Mai	ThS.	Giảng viên	Phát triển ứng dụng web mã nguồn mở; Hệ chuyên gia; Khai phá dữ liệu; Phân tích dữ liệu; Phân tích mạng xã hội	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
13	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Phạm Minh Đương	ThS.	Giảng viên	Công nghệ thông tin và ứng dụng	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
14	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Thừa Phát Tài	ThS.	Giảng viên	Hệ thống thông tin	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
15	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Ngọc Đan Thanh	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
16	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Mộng Hiền	ThS.	Giảng viên	Thị giác máy tính; xử lý ảnh	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
17	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Khắc Quốc	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
18	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Nguyễn Hoàng Duy Thiện	ThS.	Giảng viên	Lập trình di động; Điện toán đám mây; E-learning	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
19	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Ngô Thanh Huy	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
20	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Lê Minh Tự	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
21	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Khấu Văn Nhựt	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
22	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Huỳnh Văn Thanh	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
23	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Hà Thị Thúy Vi	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
24	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	Dương Ngọc Vân Khanh	ThS.	Giảng viên	Data hiding	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-cong-nghe-thong-tin	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
25	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Cao Phương Thảo	TS.	Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
26	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Trần Song Toàn	TS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
27	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Lê Minh Hải	TS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
28	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Nguyễn Thanh Hiền	ThS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
29	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Nguyễn Đức Hiệu	ThS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
30	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Triệu Quốc Huy	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
31	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Thạch Thị Via Sa Na	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
32	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Phan Thế Hiếu	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
33	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Nguyễn Thanh Tần	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
34	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Nguyễn Ngọc Tiền	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
35	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Nguyễn Hoàng Vũ	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
36	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Lê Thanh Tùng	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
37	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Lê Thành Nam	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
38	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Kim Anh Tuấn	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
39	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Đặng Hữu Phúc	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
40	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Đặng Hoàng Minh	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
41	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Phạm Tấn Hưng	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
42	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Phạm Minh Triết	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
43	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	Bùi Thị Thu Thủy	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-dien-dientu	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
44	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Huỳnh Tấn Thành	TS.	Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
45	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Lê Ngọc Long	TS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
46	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Nguyễn Thiện Thảo	TS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
47	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Nguyễn Thị Thu Hà	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
48	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Nguyễn Thị Anh Thư	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
49	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Mai Thị Thùy Lam	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
50	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Mã Thái Hòa	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
51	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	Huỳnh Thị Hồng Hoa	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-ky-thuat-hoa-hoc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
52	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Nguyễn Thành Tựu	TS.	Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-moi-truong	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
53	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Phạm Kim Long	TS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-moi-truong	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
54	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Vương Tuấn Phong	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-moi-truong	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
55	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Nguyễn Hoàng Lâm	TS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-moi-truong	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
56	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	Lê Ngọc Phương Khanh	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-moi-truong	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
57	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Huỳnh Văn Hiệp	TS.	Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
58	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Nguyễn Vy Thanh	TS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
59	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Đoàn Công Chánh	ThS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
60	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Nguyễn Thanh Tâm	TS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
61	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Võ Minh Huy	TS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
62	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Từ Hồng Nhung	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
63	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Trần Văn Khánh	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
64	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Trần Thanh Vũ	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
65	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Thạch Vũ Đình Vi	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
77	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Nguyễn Khắc Bằng	ThS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
78	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Thạch Ngọc Phúc	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
79	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Phan Văn Tuân	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
80	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Ngô Thanh Hà	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
81	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Dương Minh Hùng	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
82	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Huỳnh Thanh Bảnh	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
83	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Phạm Vũ Phong	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
84	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Thạch Mỹ Thuật	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
85	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Cao Thanh Duy	KS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
86	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Trần Huyền Trân	KS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
66	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Nguyễn Thành Công	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
67	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Nguyễn Phú Nhuận	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
68	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Ngô Gia Truyền	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
69	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Kỷ Minh Hưng	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
70	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Huỳnh Thị Mỹ Dung	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
71	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Huỳnh Hữu Trí	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
72	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Cao Hữu Lợi	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
73	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	Bùi Phước Hảo	ThS.	Giảng viên	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-xay-dung	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
74	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Trương Văn Mến	TS.	Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
75	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Trần Văn Điền	ThS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
76	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	Nguyễn Vũ Lực	ThS.	Phó Trưởng khoa	\N	https://cet.tvu.edu.vn/index.php/giang-vien/thong-tin-giang-vien/khoa-co-khi-dong-luc	t	2026-10-02 16:09:37.192408+07	2026-10-12 08:10:10.234448+07
\.


--
-- TOC entry 5269 (class 0 OID 16439)
-- Dependencies: 226
-- Data for Name: doanh_nghiep; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.doanh_nghiep (id, ten_doanh_nghiep, dia_chi, so_dien_thoai, email, linh_vuc_hoat_dong, nguoi_dai_dien, ngay_tao, ngay_cap_nhat, ma_so_thue, website, dang_hoat_dong) FROM stdin;
12	Saigon Technology	Tầng 3, Tòa nhà Orchard Parkview, 130-132 Hồng Hà, phường Đức Nhuận, Thành phố Hồ Chí Minh	0767 496 612	sales@saigontechnology.com	Phát triển phần mềm, AI, web/mobile, tư vấn và gia công phần mềm	Phuoc Nguyen - Talent Acquisition Manager	2026-10-21 20:53:36.416949	2026-10-21 20:53:37.807559	\N	\N	t
4	FPT Software Ho Chi Minh Co., Ltd.	Lô T2, Đường D1, Khu Công nghệ cao, phường Tăng Nhơn Phú, Thành phố Hồ Chí Minh, Việt Nam	028 3736 2323	fhcm.contact@fpt.com	Phát triển phần mềm, dịch vụ CNTT, chuyển đổi số, gia công phần mềm	Bộ phận liên hệ FPT Software Hồ Chí Minh	2026-10-21 20:33:45.953406	2026-10-21 20:53:37.807559	\N	\N	t
5	TMA Solutions	TMA Tower, Đường số 10, Công viên Phần mềm Quang Trung, phường Trung Mỹ Tây, Thành phố Hồ Chí Minh	028 3995 1060	sales@tmasolutions.com	Phát triển phần mềm, gia công phần mềm, AI, IoT, Fintech, Healthtech	Ms. Phuong Tran	2026-10-21 20:33:45.953406	2026-10-21 20:53:37.807559	\N	\N	t
3	Công ty TNHH Axon Active Việt Nam	Tầng 10, Tòa nhà Hải Âu, 39B Trường Sơn, phường Tân Sơn Nhất, Thành phố Hồ Chí Minh	028 7109 1234	info@axonactive.com	Phát triển phần mềm, kỹ thuật phần mềm, Agile, dịch vụ công nghệ	Bộ phận liên hệ Axon Active Việt Nam	2026-10-01 13:23:06.431693	2026-10-21 20:53:37.807559	\N	\N	t
6	Công ty Cổ phần Tập đoàn VNG	Lô Z06, Đường số 13, phường Tân Thuận, Thành phố Hồ Chí Minh, Việt Nam	028 3962 3888	info@vng.com.vn	Công nghệ số, nền tảng Internet, phần mềm, nội dung số, dịch vụ trực tuyến	Bộ phận thông tin VNG	2026-10-21 20:53:36.416949	2026-10-21 20:53:37.807559	\N	\N	t
7	NashTech Vietnam Company Limited	Tầng 3, Tòa nhà E.town, 364 Cộng Hòa, phường Tân Bình, Thành phố Hồ Chí Minh	028 3810 6200	info@nashtechglobal.com	Tư vấn CNTT, phát triển phần mềm, chuyển đổi số, dịch vụ công nghệ	Bộ phận liên hệ NashTech Việt Nam	2026-10-21 20:53:36.416949	2026-10-21 20:53:37.807559	\N	\N	t
8	Công ty TNHH Bosch Global Software Technologies	Tầng 2, Tòa nhà E-town 2, 364 Cộng Hòa, Thành phố Hồ Chí Minh	028 3812 8000	BGSV.CorporateCommunications@vn.bosch.com	Phát triển phần mềm, giải pháp kỹ thuật, CNTT doanh nghiệp, tự động hóa	Bộ phận Truyền thông doanh nghiệp Bosch Global Software Technologies	2026-10-21 20:53:36.416949	2026-10-21 20:53:37.807559	\N	\N	t
9	CMC Global	Tầng 7-10, CMC Tower, 11 Duy Tân, phường Cầu Giấy, Hà Nội	024 7109 6686	cmcglobalinfo@cmc.com.vn	Dịch vụ CNTT, phát triển phần mềm, AI, Cloud, chuyển đổi số	Bộ phận Kinh doanh CMC Global	2026-10-21 20:53:36.416949	2026-10-21 20:53:37.807559	\N	\N	t
10	Công ty Cổ phần MISA	Tầng 9, Tòa nhà Technosoft, phố Duy Tân, phường Cầu Giấy, Hà Nội	024 3795 9595	contact@misa.com.vn	Phần mềm quản trị doanh nghiệp, kế toán, giáo dục, chuyển đổi số	Bộ phận Tư vấn MISA	2026-10-21 20:53:36.416949	2026-10-21 20:53:37.807559	\N	\N	t
11	Công ty Cổ phần Công nghệ Công nghiệp Bưu chính Viễn thông - VNPT Technology	Khu Công nghiệp Công nghệ cao I, Khu Công nghệ cao Hòa Lạc, xã Hòa Lạc, Hà Nội	024 3355 5678	tuyendung@vnpt-technology.vn	Công nghệ thông tin, điện tử viễn thông, R&D, nền tảng số, chuyển đổi số	Ông Trịnh Lê Minh Hoàng	2026-10-21 20:53:36.416949	2026-10-21 20:53:37.807559	\N	\N	t
13	Công ty Cổ phần Mỹ Lan	Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam	+84 294 3846 997	info@mylangroup.com	Hóa chất chuyên dụng, mực in phun và vật liệu công nghệ	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://www.mylangroup.com	t
14	Mylan Optoelectronics	Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam	+84 743 746 787	info@mylangroup.com	Màng đa lớp dùng trong bao bì thực phẩm, dược phẩm và điện tử	\N	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978	\N	https://www.mylanoptoelectronics.com	t
15	Công ty Cổ phần RYNAN Holdings	Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam	\N	contact.rynan.holdings@example.com	Đầu tư và phát triển công nghệ	\N	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978	\N	https://www.rynantech.com	t
16	Công ty Cổ phần RYNAN Technologies Vietnam	Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam	\N	contact.rynan.technologies@example.com	Công nghệ nông nghiệp, thủy sản và in công nghiệp	\N	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978	\N	https://www.rynantech.com	t
17	Công ty Cổ phần RYNAN Smart Fertilizers	Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam	\N	contact.rynan.smartfertilizers@example.com	Nông nghiệp công nghệ cao và phân bón thông minh	\N	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978	\N	https://www.rynantech.com	t
20	KMS Technology Việt Nam	2 Tân Viên, phường Tân Sơn Hòa, Thành phố Hồ Chí Minh, Việt Nam	\N	info@kms-technology.com	Phát triển phần mềm và dịch vụ công nghệ	\N	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978	\N	https://kms-technology.com	t
21	Rikkeisoft	Tầng 2, Tòa nhà Dali, 24C Phan Đăng Lưu, phường Gia Định, Thành phố Hồ Chí Minh, Việt Nam	+84 28 2253 8004	contact@rikkeisoft.com	Phát triển phần mềm và dịch vụ công nghệ thông tin	\N	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978	\N	https://rikkeisoft.com	t
18	Công ty Cổ phần RYNAN Agrifoods	Khóm Long Trị, phường Long Đức, tỉnh Vĩnh Long, Việt Nam	+84 294 3746 991	support@rynanagrifoods.com	Vật liệu bao bì, công nghệ đóng gói và thiết bị đóng gói thực phẩm	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://www.mylanoptoelectronics.com	t
19	Công ty Cổ phần Viễn thông FPT	Lô L29B-31B-33B, đường Tân Thuận, Khu chế xuất Tân Thuận, phường Tân Thuận, Thành phố Hồ Chí Minh, Việt Nam	1900 6600	hotrokhachhang@fpt.com	Viễn thông, Internet và dịch vụ số	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://fpt.vn	t
22	Tập đoàn Công nghiệp - Viễn thông Quân đội (Viettel)	Lô D26, Khu đô thị mới Cầu Giấy, phường Yên Hòa, Hà Nội, Việt Nam	024 6255 6789	vietteladm@viettel.com.vn	Viễn thông, công nghệ số và công nghiệp công nghệ cao	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://viettel.com.vn	t
23	Tập đoàn Bưu chính Viễn thông Việt Nam (VNPT)	57 Huỳnh Thúc Kháng, phường Láng, Hà Nội, Việt Nam	1800 1091	cskh@vnpt.vn	Viễn thông, công nghệ thông tin và dịch vụ số	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://vnpt.com.vn	t
24	Công ty Cổ phần Dịch vụ Công nghệ Tin học HPT	Lô E2a-3, đường D1, Khu Công nghệ cao, phường Tăng Nhơn Phú, Thành phố Hồ Chí Minh, Việt Nam	+84 28 3826 6206	info@hpt.vn	Dịch vụ công nghệ thông tin và tích hợp hệ thống	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://www.hpt.vn	t
25	Công ty Cổ phần BKAV	Tòa nhà Bkav, Khu đô thị Yên Hòa, phường Yên Hòa, Hà Nội, Việt Nam	024 3763 2552	DuAn@bkav.com	Phần mềm, an ninh mạng và công nghệ số	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://www.bkav.com.vn	t
27	Công ty Cổ phần Công nghệ Sao Bắc Đẩu	Lô U14B-16A, đường số 22, Khu chế xuất Tân Thuận, phường Tân Thuận, Thành phố Hồ Chí Minh, Việt Nam	028 3770 0968	info@saobacdau.vn	Giải pháp, sản phẩm và dịch vụ công nghệ thông tin	\N	2026-12-15 19:45:56.614016	2026-12-15 21:14:23.082685	\N	https://saobacdau.vn	t
26	NTT DATA (Vietnam) Ltd	Tầng 10, Opal Office Tower, 92 Nguyễn Hữu Cảnh, phường Thạnh Mỹ Tây, Thành phố Hồ Chí Minh, Việt Nam	\N	contact.nttdata.vietnam@example.com	Dịch vụ công nghệ thông tin và tư vấn chuyển đổi số	\N	2026-12-15 19:45:56.614016	2026-12-15 22:32:18.086978	\N	https://www.nttdata.com	t
\.


--
-- TOC entry 5273 (class 0 OID 16466)
-- Dependencies: 230
-- Data for Name: dot_thuc_tap; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5293 (class 0 OID 24578)
-- Dependencies: 250
-- Data for Name: dot_thuc_tap_nganh; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dot_thuc_tap_nganh (id, dot_thuc_tap_id, nganh_hoc_id) FROM stdin;
\.


--
-- TOC entry 5267 (class 0 OID 16421)
-- Dependencies: 224
-- Data for Name: giang_vien; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.giang_vien (id, nguoi_dung_id, ma_giang_vien, ho_ten, so_dien_thoai, bo_mon, hoc_vi, ngay_tao, ngay_cap_nhat, danh_muc_giang_vien_id, chuc_vu, linh_vuc, ngay_sinh, gioi_tinh) FROM stdin;
4	6	DEMO-GV02	Nguyễn Nhứt Lam	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-20 12:10:31.675279	1	\N	\N	1975-02-04	NAM
3	5	DEMO-GV01	Phạm Công Hưng	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	74	Trưởng khoa	\N	1974-01-01	\N
5	7	DEMO-GV03	Kim Công Đạt	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	25	Trưởng khoa	\N	1976-03-07	\N
6	8	DEMO-GV04	Võ Công Hải	\N	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	44	Trưởng khoa	\N	1977-04-10	\N
7	9	DEMO-GV05	Dương Công Phúc	\N	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	52	Trưởng khoa	\N	1978-05-13	\N
8	10	DEMO-GV06	Sơn Công Trí	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	57	Trưởng khoa	\N	1979-06-16	\N
9	11	DEMO-GV07	Huỳnh Công Thành	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	75	Phó Trưởng khoa	\N	1980-07-19	\N
10	12	DEMO-GV08	Lý Công Nam	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	2	Phó Trưởng khoa	\N	1981-08-22	\N
11	13	DEMO-GV09	Châu Công Sơn	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	26	Phó Trưởng khoa	\N	1982-09-25	\N
12	14	DEMO-GV10	Phan Công Lợi	\N	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	45	Phó Trưởng khoa	\N	1983-01-01	\N
13	15	DEMO-GV11	Trương Anh Vũ	\N	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	53	Giảng viên	\N	1984-02-04	\N
14	16	DEMO-GV12	Nguyễn Anh Cường	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	58	Phó Trưởng khoa	\N	1985-03-07	\N
15	17	DEMO-GV13	Đặng Anh Duy	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	76	Phó Trưởng khoa	\N	1986-04-10	\N
16	18	DEMO-GV14	Đỗ Anh Thắng	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	3	\N	\N	1987-05-13	\N
17	19	DEMO-GV15	Trần Anh Bằng	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	27	Phó Trưởng khoa	\N	1988-06-16	\N
18	20	DEMO-GV16	Bùi Anh Long	\N	Khoa Kỹ thuật hóa học – Trường Kỹ thuật và Công nghệ	TS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	46	Phó Trưởng khoa	\N	1989-07-19	\N
19	21	DEMO-GV17	Lâm Anh Trung	\N	Khoa Môi trường – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	54	Giảng viên	\N	1990-08-22	\N
20	22	DEMO-GV18	Lê Anh Bảo	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497	59	Phó Trưởng khoa	\N	1991-09-25	\N
23	152	734819206	Phạm Phúc Kiệt	0327459182	Khoa Công nghệ thông tin	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Công nghệ phần mềm	1971-01-01	NAM
24	153	862407315	Ngô Khánh Dung	0336184207	Khoa Cơ khí - Động lực	TS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên chính	Cơ khí chế tạo	1974-08-12	NU
25	154	591638274	Kim Phúc Khang	0349073165	Khoa Điện - Điện tử	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Kỹ thuật điện	1977-03-23	NAM
26	155	408275961	Võ Phúc Quân	0355821740	Khoa Kỹ thuật hóa học	TS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên chính	Công nghệ hóa học	1980-10-07	NAM
27	156	916342587	Dương Khánh Tuyết	0364308721	Khoa Môi trường	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Kỹ thuật môi trường	1983-05-18	NU
28	157	627509418	Sơn Phúc Huy	0378142096	Khoa Xây dựng	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Kỹ thuật xây dựng	1986-12-02	NAM
29	158	385174629	Huỳnh Phúc Khôi	0382659134	Khoa Kinh tế	TS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên chính	Kinh tế phát triển	1989-07-13	NAM
30	159	249863571	Lý Khánh Thủy	0397415082	Khoa Kế toán	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Kế toán doanh nghiệp	1992-02-24	NU
31	160	573021946	Châu Phúc Tùng	0705261843	Khoa Quản trị kinh doanh	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Quản trị doanh nghiệp	1972-09-08	NAM
32	161	801496237	Phan Phúc Hưng	0769382501	Khoa Ngoại ngữ	TS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên chính	Ngôn ngữ Anh	1975-04-19	NAM
33	162	694257183	Trương Gia Linh	0773146928	Khoa Luật	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Luật kinh tế	1978-11-03	NU
34	163	137582604	Nguyễn Tuấn Đạt	0786024719	Khoa Điều dưỡng	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Điều dưỡng	1981-06-14	NAM
35	164	958314720	Đặng Tuấn Hải	0798351064	Khoa Dược	TS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên chính	Dược học	1984-01-25	NAM
36	165	312760895	Đỗ Gia Trâm	0814729580	Khoa Nông nghiệp	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Nông học	1987-08-09	NU
1	3	456728912	Cao Hữu Lợi	\N	Khoa Xây dựng – Trường Kỹ thuật và Công nghệ	ThS.	2026-09-28 09:43:42.805269	2026-12-16 16:50:23.897735	72	\N	\N	1971-05-28	\N
2	4	546821356	Bùi Thị Thu Thủy	\N	Khoa Điện – Điện tử – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 14:48:52.999354	2026-12-16 16:50:23.897735	43	\N	\N	1976-05-12	\N
21	23	125647893	Nguyễn Khắc Bằng	\N	Khoa Cơ khí – Động lực – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-16 16:50:23.897735	77	\N	\N	1968-04-20	\N
22	24	412365897	Nguyễn Bá Nhiệm	\N	Khoa Công nghệ thông tin – Trường Kỹ thuật và Công nghệ	ThS.	2026-10-21 20:33:45.953406	2026-12-16 16:50:23.897735	4	\N	\N	1969-03-26	\N
37	166	476938152	Trần Tuấn Trí	0821937465	Khoa Thủy sản	ThS.	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497	\N	Giảng viên	Nuôi trồng thủy sản	1990-03-20	NAM
\.


--
-- TOC entry 5298 (class 0 OID 32960)
-- Dependencies: 255
-- Data for Name: ho_so_tai_lieu_sinh_vien; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ho_so_tai_lieu_sinh_vien (id, sinh_vien_id, dot_thuc_tap_id, dang_ky_thuc_tap_id, tai_lieu_bieu_mau_id, loai_tai_lieu, ten_file, duong_dan_file, trang_thai, nguoi_kiem_tra_id, nhan_xet, ngay_nop, ngay_cap_nhat) FROM stdin;
\.


--
-- TOC entry 5287 (class 0 OID 16659)
-- Dependencies: 244
-- Data for Name: lop_hoc; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5289 (class 0 OID 16678)
-- Dependencies: 246
-- Data for Name: ma_mssv_nganh; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5285 (class 0 OID 16645)
-- Dependencies: 242
-- Data for Name: nganh_hoc; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5263 (class 0 OID 16389)
-- Dependencies: 220
-- Data for Name: nguoi_dung; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.nguoi_dung (id, email, mat_khau_hash, vai_tro, dang_hoat_dong, ngay_tao, ngay_cap_nhat, must_change_password, failed_login_attempts, login_locked_until) FROM stdin;
25	114524101@st.tvu.edu.vn	$2b$12$1XcafgNQj1Jp9925qK4sbuGFxDu1CuEV7VnNwC.Ma8lbyYf0Wxftq	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
26	115224101@st.tvu.edu.vn	$2b$12$XZmS5I7NxCtWn28aqcM47e4uh.muVPQlX4nqhe03WVxOpDoRtXHSO	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
27	117324101@st.tvu.edu.vn	$2b$12$uQh7XFCbx3zXr3xyQ6tGheDshyPy6oviAU2chQkUdwM0/MSN0PkVG	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
177	nguyen.tuan.kiet@mentor.example.test	$2b$12$l8ffVSEhDEIYWcVbR8rokueTmlR1tVamEbWcS9mJ5HNd/93B01oie	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
178	tran.hai.yen@mentor.example.test	$2b$12$fKHvw.yv7gNkbMzedlVJdeSx8bbhG3OtFxoLi2CNCs0REKQnxq95m	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
179	le.minh.phuc@mentor.example.test	$2b$12$pJrRbcpIt11Rmtz.4daJvu.gQ7qOBfIgBfFW.hmGzVYuy.G0XK1Bu	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
180	pham.ngoc.diep@mentor.example.test	$2b$12$FFKMdt0rKgB/UpV7MDZlYeY6TgfZbT/F.7OSl6DAH2NpGcwTMJMGC	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
182	dang.hoai.an@mentor.example.test	$2b$12$RaY.uQPXL3tfXJljpDxqXOw1fT0sJf.FBWnpgswcjKPp2L.j1Tu.C	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
183	bui.thanh.tam@mentor.example.test	$2b$12$UDDuAcIn4OUBoGDcOq8Xb.V0TMmrKv0nIvbaoa.LLBwGRhO8AAZni	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
184	huynh.quoc.viet@mentor.example.test	$2b$12$TolKTROSKp2NCXeU7X0ZKuFSmMa3wJmZiqGwxBu6Eb0EoTqGOgqFe	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
185	phan.ngoc.han@mentor.example.test	$2b$12$bUhQkygLqhXogd0THFHBgu6Dp26hMV7umBDzecX01czROFYWbIX4m	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
186	lam.duc.hoa@mentor.example.test	$2b$12$Fuq9D/zFUI3YgBUGNXPe6uEDmvQP.sKkfXTEWYXOV8oaga7RYtIPa	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
2	110123033@st.tvu.edu.vn	$2b$12$pUIpZ1VZP.s0KK/o9ja3ju9nwY9J.pS9WDgG4pYFbSagkZKTZS7ry	SINH_VIEN	t	2026-09-28 07:58:00.520143	2026-12-25 09:59:48.620455	t	0	\N
35	117624101@st.tvu.edu.vn	$2b$12$YVm4Ijdc0uqC6gz1wgkqNOzsWPQRqPVU74ndvR05cqO/jidECSvOm	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-25 22:17:01.850844	f	0	\N
1	admin@tvu.edu.vn	$2b$12$0Sndq9xsgRPwa31p/HGXSewQpdmapCofDf/880jbJ8iwOuzUzdyay	ADMIN	t	2026-09-25 23:05:13.002279	2026-12-25 22:35:19.438519	f	0	\N
28	110424101@st.tvu.edu.vn	$2b$12$okUm.KuGLpVvknw5Ej/qg.0RCDVntRBn7p2KdTHFOj7o7L9/W0Vr6	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
111	111525001@st.tvu.edu.vn	$2b$12$Vr6YVxMj2yM4SXoSyrIqGOIOXw7tKMa2xFVsEFJPTIaykZo.iHUCq	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
112	114725001@st.tvu.edu.vn	$2b$12$XOB8WdZ.4lcyNndRWnvPL.1gBiwc/.5Wd0OZg22FoMdUdDaIu9xci	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
113	110325001@st.tvu.edu.vn	$2b$12$Emh4vGjeVVu4r8b0vfUoGe0eANvejW8EiV/yxDIBuD.69TuBbxrj6	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
114	111324002@st.tvu.edu.vn	$2b$12$TKh0r3VyJh7Po6fk.s7JVuWRWTmkABQ3zbSyncbYYeSW0470z1eBe	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
115	119225001@st.tvu.edu.vn	$2b$12$8bS75x1My57n4PuCWkl4/.Md2ifJTDXytv03nsAIWrOzAoIYThghW	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
116	114124002@st.tvu.edu.vn	$2b$12$cTSSal.107GKd62OPSsMd.vPFf0lVTE7p.NGGdpMxNxMyAG3Ttrcq	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
117	112224002@st.tvu.edu.vn	$2b$12$0wk8lM.mi7hIKwiznN8Y7ufmEYbaTiMp2HIJUuwOyJqPKceVZ7q/O	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
118	111924002@st.tvu.edu.vn	$2b$12$Vk9icfSUpZ5kwwIWXTdqa.Y83mhoijQtkvz5WLrU.xRfz7UyUco0a	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
119	114625001@st.tvu.edu.vn	$2b$12$9w1jahS0xIGy/ESlnYZNl.Q1RgP22CLF9iwPRpRw9UwB0zoHjDMom	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
120	114524002@st.tvu.edu.vn	$2b$12$ZBZRpqdywllE3DwmQrKPV.bGkJfSXdgM2rO3lxTYZWnNT8t5JMyma	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
63	110123001@st.tvu.edu.vn	$2b$12$egkgzVpv6oEaq5WyPmurV.XE6OBVwJzVuJutvpZfF7mg018P7Yx5G	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-20 10:33:57.102188	f	0	\N
56	115224001@st.tvu.edu.vn	$2b$12$Tow4BFgXUz/eoQKfVBRprOXcKWuDyiWGWqCwBKyvk5d2qbJbp.uMq	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
57	112124001@st.tvu.edu.vn	$2b$12$w5b7J4HKB0M.clR.XhAdgOm/zVbtAfaAlun.z6Z02mgd0qxXNGpGa	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
58	111824001@st.tvu.edu.vn	$2b$12$gCnLsLSVxpLFdooK80Obd.oLDjy7WE36wkmhyoGrE9fiHIXvkpJFC	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
59	119625001@st.tvu.edu.vn	$2b$12$cl3Q8DETwhSJmBgLeQEKEeSSD7SW1HoPfUFr/z//wE5j2m0x6ps72	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
60	118024001@st.tvu.edu.vn	$2b$12$8HJNhiQMk5HTFIjR7RblEul12lBZT9Y7rJ3WGHVmoOgAlqCb22E6e	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
61	112624001@st.tvu.edu.vn	$2b$12$9l6/Pzyx2XQfJEj1ywgqlesAdOG/Kp9eedEnVmwnr5AJmrBI6C6ju	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
62	119525001@st.tvu.edu.vn	$2b$12$q9/hI1TyRM7JAfgiY3iLLO.yY9yH.BSfN7ZJldmSB211Q8HkGS2q.	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
64	116524001@st.tvu.edu.vn	$2b$12$qGAAiRsDhLScbH2h5r5bAeRVoMuH7oJXZGtNViYbkhekYvf4nxsTC	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
65	116224001@st.tvu.edu.vn	$2b$12$Czhv/WqFqHcPW1fcDE6b4u0Erc5utnnzH9uB.ueSOZxckhDeKFkC6	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
66	117724001@st.tvu.edu.vn	$2b$12$5.0JGu.1M2PH/579Kkp5V.c70BJz2wmeZUIhQ/NXQvDwNSlbk3I3C	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
67	111524001@st.tvu.edu.vn	$2b$12$EG1Oewlq2H2QmugmEceSHuzHmkN93oHkK4PMIXO0bQgwaT2h551Q.	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
68	114724001@st.tvu.edu.vn	$2b$12$W6ZYLkXG.XVB35O8U6ZJYeZ.lhq.RFHPajIt1KaOpgSUaZjDs1b4m	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
69	110324001@st.tvu.edu.vn	$2b$12$Afv4JW/g.hyB1OIOAF7oE.aI4OAcgVTNmEq47ET30CHlcHZWy46de	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
70	111324001@st.tvu.edu.vn	$2b$12$3dkzy.vAkJOlws6gO08Ii.OwBoKyf13rDaT.jmDB6qUyivl9hGe2C	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
71	119224001@st.tvu.edu.vn	$2b$12$vIj/lshrJ2fkLAoD9KVZ0.l8aUwsoFBGSdPhnVQdGexPBunC8lg8y	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
87	116024001@st.tvu.edu.vn	$2b$12$crTR9DOfKVpY7Nty6X/MPeQcv/bccD8fvA5pXqV0BKO0JH47nJW1S	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
88	116424001@st.tvu.edu.vn	$2b$12$mwKF7046JMXl1n5WonPJ3ukg/quwZ5FXG5RarIuqProqrFTe4PfJK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
89	115424001@st.tvu.edu.vn	$2b$12$s8hPs.o7rPPNalr0SnNevOzkyD4Ca1O.oa/9oXopTg3mfl/MXBu2K	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
90	118324001@st.tvu.edu.vn	$2b$12$mAocGX8Zg1eNw3z/mPbn..fNa08wPxRYTrl54Aecfh.SngXcalbcS	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
91	118424001@st.tvu.edu.vn	$2b$12$C1HKJf9eo03/Z0Y/6Tdqd.gxMck8f2Bx8XOf845YEvyyrEYSujfrG	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
92	117324001@st.tvu.edu.vn	$2b$12$yJZGBpHFBQwI3OYakjCajeCKC6ybU8w4vzsrnEMyo9Not6vAeyDpW	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
93	115324001@st.tvu.edu.vn	$2b$12$kZIqRwuEqizsWx/AtnM0humkBVdgOdWAww/uKbtNFBKReIL.Gx4Q2	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
94	116124001@st.tvu.edu.vn	$2b$12$1/pOjfzfOxhs67eRdeZw7.eHRDpElxSJS1z96EeoacG8cZb9gA0uC	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
95	115624001@st.tvu.edu.vn	$2b$12$3zPxAgrwNG7OyBjLRtTtAOsoqmWZ.RhJCnmlqAxkh3wHGzpmJ6OdO	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
96	118824001@st.tvu.edu.vn	$2b$12$BNl/NFH9PRcvQ2agEYvHo.1sIouHS69m9QOWCCMBmhn3YEzv39JVe	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
97	119124001@st.tvu.edu.vn	$2b$12$FksLhAVe0k4FGJdCfvXgLOgZ28ddURRLkNrfq3qZU0U7cdLmZGE8C	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
98	117825001@st.tvu.edu.vn	$2b$12$QEMz/fIZn3sRtIgv.5y6C.4FxSQdBhYYuuWA18FnisRpt.5ScZq22	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
99	115125001@st.tvu.edu.vn	$2b$12$.GR7EjUhjkHHXIgPE7RRye.f6/wteLNDZxfp0ILugKesSob729U6.	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
100	111725001@st.tvu.edu.vn	$2b$12$VoKopeoBv8MkAtx7ck99i.8tRKg4U.gXKrpPX9JkWMYK7MAImmsB2	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
101	116825001@st.tvu.edu.vn	$2b$12$3TGa41bRP1k48sbyV4tLa.bLsAhdcJ5lGYc7d5wEOR4/JwMfVH5me	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
152	phuckiet@tvu.edu.vn	$2b$12$iCD9vju1JD/.uAdB0Pm7lumMtcqmUm56y.aoCiuU0JdObWIPebvh.	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
153	khanhdung@tvu.edu.vn	$2b$12$A7OxCEjGBfkFVIP9ph7Rde12us3YZeMogjRjiczDJco29qxjsvt0O	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
154	phuckhang@tvu.edu.vn	$2b$12$m4toaPsHMrDvty.5hLVPuO1qsoX1fs8438Qj14NcmjZtiIdTgKos.	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
155	phucquan@tvu.edu.vn	$2b$12$uf68IhJk6GnU1yqjUryu2.eaF5eouGOrdGIIR.WhP1W7wBxHz5JMi	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
29	116624101@st.tvu.edu.vn	$2b$12$IKQ04GNqw5bCb2ppujhzgush7D1QbFd4qPd9luDRUMg25XUbQcFvq	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
30	118724101@st.tvu.edu.vn	$2b$12$5xPQy/srFV0XMC9wm7a1UOpkQNekc5PzK901cqJMkfKHtO3swCMU.	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
31	110324101@st.tvu.edu.vn	$2b$12$R/NHNKjngjM16lLXC1lfauOZlTeacaASEcgw6iS3Civ/0bLynCSCu	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
32	112224101@st.tvu.edu.vn	$2b$12$.pnQZVJEUMxiK/CfNWck7eGZ8Rz27cmTgEMANncW79fQoq8QH4P5G	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
33	110924101@st.tvu.edu.vn	$2b$12$UZA25IdAqtsw/60h.oj7iODmkCsKk6hE23KGjGnL5tJKUdFGjyva6	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
34	118324101@st.tvu.edu.vn	$2b$12$vh/L/a659VydO5bo6PjObuiKoE7jAtck43kzWA2pMFKNfxLbOJm32	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
36	114124101@st.tvu.edu.vn	$2b$12$HgWkvkE9lRBF5VM6j8yFjeJ/Cr9ImdzdVfeportOI41jUbaOD.Teq	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
37	119625101@st.tvu.edu.vn	$2b$12$Q/M2mM8l5ADxCXY6cTqUKOO4P/.N6Nvhb01UeZfUH2.zLn9YHqaiq	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
38	114624101@st.tvu.edu.vn	$2b$12$JXBmyWAx7RtKIGHnyVZMyOQZm6IGjvP1Dc46NXL26PtERuCZVjC/K	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
39	115524101@st.tvu.edu.vn	$2b$12$bP0aTQtdY1w8CDdnAtkTU.ECcMpicFJoO05VJlWNKHNEDvdy4yWTm	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
40	112624101@st.tvu.edu.vn	$2b$12$Ijj9W2lH.qvDk7tasRdfT.Pz5dXJJaGins6c6DJydmxwhgd67QcDK	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
41	118824101@st.tvu.edu.vn	$2b$12$slmBM07oGM6Yiu4si0UwpOnSLSUhtww/DPta858Q60efcNbSfyV1K	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
42	116124101@st.tvu.edu.vn	$2b$12$YgYrwDX73oiOgujCeFbfH.1YYQhkwpLz6cMfkhsDVogKNQR8qpAyq	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
43	117424101@st.tvu.edu.vn	$2b$12$ZA/XAtf43XmgcMQjYQLLt.ql9SxpTmtRafGiJBHNlETl5cmqV4IQy	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
44	114724101@st.tvu.edu.vn	$2b$12$6jpUtANl22aXWRb1aH1z/Oqsx5VtUMQkvTOwHLQeaxBqXKIeGpWb2	SINH_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
45	110123037@st.tvu.edu.vn	$2b$12$.tMzVf.PP4CnfZowZnrJoe13kMVunOhluSoSmMD47SSQ/F5yXkiKG	SINH_VIEN	t	2026-10-22 13:44:32.792076	2026-12-16 18:59:11.728642	f	0	\N
52	117824001@st.tvu.edu.vn	$2b$12$PJFyR5qXOZVkDo0Kn340JexH0eiozpLS.pOi9KZfjPccOjeXlMRr6	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
53	115124001@st.tvu.edu.vn	$2b$12$m7dcWunpx3a.i8oYrT3/VePXlHSi.h5xyFZqUGpQ1QNqG9XNxDfTm	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
54	111724001@st.tvu.edu.vn	$2b$12$3RiIguc33lWVLr4pkDyh.Oy0cEQRBGiru5kGa2exPx4cV/0oa7DPG	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
55	116824001@st.tvu.edu.vn	$2b$12$EvGIh/45xIilHAz2Myn3OeSog0uBhpboJVjkxBZ6S35ZXUKhTaToO	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
74	111924001@st.tvu.edu.vn	$2b$12$2HI7TwZqHOQOCJAXFjZjJObBhOT3pPb5LPKEqUvWvNE/ePq4l6fXa	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
75	114624001@st.tvu.edu.vn	$2b$12$D4xovD0DN0hzBQum9ytmr..aLDxHu00aD8q5nsdcuD3grcBkdQYIa	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
76	114524001@st.tvu.edu.vn	$2b$12$ho8JIno4VA37opBvZ2s2fen8tuvrWNtzFeXtXZVn0ec.v89pAa6E2	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
77	110924001@st.tvu.edu.vn	$2b$12$0xvSxG8nTQ6Qt8W35K376.aRkqjhWGhwp.eksw8OVuS8y9TDNKk1u	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
78	117424001@st.tvu.edu.vn	$2b$12$daPTC0QuhMoLAnU9l0tWVus9wqMmBYVBzgLoP4fiGeUOKPmP7c4ru	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
79	117624001@st.tvu.edu.vn	$2b$12$wzDYecURsa/69.cq1uh8qu23P7E/PnTSkpzdmepqq.mJkFVsk9M1W	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
80	117124001@st.tvu.edu.vn	$2b$12$ohXRRuBDah.nXaAjyCl7zO2UkWfHkjQMKHqDO7ijlFm9Ah9xMhoCq	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
81	115524001@st.tvu.edu.vn	$2b$12$a7sSdpJuBcg1H80ZPTcq1.ZxJpOfD/2.YpuoCRWD.KsZBJUx/nAd.	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
82	110424001@st.tvu.edu.vn	$2b$12$ZaInW/X7r6Lb4AfLUGlu6OgpedlSfCQZuGaI.4xcK0w49aHatkq1K	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
83	114824001@st.tvu.edu.vn	$2b$12$i73pDl6fXTd9LRKkKXYFG.A7YMfugajH5j6gwlf7J5tS1O2ygJXHC	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
84	118724001@st.tvu.edu.vn	$2b$12$IFNCv7AbjCnQ9mDrWcCacOGp5H5TeKjzqZ24gF.dnWMFFZWiVCRfK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
85	116624001@st.tvu.edu.vn	$2b$12$/yzATDuAn3gR.pruDTEFtu7bC896V2xjdsIJTgMOTV2c6SH3Z9uiW	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
86	112524001@st.tvu.edu.vn	$2b$12$odFn3udgRr1BpvCpdx9ZPOJSTfNRJCdNbxQo027u8QDhkAKG2QxXu	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
102	115225001@st.tvu.edu.vn	$2b$12$YHLi568Io.2V.PLK3nImSufaPwUQptUeDZ9XFYT4lnQV21n3bL3L6	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
103	112124002@st.tvu.edu.vn	$2b$12$wFU5/4uv1YMETW2YjQIl7Oz27zwfH/wfrQ2iWabGVBE7VzM1gCzxK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
104	111825001@st.tvu.edu.vn	$2b$12$ViF7BpNtk/8gZm4qiQ4BTOmHdQFaSNL1NHp7gi/DNZXEFKlihzI3S	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
105	118024002@st.tvu.edu.vn	$2b$12$ALFnBryvSooBjBzAkOvv6uSMa/5L6FOYgkbg1bUhMkC41jNNHzLme	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
106	112625001@st.tvu.edu.vn	$2b$12$BPlbnaA8hRTK0RX80OkEEe6YjzqhsqKVlDchAcXB8.lMUZsUJeeCm	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
107	110123002@st.tvu.edu.vn	$2b$12$1jLiJIiNdIkWnNIo50Nauu76LvB2KIbNo1l/niyYvrJ8.zUR9BDDK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
108	116525001@st.tvu.edu.vn	$2b$12$lm6Ngf1Ny.Cyy4Aw8.yR.O7CIYsx9ii1WGK/aMSGrpvCQ/bwSACYG	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
109	116225001@st.tvu.edu.vn	$2b$12$A18bp.O68A96m7EfrUkOBu5FlxvXLDEkaJicI9SEOAzeHGqpjLcmu	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
110	117725001@st.tvu.edu.vn	$2b$12$bCqjymd5DhKAdMmhQno0uO3Bv250rdGccUlsd0vF3OGh2YX7RsUZu	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
123	117625001@st.tvu.edu.vn	$2b$12$GdVn0Y4O.rjZXQ6YLS2xPOt7KMXjUjoDwcn6sXNFWDz.i53RoyR.K	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
124	117125001@st.tvu.edu.vn	$2b$12$cHWbq/qUIP5KK79e9Ya6/ObH237A5TW3Fvp5MewL3eojh85XzgMRy	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
125	115525001@st.tvu.edu.vn	$2b$12$1HIgDKWfH1z8Xv1XEBIeIeQlU.QsxbcH3/4.g2W3LyHFIYRLCLsQO	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
126	110424002@st.tvu.edu.vn	$2b$12$rjEaklvYnW7pvRiHdF.ho.g3XtOHEFdJCMNoi0OsWckKR5MW.I0di	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
127	114825001@st.tvu.edu.vn	$2b$12$sdBrfXzrN2JbxtBdVITIc.MaV61GLBgXu4YPsue1tatkfa5GCDROu	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
121	110925001@st.tvu.edu.vn	$2b$12$q.3xfhvpJMiWUtGfFyYNjeMuSqTToaYc3Kgd6L109FrTN3PsY8yIa	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
3	huuloi@tvu.edu.vn	$2b$12$KppCwkdzxZbMHfyt8dtNtuGfwj1nRtYWoCAwVrQRuGNlJqEouKuoi	GIANG_VIEN	t	2026-09-28 09:43:42.805269	2026-12-16 19:01:54.919657	f	0	\N
151	110925002@st.tvu.edu.vn	$2b$12$h11Z3cvPCbBeJxSR9ZTue.Daco4y7PKSzXcKig7OxiY.Q4uheNNwW	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-25 09:54:05.657908	f	0	\N
122	117425001@st.tvu.edu.vn	$2b$12$8VPgYIk0Z1ZxVvZn7h2RCOke5B4p04eaTSLuR5.6htdbukxhOKgdW	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
128	118725001@st.tvu.edu.vn	$2b$12$MTitqixt0O9TD17G5QemD.OpdhwpYqlBT3RFl/hzoB.UkUrvgX3XK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
129	116625001@st.tvu.edu.vn	$2b$12$BKtYm4ycnIsy5PyjXcM07uT8p0UMBtg1iPbKtjPJdwjh3vijBTg3G	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
130	112525001@st.tvu.edu.vn	$2b$12$WmPkYlIKogmb/SD5INltE.fUFF53J27iFlqEvmfouUlVDts5A4nTK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
131	116024002@st.tvu.edu.vn	$2b$12$G3vvuESMPnOBn4ofdAPHaeUXr/oBGgcstnXQEjTPiv/knl7ihNoge	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
132	116424002@st.tvu.edu.vn	$2b$12$pCu3Yiu1kXODrhFYujdXiu1IHktq4d1oHen6ys8SOtifj0U2cDRkC	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
134	118325001@st.tvu.edu.vn	$2b$12$lOKqciXWBqJXMRv4sxJOzuIdEBB9qiziSsrMb8D65dCd69rzzZXt6	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
135	118425001@st.tvu.edu.vn	$2b$12$SLREtqp2PRm6QX92llLEyetiel6aDpxEabzWolC.7pRQ5FCeYykLa	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
136	117324002@st.tvu.edu.vn	$2b$12$sN.GUgdIUriQ7i5/F3eDI.AJMTBJO/TZs4dcHeN3qnChP2mNaxNcu	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
137	115324002@st.tvu.edu.vn	$2b$12$S3igXCU3JCV0xkuUc/Ex/.ma6UPa6TT3gtNPf4RI2H3uVHgCvY2RK	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
138	116125001@st.tvu.edu.vn	$2b$12$rUnmLV53QRZTBaKVERZgZuJLQMoSxX8nYR4PgT02HWAr7EpT/drZC	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
139	115624002@st.tvu.edu.vn	$2b$12$aGNGAlwSO5GDmcGgMffmwepqQGkPK8x.D0hMSJkNeWXVNYoz4pUmq	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
140	118825001@st.tvu.edu.vn	$2b$12$yrZ32.zEiz4bqMszMxKuru8gTn9OHHLtFloYiRu926g6EqQzaux/e	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
141	119125001@st.tvu.edu.vn	$2b$12$zpgC.hBbVpe7HE8SbzmtAekIMaev2rZiixpizW6Kh3o5b6u4KKYBe	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
142	117825002@st.tvu.edu.vn	$2b$12$8uI/AXBiakLqMtY.yGes/.TwexunN.3chYltbNw/b8vEgB71dZqL6	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
143	112124003@st.tvu.edu.vn	$2b$12$M7zyjjPZQZ7mrr4ZiBNoluMm8IGMCmwYHLa4VIYzP6sOz9BRs5n2y	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
144	118025001@st.tvu.edu.vn	$2b$12$yvyD.dsSYstjaAlnd2x7Vu2rug7c5hs6Cdyjf3hV4mTucSuLgAie2	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
145	110123003@st.tvu.edu.vn	$2b$12$eyOfUurRDlq3sPCoeGmWqeHr7Lv77WYdEUoRb5YjasxcYKfqfuEH2	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
146	111324003@st.tvu.edu.vn	$2b$12$att/xblf00SUsq7wlkPf/.ksKv.EcCbm9/Tov4d/Z3JFkXA8Lg50y	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
147	114124003@st.tvu.edu.vn	$2b$12$Z/ir4SkVt1IoNXXBSVUDP.JktR2naWs/PgJ1dNB5Pjt0xuAI.ieZO	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
148	112225001@st.tvu.edu.vn	$2b$12$Ji2IeESFAVRkeZxtcOMF1uUe2ggEGH7J/aBaQs5HeNEI1InBa7Rty	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
13	congson@tvu.edu.vn	$2b$12$zVFNA9jDhOWRVCMKvPXfbut10hRysPE.3ig80GHoeXBoPb2rj/B2C	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
149	111925001@st.tvu.edu.vn	$2b$12$eQr2Kou6YzC3W7lGq4r06O6URq4/eumY0oh1v5ml/U9.bCEqls1Da	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
150	114525001@st.tvu.edu.vn	$2b$12$q1aiHPLeapr8Mlfb/8PuWOYypCWmvH5MUqp.SJGo96pqNdggPcDgW	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
4	thuthuy@tvu.edu.vn	$2b$12$v2PAr6h2S1LPjOWMKMqDL..T3rTRk.Y5dgN5vvxTicpA5xtHsBJGO	GIANG_VIEN	t	2026-10-21 14:48:52.999354	2026-12-16 18:59:11.728642	f	0	\N
14	congloi@tvu.edu.vn	$2b$12$N747.Y5WGDMVGJJcZxJUGe0txmkbv8bkk/c2KypQgBLzJP7nYCSIm	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
72	114124001@st.tvu.edu.vn	$2b$12$o.Xmjd76FZPx.40EnjR4senilMLSxd4q9/LOmY24g.jokWt9lKtKO	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
73	112224001@st.tvu.edu.vn	$2b$12$fpiddVfS95Ivfl4PyuMa6uiqhMTsoipzipzsWfloQ3sxLNckZ.9t.	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
5	conghung@tvu.edu.vn	$2b$12$cehin.93YkorqqOTx4uwnOj1/mn7L3049OsigQcbMAKve6sXecH0O	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
7	congdat@tvu.edu.vn	$2b$12$Emw2/NDX359UwSapeKGVVefz.briRWAYkUCqNWvMgKrmjj7EUidpC	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
8	conghai@tvu.edu.vn	$2b$12$m.mnGVDbNLOxYJ/Dz5n8Be5Jx0wzFu737PcC1YiLQYzozmh7vQdsK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
9	congphuc@tvu.edu.vn	$2b$12$pmw3ZHXASYgvEzsNaFCIh.5eSkey7ZUA.vnOt56SqtouOgeh96n8C	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
10	congtri@tvu.edu.vn	$2b$12$HcVcMfAgrDanFfaMl3pFv.PV./Hyk9vl8srBuHWQ8VxRNlhNXjxKC	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
11	congthanh@tvu.edu.vn	$2b$12$nfQofxAEsbCc4C8wFLOaJOwCtIgiWJgsWvWZR3UrlPDj4o18dnl0.	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
12	congnam@tvu.edu.vn	$2b$12$ZSTT9LP.4o3PD3.EnY/hFejWtjbYHFSmBgY2zmL0WyNGTTQux4GYy	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
15	anhvu@tvu.edu.vn	$2b$12$ESu8V7WOU3Uw7KoIPYVcau5gZ18k5k8HjYG8XsuZJmtJkJyuVOBt.	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
47	huongdan.demo1@example.com	$2b$12$BmKQ.sRlQAgd70T0ywDqrunn/QA6gyaDjskwgSQw8cW3Nfj7qXZbS	MENTOR	t	2026-12-05 13:01:38.605199	2026-12-25 22:30:50.283194	f	0	\N
6	nhutlam@tvu.edu.vn	$2b$12$uy4GftgSGVrTa3eHgLMaOe5x4bvN7ykpreNafwdKUC8y5rpbD273.	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-25 22:32:02.433531	f	0	\N
19	anhbang@tvu.edu.vn	$2b$12$w7ZQfG/g6A.yvVcuNvqfLeMs27d9HMiLSKbxYOf4/nwGZMKsicOyC	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-20 10:33:58.173824	f	0	\N
173	bui.minh.quan@mentor.example.test	$2b$12$Ho1srzZCBdlCf/9Sw52C0O06JeADfdBEKhqUCoqnaI6ZBCKCkb4Q.	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-20 10:33:59.008805	f	0	\N
16	anhcuong@tvu.edu.vn	$2b$12$NeKM/GcQeKzM4wMDevNq4uZAkDFBuLryFUdGasxqor8FiqjGx1iqK	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
17	anhduy@tvu.edu.vn	$2b$12$vPyoPkyj6nByEAxw0yTwFOQZilIXxPazzVTAxcs3ETtA6a76Yvfzq	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
18	anhthang@tvu.edu.vn	$2b$12$0VP0ONZrQAyQUqtMUny1YuWBUfJh1M0LsuVKwwsnB.RVCwFQKwUIu	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
20	anhlong@tvu.edu.vn	$2b$12$zDerXFbq1MbuyLz2LzvxHeWh9gvhM66xlyEU8e.Kwmf/TWvWUIaeC	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
21	anhtrung@tvu.edu.vn	$2b$12$K7uFWRSiZSJ.4jlTgZfQIupIgy9SwWEC5pZ/bvO5RgKikguFcVTY2	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
22	anhbao@tvu.edu.vn	$2b$12$bx7UME9Jf2m92GT5Zii7C.JIQ64tlFhTbXCScFey7UFjZzJMtzw3y	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
156	khanhtuyet@tvu.edu.vn	$2b$12$iDNQlw6aCNJ7NZCefPEhg.0PzqwwSPOxnXJirrQMpxXrkqocDvwHq	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
157	phuchuy@tvu.edu.vn	$2b$12$bjme..skbGHUqweozn2.9u3vj9/5Fhi5s0/fvBprdHw5i5E/t.c3u	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
158	phuckhoi@tvu.edu.vn	$2b$12$vrVJcELZDAg6TwLrXYAp1uMMtGLeQN2ekuuOI.8sfa5EAiMbi2yBy	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
159	khanhthuy@tvu.edu.vn	$2b$12$Wn07M4r9DLPFz5DfgXux3.n4OKXL3UcIGCF13GB8TNfUA.NzVZRAy	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
160	phuctung@tvu.edu.vn	$2b$12$0m93ihVfqxN7gsBiubN6MOPgpdCOAkQgKO324NwTb/yodqv1zbHQy	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
161	phuchung@tvu.edu.vn	$2b$12$XYcUOvoLPk1awhJm0pPBfuJdziWK0H0UoCSxzNwxi.tpTolY6BYzy	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
162	gialinh@tvu.edu.vn	$2b$12$3OHp6kDKOS2n4EctM3UTQ.N6Kf9OQPn1STskuehAZXIkRd3sHXPbe	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
163	tuandat@tvu.edu.vn	$2b$12$2hmXnIMTfGzlsKhO5nCqXezN4lJAmYCpZZFgCqtaWSxo7aVLFRd4i	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
164	tuanhai@tvu.edu.vn	$2b$12$mLFKP8oPVfh1Y1qakaZT1ONGaHBjU5tZDUXZ1ea9/W2Yv.PfgzjTm	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
165	giatram@tvu.edu.vn	$2b$12$KJEIxUR/nRP81YlxMYdKquOCvlD/dG8.V8MkCEbMcc0fdcuRTVkDe	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
166	tuantri@tvu.edu.vn	$2b$12$Ol9/WQi2uyrxXxtrsvt4neyvuhdD6qrFy5fzVEE2U6azzTD8skAVK	GIANG_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
133	115424002@st.tvu.edu.vn	$2b$12$I6yz3CCTptuDD6kt1gWeG.MC41pVLhGXM2w2CUtBHbQ4G7i2NJSpy	SINH_VIEN	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
23	khacbang@tvu.edu.vn	$2b$12$hPKU7ev1aJc7.mhzIx59beR8NQCKfXsaEPVwEXyFHP.FdJ0kppRHu	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
24	banhiem@tvu.edu.vn	$2b$12$qnpoAogoo0/J9nHC1WTVC.3WOwfo9qzohb/gebYKHuKs82B2gY6i.	GIANG_VIEN	t	2026-10-21 20:33:45.953406	2026-12-16 18:59:11.728642	f	0	\N
167	nguyen.minh.khoi@mentor.example.test	$2b$12$wD9PIQiDJ9P9JSftkZ0vZewqEBMglzqMiNuRPxMi1HAbR54Ov1xGK	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
168	tran.ngoc.anh@mentor.example.test	$2b$12$A8mfmvfuUoHabBit715JeOSLOsYFtCv5QBM6lvV2Y4hgal9YHg2PG	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
169	le.quoc.hung@mentor.example.test	$2b$12$hcXh01EnfH07CYJnuMFOwuY7HiwCN7zaXgCmWEruZLZ1KL3DQf3Ui	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
170	pham.thu.ha@mentor.example.test	$2b$12$v./vTLmR4CP7JD8LAKU8euNFO8mpDgR1Hj6yg1jCYGm40PiYzSMIO	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
171	vo.thanh.dat@mentor.example.test	$2b$12$FVUcDy6PfpMmacMTTN0P6OWsg6JK1PKN5V6CHciaLrEZTQdjRGcC6	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
181	vo.nhat.nam@mentor.example.test	$2b$12$G33wW8DXg1JOZX/SSJ/dRO/Rlz3e8BYsysHd2pzlL0i4tWzcFz6Mi	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
172	dang.bao.ngoc@mentor.example.test	$2b$12$0g1h8NNWtdZn4pqLt6kX1u.VrCRi32LwLrrLw8Xdn5R6WlppHApTS	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
174	do.thanh.thao@mentor.example.test	$2b$12$EQcNBYCaC8C9FGYwUtc7IenIveECOeGHhkN1uPAlkMfouGn43wm/m	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
175	ho.gia.bao@mentor.example.test	$2b$12$2R5/ZaKYA8ToCQRGsQxKOePuUHL5fgE/v9UOEv8XuIMr9trKZUdpC	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
176	duong.khanh.linh@mentor.example.test	$2b$12$XgYEVTXFQozO9LvPPrxMUeaNs4a8K5XU3nooDzXPdyUa/ohTH4d4i	MENTOR	t	2026-12-15 19:45:56.614016	2026-12-16 18:59:11.728642	f	0	\N
\.


--
-- TOC entry 5304 (class 0 OID 33935)
-- Dependencies: 261
-- Data for Name: password_reset_requests; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.password_reset_requests (id, user_id, email, vai_tro, trang_thai, ngay_yeu_cau, ngay_xu_ly, admin_id, ghi_chu) FROM stdin;
1	47	huongdan.demo1@example.com	MENTOR	resolved	2026-12-23 13:05:19.830276+07	2026-12-23 13:06:12.965652+07	1	\N
2	151	110925002@st.tvu.edu.vn	SINH_VIEN	resolved	2026-12-25 09:47:21.456708+07	2026-12-25 09:48:19.484161+07	1	\N
4	25	114524101@st.tvu.edu.vn	SINH_VIEN	pending	2026-12-24 09:54:49.350134+07	\N	\N	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
5	26	115224101@st.tvu.edu.vn	SINH_VIEN	pending	2026-12-23 09:54:49.350134+07	\N	\N	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
6	3	huuloi@tvu.edu.vn	GIANG_VIEN	pending	2026-12-22 09:54:49.350134+07	\N	\N	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
7	4	thuthuy@tvu.edu.vn	GIANG_VIEN	pending	2026-12-21 09:54:49.350134+07	\N	\N	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
8	167	nguyen.minh.khoi@mentor.example.test	MENTOR	pending	2026-12-20 09:54:49.350134+07	\N	\N	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
9	27	117324101@st.tvu.edu.vn	SINH_VIEN	resolved	2026-12-18 09:54:49.350134+07	2026-12-19 09:54:49.350134+07	1	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
10	5	conghung@tvu.edu.vn	GIANG_VIEN	resolved	2026-12-16 09:54:49.350134+07	2026-12-17 09:54:49.350134+07	1	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
11	168	tran.ngoc.anh@mentor.example.test	MENTOR	resolved	2026-12-14 09:54:49.350134+07	2026-12-15 09:54:49.350134+07	1	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
12	28	110424101@st.tvu.edu.vn	SINH_VIEN	rejected	2026-12-12 09:54:49.350134+07	2026-12-13 09:54:49.350134+07	1	Dữ liệu mẫu phục vụ kiểm thử chức năng quên mật khẩu.
3	2	110123033@st.tvu.edu.vn	SINH_VIEN	resolved	2026-12-24 21:54:49.350134+07	2026-12-25 09:59:48.620455+07	1	\N
\.


--
-- TOC entry 5277 (class 0 OID 16517)
-- Dependencies: 234
-- Data for Name: phan_cong_giang_vien; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.phan_cong_giang_vien (id, dang_ky_thuc_tap_id, giang_vien_id, ngay_phan_cong, ghi_chu) FROM stdin;
6	11	3	2026-10-30 14:07:22.011602	Phân công demo
7	12	4	2026-10-11 00:00:00	Phân công demo
8	13	4	2026-10-11 00:00:00	Phân công demo
9	14	4	2026-10-11 00:00:00	Phân công demo
10	15	4	2026-10-11 00:00:00	Phân công demo
11	16	4	2026-10-11 00:00:00	Phân công demo
12	17	5	2026-10-11 00:00:00	Phân công demo
13	18	5	2026-10-05 00:00:00	Phân công demo
14	19	5	2026-10-05 00:00:00	Phân công demo
15	20	5	2026-10-05 00:00:00	Phân công demo
16	21	5	2026-10-05 00:00:00	Phân công demo
1	1	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
30	2	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
31	3	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
32	4	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
33	5	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
34	6	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
2	7	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
3	8	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
4	9	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
5	10	16	2026-10-31 12:54:46.991328	Phân công demo Điểm Hạnh
29	23	16	2026-10-31 22:54:27.714669	\N
35	24	23	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
36	25	24	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
37	26	25	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
38	27	26	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
39	28	27	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
40	29	28	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
41	30	29	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
42	31	30	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
43	32	31	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
44	33	32	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
45	34	33	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
46	35	34	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
47	36	35	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
48	37	36	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
49	38	37	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
50	39	23	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
51	40	24	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
52	41	25	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
53	42	26	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
54	43	27	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
55	44	23	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
56	45	24	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
57	46	25	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
58	47	26	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
59	48	27	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
60	49	28	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
61	50	29	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
62	51	30	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
63	52	31	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
64	53	32	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
65	54	33	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
66	55	34	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
67	56	35	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
68	57	36	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
69	58	37	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
70	59	29	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
71	60	30	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
72	61	31	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
73	62	32	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
74	63	33	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
75	64	34	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
76	65	35	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
77	66	36	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
78	67	37	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
79	68	23	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
80	69	24	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
81	70	25	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
82	71	26	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
83	72	27	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
84	73	28	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
85	74	29	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
86	75	30	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
87	76	31	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
88	77	32	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
89	78	33	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
90	79	34	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
91	80	35	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
92	81	36	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
93	82	37	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
94	83	23	2026-12-15 19:45:56.614016	Phân công mô phỏng phục vụ kiểm thử đồ án
\.


--
-- TOC entry 5265 (class 0 OID 16402)
-- Dependencies: 222
-- Data for Name: sinh_vien; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sinh_vien (id, nguoi_dung_id, ma_sinh_vien, ho_ten, ngay_sinh, gioi_tinh, so_dien_thoai, lop, nganh, khoa_hoc, ngay_tao, ngay_cap_nhat) FROM stdin;
1	2	110123033	Võ Thị Kiều Nhi	2005-08-16	NU	0817166927	DA23TTA	CNTT	23	2026-09-28 07:58:00.520143	2026-09-28 09:18:52.890162
22	45	110123037	Trần Hoàng Oanh	2005-12-23	NU	\N	DA23TTA	Công nghệ thông tin	2023	2026-10-22 13:44:32.792076	2026-10-22 13:44:32.792076
122	151	110925002	Thạch Gia Sơn	2004-10-10	NAM	0850571044	DA25QVB	Quản trị văn phòng	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
2	25	114524101	Phạm Nhật Lợi	2006-01-01	\N	\N	DA24TCNHA	Tài chính – Ngân hàng	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
3	26	115224101	Ngô Nhật Vũ	2005-08-12	\N	\N	DA24DT	Công nghệ kỹ thuật điều khiển và tự động hóa	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
4	27	117324101	Kim Nhật Cường	2004-03-23	\N	\N	DA24PHCNA	Kỹ thuật phục hồi chức năng	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
5	28	110424101	Võ Nhật Duy	2003-10-07	\N	\N	DA24NNAA	Ngôn ngữ Anh	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
6	29	116624101	Dương Nhật Thắng	2006-05-18	\N	\N	DA24QDL	Quản trị dịch vụ du lịch và lữ hành	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
7	30	118724101	Sơn Nhật Bằng	2005-12-02	\N	\N	DA24NNTQ	Ngôn ngữ Trung Quốc	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
8	31	110324101	Huỳnh Nhật Long	2004-07-13	\N	\N	DA24TS	Nuôi trồng thủy sản	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
9	32	112224101	Lý Nhật Trung	2003-02-24	\N	\N	DA24QKDA	Quản trị kinh doanh	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
10	33	110924101	Châu Nhật Bảo	2006-09-08	\N	\N	DA24QV	Quản trị văn phòng	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
11	34	118324101	Phan Nhật Hiếu	2005-04-19	\N	\N	DA24YHDP	Y học dự phòng	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
12	35	117624101	Trương Mai Phương	2005-08-16	NU	0817166927	DA24TMDT	Thương mại điện tử	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
13	36	114124101	Nguyễn Trọng Kiệt	2003-06-14	\N	\N	DA24LA	Luật	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
14	37	119625101	Đặng Trọng Tài	2007-01-25	\N	\N	DA25CDT	Công nghệ kỹ thuật cơ điện tử	2025	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
15	38	114624101	Đỗ Trọng Khang	2005-08-09	\N	\N	DA24K	Kinh tế	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
16	39	115524101	Trần Trọng Quân	2004-03-20	\N	\N	DA24NCT	Biểu diễn nhạc cụ truyền thống	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
17	40	112624101	Bùi Trọng Nghĩa	2003-10-04	\N	\N	DA24HH	Công nghệ kỹ thuật hóa học	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
18	41	118824101	Lâm Trọng Huy	2006-05-15	\N	\N	DA24HD	Hóa dược	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
19	42	116124101	Lê Trọng Khôi	2005-12-26	\N	\N	DA24YTC	Y tế công cộng	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
20	43	117424101	Hồ Trọng An	2004-07-10	\N	\N	DA24QLNN	Quản lý nhà nước	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
21	44	114724101	Thạch Trọng Tùng	2003-02-21	\N	\N	DA24NN	Nông nghiệp	2024	2026-10-21 20:33:45.953406	2026-12-16 18:51:29.57497
23	52	117824001	Phạm Văn Huy	2006-01-01	NAM	0954435761	DA24QLTD	Quản lý thể dục thể thao	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
30	59	119625001	Lý Thị My	2004-02-24	NU	0555616904	DA25CDT	Công nghệ kỹ thuật cơ điện tử	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
37	66	117724001	Trần Đức Vũ	2004-03-20	NAM	0361830751	DA24CNSH	Công nghệ sinh học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
40	69	110324001	Lê Đức Thắng	2005-12-26	NAM	0635203442	DA24TS	Nuôi trồng thủy sản	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
50	79	117624001	Lý Hữu Quân	2003-10-01	NAM	0509757276	DA24TMDT	Thương mại điện tử	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
57	86	112524001	Trần Mỹ Linh	2004-11-24	NU	0110938419	DA24VH	Văn hóa học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
60	89	115424001	Lê Mỹ Trâm	2005-08-03	NU	0384311110	DA24DDA	Điều dưỡng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
70	99	115125001	Lý Quang Bằng	2004-06-05	NAM	0258864944	DA25CXH	Công tác xã hội	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
77	106	112625001	Trần Hoàng Tài	2005-07-01	NAM	0760046087	DA25HH	Công nghệ kỹ thuật hóa học	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
83	112	114725001	Phạm Xuân An	2007-01-13	NAM	0406791469	DA25NN	Nông nghiệp	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
84	113	110325001	Ngô Kim Thảo	2006-08-24	NU	0566259934	DA25TS	Nuôi trồng thủy sản	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
85	114	111324002	Kim Xuân Hưng	2004-03-08	NAM	0520695695	DA24TYB	Thú y	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
86	115	119225001	Võ Xuân Thiện	2004-10-19	NAM	0680164160	DA25LQLC	Logistics và Quản lý chuỗi cung ứng	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
87	116	114124002	Dương Kim Quỳnh	2006-05-03	NU	0839632625	DA24LB	Luật	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
88	117	112224002	Sơn Xuân Hải	2005-12-14	NAM	0794068386	DA24QKDB	Quản trị kinh doanh	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
89	118	111924002	Huỳnh Xuân Phúc	2004-07-25	NAM	0953536851	DA24KTB	Kế toán	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
90	119	114625001	Lý Kim Nhi	2004-02-09	NU	0213005316	DA25K	Kinh tế	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
91	120	114524002	Châu Xuân Thành	2006-09-20	NAM	0167441077	DA24TCNHB	Tài chính – Ngân hàng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
92	121	110925001	Phan Xuân Nam	2006-04-04	NAM	0326909542	DA25QVA	Quản trị văn phòng	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
93	122	117425001	Trương Diệu Hoa	2005-11-15	NU	0281345303	DA25QLNNA	Quản lý nhà nước	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
94	123	117625001	Nguyễn Thành Lợi	2004-06-26	NAM	0440813768	DA25TMDT	Thương mại điện tử	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
95	124	117125001	Đặng Thành Vũ	2007-01-10	NAM	0600282233	DA25ANH	Âm nhạc học	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
24	53	115124001	Ngô Thị Uyên	2005-08-12	NU	0213904226	DA24CXH	Công tác xã hội	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
25	54	111724001	Kim Văn An	2004-03-23	NAM	0168339987	DA24XD	Công nghệ kỹ thuật công trình xây dựng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
26	55	116824001	Võ Văn Tùng	2003-10-07	NAM	0327808452	DA24XDGT	Kỹ thuật xây dựng công trình giao thông	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
27	56	115224001	Dương Thị Ánh	2006-05-18	NU	0487276917	DA24DT	Công nghệ kỹ thuật điều khiển và tự động hóa	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
28	57	112124001	Sơn Văn Thiện	2005-12-02	NAM	0441712678	DA24KDA	Công nghệ kỹ thuật điện, điện tử	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
29	58	111824001	Huỳnh Văn Đạt	2004-07-13	NAM	0601181143	DA24CK	Công nghệ kỹ thuật cơ khí	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
31	60	118024001	Châu Văn Phúc	2006-09-08	NAM	0715085369	DA24CNOTA	Công nghệ kỹ thuật ô tô	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
32	61	112624001	Phan Văn Trí	2005-04-19	NAM	0874553834	DA24HH	Công nghệ kỹ thuật hóa học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
33	62	119525001	Trương Ngọc Như	2005-11-03	NU	0828989595	DA25TTNT	Trí tuệ nhân tạo	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
34	63	110123001	Nguyễn Đức Nam	2002-06-14	NAM	0988458060	DA23TTA	Công nghệ thông tin	2023	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
35	64	116524001	Đặng Đức Sơn	2006-01-25	NAM	0247926525	DA24CTH	Chính trị học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
36	65	116224001	Đỗ Ngọc Mai	2005-08-09	NU	0202362286	DA24CNTP	Công nghệ thực phẩm	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
38	67	111524001	Bùi Đức Cường	2003-10-04	NAM	0316266512	DA24BVTV	Bảo vệ thực vật	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
39	68	114724001	Lâm Ngọc Trang	2006-05-15	NU	0475734977	DA24NN	Nông nghiệp	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
41	70	111324001	Hồ Đức Bằng	2004-07-10	NAM	0589639203	DA24TYA	Thú y	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
42	71	119224001	Thạch Ngọc Lan	2003-02-21	NU	0749107668	DA24LQLC	Logistics và Quản lý chuỗi cung ứng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
43	72	114124001	Phạm Hữu Trung	2006-09-05	NAM	0703543429	DA24LA	Luật	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
44	73	112224001	Ngô Hữu Bảo	2005-04-16	NAM	0863011894	DA24QKDA	Quản trị kinh doanh	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
45	74	111924001	Kim Thu Vân	2004-11-27	NU	0122480359	DA24KTA	Kế toán	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
46	75	114624001	Võ Hữu Phong	2003-06-11	NAM	0976916120	DA24K	Kinh tế	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
47	76	114524001	Dương Hữu Kiệt	2006-01-22	NAM	0236384585	DA24TCNHA	Tài chính – Ngân hàng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
48	77	110924001	Sơn Thu Dung	2005-08-06	NU	0395853050	DA24QV	Quản trị văn phòng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
49	78	117424001	Huỳnh Hữu Khang	2004-03-17	NAM	0350288811	DA24QLNN	Quản lý nhà nước	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
51	80	117124001	Châu Thu Tuyết	2006-05-12	NU	0464193037	DA24ANH	Âm nhạc học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
52	81	115524001	Phan Hữu Huy	2005-12-23	NAM	0623661502	DA24NCT	Biểu diễn nhạc cụ truyền thống	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
53	82	110424001	Trương Minh Khôi	2004-07-07	NAM	0783129967	DA24NNAA	Ngôn ngữ Anh	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
54	83	114824001	Nguyễn Mỹ Thủy	2003-02-18	NU	0737565728	DA24NNK	Ngôn ngữ Khmer	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
55	84	118724001	Đặng Minh Tùng	2006-09-02	NAM	0897034193	DA24NNTQ	Ngôn ngữ Trung Quốc	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
56	85	116624001	Đỗ Minh Hưng	2005-04-13	NAM	0156502658	DA24QDL	Quản trị dịch vụ du lịch và lữ hành	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
58	87	116024001	Bùi Minh Đạt	2003-06-08	NAM	0270406884	DA24YKA	Y khoa	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
59	88	116424001	Lâm Minh Hải	2006-01-19	NAM	0224842645	DA24RHMA	Răng – Hàm – Mặt	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
61	90	118324001	Hồ Minh Trí	2004-03-14	NAM	0543779575	DA24YHDP	Y học dự phòng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
62	91	118424001	Thạch Minh Thành	2003-10-25	NAM	0498215336	DA24KTHY	Kỹ thuật hình ảnh y học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
63	92	117324001	Phạm Bích Chi	2006-05-09	NU	0657683801	DA24PHCNA	Kỹ thuật phục hồi chức năng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
64	93	115324001	Ngô Quang Sơn	2005-12-20	NAM	0612119562	DA24XYHA	Kỹ thuật xét nghiệm y học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
65	94	116124001	Kim Quang Lợi	2004-07-04	NAM	0771588027	DA24YTC	Y tế công cộng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
66	95	115624001	Võ Bích Loan	2003-02-15	NU	0931056492	DA24DA	Dược học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
67	96	118824001	Dương Quang Cường	2006-09-26	NAM	0885492253	DA24HD	Hóa dược	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
68	97	119124001	Sơn Quang Duy	2005-04-10	NAM	0144960718	DA24QLTN	Quản lý tài nguyên và môi trường	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
69	98	117825001	Huỳnh Bích Diệp	2005-11-21	NU	0304429183	DA25QLTDA	Quản lý thể dục thể thao	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
71	100	111725001	Châu Quang Long	2007-01-16	NAM	0418333409	DA25XD	Công nghệ kỹ thuật công trình xây dựng	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
72	101	116825001	Phan Bích Tâm	2006-08-27	NU	0372769170	DA25XDGT	Kỹ thuật xây dựng công trình giao thông	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
73	102	115225001	Trương Hoàng Bảo	2005-03-11	NAM	0532237635	DA25DT	Công nghệ kỹ thuật điều khiển và tự động hóa	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
74	103	112124002	Nguyễn Hoàng Hiếu	2003-10-22	NAM	0691706100	DA24KDB	Công nghệ kỹ thuật điện, điện tử	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
75	104	111825001	Đặng Thanh Phương	2007-05-06	NU	0646141861	DA25CK	Công nghệ kỹ thuật cơ khí	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
76	105	118024002	Đỗ Hoàng Kiệt	2005-12-17	NAM	0805610326	DA24CNOTB	Công nghệ kỹ thuật ô tô	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
78	107	110123002	Bùi Thanh Hương	2002-02-12	NU	0919514552	DA23TTB	Công nghệ thông tin	2023	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
79	108	116525001	Lâm Hoàng Quân	2007-09-23	NAM	0178983017	DA25CTH	Chính trị học	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
80	109	116225001	Lê Hoàng Nghĩa	2006-04-07	NAM	0133418778	DA25CNTP	Công nghệ thực phẩm	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
81	110	117725001	Hồ Thanh Ngân	2005-11-18	NU	0292887243	DA25CNSH	Công nghệ sinh học	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
82	111	111525001	Thạch Hoàng Khôi	2004-06-02	NAM	0452355708	DA25BVTV	Bảo vệ thực vật	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
96	125	115525001	Đỗ Diệu Huyền	2006-08-21	NU	0554717994	DA25NCT	Biểu diễn nhạc cụ truyền thống	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
97	126	110424002	Trần Thành Duy	2004-03-05	NAM	0714186459	DA24NNAB	Ngôn ngữ Anh	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
98	127	114825001	Bùi Thành Thắng	2004-10-16	NAM	0668622220	DA25NNKA	Ngôn ngữ Khmer	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
99	128	118725001	Lâm Diệu Hạnh	2007-05-27	NU	0828090685	DA25NNTQ	Ngôn ngữ Trung Quốc	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
100	129	116625001	Lê Thành Long	2006-12-11	NAM	0987559150	DA25QDLA	Quản trị dịch vụ du lịch và lữ hành	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
101	130	112525001	Hồ Thành Trung	2005-07-22	NAM	0941994911	DA25VH	Văn hóa học	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
102	131	116024002	Thạch Diệu Vy	2003-02-06	NU	0201463376	DA24YKB	Y khoa	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
103	132	116424002	Phạm Quốc Hiếu	2006-09-17	NAM	0360931841	DA24RHMB	Răng – Hàm – Mặt	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
104	133	115424002	Ngô Quốc Phong	2005-04-01	NAM	0315367602	DA24DDB	Điều dưỡng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
105	134	118325001	Kim Hoài Yến	2005-11-12	NU	0474836067	DA25YHDP	Y học dự phòng	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
106	135	118425001	Võ Quốc Tài	2004-06-23	NAM	0429271828	DA25KTHY	Kỹ thuật hình ảnh y học	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
107	136	117324002	Dương Quốc Khang	2006-01-07	NAM	0588740293	DA24PHCNB	Kỹ thuật phục hồi chức năng	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
108	137	115324002	Sơn Hoài Hà	2005-08-18	NU	0748208758	DA24XYHB	Kỹ thuật xét nghiệm y học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
109	138	116125001	Huỳnh Quốc Nghĩa	2005-03-02	NAM	0702644519	DA25YTC	Y tế công cộng	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
110	139	115624002	Lý Quốc Huy	2003-10-13	NAM	0862112984	DA24DB	Dược học	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
111	140	118825001	Châu Hoài Uyên	2007-05-24	NU	0121581449	DA25HD	Hóa dược	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
112	141	119125001	Phan Quốc An	2006-12-08	NAM	0976017210	DA25QLTN	Quản lý tài nguyên và môi trường	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
113	142	117825002	Trương Gia Tùng	2005-07-19	NAM	0235485675	DA25QLTDB	Quản lý thể dục thể thao	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
114	143	112124003	Nguyễn Quỳnh Ánh	2003-02-03	NU	0189921436	DA24KDC	Công nghệ kỹ thuật điện, điện tử	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
115	144	118025001	Đặng Gia Thiện	2007-09-14	NAM	0349389901	DA25CNOTA	Công nghệ kỹ thuật ô tô	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
116	145	110123003	Đỗ Gia Đạt	2004-04-25	NAM	0508858366	DA23TTC	Công nghệ thông tin	2023	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
117	146	111324003	Trần Quỳnh My	2004-11-09	NU	0463294127	DA24TYC	Thú y	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
118	147	114124003	Bùi Gia Phúc	2003-06-20	NAM	0622762592	DA24LC	Luật	2024	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
119	148	112225001	Lâm Gia Trí	2007-01-04	NAM	0577198353	DA25QKDA	Quản trị kinh doanh	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
120	149	111925001	Lê Quỳnh Như	2006-08-15	NU	0736666818	DA25KTA	Kế toán	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
121	150	114525001	Hồ Gia Nam	2005-03-26	NAM	0896135283	DA25TCNHA	Tài chính – Ngân hàng	2025	2026-12-15 19:45:56.614016	2026-12-16 18:51:29.57497
\.


--
-- TOC entry 5296 (class 0 OID 32933)
-- Dependencies: 253
-- Data for Name: tai_lieu_bieu_mau; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tai_lieu_bieu_mau (id, ten_tai_lieu, mo_ta, loai_tai_lieu, doi_tuong, dot_thuc_tap_id, phien_ban, ten_file, duong_dan_file, cong_bo, nguoi_tao_id, ngay_tao, ngay_cap_nhat, ma_seed, ngay_cong_bo, kich_thuoc_bytes) FROM stdin;
1	Đơn xin thực tập	Đơn tham khảo để sinh viên trình bày nguyện vọng, thông tin đơn vị và cam kết thực tập.	DON_XIN_THUC_TAP	SINH_VIEN	\N	1	01-don-xin-thuc-tap.docx	private-documents/template_1797230715954_157390b5-550c-4bcc-94f3-4eadf262f484.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_DON_XIN_THUC_TAP	2026-12-14 13:45:15.94349+07	2901
2	Phiếu đăng ký thực tập	Phiếu tổng hợp thông tin sinh viên, đợt thực tập và đơn vị tiếp nhận.	PHIEU_DANG_KY	SINH_VIEN	\N	1	02-phieu-dang-ky-thuc-tap.docx	private-documents/template_1797230715964_44becbd3-e975-4229-9b84-21279c87de0d.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_PHIEU_DANG_KY	2026-12-14 13:45:15.94349+07	2888
3	Mẫu giấy giới thiệu thực tập	Mẫu tham khảo giới thiệu sinh viên liên hệ đơn vị thực tập.	GIAY_GIOI_THIEU	SINH_VIEN	\N	1	03-mau-giay-gioi-thieu.docx	private-documents/template_1797230715969_02e29c67-1444-4a9d-87a7-917875528593.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_GIAY_GIOI_THIEU	2026-12-14 13:45:15.94349+07	2876
4	Giấy xác nhận tiếp nhận của doanh nghiệp	Mẫu để doanh nghiệp ghi nhận thông tin tiếp nhận sinh viên.	GIAY_TIEP_NHAN	SINH_VIEN	\N	1	04-giay-xac-nhan-tiep-nhan.docx	private-documents/template_1797230715974_ba469051-ef2a-4b7f-9e34-14c461cae1e8.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_GIAY_TIEP_NHAN	2026-12-14 13:45:15.94349+07	2802
5	Mẫu kế hoạch thực tập	Mẫu lập mục tiêu, tiến độ và kết quả dự kiến của kỳ thực tập.	KE_HOACH	SINH_VIEN	\N	1	05-mau-ke-hoach-thuc-tap.docx	private-documents/template_1797230715979_c62b9203-4d85-4a88-8406-5979dee4a091.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_KE_HOACH	2026-12-14 13:45:15.94349+07	2904
6	Mẫu nhật ký thực tập	Mẫu ghi công việc, kiến thức, khó khăn và kế hoạch theo tuần.	NHAT_KY	SINH_VIEN	\N	1	06-mau-nhat-ky-thuc-tap.docx	private-documents/template_1797230715983_5708d7ee-70ee-4a73-9b4b-75a9dd0147e3.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_NHAT_KY	2026-12-14 13:45:15.94349+07	2695
7	Mẫu đề cương thực tập	Mẫu xây dựng bối cảnh, mục tiêu, phạm vi và phương pháp thực hiện.	DE_CUONG	SINH_VIEN	\N	1	07-mau-de-cuong-thuc-tap.docx	private-documents/template_1797230715987_a64a026b-8b78-45a7-b554-4b7d3a2818f3.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_DE_CUONG	2026-12-14 13:45:15.94349+07	2920
8	Mẫu báo cáo thực tập	Khung nội dung tham khảo để chuẩn bị báo cáo thực tập.	BAO_CAO_CUOI_KY	SINH_VIEN	\N	1	08-mau-bao-cao-thuc-tap.docx	private-documents/template_1797230715992_00f9ed3c-9add-469b-b1a5-46d34a971bf9.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_BAO_CAO_CUOI_KY	2026-12-14 13:45:15.94349+07	3038
9	Phiếu nhận xét cán bộ hướng dẫn doanh nghiệp	Mẫu nhận xét về chuyên môn, tiến độ, trách nhiệm và kỹ năng.	NHAN_XET_DOANH_NGHIEP	SINH_VIEN	\N	1	09-phieu-nhan-xet-doanh-nghiep.docx	private-documents/template_1797230715997_6fa31157-50b4-4d31-9915-564a0a8f93a0.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_NHAN_XET_DOANH_NGHIEP	2026-12-14 13:45:15.94349+07	2860
10	Phiếu đánh giá của giảng viên hướng dẫn	Mẫu tham khảo ghi nhận tiêu chí và nhận xét của giảng viên.	PHIEU_DANH_GIA	SINH_VIEN	\N	1	10-phieu-danh-gia-giang-vien.docx	private-documents/template_1797230716002_10c70eea-6f24-44ea-870e-9b94cccde4b6.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_PHIEU_DANH_GIA	2026-12-14 13:45:15.94349+07	2854
11	Giấy xác nhận hoàn thành thực tập	Mẫu để đơn vị ghi nhận quá trình tham gia thực tập của sinh viên.	XAC_NHAN_HOAN_THANH	SINH_VIEN	\N	1	11-giay-xac-nhan-hoan-thanh.docx	private-documents/template_1797230716007_bab86607-22cd-4ee5-8b91-ceb71b96af38.docx	t	\N	2026-12-14 13:45:15.94349	2026-12-14 13:45:15.94349	DEMO_FORM_XAC_NHAN_HOAN_THANH	2026-12-14 13:45:15.94349+07	2752
\.


--
-- TOC entry 5294 (class 0 OID 24624)
-- Dependencies: 251
-- Data for Name: thong_bao_admin_da_doc; Type: TABLE DATA; Schema: public; Owner: postgres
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
-- TOC entry 5302 (class 0 OID 33046)
-- Dependencies: 259
-- Data for Name: thong_bao_nguoi_dung; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.thong_bao_nguoi_dung (id, nguoi_dung_id, loai, khoa_su_kien, tieu_de, noi_dung, duong_dan, ngay_tao, ngay_doc) FROM stdin;
1	2	LECTURER_FEEDBACK	progress:22:2026-10-31 12:54:46.991328	Giảng viên nhận xét tiến độ tuần 1	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	/student/progress	2026-10-31 12:54:46.991328+07	\N
2	2	LECTURER_ASSIGNED	assignment:29:2026-10-31 22:54:27.714669	Đã phân công giảng viên hướng dẫn	Nguyễn Trần Diễm Hạnh được phân công hướng dẫn bạn.	/student/progress	2026-10-31 22:54:27.714669+07	\N
3	2	LECTURER_ASSIGNED	assignment:1:2026-10-31 12:54:46.991328	Đã phân công giảng viên hướng dẫn	Nguyễn Trần Diễm Hạnh được phân công hướng dẫn bạn.	/student/progress	2026-10-31 12:54:46.991328+07	\N
10	47	MENTOR_STUDENT_ASSIGNED	registration:2:2026-10-31 12:54:46.991328	Sinh viên được phân công hướng dẫn	Nguyễn Minh Anh (114524101) đã được phân công cho bạn.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
11	47	MENTOR_STUDENT_ASSIGNED	registration:4:2026-10-31 12:54:46.991328	Sinh viên được phân công hướng dẫn	Lê Ngọc Mai (117324101) đã được phân công cho bạn.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
12	47	MENTOR_STUDENT_ASSIGNED	registration:6:2026-10-31 12:54:46.991328	Sinh viên được phân công hướng dẫn	Võ Minh Châu (116624101) đã được phân công cho bạn.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
13	47	MENTOR_STUDENT_ASSIGNED	registration:8:2026-10-31 12:54:46.991328	Sinh viên được phân công hướng dẫn	Bùi Thu Hà (110324101) đã được phân công cho bạn.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
14	47	MENTOR_STUDENT_ASSIGNED	registration:12:2026-10-30 14:07:22.011602	Sinh viên được phân công hướng dẫn	Nguyễn Thảo Linh (117624101) đã được phân công cho bạn.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
15	47	MENTOR_STUDENT_ASSIGNED	registration:14:2026-10-30 14:07:22.011602	Sinh viên được phân công hướng dẫn	Lê Hoàng Minh (119625101) đã được phân công cho bạn.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
16	47	MENTOR_STUDENT_ASSIGNED	registration:10:2026-10-31 12:54:46.991328	Sinh viên được phân công hướng dẫn	Hồ Ngọc Lan (110924101) đã được phân công cho bạn.	/mentor/students	2026-10-31 12:54:46.991328+07	\N
17	47	MENTOR_STUDENT_ASSIGNED	registration:16:2026-10-30 14:07:22.011602	Sinh viên được phân công hướng dẫn	Võ Quỳnh Như (115524101) đã được phân công cho bạn.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
18	47	MENTOR_STUDENT_ASSIGNED	registration:18:2026-10-30 14:07:22.011602	Sinh viên được phân công hướng dẫn	Bùi Anh Quân (118824101) đã được phân công cho bạn.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
19	47	MENTOR_STUDENT_ASSIGNED	registration:20:2026-10-30 14:07:22.011602	Sinh viên được phân công hướng dẫn	Hồ Phương Thảo (117424101) đã được phân công cho bạn.	/mentor/students	2026-10-30 14:07:22.011602+07	\N
20	47	MENTOR_PROGRESS	progress:24:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 1	Nguyễn Minh Anh: Tìm hiểu quy trình làm việc	/mentor/students	2026-10-31 12:54:46.991328+07	\N
21	47	MENTOR_PROGRESS	progress:25:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 2	Nguyễn Minh Anh: Thực hiện công việc chuyên môn	/mentor/students	2026-10-31 12:54:46.991328+07	\N
22	47	MENTOR_PROGRESS	progress:28:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 1	Lê Ngọc Mai: Tìm hiểu quy trình làm việc	/mentor/students	2026-10-31 12:54:46.991328+07	\N
23	47	MENTOR_PROGRESS	progress:29:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 2	Lê Ngọc Mai: Thực hiện công việc chuyên môn	/mentor/students	2026-10-31 12:54:46.991328+07	\N
24	47	MENTOR_PROGRESS	progress:32:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 1	Võ Minh Châu: Tìm hiểu quy trình làm việc	/mentor/students	2026-10-31 12:54:46.991328+07	\N
25	47	MENTOR_PROGRESS	progress:33:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 2	Võ Minh Châu: Thực hiện công việc chuyên môn	/mentor/students	2026-10-31 12:54:46.991328+07	\N
26	47	MENTOR_PROGRESS	progress:36:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 1	Bùi Thu Hà: Tìm hiểu quy trình làm việc	/mentor/students	2026-10-31 12:54:46.991328+07	\N
27	47	MENTOR_PROGRESS	progress:37:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 2	Bùi Thu Hà: Thực hiện công việc chuyên môn	/mentor/students	2026-10-31 12:54:46.991328+07	\N
28	47	MENTOR_PROGRESS	progress:1:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Nguyễn Thảo Linh: Tìm hiểu môi trường và quy trình	/mentor/students	2026-10-30 14:07:22.011602+07	\N
29	47	MENTOR_PROGRESS	progress:2:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Nguyễn Thảo Linh: Thực hiện nhiệm vụ chuyên môn	/mentor/students	2026-10-30 14:07:22.011602+07	\N
30	47	MENTOR_PROGRESS	progress:5:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Lê Hoàng Minh: Tìm hiểu môi trường và quy trình	/mentor/students	2026-10-30 14:07:22.011602+07	\N
31	47	MENTOR_PROGRESS	progress:6:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Lê Hoàng Minh: Thực hiện nhiệm vụ chuyên môn	/mentor/students	2026-10-30 14:07:22.011602+07	\N
32	47	MENTOR_PROGRESS	progress:40:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 1	Hồ Ngọc Lan: Tìm hiểu quy trình làm việc	/mentor/students	2026-10-31 12:54:46.991328+07	\N
33	47	MENTOR_PROGRESS	progress:41:2026-10-31 12:54:46.991328	Sinh viên cập nhật tiến độ tuần 2	Hồ Ngọc Lan: Thực hiện công việc chuyên môn	/mentor/students	2026-10-31 12:54:46.991328+07	\N
34	47	MENTOR_PROGRESS	progress:9:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Võ Quỳnh Như: Tìm hiểu môi trường và quy trình	/mentor/students	2026-10-30 14:07:22.011602+07	\N
35	47	MENTOR_PROGRESS	progress:10:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Võ Quỳnh Như: Thực hiện nhiệm vụ chuyên môn	/mentor/students	2026-10-30 14:07:22.011602+07	\N
36	47	MENTOR_PROGRESS	progress:13:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Bùi Anh Quân: Tìm hiểu môi trường và quy trình	/mentor/students	2026-10-30 14:07:22.011602+07	\N
37	47	MENTOR_PROGRESS	progress:14:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Bùi Anh Quân: Thực hiện nhiệm vụ chuyên môn	/mentor/students	2026-10-30 14:07:22.011602+07	\N
38	47	MENTOR_PROGRESS	progress:17:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Hồ Phương Thảo: Tìm hiểu môi trường và quy trình	/mentor/students	2026-10-30 14:07:22.011602+07	\N
39	47	MENTOR_PROGRESS	progress:18:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Hồ Phương Thảo: Thực hiện nhiệm vụ chuyên môn	/mentor/students	2026-10-30 14:07:22.011602+07	\N
398	52	SYSTEM	dataset-v1-student-welcome-117824001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
399	53	SYSTEM	dataset-v1-student-welcome-115124001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
400	54	SYSTEM	dataset-v1-student-welcome-111724001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
401	55	SYSTEM	dataset-v1-student-welcome-116824001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
141	1	LECTURER_CAPACITY	16:2	Giảng viên đủ 10/10	Giảng viên Nguyễn Trần Diễm Hạnh đã đạt giới hạn 10/10 sinh viên (học kỳ 1 - 2026-2027).	/admin/assignments	2026-12-14 14:05:39.704849+07	2026-12-14 14:05:39.704849+07
413	67	SYSTEM	dataset-v1-student-welcome-111524001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
414	68	SYSTEM	dataset-v1-student-welcome-114724001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
415	69	SYSTEM	dataset-v1-student-welcome-110324001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
416	70	SYSTEM	dataset-v1-student-welcome-111324001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
417	71	SYSTEM	dataset-v1-student-welcome-119224001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
3177	63	LECTURER_FEEDBACK	progress:89:2026-12-15 19:45:56.614016	Giảng viên nhận xét tiến độ tuần 4	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	/student/progress	2026-12-15 19:45:56.614016+07	\N
183	35	LECTURER_FEEDBACK	progress:1:2026-12-03 13:14:14.729993	Giảng viên nhận xét tiến độ tuần 1	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	/student/progress	2026-12-03 13:14:14.729993+07	2026-12-14 14:11:37.280326+07
184	35	LECTURER_ASSIGNED	assignment:7:2026-10-11 00:00:00	Đã phân công giảng viên hướng dẫn	Nguyễn Nhứt Lam được phân công hướng dẫn bạn.	/student/progress	2026-10-11 00:00:00+07	2026-12-14 14:11:42.558513+07
197	6	REPORT_SUBMITTED	report:1:2026-10-30 14:07:22.011602	Sinh viên đã nộp báo cáo	Lê Hoàng Minh vừa nộp Báo cáo thực tập demo 13.	/lecturer/reports	2026-10-30 14:07:22.011602+07	\N
198	6	REPORT_SUBMITTED	report:3:2026-10-30 14:07:22.011602	Sinh viên đã nộp báo cáo	Võ Quỳnh Như vừa nộp Báo cáo thực tập demo 15.	/lecturer/reports	2026-10-30 14:07:22.011602+07	\N
199	6	REPORT_SUBMITTED	report:17:2026-12-03 13:15:32.032748	Sinh viên đã nộp báo cáo	Nguyễn Thảo Linh vừa nộp baocaothuctap.	/lecturer/reports	2026-12-03 13:15:32.032748+07	\N
200	6	PROGRESS_SUBMITTED	progress:1:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Nguyễn Thảo Linh: Tìm hiểu môi trường và quy trình	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
201	6	PROGRESS_SUBMITTED	progress:2:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Nguyễn Thảo Linh: Thực hiện nhiệm vụ chuyên môn	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
202	6	PROGRESS_SUBMITTED	progress:3:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Trần Đức Long: Tìm hiểu môi trường và quy trình	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
203	6	PROGRESS_SUBMITTED	progress:4:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Trần Đức Long: Thực hiện nhiệm vụ chuyên môn	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
204	6	PROGRESS_SUBMITTED	progress:5:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Lê Hoàng Minh: Tìm hiểu môi trường và quy trình	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
205	6	PROGRESS_SUBMITTED	progress:6:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Lê Hoàng Minh: Thực hiện nhiệm vụ chuyên môn	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
206	6	PROGRESS_SUBMITTED	progress:7:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Phạm Bảo Ngọc: Tìm hiểu môi trường và quy trình	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
207	6	PROGRESS_SUBMITTED	progress:8:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Phạm Bảo Ngọc: Thực hiện nhiệm vụ chuyên môn	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
208	6	PROGRESS_SUBMITTED	progress:9:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 1	Võ Quỳnh Như: Tìm hiểu môi trường và quy trình	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
209	6	PROGRESS_SUBMITTED	progress:10:2026-10-30 14:07:22.011602	Sinh viên cập nhật tiến độ tuần 2	Võ Quỳnh Như: Thực hiện nhiệm vụ chuyên môn	/lecturer/students	2026-10-30 14:07:22.011602+07	\N
3178	63	MENTOR_FEEDBACK	mentor-progress:89:2026-12-15 19:45:56.614016	Cán bộ doanh nghiệp nhận xét tiến độ tuần 4	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	/student/progress	2026-07-09 16:00:00+07	\N
3179	63	EVALUATION_PUBLISHED	evaluation:18:2026-12-15 19:45:56.614016	Kết quả thực tập đã được công bố	Kết quả đánh giá của bạn đã sẵn sàng để xem.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
3180	63	LECTURER_ASSIGNED	assignment:46:2026-12-15 19:45:56.614016	Đã phân công giảng viên hướng dẫn	Nguyễn Tuấn Đạt được phân công hướng dẫn bạn.	/student/progress	2026-12-15 19:45:56.614016+07	\N
348	35	LECTURER_FEEDBACK	progress:2:2026-12-14 14:13:17.479733	Giảng viên nhận xét tiến độ tuần 2	thực hiện tiếp tiện độ	/student/progress	2026-12-14 14:13:17.479733+07	\N
349	35	REPORT_REVIEW	report:17:DA_DUYET:2026-12-15 14:37:28.738628	Báo cáo đã được duyệt	baocaothuctap	/student/reports	2026-12-15 14:37:28.738628+07	\N
418	72	SYSTEM	dataset-v1-student-welcome-114124001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
419	73	SYSTEM	dataset-v1-student-welcome-112224001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
420	74	SYSTEM	dataset-v1-student-welcome-111924001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
421	75	SYSTEM	dataset-v1-student-welcome-114624001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
422	76	SYSTEM	dataset-v1-student-welcome-114524001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
423	77	SYSTEM	dataset-v1-student-welcome-110924001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
424	78	SYSTEM	dataset-v1-student-welcome-117424001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
425	79	SYSTEM	dataset-v1-student-welcome-117624001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
426	80	SYSTEM	dataset-v1-student-welcome-117124001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
427	81	SYSTEM	dataset-v1-student-welcome-115524001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
428	82	SYSTEM	dataset-v1-student-welcome-110424001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
429	83	SYSTEM	dataset-v1-student-welcome-114824001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
430	84	SYSTEM	dataset-v1-student-welcome-118724001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
431	85	SYSTEM	dataset-v1-student-welcome-116624001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
432	86	SYSTEM	dataset-v1-student-welcome-112524001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
433	87	SYSTEM	dataset-v1-student-welcome-116024001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
434	88	SYSTEM	dataset-v1-student-welcome-116424001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
435	89	SYSTEM	dataset-v1-student-welcome-115424001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
436	90	SYSTEM	dataset-v1-student-welcome-118324001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
437	91	SYSTEM	dataset-v1-student-welcome-118424001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
438	92	SYSTEM	dataset-v1-student-welcome-117324001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
439	93	SYSTEM	dataset-v1-student-welcome-115324001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
440	94	SYSTEM	dataset-v1-student-welcome-116124001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
441	95	SYSTEM	dataset-v1-student-welcome-115624001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
442	96	SYSTEM	dataset-v1-student-welcome-118824001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
443	97	SYSTEM	dataset-v1-student-welcome-119124001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
444	98	SYSTEM	dataset-v1-student-welcome-117825001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
445	99	SYSTEM	dataset-v1-student-welcome-115125001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
446	100	SYSTEM	dataset-v1-student-welcome-111725001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
447	101	SYSTEM	dataset-v1-student-welcome-116825001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
448	102	SYSTEM	dataset-v1-student-welcome-115225001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
449	103	SYSTEM	dataset-v1-student-welcome-112124002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
450	104	SYSTEM	dataset-v1-student-welcome-111825001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
451	105	SYSTEM	dataset-v1-student-welcome-118024002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
452	106	SYSTEM	dataset-v1-student-welcome-112625001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
453	107	SYSTEM	dataset-v1-student-welcome-110123002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
454	108	SYSTEM	dataset-v1-student-welcome-116525001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
455	109	SYSTEM	dataset-v1-student-welcome-116225001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
456	110	SYSTEM	dataset-v1-student-welcome-117725001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
457	111	SYSTEM	dataset-v1-student-welcome-111525001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
458	112	SYSTEM	dataset-v1-student-welcome-114725001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
459	113	SYSTEM	dataset-v1-student-welcome-110325001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
460	114	SYSTEM	dataset-v1-student-welcome-111324002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
461	115	SYSTEM	dataset-v1-student-welcome-119225001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
462	116	SYSTEM	dataset-v1-student-welcome-114124002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
463	117	SYSTEM	dataset-v1-student-welcome-112224002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
464	118	SYSTEM	dataset-v1-student-welcome-111924002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
465	119	SYSTEM	dataset-v1-student-welcome-114625001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
466	120	SYSTEM	dataset-v1-student-welcome-114524002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
467	121	SYSTEM	dataset-v1-student-welcome-110925001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
468	122	SYSTEM	dataset-v1-student-welcome-117425001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
469	123	SYSTEM	dataset-v1-student-welcome-117625001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
470	124	SYSTEM	dataset-v1-student-welcome-117125001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
471	125	SYSTEM	dataset-v1-student-welcome-115525001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
472	126	SYSTEM	dataset-v1-student-welcome-110424002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
473	127	SYSTEM	dataset-v1-student-welcome-114825001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
474	128	SYSTEM	dataset-v1-student-welcome-118725001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
475	129	SYSTEM	dataset-v1-student-welcome-116625001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
476	130	SYSTEM	dataset-v1-student-welcome-112525001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
477	131	SYSTEM	dataset-v1-student-welcome-116024002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
478	132	SYSTEM	dataset-v1-student-welcome-116424002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
479	133	SYSTEM	dataset-v1-student-welcome-115424002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
480	134	SYSTEM	dataset-v1-student-welcome-118325001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
481	135	SYSTEM	dataset-v1-student-welcome-118425001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
482	136	SYSTEM	dataset-v1-student-welcome-117324002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
483	137	SYSTEM	dataset-v1-student-welcome-115324002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
484	138	SYSTEM	dataset-v1-student-welcome-116125001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
485	139	SYSTEM	dataset-v1-student-welcome-115624002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
486	140	SYSTEM	dataset-v1-student-welcome-118825001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
487	141	SYSTEM	dataset-v1-student-welcome-119125001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
488	142	SYSTEM	dataset-v1-student-welcome-117825002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
489	143	SYSTEM	dataset-v1-student-welcome-112124003	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
490	144	SYSTEM	dataset-v1-student-welcome-118025001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
491	145	SYSTEM	dataset-v1-student-welcome-110123003	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
492	146	SYSTEM	dataset-v1-student-welcome-111324003	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
493	147	SYSTEM	dataset-v1-student-welcome-114124003	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
494	148	SYSTEM	dataset-v1-student-welcome-112225001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
495	149	SYSTEM	dataset-v1-student-welcome-111925001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
496	150	SYSTEM	dataset-v1-student-welcome-114525001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
497	151	SYSTEM	dataset-v1-student-welcome-110925002	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
498	52	SYSTEM	dataset-v1-registration-24	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
499	53	SYSTEM	dataset-v1-registration-25	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
500	54	SYSTEM	dataset-v1-registration-26	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
501	55	SYSTEM	dataset-v1-registration-27	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
502	56	SYSTEM	dataset-v1-registration-28	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
503	57	SYSTEM	dataset-v1-registration-29	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
504	58	SYSTEM	dataset-v1-registration-30	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
505	59	SYSTEM	dataset-v1-registration-31	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
506	60	SYSTEM	dataset-v1-registration-32	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
507	61	SYSTEM	dataset-v1-registration-33	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
508	62	SYSTEM	dataset-v1-registration-34	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
509	63	SYSTEM	dataset-v1-registration-35	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
510	64	SYSTEM	dataset-v1-registration-36	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
511	65	SYSTEM	dataset-v1-registration-37	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
512	66	SYSTEM	dataset-v1-registration-38	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
513	67	SYSTEM	dataset-v1-registration-39	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
514	68	SYSTEM	dataset-v1-registration-40	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
515	69	SYSTEM	dataset-v1-registration-41	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
516	70	SYSTEM	dataset-v1-registration-42	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
517	71	SYSTEM	dataset-v1-registration-43	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 01 đang ở trạng thái hoàn thành.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
518	72	SYSTEM	dataset-v1-registration-44	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
519	73	SYSTEM	dataset-v1-registration-45	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
520	74	SYSTEM	dataset-v1-registration-46	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
521	75	SYSTEM	dataset-v1-registration-47	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
522	76	SYSTEM	dataset-v1-registration-48	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
523	77	SYSTEM	dataset-v1-registration-49	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
524	78	SYSTEM	dataset-v1-registration-50	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
525	79	SYSTEM	dataset-v1-registration-51	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
526	80	SYSTEM	dataset-v1-registration-52	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
527	81	SYSTEM	dataset-v1-registration-53	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
528	82	SYSTEM	dataset-v1-registration-54	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
529	83	SYSTEM	dataset-v1-registration-55	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
530	84	SYSTEM	dataset-v1-registration-56	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
531	85	SYSTEM	dataset-v1-registration-57	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
532	86	SYSTEM	dataset-v1-registration-58	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
533	87	SYSTEM	dataset-v1-registration-59	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
534	88	SYSTEM	dataset-v1-registration-60	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
535	89	SYSTEM	dataset-v1-registration-61	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
536	90	SYSTEM	dataset-v1-registration-62	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
537	91	SYSTEM	dataset-v1-registration-63	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
538	92	SYSTEM	dataset-v1-registration-64	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
539	93	SYSTEM	dataset-v1-registration-65	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
540	94	SYSTEM	dataset-v1-registration-66	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
541	95	SYSTEM	dataset-v1-registration-67	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
542	96	SYSTEM	dataset-v1-registration-68	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 02 đang ở trạng thái đang thực tập.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
543	97	SYSTEM	dataset-v1-registration-69	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
544	98	SYSTEM	dataset-v1-registration-70	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
545	99	SYSTEM	dataset-v1-registration-71	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
546	100	SYSTEM	dataset-v1-registration-72	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
547	101	SYSTEM	dataset-v1-registration-73	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
548	102	SYSTEM	dataset-v1-registration-74	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
549	103	SYSTEM	dataset-v1-registration-75	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
550	104	SYSTEM	dataset-v1-registration-76	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
551	105	SYSTEM	dataset-v1-registration-77	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
552	106	SYSTEM	dataset-v1-registration-78	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
553	107	SYSTEM	dataset-v1-registration-79	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
554	108	SYSTEM	dataset-v1-registration-80	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
555	109	SYSTEM	dataset-v1-registration-81	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
556	110	SYSTEM	dataset-v1-registration-82	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
557	111	SYSTEM	dataset-v1-registration-83	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 03 đang ở trạng thái đã duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
558	112	SYSTEM	dataset-v1-registration-84	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
559	113	SYSTEM	dataset-v1-registration-85	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
560	114	SYSTEM	dataset-v1-registration-86	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
561	115	SYSTEM	dataset-v1-registration-87	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
562	116	SYSTEM	dataset-v1-registration-88	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
563	117	SYSTEM	dataset-v1-registration-89	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
564	118	SYSTEM	dataset-v1-registration-90	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
565	119	SYSTEM	dataset-v1-registration-91	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
566	120	SYSTEM	dataset-v1-registration-92	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
567	121	SYSTEM	dataset-v1-registration-93	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái chờ duyệt.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
568	122	SYSTEM	dataset-v1-registration-94	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
569	123	SYSTEM	dataset-v1-registration-95	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
570	124	SYSTEM	dataset-v1-registration-96	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
571	125	SYSTEM	dataset-v1-registration-97	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
572	126	SYSTEM	dataset-v1-registration-98	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
573	127	SYSTEM	dataset-v1-registration-99	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
574	128	SYSTEM	dataset-v1-registration-100	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
575	129	SYSTEM	dataset-v1-registration-101	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
576	130	SYSTEM	dataset-v1-registration-102	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
577	131	SYSTEM	dataset-v1-registration-103	Cập nhật hồ sơ thực tập	Hồ sơ trong đợt thực tập 04 đang ở trạng thái từ chối.	/student/internship-registration	2026-12-15 19:45:56.614016+07	\N
578	167	SYSTEM	dataset-v1-mentor-assignment-24	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117824001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
579	168	SYSTEM	dataset-v1-mentor-assignment-25	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115124001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
580	169	SYSTEM	dataset-v1-mentor-assignment-26	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111724001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
581	170	SYSTEM	dataset-v1-mentor-assignment-27	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116824001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
582	171	SYSTEM	dataset-v1-mentor-assignment-28	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115224001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
583	172	SYSTEM	dataset-v1-mentor-assignment-29	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 112124001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
584	173	SYSTEM	dataset-v1-mentor-assignment-30	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111824001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
585	174	SYSTEM	dataset-v1-mentor-assignment-31	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 119625001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
586	175	SYSTEM	dataset-v1-mentor-assignment-32	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 118024001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
587	176	SYSTEM	dataset-v1-mentor-assignment-33	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 112624001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
588	177	SYSTEM	dataset-v1-mentor-assignment-34	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 119525001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
589	178	SYSTEM	dataset-v1-mentor-assignment-35	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 110123001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
590	179	SYSTEM	dataset-v1-mentor-assignment-36	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116524001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
591	180	SYSTEM	dataset-v1-mentor-assignment-37	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116224001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
592	181	SYSTEM	dataset-v1-mentor-assignment-38	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117724001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
593	182	SYSTEM	dataset-v1-mentor-assignment-39	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111524001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
594	183	SYSTEM	dataset-v1-mentor-assignment-40	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 114724001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
595	184	SYSTEM	dataset-v1-mentor-assignment-41	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 110324001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
596	185	SYSTEM	dataset-v1-mentor-assignment-42	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111324001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
597	186	SYSTEM	dataset-v1-mentor-assignment-43	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 119224001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
598	167	SYSTEM	dataset-v1-mentor-assignment-44	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 114124001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
599	168	SYSTEM	dataset-v1-mentor-assignment-45	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 112224001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
600	169	SYSTEM	dataset-v1-mentor-assignment-46	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111924001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
601	170	SYSTEM	dataset-v1-mentor-assignment-47	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 114624001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
602	171	SYSTEM	dataset-v1-mentor-assignment-48	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 114524001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
603	172	SYSTEM	dataset-v1-mentor-assignment-49	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 110924001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
604	173	SYSTEM	dataset-v1-mentor-assignment-50	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117424001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
605	174	SYSTEM	dataset-v1-mentor-assignment-51	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117624001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
606	175	SYSTEM	dataset-v1-mentor-assignment-52	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117124001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
607	176	SYSTEM	dataset-v1-mentor-assignment-53	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115524001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
608	177	SYSTEM	dataset-v1-mentor-assignment-54	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 110424001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
609	178	SYSTEM	dataset-v1-mentor-assignment-55	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 114824001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
610	179	SYSTEM	dataset-v1-mentor-assignment-56	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 118724001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
611	180	SYSTEM	dataset-v1-mentor-assignment-57	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116624001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
612	181	SYSTEM	dataset-v1-mentor-assignment-58	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 112524001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
613	182	SYSTEM	dataset-v1-mentor-assignment-59	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116024001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
614	183	SYSTEM	dataset-v1-mentor-assignment-60	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116424001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
615	184	SYSTEM	dataset-v1-mentor-assignment-61	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115424001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
616	185	SYSTEM	dataset-v1-mentor-assignment-62	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 118324001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
617	186	SYSTEM	dataset-v1-mentor-assignment-63	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 118424001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
618	167	SYSTEM	dataset-v1-mentor-assignment-64	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117324001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
619	168	SYSTEM	dataset-v1-mentor-assignment-65	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115324001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
620	169	SYSTEM	dataset-v1-mentor-assignment-66	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116124001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
621	170	SYSTEM	dataset-v1-mentor-assignment-67	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115624001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
622	171	SYSTEM	dataset-v1-mentor-assignment-68	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 118824001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
623	172	SYSTEM	dataset-v1-mentor-assignment-69	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 119124001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
624	173	SYSTEM	dataset-v1-mentor-assignment-70	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117825001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
625	174	SYSTEM	dataset-v1-mentor-assignment-71	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115125001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
626	175	SYSTEM	dataset-v1-mentor-assignment-72	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111725001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
627	176	SYSTEM	dataset-v1-mentor-assignment-73	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116825001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
628	177	SYSTEM	dataset-v1-mentor-assignment-74	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 115225001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
629	178	SYSTEM	dataset-v1-mentor-assignment-75	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 112124002 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
630	179	SYSTEM	dataset-v1-mentor-assignment-76	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111825001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
631	180	SYSTEM	dataset-v1-mentor-assignment-77	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 118024002 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
632	181	SYSTEM	dataset-v1-mentor-assignment-78	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 112625001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
633	182	SYSTEM	dataset-v1-mentor-assignment-79	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 110123002 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
634	183	SYSTEM	dataset-v1-mentor-assignment-80	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116525001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
635	184	SYSTEM	dataset-v1-mentor-assignment-81	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 116225001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
636	185	SYSTEM	dataset-v1-mentor-assignment-82	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 117725001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
637	186	SYSTEM	dataset-v1-mentor-assignment-83	Sinh viên được phân công hướng dẫn	Bạn được phân công hướng dẫn sinh viên 111525001 tại doanh nghiệp.	\N	2026-12-15 19:45:56.614016+07	\N
638	52	SYSTEM	dataset-v1-report-24	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
639	53	SYSTEM	dataset-v1-report-25	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
640	54	SYSTEM	dataset-v1-report-26	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
641	55	SYSTEM	dataset-v1-report-27	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
642	56	SYSTEM	dataset-v1-report-28	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
643	57	SYSTEM	dataset-v1-report-29	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
644	58	SYSTEM	dataset-v1-report-30	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
645	59	SYSTEM	dataset-v1-report-31	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
646	60	SYSTEM	dataset-v1-report-32	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
647	61	SYSTEM	dataset-v1-report-33	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
648	62	SYSTEM	dataset-v1-report-34	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
649	63	SYSTEM	dataset-v1-report-35	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
650	64	SYSTEM	dataset-v1-report-36	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
651	65	SYSTEM	dataset-v1-report-37	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
652	66	SYSTEM	dataset-v1-report-38	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
653	67	SYSTEM	dataset-v1-report-39	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
654	68	SYSTEM	dataset-v1-report-40	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
655	69	SYSTEM	dataset-v1-report-41	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
656	70	SYSTEM	dataset-v1-report-42	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
657	71	SYSTEM	dataset-v1-report-43	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã nộp.	/student/reports	2026-12-15 19:45:56.614016+07	\N
658	72	SYSTEM	dataset-v1-report-44	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
659	73	SYSTEM	dataset-v1-report-45	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
660	74	SYSTEM	dataset-v1-report-46	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
661	75	SYSTEM	dataset-v1-report-47	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
662	76	SYSTEM	dataset-v1-report-48	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
663	77	SYSTEM	dataset-v1-report-49	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
664	78	SYSTEM	dataset-v1-report-50	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
665	79	SYSTEM	dataset-v1-report-51	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
666	80	SYSTEM	dataset-v1-report-52	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
667	81	SYSTEM	dataset-v1-report-53	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái đã duyệt.	/student/reports	2026-12-15 19:45:56.614016+07	\N
668	82	SYSTEM	dataset-v1-report-54	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
669	83	SYSTEM	dataset-v1-report-55	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
670	84	SYSTEM	dataset-v1-report-56	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
671	85	SYSTEM	dataset-v1-report-57	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
672	86	SYSTEM	dataset-v1-report-58	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
673	87	SYSTEM	dataset-v1-report-59	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
675	89	SYSTEM	dataset-v1-report-61	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
676	90	SYSTEM	dataset-v1-report-62	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
677	91	SYSTEM	dataset-v1-report-63	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
678	52	SYSTEM	dataset-v1-lecturer-evaluation-24	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
679	52	SYSTEM	dataset-v1-mentor-evaluation-24	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
680	53	SYSTEM	dataset-v1-lecturer-evaluation-25	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
681	53	SYSTEM	dataset-v1-mentor-evaluation-25	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
682	54	SYSTEM	dataset-v1-lecturer-evaluation-26	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
683	54	SYSTEM	dataset-v1-mentor-evaluation-26	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
684	55	SYSTEM	dataset-v1-lecturer-evaluation-27	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
685	55	SYSTEM	dataset-v1-mentor-evaluation-27	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
686	56	SYSTEM	dataset-v1-lecturer-evaluation-28	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
687	56	SYSTEM	dataset-v1-mentor-evaluation-28	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
688	57	SYSTEM	dataset-v1-lecturer-evaluation-29	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
689	57	SYSTEM	dataset-v1-mentor-evaluation-29	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
690	58	SYSTEM	dataset-v1-lecturer-evaluation-30	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
691	58	SYSTEM	dataset-v1-mentor-evaluation-30	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
692	59	SYSTEM	dataset-v1-lecturer-evaluation-31	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
693	59	SYSTEM	dataset-v1-mentor-evaluation-31	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
694	60	SYSTEM	dataset-v1-lecturer-evaluation-32	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
695	60	SYSTEM	dataset-v1-mentor-evaluation-32	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
696	61	SYSTEM	dataset-v1-lecturer-evaluation-33	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
697	61	SYSTEM	dataset-v1-mentor-evaluation-33	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
698	62	SYSTEM	dataset-v1-lecturer-evaluation-34	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
699	62	SYSTEM	dataset-v1-mentor-evaluation-34	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
700	63	SYSTEM	dataset-v1-lecturer-evaluation-35	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
701	63	SYSTEM	dataset-v1-mentor-evaluation-35	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
702	64	SYSTEM	dataset-v1-lecturer-evaluation-36	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
703	64	SYSTEM	dataset-v1-mentor-evaluation-36	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
704	65	SYSTEM	dataset-v1-lecturer-evaluation-37	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
705	65	SYSTEM	dataset-v1-mentor-evaluation-37	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
706	66	SYSTEM	dataset-v1-lecturer-evaluation-38	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
707	66	SYSTEM	dataset-v1-mentor-evaluation-38	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
708	67	SYSTEM	dataset-v1-lecturer-evaluation-39	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
709	67	SYSTEM	dataset-v1-mentor-evaluation-39	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
710	68	SYSTEM	dataset-v1-lecturer-evaluation-40	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
711	68	SYSTEM	dataset-v1-mentor-evaluation-40	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
712	69	SYSTEM	dataset-v1-lecturer-evaluation-41	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
713	69	SYSTEM	dataset-v1-mentor-evaluation-41	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
714	70	SYSTEM	dataset-v1-lecturer-evaluation-42	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
715	70	SYSTEM	dataset-v1-mentor-evaluation-42	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
716	71	SYSTEM	dataset-v1-lecturer-evaluation-43	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
717	71	SYSTEM	dataset-v1-mentor-evaluation-43	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
718	72	SYSTEM	dataset-v1-lecturer-evaluation-44	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
719	72	SYSTEM	dataset-v1-mentor-evaluation-44	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
720	73	SYSTEM	dataset-v1-lecturer-evaluation-45	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
721	73	SYSTEM	dataset-v1-mentor-evaluation-45	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
722	74	SYSTEM	dataset-v1-lecturer-evaluation-46	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
723	74	SYSTEM	dataset-v1-mentor-evaluation-46	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
724	75	SYSTEM	dataset-v1-lecturer-evaluation-47	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
725	75	SYSTEM	dataset-v1-mentor-evaluation-47	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
726	76	SYSTEM	dataset-v1-lecturer-evaluation-48	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
727	76	SYSTEM	dataset-v1-mentor-evaluation-48	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
728	77	SYSTEM	dataset-v1-lecturer-evaluation-49	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
729	77	SYSTEM	dataset-v1-mentor-evaluation-49	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
730	78	SYSTEM	dataset-v1-lecturer-evaluation-50	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
731	78	SYSTEM	dataset-v1-mentor-evaluation-50	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
732	79	SYSTEM	dataset-v1-lecturer-evaluation-51	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
733	79	SYSTEM	dataset-v1-mentor-evaluation-51	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
734	80	SYSTEM	dataset-v1-lecturer-evaluation-52	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
735	80	SYSTEM	dataset-v1-mentor-evaluation-52	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
736	81	SYSTEM	dataset-v1-lecturer-evaluation-53	Kết quả đánh giá thực tập	Kết quả đã được công bố trong hồ sơ thực tập.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
737	81	SYSTEM	dataset-v1-mentor-evaluation-53	Nhận xét từ doanh nghiệp	Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.	/student/evaluation	2026-12-15 19:45:56.614016+07	\N
738	1	SYSTEM	dataset-v1-dataset-summary	Đã cập nhật dữ liệu thực tập	Danh sách hồ sơ, báo cáo và đánh giá đã được cập nhật.	\N	2026-12-15 19:45:56.614016+07	\N
1260	152	SYSTEM	dataset-v1-assignment-24	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117824001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1262	153	SYSTEM	dataset-v1-assignment-25	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115124001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1264	154	SYSTEM	dataset-v1-assignment-26	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111724001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1266	155	SYSTEM	dataset-v1-assignment-27	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116824001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1268	156	SYSTEM	dataset-v1-assignment-28	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115224001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1270	157	SYSTEM	dataset-v1-assignment-29	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 112124001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1272	158	SYSTEM	dataset-v1-assignment-30	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111824001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1274	159	SYSTEM	dataset-v1-assignment-31	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 119625001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1276	160	SYSTEM	dataset-v1-assignment-32	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 118024001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1278	161	SYSTEM	dataset-v1-assignment-33	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 112624001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1280	162	SYSTEM	dataset-v1-assignment-34	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 119525001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1282	163	SYSTEM	dataset-v1-assignment-35	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 110123001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1284	164	SYSTEM	dataset-v1-assignment-36	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116524001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1286	165	SYSTEM	dataset-v1-assignment-37	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116224001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1288	166	SYSTEM	dataset-v1-assignment-38	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117724001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1290	152	SYSTEM	dataset-v1-assignment-39	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111524001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1292	153	SYSTEM	dataset-v1-assignment-40	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 114724001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1294	154	SYSTEM	dataset-v1-assignment-41	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 110324001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1296	155	SYSTEM	dataset-v1-assignment-42	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111324001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1298	156	SYSTEM	dataset-v1-assignment-43	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 119224001 trong đợt thực tập 01.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1300	152	SYSTEM	dataset-v1-assignment-44	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 114124001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1302	153	SYSTEM	dataset-v1-assignment-45	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 112224001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1304	154	SYSTEM	dataset-v1-assignment-46	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111924001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1306	155	SYSTEM	dataset-v1-assignment-47	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 114624001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1308	156	SYSTEM	dataset-v1-assignment-48	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 114524001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1310	157	SYSTEM	dataset-v1-assignment-49	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 110924001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1312	158	SYSTEM	dataset-v1-assignment-50	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117424001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1314	159	SYSTEM	dataset-v1-assignment-51	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117624001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1316	160	SYSTEM	dataset-v1-assignment-52	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117124001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1318	161	SYSTEM	dataset-v1-assignment-53	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115524001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1320	162	SYSTEM	dataset-v1-assignment-54	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 110424001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1322	163	SYSTEM	dataset-v1-assignment-55	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 114824001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1324	164	SYSTEM	dataset-v1-assignment-56	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 118724001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1326	165	SYSTEM	dataset-v1-assignment-57	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116624001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1328	166	SYSTEM	dataset-v1-assignment-58	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 112524001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1330	158	SYSTEM	dataset-v1-assignment-59	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116024001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1332	159	SYSTEM	dataset-v1-assignment-60	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116424001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1334	160	SYSTEM	dataset-v1-assignment-61	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115424001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1358	157	SYSTEM	dataset-v1-assignment-73	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116825001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1360	158	SYSTEM	dataset-v1-assignment-74	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115225001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1362	159	SYSTEM	dataset-v1-assignment-75	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 112124002 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1364	160	SYSTEM	dataset-v1-assignment-76	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111825001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1366	161	SYSTEM	dataset-v1-assignment-77	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 118024002 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1368	162	SYSTEM	dataset-v1-assignment-78	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 112625001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1370	163	SYSTEM	dataset-v1-assignment-79	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 110123002 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1372	164	SYSTEM	dataset-v1-assignment-80	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116525001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1374	165	SYSTEM	dataset-v1-assignment-81	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116225001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1376	166	SYSTEM	dataset-v1-assignment-82	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117725001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1378	152	SYSTEM	dataset-v1-assignment-83	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111525001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
3181	173	MENTOR_STUDENT_ASSIGNED	registration:50:2026-12-15 21:09:42.430057	Sinh viên được phân công hướng dẫn	Huỳnh Hữu Khang (117424001) đã được phân công cho bạn.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3182	173	MENTOR_STUDENT_ASSIGNED	registration:70:2026-12-15 21:09:42.430057	Sinh viên được phân công hướng dẫn	Huỳnh Bích Diệp (117825001) đã được phân công cho bạn.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3183	173	MENTOR_STUDENT_ASSIGNED	registration:30:2026-12-15 21:09:42.430057	Sinh viên được phân công hướng dẫn	Huỳnh Văn Đạt (111824001) đã được phân công cho bạn.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3184	173	MENTOR_STUDENT_ASSIGNED	registration:90:2026-12-15 21:09:42.430057	Sinh viên được phân công hướng dẫn	Huỳnh Xuân Phúc (111924002) đã được phân công cho bạn.	/mentor/students	2026-12-15 21:09:42.430057+07	\N
3185	173	MENTOR_PROGRESS	progress:146:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 1	Huỳnh Hữu Khang: Làm quen môi trường và quy trình	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3186	173	MENTOR_PROGRESS	progress:147:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 2	Huỳnh Hữu Khang: Thực hiện nhiệm vụ chuyên môn	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3187	173	MENTOR_PROGRESS	progress:148:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 3	Huỳnh Hữu Khang: Phối hợp và cập nhật kết quả	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3188	173	MENTOR_PROGRESS	progress:149:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 4	Huỳnh Hữu Khang: Tổng hợp công việc tuần	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3189	173	MENTOR_PROGRESS	progress:66:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 1	Huỳnh Văn Đạt: Làm quen môi trường và quy trình	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3190	173	MENTOR_PROGRESS	progress:67:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 2	Huỳnh Văn Đạt: Thực hiện nhiệm vụ chuyên môn	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3191	173	MENTOR_PROGRESS	progress:68:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 3	Huỳnh Văn Đạt: Phối hợp và cập nhật kết quả	/mentor/students	2026-12-15 19:45:56.614016+07	\N
3192	173	MENTOR_PROGRESS	progress:69:2026-12-15 19:45:56.614016	Sinh viên cập nhật tiến độ tuần 4	Huỳnh Văn Đạt: Tổng hợp công việc tuần	/mentor/students	2026-12-15 19:45:56.614016+07	\N
402	56	SYSTEM	dataset-v1-student-welcome-115224001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
403	57	SYSTEM	dataset-v1-student-welcome-112124001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
404	58	SYSTEM	dataset-v1-student-welcome-111824001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
405	59	SYSTEM	dataset-v1-student-welcome-119625001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
406	60	SYSTEM	dataset-v1-student-welcome-118024001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
407	61	SYSTEM	dataset-v1-student-welcome-112624001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
408	62	SYSTEM	dataset-v1-student-welcome-119525001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
409	63	SYSTEM	dataset-v1-student-welcome-110123001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
410	64	SYSTEM	dataset-v1-student-welcome-116524001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
411	65	SYSTEM	dataset-v1-student-welcome-116224001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
412	66	SYSTEM	dataset-v1-student-welcome-117724001	Chào mừng đến với hệ thống	Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.	/student/dashboard	2026-12-15 19:45:56.614016+07	\N
1481	1	REGISTRATION_PENDING	84	Đăng ký thực tập mới	Nguyễn Thị Anh - 114725001 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-10 09:00:00+07	\N
1482	1	REGISTRATION_PENDING	85	Đăng ký thực tập mới	Trần Thị Anh - 110325001 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-10 09:00:00+07	\N
1483	1	REGISTRATION_PENDING	86	Đăng ký thực tập mới	Lê Thị Anh - 111324002 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-10 09:00:00+07	\N
1484	1	REGISTRATION_PENDING	87	Đăng ký thực tập mới	Phạm Thị Anh - 119225001 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-10 09:00:00+07	\N
1485	1	REGISTRATION_PENDING	88	Đăng ký thực tập mới	Huỳnh Thị Anh - 114124002 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-10 09:00:00+07	\N
1486	1	REGISTRATION_PENDING	89	Đăng ký thực tập mới	Võ Thị Anh - 112224002 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-10 09:00:00+07	\N
1487	1	REGISTRATION_PENDING	90	Đăng ký thực tập mới	Đặng Thị Anh - 111924002 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-10 09:00:00+07	\N
1488	1	REGISTRATION_PENDING	91	Đăng ký thực tập mới	Bùi Thị Anh - 114625001 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-11 09:00:00+07	\N
1489	1	REGISTRATION_PENDING	92	Đăng ký thực tập mới	Đỗ Thị Anh - 114524002 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-11 09:00:00+07	\N
1490	1	REGISTRATION_PENDING	93	Đăng ký thực tập mới	Hồ Thị Anh - 110925001 vừa gửi đăng ký thực tập.	/admin/registrations	2026-12-11 09:00:00+07	\N
674	88	SYSTEM	dataset-v1-report-60	Báo cáo thực tập đã được ghi nhận	Báo cáo của bạn đang có trạng thái cần chỉnh sửa.	/student/reports	2026-12-15 19:45:56.614016+07	\N
1336	161	SYSTEM	dataset-v1-assignment-62	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 118324001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1338	162	SYSTEM	dataset-v1-assignment-63	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 118424001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1340	163	SYSTEM	dataset-v1-assignment-64	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117324001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1342	164	SYSTEM	dataset-v1-assignment-65	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115324001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1344	165	SYSTEM	dataset-v1-assignment-66	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 116124001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1346	166	SYSTEM	dataset-v1-assignment-67	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115624001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1348	152	SYSTEM	dataset-v1-assignment-68	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 118824001 trong đợt thực tập 02.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1350	153	SYSTEM	dataset-v1-assignment-69	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 119124001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1352	154	SYSTEM	dataset-v1-assignment-70	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 117825001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1354	155	SYSTEM	dataset-v1-assignment-71	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 115125001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
1356	156	SYSTEM	dataset-v1-assignment-72	Phân công hướng dẫn sinh viên	Bạn được phân công hướng dẫn sinh viên 111725001 trong đợt thực tập 03.	/lecturer/students	2026-12-15 20:08:12.499844+07	\N
\.


--
-- TOC entry 5279 (class 0 OID 16539)
-- Dependencies: 236
-- Data for Name: tien_do_thuc_tap; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tien_do_thuc_tap (id, dang_ky_thuc_tap_id, so_tuan, tieu_de, noi_dung, ngay_bao_cao, nhan_xet_giang_vien, ngay_tao, ngay_cap_nhat, nhan_xet_mentor, nguoi_nhan_xet_mentor_id, ngay_nhan_xet_mentor) FROM stdin;
3	13	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 12: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-17	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
4	13	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 12: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
5	14	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 13: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-17	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
6	14	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 13: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
7	15	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 14: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-17	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
8	15	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 14: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
9	16	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 15: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-17	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
10	16	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 15: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
11	17	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 16: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-17	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
12	17	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 16: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-24	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
13	18	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 17: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-11	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
14	18	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 17: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
15	19	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 18: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-11	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
16	19	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 18: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
17	20	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 19: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-11	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
18	20	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 19: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
19	21	1	Tìm hiểu môi trường và quy trình	Báo cáo demo 20: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-11	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
20	21	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo demo 20: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-18	\N	2026-10-30 14:07:22.011602	2026-10-30 14:07:22.011602	\N	\N	\N
1	12	1	Tìm hiểu môi trường và quy trình	Báo cáo: Tìm hiểu nội quy, phối hợp với cán bộ hướng dẫn.	2026-10-17	Đã nắm được quy trình. Tiếp tục cập nhật kết quả công việc.	2026-10-30 14:07:22.011602	2026-12-03 13:14:14.729993	\N	\N	\N
22	1	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 1: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
23	1	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 1: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
24	2	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 2: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
25	2	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 2: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
26	3	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 3: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
27	3	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 3: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
28	4	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 4: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
29	4	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 4: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
30	5	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 5: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
31	5	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 5: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
32	6	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 6: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
2	12	2	Thực hiện nhiệm vụ chuyên môn	Báo cáo: Thực hiện nhiệm vụ được giao, tổng hợp kết quả và khó khăn.	2026-10-24	thực hiện tiếp tiện độ	2026-10-30 14:07:22.011602	2026-12-14 14:13:17.479733	\N	\N	\N
33	6	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 6: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
34	7	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 7: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
35	7	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 7: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
36	8	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 8: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
37	8	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 8: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
38	9	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 9: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
39	9	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 9: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
40	10	1	Tìm hiểu quy trình làm việc	Nhật ký demo sinh viên 10: Tìm hiểu đơn vị và nhiệm vụ thực tập.	2026-10-17	Đã nắm được quy trình, tiếp tục cập nhật kết quả.	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
41	10	2	Thực hiện công việc chuyên môn	Nhật ký demo sinh viên 10: Tổng hợp kết quả nhiệm vụ được hướng dẫn.	2026-10-24	\N	2026-10-31 12:54:46.991328	2026-10-31 12:54:46.991328	\N	\N	\N
42	24	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
43	24	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
44	24	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
45	24	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	167	2026-07-09 16:00:00
46	25	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
47	25	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
48	25	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
49	25	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	168	2026-07-09 16:00:00
50	26	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
51	26	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
52	26	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
53	26	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	169	2026-07-09 16:00:00
54	27	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
55	27	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
56	27	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
57	27	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	170	2026-07-09 16:00:00
58	28	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
59	28	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
60	28	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
61	28	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	171	2026-07-09 16:00:00
62	29	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
63	29	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
64	29	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
65	29	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	172	2026-07-09 16:00:00
66	30	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
67	30	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
68	30	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
69	30	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	173	2026-07-09 16:00:00
70	31	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
71	31	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
72	31	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
73	31	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	174	2026-07-09 16:00:00
74	32	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
75	32	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
76	32	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
77	32	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	175	2026-07-09 16:00:00
78	33	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
79	33	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
80	33	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
81	33	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	176	2026-07-09 16:00:00
82	34	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
83	34	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
84	34	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
85	34	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	177	2026-07-09 16:00:00
86	35	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
87	35	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
88	35	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
89	35	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	178	2026-07-09 16:00:00
90	36	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
91	36	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
92	36	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
93	36	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	179	2026-07-09 16:00:00
94	37	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
95	37	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
96	37	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
97	37	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	180	2026-07-09 16:00:00
98	38	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
99	38	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
100	38	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
101	38	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	181	2026-07-09 16:00:00
102	39	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
103	39	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
104	39	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
128	45	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
105	39	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	182	2026-07-09 16:00:00
106	40	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
107	40	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
108	40	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
109	40	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	183	2026-07-09 16:00:00
110	41	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
111	41	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
112	41	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
113	41	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	184	2026-07-09 16:00:00
114	42	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
115	42	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
116	42	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
117	42	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	185	2026-07-09 16:00:00
118	43	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-18	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
119	43	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-06-25	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
120	43	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-02	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
121	43	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-07-09	Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	186	2026-07-09 16:00:00
122	44	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
123	44	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
124	44	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
125	44	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	167	2026-12-11 16:00:00
126	45	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
127	45	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
129	45	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	168	2026-12-11 16:00:00
130	46	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
131	46	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
132	46	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
133	46	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	169	2026-12-11 16:00:00
134	47	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
135	47	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
136	47	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
137	47	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	170	2026-12-11 16:00:00
138	48	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
139	48	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
140	48	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
141	48	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	171	2026-12-11 16:00:00
142	49	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
143	49	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
144	49	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
145	49	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	172	2026-12-11 16:00:00
146	50	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
147	50	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
148	50	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
149	50	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	173	2026-12-11 16:00:00
150	51	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
151	51	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
152	51	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
153	51	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	174	2026-12-11 16:00:00
154	52	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
155	52	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
156	52	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
157	52	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	175	2026-12-11 16:00:00
158	53	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
159	53	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
160	53	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
161	53	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	176	2026-12-11 16:00:00
162	54	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
163	54	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
164	54	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
165	54	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	177	2026-12-11 16:00:00
166	55	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
167	55	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
168	55	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
169	55	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	178	2026-12-11 16:00:00
170	56	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
171	56	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
172	56	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
173	56	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	179	2026-12-11 16:00:00
174	57	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
175	57	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
176	57	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
177	57	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	180	2026-12-11 16:00:00
178	58	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
179	58	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
180	58	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
181	58	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	181	2026-12-11 16:00:00
182	59	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
183	59	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
184	59	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
185	59	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	182	2026-12-11 16:00:00
186	60	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
187	60	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
188	60	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
189	60	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	183	2026-12-11 16:00:00
190	61	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
191	61	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
192	61	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
193	61	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	184	2026-12-11 16:00:00
194	62	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
195	62	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
196	62	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
197	62	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	185	2026-12-11 16:00:00
198	63	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
199	63	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
200	63	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
201	63	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	186	2026-12-11 16:00:00
202	64	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
203	64	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
204	64	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
205	64	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	167	2026-12-11 16:00:00
206	65	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
207	65	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
208	65	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
209	65	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	168	2026-12-11 16:00:00
210	66	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
211	66	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
212	66	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
213	66	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	169	2026-12-11 16:00:00
214	67	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
215	67	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
216	67	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
217	67	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	170	2026-12-11 16:00:00
218	68	1	Làm quen môi trường và quy trình	Nhật ký mô phỏng tuần 1: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-20	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
219	68	2	Thực hiện nhiệm vụ chuyên môn	Nhật ký mô phỏng tuần 2: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-11-27	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
220	68	3	Phối hợp và cập nhật kết quả	Nhật ký mô phỏng tuần 3: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-04	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	\N	\N	\N
221	68	4	Tổng hợp công việc tuần	Nhật ký mô phỏng tuần 4: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.	2026-12-11	\N	2026-12-15 19:45:56.614016	2026-12-15 19:45:56.614016	Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.	171	2026-12-11 16:00:00
\.


--
-- TOC entry 5332 (class 0 OID 0)
-- Dependencies: 237
-- Name: bao_cao_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.bao_cao_thuc_tap_id_seq', 57, true);


--
-- TOC entry 5333 (class 0 OID 0)
-- Dependencies: 227
-- Name: can_bo_huong_dan_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.can_bo_huong_dan_id_seq', 37, true);


--
-- TOC entry 5334 (class 0 OID 0)
-- Dependencies: 231
-- Name: dang_ky_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dang_ky_thuc_tap_id_seq', 103, true);


--
-- TOC entry 5335 (class 0 OID 0)
-- Dependencies: 256
-- Name: danh_gia_mentor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.danh_gia_mentor_id_seq', 30, true);


--
-- TOC entry 5336 (class 0 OID 0)
-- Dependencies: 239
-- Name: danh_gia_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.danh_gia_thuc_tap_id_seq', 36, true);


--
-- TOC entry 5337 (class 0 OID 0)
-- Dependencies: 247
-- Name: danh_muc_giang_vien_tvu_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.danh_muc_giang_vien_tvu_id_seq', 344, true);


--
-- TOC entry 5338 (class 0 OID 0)
-- Dependencies: 225
-- Name: doanh_nghiep_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.doanh_nghiep_id_seq', 27, true);


--
-- TOC entry 5339 (class 0 OID 0)
-- Dependencies: 229
-- Name: dot_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dot_thuc_tap_id_seq', 11, true);


--
-- TOC entry 5340 (class 0 OID 0)
-- Dependencies: 249
-- Name: dot_thuc_tap_nganh_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.dot_thuc_tap_nganh_id_seq', 1, false);


--
-- TOC entry 5341 (class 0 OID 0)
-- Dependencies: 223
-- Name: giang_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.giang_vien_id_seq', 39, true);


--
-- TOC entry 5342 (class 0 OID 0)
-- Dependencies: 254
-- Name: ho_so_tai_lieu_sinh_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ho_so_tai_lieu_sinh_vien_id_seq', 1, false);


--
-- TOC entry 5343 (class 0 OID 0)
-- Dependencies: 243
-- Name: lop_hoc_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.lop_hoc_id_seq', 636, true);


--
-- TOC entry 5344 (class 0 OID 0)
-- Dependencies: 245
-- Name: ma_mssv_nganh_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ma_mssv_nganh_id_seq', 556, true);


--
-- TOC entry 5345 (class 0 OID 0)
-- Dependencies: 241
-- Name: nganh_hoc_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.nganh_hoc_id_seq', 196, true);


--
-- TOC entry 5346 (class 0 OID 0)
-- Dependencies: 219
-- Name: nguoi_dung_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.nguoi_dung_id_seq', 191, true);


--
-- TOC entry 5347 (class 0 OID 0)
-- Dependencies: 260
-- Name: password_reset_requests_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.password_reset_requests_id_seq', 12, true);


--
-- TOC entry 5348 (class 0 OID 0)
-- Dependencies: 233
-- Name: phan_cong_giang_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.phan_cong_giang_vien_id_seq', 94, true);


--
-- TOC entry 5349 (class 0 OID 0)
-- Dependencies: 221
-- Name: sinh_vien_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.sinh_vien_id_seq', 124, true);


--
-- TOC entry 5350 (class 0 OID 0)
-- Dependencies: 252
-- Name: tai_lieu_bieu_mau_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tai_lieu_bieu_mau_id_seq', 11, true);


--
-- TOC entry 5351 (class 0 OID 0)
-- Dependencies: 258
-- Name: thong_bao_nguoi_dung_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.thong_bao_nguoi_dung_id_seq', 5597, true);


--
-- TOC entry 5352 (class 0 OID 0)
-- Dependencies: 235
-- Name: tien_do_thuc_tap_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tien_do_thuc_tap_id_seq', 221, true);


--
-- TOC entry 5013 (class 2606 OID 16573)
-- Name: bao_cao_thuc_tap bao_cao_thuc_tap_dang_ky_thuc_tap_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bao_cao_thuc_tap
    ADD CONSTRAINT bao_cao_thuc_tap_dang_ky_thuc_tap_id_key UNIQUE (dang_ky_thuc_tap_id);


--
-- TOC entry 5015 (class 2606 OID 16571)
-- Name: bao_cao_thuc_tap bao_cao_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bao_cao_thuc_tap
    ADD CONSTRAINT bao_cao_thuc_tap_pkey PRIMARY KEY (id);


--
-- TOC entry 4984 (class 2606 OID 16457)
-- Name: can_bo_huong_dan can_bo_huong_dan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT can_bo_huong_dan_pkey PRIMARY KEY (id);


--
-- TOC entry 4940 (class 2606 OID 32930)
-- Name: dang_ky_thuc_tap ck_dang_ky_hinh_thuc; Type: CHECK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE public.dang_ky_thuc_tap
    ADD CONSTRAINT ck_dang_ky_hinh_thuc CHECK (((hinh_thuc)::text = ANY ((ARRAY['DOANH_NGHIEP_LIEN_KET'::character varying, 'TU_TIM_DOANH_NGHIEP'::character varying])::text[]))) NOT VALID;


--
-- TOC entry 4941 (class 2606 OID 32931)
-- Name: dang_ky_thuc_tap ck_dang_ky_kiem_duyet; Type: CHECK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE public.dang_ky_thuc_tap
    ADD CONSTRAINT ck_dang_ky_kiem_duyet CHECK (((trang_thai_kiem_duyet IS NULL) OR ((trang_thai_kiem_duyet)::text = ANY ((ARRAY['CHO_KIEM_DUYET'::character varying, 'CAN_BO_SUNG'::character varying, 'DA_DUYET'::character varying, 'TU_CHOI'::character varying])::text[])))) NOT VALID;


--
-- TOC entry 4994 (class 2606 OID 16493)
-- Name: dang_ky_thuc_tap dang_ky_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT dang_ky_thuc_tap_pkey PRIMARY KEY (id);


--
-- TOC entry 5058 (class 2606 OID 33012)
-- Name: danh_gia_mentor danh_gia_mentor_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_pkey PRIMARY KEY (id);


--
-- TOC entry 5017 (class 2606 OID 16596)
-- Name: danh_gia_thuc_tap danh_gia_thuc_tap_dang_ky_thuc_tap_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT danh_gia_thuc_tap_dang_ky_thuc_tap_id_key UNIQUE (dang_ky_thuc_tap_id);


--
-- TOC entry 5019 (class 2606 OID 16594)
-- Name: danh_gia_thuc_tap danh_gia_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT danh_gia_thuc_tap_pkey PRIMARY KEY (id);


--
-- TOC entry 5039 (class 2606 OID 16708)
-- Name: danh_muc_giang_vien_tvu danh_muc_giang_vien_tvu_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_muc_giang_vien_tvu
    ADD CONSTRAINT danh_muc_giang_vien_tvu_pkey PRIMARY KEY (id);


--
-- TOC entry 4982 (class 2606 OID 16448)
-- Name: doanh_nghiep doanh_nghiep_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doanh_nghiep
    ADD CONSTRAINT doanh_nghiep_pkey PRIMARY KEY (id);


--
-- TOC entry 5045 (class 2606 OID 24583)
-- Name: dot_thuc_tap_nganh dot_thuc_tap_nganh_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT dot_thuc_tap_nganh_pkey PRIMARY KEY (id);


--
-- TOC entry 4990 (class 2606 OID 16477)
-- Name: dot_thuc_tap dot_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap
    ADD CONSTRAINT dot_thuc_tap_pkey PRIMARY KEY (id);


--
-- TOC entry 4975 (class 2606 OID 16432)
-- Name: giang_vien giang_vien_ma_giang_vien_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_ma_giang_vien_key UNIQUE (ma_giang_vien);


--
-- TOC entry 4977 (class 2606 OID 16430)
-- Name: giang_vien giang_vien_nguoi_dung_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_nguoi_dung_id_key UNIQUE (nguoi_dung_id);


--
-- TOC entry 4979 (class 2606 OID 16428)
-- Name: giang_vien giang_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_pkey PRIMARY KEY (id);


--
-- TOC entry 5055 (class 2606 OID 32971)
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_pkey PRIMARY KEY (id);


--
-- TOC entry 5030 (class 2606 OID 16671)
-- Name: lop_hoc lop_hoc_ma_lop_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lop_hoc
    ADD CONSTRAINT lop_hoc_ma_lop_key UNIQUE (ma_lop);


--
-- TOC entry 5032 (class 2606 OID 16669)
-- Name: lop_hoc lop_hoc_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lop_hoc
    ADD CONSTRAINT lop_hoc_pkey PRIMARY KEY (id);


--
-- TOC entry 5035 (class 2606 OID 16689)
-- Name: ma_mssv_nganh ma_mssv_nganh_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ma_mssv_nganh
    ADD CONSTRAINT ma_mssv_nganh_pkey PRIMARY KEY (id);


--
-- TOC entry 5024 (class 2606 OID 16657)
-- Name: nganh_hoc nganh_hoc_ma_nganh_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nganh_hoc
    ADD CONSTRAINT nganh_hoc_ma_nganh_key UNIQUE (ma_nganh);


--
-- TOC entry 5026 (class 2606 OID 16655)
-- Name: nganh_hoc nganh_hoc_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nganh_hoc
    ADD CONSTRAINT nganh_hoc_pkey PRIMARY KEY (id);


--
-- TOC entry 4963 (class 2606 OID 16400)
-- Name: nguoi_dung nguoi_dung_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nguoi_dung
    ADD CONSTRAINT nguoi_dung_email_key UNIQUE (email);


--
-- TOC entry 4965 (class 2606 OID 16398)
-- Name: nguoi_dung nguoi_dung_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nguoi_dung
    ADD CONSTRAINT nguoi_dung_pkey PRIMARY KEY (id);


--
-- TOC entry 5069 (class 2606 OID 33948)
-- Name: password_reset_requests password_reset_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_requests
    ADD CONSTRAINT password_reset_requests_pkey PRIMARY KEY (id);


--
-- TOC entry 5004 (class 2606 OID 16527)
-- Name: phan_cong_giang_vien phan_cong_giang_vien_dang_ky_thuc_tap_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT phan_cong_giang_vien_dang_ky_thuc_tap_id_key UNIQUE (dang_ky_thuc_tap_id);


--
-- TOC entry 5006 (class 2606 OID 16525)
-- Name: phan_cong_giang_vien phan_cong_giang_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT phan_cong_giang_vien_pkey PRIMARY KEY (id);


--
-- TOC entry 4969 (class 2606 OID 16414)
-- Name: sinh_vien sinh_vien_ma_sinh_vien_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_ma_sinh_vien_key UNIQUE (ma_sinh_vien);


--
-- TOC entry 4971 (class 2606 OID 16412)
-- Name: sinh_vien sinh_vien_nguoi_dung_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_nguoi_dung_id_key UNIQUE (nguoi_dung_id);


--
-- TOC entry 4973 (class 2606 OID 16410)
-- Name: sinh_vien sinh_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_pkey PRIMARY KEY (id);


--
-- TOC entry 5052 (class 2606 OID 32947)
-- Name: tai_lieu_bieu_mau tai_lieu_bieu_mau_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau
    ADD CONSTRAINT tai_lieu_bieu_mau_pkey PRIMARY KEY (id);


--
-- TOC entry 5049 (class 2606 OID 24630)
-- Name: thong_bao_admin_da_doc thong_bao_admin_da_doc_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thong_bao_admin_da_doc
    ADD CONSTRAINT thong_bao_admin_da_doc_pkey PRIMARY KEY (nguoi_dung_id, loai, tham_chieu_id);


--
-- TOC entry 5063 (class 2606 OID 33054)
-- Name: thong_bao_nguoi_dung thong_bao_nguoi_dung_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung
    ADD CONSTRAINT thong_bao_nguoi_dung_pkey PRIMARY KEY (id);


--
-- TOC entry 5009 (class 2606 OID 16550)
-- Name: tien_do_thuc_tap tien_do_thuc_tap_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT tien_do_thuc_tap_pkey PRIMARY KEY (id);


--
-- TOC entry 4987 (class 2606 OID 16459)
-- Name: can_bo_huong_dan uq_can_bo_doanh_nghiep; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT uq_can_bo_doanh_nghiep UNIQUE (id, doanh_nghiep_id);


--
-- TOC entry 5043 (class 2606 OID 16710)
-- Name: danh_muc_giang_vien_tvu uq_dm_giang_vien_tvu; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_muc_giang_vien_tvu
    ADD CONSTRAINT uq_dm_giang_vien_tvu UNIQUE (ho_ten, khoa_don_vi);


--
-- TOC entry 5047 (class 2606 OID 24585)
-- Name: dot_thuc_tap_nganh uq_dot_thuc_tap_nganh; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT uq_dot_thuc_tap_nganh UNIQUE (dot_thuc_tap_id, nganh_hoc_id);


--
-- TOC entry 4992 (class 2606 OID 33924)
-- Name: dot_thuc_tap uq_dot_thuc_tap_schedule; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap
    ADD CONSTRAINT uq_dot_thuc_tap_schedule UNIQUE (hoc_ky, nam_hoc, ngay_bat_dau_thuc_tap, ngay_ket_thuc_thuc_tap);


--
-- TOC entry 5037 (class 2606 OID 16691)
-- Name: ma_mssv_nganh uq_ma_mssv_nganh; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ma_mssv_nganh
    ADD CONSTRAINT uq_ma_mssv_nganh UNIQUE (nganh_id, khoa_nhap_hoc, prefix_mssv);


--
-- TOC entry 5001 (class 2606 OID 16495)
-- Name: dang_ky_thuc_tap uq_sinh_vien_dot; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT uq_sinh_vien_dot UNIQUE (sinh_vien_id, dot_thuc_tap_id);


--
-- TOC entry 5065 (class 2606 OID 33056)
-- Name: thong_bao_nguoi_dung uq_thong_bao_nguoi_dung_su_kien; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung
    ADD CONSTRAINT uq_thong_bao_nguoi_dung_su_kien UNIQUE (nguoi_dung_id, loai, khoa_su_kien);


--
-- TOC entry 5011 (class 2606 OID 16552)
-- Name: tien_do_thuc_tap uq_tien_do_tuan; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT uq_tien_do_tuan UNIQUE (dang_ky_thuc_tap_id, so_tuan);


--
-- TOC entry 4985 (class 1259 OID 16609)
-- Name: idx_can_bo_doanh_nghiep; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_can_bo_doanh_nghiep ON public.can_bo_huong_dan USING btree (doanh_nghiep_id);


--
-- TOC entry 4995 (class 1259 OID 16613)
-- Name: idx_dang_ky_can_bo; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dang_ky_can_bo ON public.dang_ky_thuc_tap USING btree (can_bo_huong_dan_id);


--
-- TOC entry 4996 (class 1259 OID 16612)
-- Name: idx_dang_ky_doanh_nghiep; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dang_ky_doanh_nghiep ON public.dang_ky_thuc_tap USING btree (doanh_nghiep_id);


--
-- TOC entry 4997 (class 1259 OID 16611)
-- Name: idx_dang_ky_dot; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dang_ky_dot ON public.dang_ky_thuc_tap USING btree (dot_thuc_tap_id);


--
-- TOC entry 4998 (class 1259 OID 16610)
-- Name: idx_dang_ky_sinh_vien; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dang_ky_sinh_vien ON public.dang_ky_thuc_tap USING btree (sinh_vien_id);


--
-- TOC entry 4999 (class 1259 OID 16614)
-- Name: idx_dang_ky_trang_thai; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dang_ky_trang_thai ON public.dang_ky_thuc_tap USING btree (trang_thai);


--
-- TOC entry 5020 (class 1259 OID 16617)
-- Name: idx_danh_gia_giang_vien; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_danh_gia_giang_vien ON public.danh_gia_thuc_tap USING btree (giang_vien_id);


--
-- TOC entry 5040 (class 1259 OID 16716)
-- Name: idx_dm_gv_khoa; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dm_gv_khoa ON public.danh_muc_giang_vien_tvu USING btree (khoa_don_vi);


--
-- TOC entry 5041 (class 1259 OID 16717)
-- Name: idx_dm_gv_ten; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dm_gv_ten ON public.danh_muc_giang_vien_tvu USING btree (ho_ten);


--
-- TOC entry 4980 (class 1259 OID 16608)
-- Name: idx_giang_vien_nguoi_dung; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_giang_vien_nguoi_dung ON public.giang_vien USING btree (nguoi_dung_id);


--
-- TOC entry 5027 (class 1259 OID 16714)
-- Name: idx_lop_hoc_khoa; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_lop_hoc_khoa ON public.lop_hoc USING btree (khoa_nhap_hoc);


--
-- TOC entry 5028 (class 1259 OID 16713)
-- Name: idx_lop_hoc_nganh; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_lop_hoc_nganh ON public.lop_hoc USING btree (nganh_id);


--
-- TOC entry 5033 (class 1259 OID 16715)
-- Name: idx_mssv_prefix; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mssv_prefix ON public.ma_mssv_nganh USING btree (prefix_mssv, khoa_nhap_hoc);


--
-- TOC entry 5021 (class 1259 OID 16712)
-- Name: idx_nganh_hoc_nhom; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_nganh_hoc_nhom ON public.nganh_hoc USING btree (nhom_nganh);


--
-- TOC entry 5022 (class 1259 OID 16711)
-- Name: idx_nganh_hoc_ten; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_nganh_hoc_ten ON public.nganh_hoc USING btree (ten_nganh);


--
-- TOC entry 4961 (class 1259 OID 33928)
-- Name: idx_nguoi_dung_login_locked_until; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_nguoi_dung_login_locked_until ON public.nguoi_dung USING btree (login_locked_until) WHERE (login_locked_until IS NOT NULL);


--
-- TOC entry 5002 (class 1259 OID 16615)
-- Name: idx_phan_cong_giang_vien; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_phan_cong_giang_vien ON public.phan_cong_giang_vien USING btree (giang_vien_id);


--
-- TOC entry 4967 (class 1259 OID 16607)
-- Name: idx_sinh_vien_nguoi_dung; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sinh_vien_nguoi_dung ON public.sinh_vien USING btree (nguoi_dung_id);


--
-- TOC entry 5007 (class 1259 OID 16616)
-- Name: idx_tien_do_dang_ky; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_tien_do_dang_ky ON public.tien_do_thuc_tap USING btree (dang_ky_thuc_tap_id);


--
-- TOC entry 5059 (class 1259 OID 33031)
-- Name: ix_danh_gia_mentor_registration_history; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_danh_gia_mentor_registration_history ON public.danh_gia_mentor USING btree (dang_ky_thuc_tap_id, ngay_gui DESC, id DESC);


--
-- TOC entry 5056 (class 1259 OID 32997)
-- Name: ix_ho_so_tai_lieu_sinh_vien; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_ho_so_tai_lieu_sinh_vien ON public.ho_so_tai_lieu_sinh_vien USING btree (sinh_vien_id, dot_thuc_tap_id, ngay_nop DESC);


--
-- TOC entry 5066 (class 1259 OID 33960)
-- Name: ix_password_reset_status_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_password_reset_status_date ON public.password_reset_requests USING btree (trang_thai, ngay_yeu_cau DESC);


--
-- TOC entry 5067 (class 1259 OID 33961)
-- Name: ix_password_reset_user_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_password_reset_user_date ON public.password_reset_requests USING btree (user_id, ngay_yeu_cau DESC);


--
-- TOC entry 5050 (class 1259 OID 32958)
-- Name: ix_tai_lieu_cong_bo_loai; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tai_lieu_cong_bo_loai ON public.tai_lieu_bieu_mau USING btree (cong_bo, loai_tai_lieu);


--
-- TOC entry 5061 (class 1259 OID 33062)
-- Name: ix_thong_bao_nguoi_dung_chua_doc; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_thong_bao_nguoi_dung_chua_doc ON public.thong_bao_nguoi_dung USING btree (nguoi_dung_id, ngay_tao DESC) WHERE (ngay_doc IS NULL);


--
-- TOC entry 4988 (class 1259 OID 32923)
-- Name: uq_can_bo_huong_dan_nguoi_dung; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_can_bo_huong_dan_nguoi_dung ON public.can_bo_huong_dan USING btree (nguoi_dung_id) WHERE (nguoi_dung_id IS NOT NULL);


--
-- TOC entry 5060 (class 1259 OID 33030)
-- Name: uq_danh_gia_mentor_registration_mentor; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_danh_gia_mentor_registration_mentor ON public.danh_gia_mentor USING btree (dang_ky_thuc_tap_id, can_bo_huong_dan_id);


--
-- TOC entry 4966 (class 1259 OID 33860)
-- Name: uq_nguoi_dung_email_lower; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_nguoi_dung_email_lower ON public.nguoi_dung USING btree (lower((email)::text));


--
-- TOC entry 5070 (class 1259 OID 33959)
-- Name: uq_password_reset_pending_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_password_reset_pending_user ON public.password_reset_requests USING btree (user_id) WHERE ((trang_thai)::text = 'pending'::text);


--
-- TOC entry 5053 (class 1259 OID 33063)
-- Name: uq_tai_lieu_bieu_mau_ma_seed; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_tai_lieu_bieu_mau_ma_seed ON public.tai_lieu_bieu_mau USING btree (ma_seed);


--
-- TOC entry 5115 (class 2620 OID 16627)
-- Name: bao_cao_thuc_tap trg_bao_cao_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_bao_cao_cap_nhat BEFORE UPDATE ON public.bao_cao_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5111 (class 2620 OID 16623)
-- Name: can_bo_huong_dan trg_can_bo_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_can_bo_cap_nhat BEFORE UPDATE ON public.can_bo_huong_dan FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5113 (class 2620 OID 16625)
-- Name: dang_ky_thuc_tap trg_dang_ky_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_dang_ky_cap_nhat BEFORE UPDATE ON public.dang_ky_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5116 (class 2620 OID 16628)
-- Name: danh_gia_thuc_tap trg_danh_gia_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_danh_gia_cap_nhat BEFORE UPDATE ON public.danh_gia_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5110 (class 2620 OID 16622)
-- Name: doanh_nghiep trg_doanh_nghiep_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_doanh_nghiep_cap_nhat BEFORE UPDATE ON public.doanh_nghiep FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5112 (class 2620 OID 16624)
-- Name: dot_thuc_tap trg_dot_thuc_tap_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_dot_thuc_tap_cap_nhat BEFORE UPDATE ON public.dot_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5109 (class 2620 OID 16621)
-- Name: giang_vien trg_giang_vien_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_giang_vien_cap_nhat BEFORE UPDATE ON public.giang_vien FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5107 (class 2620 OID 16619)
-- Name: nguoi_dung trg_nguoi_dung_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_nguoi_dung_cap_nhat BEFORE UPDATE ON public.nguoi_dung FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5108 (class 2620 OID 16620)
-- Name: sinh_vien trg_sinh_vien_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_sinh_vien_cap_nhat BEFORE UPDATE ON public.sinh_vien FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5114 (class 2620 OID 16626)
-- Name: tien_do_thuc_tap trg_tien_do_cap_nhat; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_tien_do_cap_nhat BEFORE UPDATE ON public.tien_do_thuc_tap FOR EACH ROW EXECUTE FUNCTION public.cap_nhat_thoi_gian();


--
-- TOC entry 5074 (class 2606 OID 32918)
-- Name: can_bo_huong_dan can_bo_huong_dan_nguoi_dung_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT can_bo_huong_dan_nguoi_dung_id_fkey FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- TOC entry 5076 (class 2606 OID 32925)
-- Name: dang_ky_thuc_tap dang_ky_thuc_tap_nguoi_kiem_duyet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT dang_ky_thuc_tap_nguoi_kiem_duyet_id_fkey FOREIGN KEY (nguoi_kiem_duyet_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- TOC entry 5101 (class 2606 OID 33020)
-- Name: danh_gia_mentor danh_gia_mentor_can_bo_huong_dan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_can_bo_huong_dan_id_fkey FOREIGN KEY (can_bo_huong_dan_id) REFERENCES public.can_bo_huong_dan(id) ON DELETE RESTRICT;


--
-- TOC entry 5102 (class 2606 OID 33015)
-- Name: danh_gia_mentor danh_gia_mentor_dang_ky_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_dang_ky_thuc_tap_id_fkey FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE CASCADE;


--
-- TOC entry 5103 (class 2606 OID 33025)
-- Name: danh_gia_mentor danh_gia_mentor_nguoi_gui_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_mentor
    ADD CONSTRAINT danh_gia_mentor_nguoi_gui_id_fkey FOREIGN KEY (nguoi_gui_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- TOC entry 5086 (class 2606 OID 33040)
-- Name: danh_gia_thuc_tap danh_gia_thuc_tap_nguoi_cong_bo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT danh_gia_thuc_tap_nguoi_cong_bo_id_fkey FOREIGN KEY (nguoi_cong_bo_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- TOC entry 5091 (class 2606 OID 24586)
-- Name: dot_thuc_tap_nganh dot_thuc_tap_nganh_dot_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT dot_thuc_tap_nganh_dot_thuc_tap_id_fkey FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE CASCADE;


--
-- TOC entry 5092 (class 2606 OID 24591)
-- Name: dot_thuc_tap_nganh dot_thuc_tap_nganh_nganh_hoc_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dot_thuc_tap_nganh
    ADD CONSTRAINT dot_thuc_tap_nganh_nganh_hoc_id_fkey FOREIGN KEY (nganh_hoc_id) REFERENCES public.nganh_hoc(id) ON DELETE RESTRICT;


--
-- TOC entry 5085 (class 2606 OID 16574)
-- Name: bao_cao_thuc_tap fk_bao_cao_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.bao_cao_thuc_tap
    ADD CONSTRAINT fk_bao_cao_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- TOC entry 5075 (class 2606 OID 16460)
-- Name: can_bo_huong_dan fk_can_bo_doanh_nghiep; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.can_bo_huong_dan
    ADD CONSTRAINT fk_can_bo_doanh_nghiep FOREIGN KEY (doanh_nghiep_id) REFERENCES public.doanh_nghiep(id) ON DELETE RESTRICT;


--
-- TOC entry 5077 (class 2606 OID 16511)
-- Name: dang_ky_thuc_tap fk_dang_ky_can_bo_doanh_nghiep; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_can_bo_doanh_nghiep FOREIGN KEY (can_bo_huong_dan_id, doanh_nghiep_id) REFERENCES public.can_bo_huong_dan(id, doanh_nghiep_id) ON DELETE RESTRICT;


--
-- TOC entry 5078 (class 2606 OID 16506)
-- Name: dang_ky_thuc_tap fk_dang_ky_doanh_nghiep; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_doanh_nghiep FOREIGN KEY (doanh_nghiep_id) REFERENCES public.doanh_nghiep(id) ON DELETE RESTRICT;


--
-- TOC entry 5079 (class 2606 OID 16501)
-- Name: dang_ky_thuc_tap fk_dang_ky_dot; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_dot FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE RESTRICT;


--
-- TOC entry 5080 (class 2606 OID 16496)
-- Name: dang_ky_thuc_tap fk_dang_ky_sinh_vien; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_thuc_tap
    ADD CONSTRAINT fk_dang_ky_sinh_vien FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE RESTRICT;


--
-- TOC entry 5087 (class 2606 OID 16597)
-- Name: danh_gia_thuc_tap fk_danh_gia_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT fk_danh_gia_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- TOC entry 5088 (class 2606 OID 16602)
-- Name: danh_gia_thuc_tap fk_danh_gia_giang_vien; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.danh_gia_thuc_tap
    ADD CONSTRAINT fk_danh_gia_giang_vien FOREIGN KEY (giang_vien_id) REFERENCES public.giang_vien(id) ON DELETE RESTRICT;


--
-- TOC entry 5072 (class 2606 OID 16433)
-- Name: giang_vien fk_giang_vien_nguoi_dung; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT fk_giang_vien_nguoi_dung FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE RESTRICT;


--
-- TOC entry 5081 (class 2606 OID 16528)
-- Name: phan_cong_giang_vien fk_phan_cong_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT fk_phan_cong_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- TOC entry 5082 (class 2606 OID 16533)
-- Name: phan_cong_giang_vien fk_phan_cong_giang_vien; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phan_cong_giang_vien
    ADD CONSTRAINT fk_phan_cong_giang_vien FOREIGN KEY (giang_vien_id) REFERENCES public.giang_vien(id) ON DELETE RESTRICT;


--
-- TOC entry 5071 (class 2606 OID 16415)
-- Name: sinh_vien fk_sinh_vien_nguoi_dung; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT fk_sinh_vien_nguoi_dung FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE RESTRICT;


--
-- TOC entry 5083 (class 2606 OID 16553)
-- Name: tien_do_thuc_tap fk_tien_do_dang_ky; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT fk_tien_do_dang_ky FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE RESTRICT;


--
-- TOC entry 5073 (class 2606 OID 16718)
-- Name: giang_vien giang_vien_danh_muc_giang_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_danh_muc_giang_vien_id_fkey FOREIGN KEY (danh_muc_giang_vien_id) REFERENCES public.danh_muc_giang_vien_tvu(id) ON DELETE RESTRICT;


--
-- TOC entry 5096 (class 2606 OID 32982)
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_dang_ky_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_dang_ky_thuc_tap_id_fkey FOREIGN KEY (dang_ky_thuc_tap_id) REFERENCES public.dang_ky_thuc_tap(id) ON DELETE SET NULL;


--
-- TOC entry 5097 (class 2606 OID 32977)
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_dot_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_dot_thuc_tap_id_fkey FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE RESTRICT;


--
-- TOC entry 5098 (class 2606 OID 32992)
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_nguoi_kiem_tra_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_nguoi_kiem_tra_id_fkey FOREIGN KEY (nguoi_kiem_tra_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- TOC entry 5099 (class 2606 OID 32972)
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_sinh_vien_id_fkey FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- TOC entry 5100 (class 2606 OID 32987)
-- Name: ho_so_tai_lieu_sinh_vien ho_so_tai_lieu_sinh_vien_tai_lieu_bieu_mau_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ho_so_tai_lieu_sinh_vien
    ADD CONSTRAINT ho_so_tai_lieu_sinh_vien_tai_lieu_bieu_mau_id_fkey FOREIGN KEY (tai_lieu_bieu_mau_id) REFERENCES public.tai_lieu_bieu_mau(id) ON DELETE SET NULL;


--
-- TOC entry 5089 (class 2606 OID 16672)
-- Name: lop_hoc lop_hoc_nganh_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lop_hoc
    ADD CONSTRAINT lop_hoc_nganh_id_fkey FOREIGN KEY (nganh_id) REFERENCES public.nganh_hoc(id) ON DELETE RESTRICT;


--
-- TOC entry 5090 (class 2606 OID 16692)
-- Name: ma_mssv_nganh ma_mssv_nganh_nganh_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ma_mssv_nganh
    ADD CONSTRAINT ma_mssv_nganh_nganh_id_fkey FOREIGN KEY (nganh_id) REFERENCES public.nganh_hoc(id) ON DELETE CASCADE;


--
-- TOC entry 5105 (class 2606 OID 33954)
-- Name: password_reset_requests password_reset_requests_admin_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_requests
    ADD CONSTRAINT password_reset_requests_admin_id_fkey FOREIGN KEY (admin_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- TOC entry 5106 (class 2606 OID 33949)
-- Name: password_reset_requests password_reset_requests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_requests
    ADD CONSTRAINT password_reset_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.nguoi_dung(id);


--
-- TOC entry 5094 (class 2606 OID 32948)
-- Name: tai_lieu_bieu_mau tai_lieu_bieu_mau_dot_thuc_tap_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau
    ADD CONSTRAINT tai_lieu_bieu_mau_dot_thuc_tap_id_fkey FOREIGN KEY (dot_thuc_tap_id) REFERENCES public.dot_thuc_tap(id) ON DELETE SET NULL;


--
-- TOC entry 5095 (class 2606 OID 32953)
-- Name: tai_lieu_bieu_mau tai_lieu_bieu_mau_nguoi_tao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tai_lieu_bieu_mau
    ADD CONSTRAINT tai_lieu_bieu_mau_nguoi_tao_id_fkey FOREIGN KEY (nguoi_tao_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


--
-- TOC entry 5093 (class 2606 OID 24631)
-- Name: thong_bao_admin_da_doc thong_bao_admin_da_doc_nguoi_dung_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thong_bao_admin_da_doc
    ADD CONSTRAINT thong_bao_admin_da_doc_nguoi_dung_id_fkey FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE CASCADE;


--
-- TOC entry 5104 (class 2606 OID 33057)
-- Name: thong_bao_nguoi_dung thong_bao_nguoi_dung_nguoi_dung_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thong_bao_nguoi_dung
    ADD CONSTRAINT thong_bao_nguoi_dung_nguoi_dung_id_fkey FOREIGN KEY (nguoi_dung_id) REFERENCES public.nguoi_dung(id) ON DELETE CASCADE;


--
-- TOC entry 5084 (class 2606 OID 33033)
-- Name: tien_do_thuc_tap tien_do_thuc_tap_nguoi_nhan_xet_mentor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tien_do_thuc_tap
    ADD CONSTRAINT tien_do_thuc_tap_nguoi_nhan_xet_mentor_id_fkey FOREIGN KEY (nguoi_nhan_xet_mentor_id) REFERENCES public.nguoi_dung(id) ON DELETE SET NULL;


-- Completed on 2026-12-26 09:45:32

--
-- PostgreSQL database dump complete
--

\unrestrict E0xggR2MAMOQShXv09VFsyEagk94mQ5Spng88JqbtKj92Be1PbY4l8G0KJjSyIj

