require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const express = require('express');
const { once } = require('node:events');
const bcrypt = require('bcryptjs');
const pool = require('../src/config/database');
const reportFiles = require('../src/services/reportFiles');
const { companyDefinitions, lecturerDefinitions, mentorDefinitions, sampleStudentPhone } = require('./realistic-sample-profiles');

async function verify() {
  const identity = (await pool.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
  if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') throw new Error('DATABASE_IDENTITY_OR_ENCODING');
  const samplePhones = Array.from({ length: 100 }, (_, i) => sampleStudentPhone(i));
  const scalar = async (sql, values = []) => Number((await pool.query(sql, values)).rows[0].n);
  const counts = {
    sinhVien: await scalar("SELECT COUNT(*) n FROM sinh_vien WHERE so_dien_thoai=ANY($1::text[]) AND nguoi_dung_id IN (SELECT id FROM nguoi_dung WHERE email=ma_sinh_vien||'@st.tvu.edu.vn' AND vai_tro='SINH_VIEN')", [samplePhones]),
    giangVien: await scalar("SELECT COUNT(*) n FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id WHERE lower(u.email)=ANY($1::text[]) AND u.vai_tro='GIANG_VIEN'", [lecturerDefinitions.map(item => item.email.toLowerCase())]),
    doanhNghiep: await scalar("SELECT COUNT(*) n FROM doanh_nghiep WHERE ten_doanh_nghiep=ANY($1::text[])", [companyDefinitions.map(item => item.name)]),
    mentor: await scalar("SELECT COUNT(*) n FROM can_bo_huong_dan c JOIN nguoi_dung u ON u.id=c.nguoi_dung_id WHERE lower(u.email)=ANY($1::text[]) AND u.vai_tro='MENTOR' AND c.dang_hoat_dong AND u.dang_hoat_dong", [mentorDefinitions.map(item => item.email.toLowerCase())]),
    dotThucTap: await scalar("SELECT COUNT(*) n FROM dot_thuc_tap"),
    dangKy: await scalar("SELECT COUNT(*) n FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.so_dien_thoai=ANY($1::text[])", [samplePhones]),
    phanCong: await scalar("SELECT COUNT(*) n FROM phan_cong_giang_vien pc JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.so_dien_thoai=ANY($1::text[])", [samplePhones]),
    tienDo: await scalar("SELECT COUNT(*) n FROM tien_do_thuc_tap td JOIN dang_ky_thuc_tap dk ON dk.id=td.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.so_dien_thoai=ANY($1::text[])", [samplePhones]),
    baoCao: await scalar("SELECT COUNT(*) n FROM bao_cao_thuc_tap b JOIN dang_ky_thuc_tap dk ON dk.id=b.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.so_dien_thoai=ANY($1::text[])", [samplePhones]),
    danhGiaGiangVien: await scalar("SELECT COUNT(*) n FROM danh_gia_thuc_tap e JOIN dang_ky_thuc_tap dk ON dk.id=e.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.so_dien_thoai=ANY($1::text[]) AND e.cong_bo=true", [samplePhones]),
    danhGiaMentor: await scalar("SELECT COUNT(*) n FROM danh_gia_mentor e JOIN dang_ky_thuc_tap dk ON dk.id=e.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.so_dien_thoai=ANY($1::text[]) AND e.trang_thai='SUBMITTED' AND e.cong_bo=true", [samplePhones]),
    thongBao: await scalar("SELECT COUNT(*) n FROM thong_bao_nguoi_dung WHERE loai='SYSTEM' AND khoa_su_kien LIKE 'dataset-v1-%'"),
  };
  const expectations = { sinhVien: 100, giangVien: 15, doanhNghiep: 15, mentor: 20, dangKy: 80, phanCong: 60, tienDo: 180, baoCao: 40, danhGiaGiangVien: 30, danhGiaMentor: 30 };
  for (const [key, expected] of Object.entries(expectations)) if (counts[key] !== expected) throw new Error(`COUNT_${key}_${counts[key]}_EXPECTED_${expected}`);

  const businessRows = (await pool.query(`SELECT ten_doanh_nghiep AS name,dia_chi AS address,email,so_dien_thoai AS phone,website
    FROM doanh_nghiep WHERE ten_doanh_nghiep=ANY($1::text[])`, [companyDefinitions.map(item => item.name)])).rows;
  if (businessRows.length !== companyDefinitions.length || businessRows.some(row => /mô phỏng|địa chỉ mô phỏng/i.test(`${row.name} ${row.address}`) || !row.email || !row.website)) throw new Error('COMPANY_PUBLIC_DATA_OR_WEBSITE_INVALID');
  const lecturerRows = (await pool.query(`SELECT g.ma_giang_vien AS code,g.ho_ten AS name,g.so_dien_thoai AS phone,g.bo_mon AS department,
      g.hoc_vi AS degree,g.danh_muc_giang_vien_id,to_char(g.ngay_sinh,'YYYY-MM-DD') AS "ngaySinh",g.gioi_tinh AS "gioiTinh",u.email
    FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id WHERE lower(u.email)=ANY($1::text[])`, [lecturerDefinitions.map(item => item.email.toLowerCase())])).rows;
  const expectedLecturers = new Map(lecturerDefinitions.map(item => [item.email.toLowerCase(), item]));
  if (lecturerRows.length !== 15 || lecturerRows.some(row => {
    const expected = expectedLecturers.get(row.email.toLowerCase());
    return !expected || row.code !== expected.code || row.name !== expected.name || row.phone !== expected.phone || row.department !== expected.department || row.degree !== expected.degree || !row.ngaySinh || !row.gioiTinh || row.danh_muc_giang_vien_id !== null;
  })) throw new Error('SAMPLE_LECTURER_PROFILE_MISMATCH');
  if (new Set(lecturerRows.map(row => row.code)).size !== 15 || new Set(lecturerRows.map(row => row.phone)).size !== 15 || lecturerRows.some(row => !/^\d{9}$/.test(row.code) || !/^0\d{9}$/.test(row.phone) || row.email.startsWith('seed.lecturer.'))) throw new Error('SAMPLE_LECTURER_FORMAT_INVALID');
  const mentorRows = (await pool.query(`SELECT c.ho_ten AS name,c.so_dien_thoai AS phone,c.chuc_vu AS position,c.email AS profile_email,u.email AS login_email,u.vai_tro
    FROM can_bo_huong_dan c JOIN nguoi_dung u ON u.id=c.nguoi_dung_id WHERE lower(u.email)=ANY($1::text[])`, [mentorDefinitions.map(item => item.email.toLowerCase())])).rows;
  const expectedMentors = new Map(mentorDefinitions.map(item => [item.email.toLowerCase(), item]));
  if (mentorRows.length !== mentorDefinitions.length || mentorRows.some(row => {
    const expected = expectedMentors.get(row.login_email.toLowerCase());
    return !expected || row.profile_email.toLowerCase() !== row.login_email.toLowerCase() || row.vai_tro !== 'MENTOR'
      || row.name !== expected.name || row.phone !== expected.phone || row.position !== expected.position;
  })) throw new Error('SAMPLE_MENTOR_PROFILE_MISMATCH');

  const consistency = (await pool.query(`SELECT
    COUNT(*) FILTER (WHERE sv.ma_sinh_vien !~ '^[0-9]{9}$' OR u.email<>sv.ma_sinh_vien||'@st.tvu.edu.vn' OR u.vai_tro<>'SINH_VIEN' OR sv.so_dien_thoai !~ '^0[0-9]{9}$')::int AS student_invalid,
    COUNT(*) FILTER (WHERE n.id IS NULL OR l.id IS NULL OR l.nganh_id<>n.id OR l.khoa_nhap_hoc::text<>sv.khoa_hoc OR NOT EXISTS(SELECT 1 FROM ma_mssv_nganh m WHERE m.nganh_id=n.id AND m.khoa_nhap_hoc=l.khoa_nhap_hoc AND m.xac_minh AND sv.ma_sinh_vien LIKE m.prefix_mssv||'%' AND substring(sv.ma_sinh_vien from 5 for 2)=right(sv.khoa_hoc,2)))::int AS reference_mismatch
    FROM sinh_vien sv JOIN nguoi_dung u ON u.id=sv.nguoi_dung_id LEFT JOIN nganh_hoc n ON n.ten_nganh=sv.nganh LEFT JOIN lop_hoc l ON l.ma_lop=sv.lop
    WHERE sv.so_dien_thoai=ANY($1::text[])`, [samplePhones])).rows[0];
  if (consistency.student_invalid || consistency.reference_mismatch) throw new Error('STUDENT_REFERENCE_OR_VALIDATION_MISMATCH');
  const businessesWithoutMentor = await scalar("SELECT COUNT(*) n FROM doanh_nghiep d WHERE d.ten_doanh_nghiep=ANY($1::text[]) AND NOT EXISTS(SELECT 1 FROM can_bo_huong_dan c JOIN nguoi_dung u ON u.id=c.nguoi_dung_id WHERE c.doanh_nghiep_id=d.id AND c.dang_hoat_dong AND u.dang_hoat_dong)", [companyDefinitions.map(item => item.name)]);
  if (businessesWithoutMentor) throw new Error('COMPANY_WITHOUT_ACTIVE_MENTOR');
  const capacity = await scalar(`SELECT COUNT(*) n FROM (SELECT pc.giang_vien_id,dk.dot_thuc_tap_id,COUNT(*) c FROM phan_cong_giang_vien pc JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id GROUP BY 1,2 HAVING COUNT(*)>10) over_capacity`);
  if (capacity) throw new Error('LECTURER_CAPACITY_EXCEEDED');
  const duplicateStudentPeriods = await scalar('SELECT COUNT(*) n FROM (SELECT sinh_vien_id,dot_thuc_tap_id FROM dang_ky_thuc_tap GROUP BY 1,2 HAVING COUNT(*)>1) duplicates');
  if (duplicateStudentPeriods) throw new Error('DUPLICATE_STUDENT_PERIOD');
  const mentorCompanyMismatch = await scalar('SELECT COUNT(*) n FROM dang_ky_thuc_tap dk JOIN can_bo_huong_dan c ON c.id=dk.can_bo_huong_dan_id WHERE dk.doanh_nghiep_id<>c.doanh_nghiep_id');
  if (mentorCompanyMismatch) throw new Error('MENTOR_COMPANY_MISMATCH');
  const periodStates = (await pool.query(`SELECT p.trang_thai_tu_dong AS status,COUNT(*)::int AS n FROM (${require('../src/utils/periodStatus').periodSource('$1')}) p
    WHERE p.id IN (SELECT DISTINCT dk.dot_thuc_tap_id FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.so_dien_thoai=ANY($2::text[])) GROUP BY 1 ORDER BY 1`, [new Date(), samplePhones])).rows;
  const visibleSampleTechnicalStrings = await scalar(`SELECT COUNT(*) n FROM (
    SELECT dk.id FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
      WHERE sv.so_dien_thoai=ANY($1::text[]) AND (dk.vi_tri_thuc_tap ~* '(mô phỏng|dữ liệu kiểm thử|seed[.])')
    UNION ALL
    SELECT b.id FROM bao_cao_thuc_tap b JOIN dang_ky_thuc_tap dk ON dk.id=b.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
      WHERE sv.so_dien_thoai=ANY($1::text[]) AND b.ten_bao_cao ~* '(mô phỏng|seed[.])'
    UNION ALL
    SELECT t.id FROM thong_bao_nguoi_dung t WHERE t.khoa_su_kien LIKE 'dataset-v1-%'
      AND (t.tieu_de || ' ' || t.noi_dung) ~* '(mô phỏng|CHO_DUYET|DA_DUYET|DANG_THUC_TAP|HOAN_THANH|TU_CHOI)'
    UNION ALL
    SELECT u.id FROM nguoi_dung u WHERE lower(u.email) LIKE 'mentor.seed.%@example.com'
  ) leaks`, [samplePhones]);
  const periodLabelsNeedNormalization = await scalar("SELECT COUNT(*) n FROM dot_thuc_tap WHERE hoc_ky !~ '^Học kỳ [12]$' ");
  if (periodLabelsNeedNormalization) throw new Error('PERIOD_LABELS_NOT_NORMALIZED');
  const noticesByEvent = (await pool.query(`SELECT CASE
    WHEN khoa_su_kien LIKE 'dataset-v1-student-welcome-%' THEN 'student-welcome'
    WHEN khoa_su_kien LIKE 'dataset-v1-registration-%' THEN 'registration'
    WHEN khoa_su_kien LIKE 'dataset-v1-assignment-%' THEN 'lecturer-assignment'
    WHEN khoa_su_kien LIKE 'dataset-v1-mentor-assignment-%' THEN 'mentor-assignment'
    WHEN khoa_su_kien LIKE 'dataset-v1-report-%' THEN 'report'
    WHEN khoa_su_kien LIKE 'dataset-v1-lecturer-evaluation-%' THEN 'lecturer-evaluation'
    WHEN khoa_su_kien LIKE 'dataset-v1-mentor-evaluation-%' THEN 'mentor-evaluation'
    WHEN khoa_su_kien='dataset-v1-dataset-summary' THEN 'admin-summary'
    ELSE 'other' END AS event,COUNT(*)::int AS n FROM thong_bao_nguoi_dung WHERE loai='SYSTEM' AND khoa_su_kien LIKE 'dataset-v1-%' GROUP BY 1 ORDER BY 1`)).rows;
  const noticeCount = Object.fromEntries(noticesByEvent.map(row => [row.event, row.n]));
  for (const [event, expected] of Object.entries({ 'student-welcome': 100, registration: 80, 'lecturer-assignment': 60, 'mentor-assignment': 60, report: 40, 'lecturer-evaluation': 30, 'mentor-evaluation': 30, 'admin-summary': 1 })) {
    if (noticeCount[event] !== expected) throw new Error(`NOTIFICATION_${event}_${noticeCount[event] || 0}_EXPECTED_${expected}`);
  }

  const reports = (await pool.query('SELECT id,duong_dan_file FROM bao_cao_thuc_tap ORDER BY id')).rows;
  const missingReportFiles = [];
  for (const report of reports) {
    try { await reportFiles.resolveFile(report.duong_dan_file); }
    catch { missingReportFiles.push(String(report.id)); }
  }
  if (missingReportFiles.length) throw new Error(`MISSING_REPORT_FILES_${missingReportFiles.length}`);

  const accounts = [];
  const student = (await pool.query("SELECT u.email,u.vai_tro,u.dang_hoat_dong,u.mat_khau_hash,sv.ma_sinh_vien,to_char(sv.ngay_sinh,'YYYY-MM-DD') AS birth_date FROM sinh_vien sv JOIN nguoi_dung u ON u.id=sv.nguoi_dung_id WHERE sv.so_dien_thoai=ANY($1::text[]) ORDER BY sv.ma_sinh_vien LIMIT 1", [samplePhones])).rows[0];
  const lecturersForLogin = (await pool.query("SELECT u.email,u.vai_tro,u.dang_hoat_dong,u.mat_khau_hash,to_char(g.ngay_sinh,'YYYY-MM-DD') AS birth_date FROM nguoi_dung u JOIN giang_vien g ON g.nguoi_dung_id=u.id WHERE lower(u.email)=ANY($1::text[]) ORDER BY u.email", [lecturerDefinitions.map(item => item.email.toLowerCase())])).rows;
  const mentorsForLogin = (await pool.query("SELECT u.email,u.vai_tro,u.dang_hoat_dong,u.mat_khau_hash FROM nguoi_dung u WHERE lower(u.email)=ANY($1::text[]) ORDER BY u.email", [mentorDefinitions.map(item => item.email.toLowerCase())])).rows;
  if (!student || lecturersForLogin.length !== 15 || mentorsForLogin.length !== 20) throw new Error('SAMPLE_LOGIN_ACCOUNT_MISSING');
  const birthPassword = date => `${date.slice(8,10)}${date.slice(5,7)}${date.slice(0,4)}`;
  accounts.push({ ...student, password: birthPassword(student.birth_date), expectedRole: 'SINH_VIEN' }, { ...lecturersForLogin[0], password: birthPassword(lecturersForLogin[0].birth_date), expectedRole: 'GIANG_VIEN' }, { ...mentorsForLogin[0], password: '12345678', expectedRole: 'MENTOR' });
  for (const item of accounts) {
    if (item.vai_tro !== item.expectedRole || !item.dang_hoat_dong || await bcrypt.compare(item.password, item.mat_khau_hash) !== true || bcrypt.getRounds(item.mat_khau_hash) < 10) throw new Error(`PASSWORD_HASH_OR_ACCOUNT_${item.expectedRole}`);
  }

  const app = express(); app.use(express.json()); app.use('/api/auth', require('../src/routes/authRoutes'));
  const server = app.listen(0, '127.0.0.1'); await once(server, 'listening');
  const port = server.address().port;
  try {
    for (const item of accounts) {
      const response = await fetch(`http://127.0.0.1:${port}/api/auth/login`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ email: item.email, password: item.password }) });
      const result = await response.json();
      if (!response.ok || !result.success || result.user?.vaiTro !== item.expectedRole || !result.token) throw new Error(`LOGIN_FAILED_${item.expectedRole}_${response.status}`);
    }
  } finally { await new Promise(resolve => server.close(resolve)); }
  console.log(JSON.stringify({ database: identity.name, encoding: identity.encoding, simulatedAdditionsVerified: counts, studentReferenceCheck: 'PASS', companiesHaveActiveMentor: 'PASS', lecturerCapacity: 'PASS', uniqueStudentPerPeriod: 'PASS', mentorBusinessOwnership: 'PASS', periodStates, visibleSampleTechnicalStrings, periodLabelsNeedNormalization, notificationsByEvent: noticesByEvent, allReportFilesResolve: reports.length, bcryptHashesAndCommonLogin: { student: 'PASS', lecturer: 'PASS', mentor: 'PASS', lecturerProfilesVerified: lecturersForLogin.length, mentorAccountsPresent: mentorsForLogin.length }, passwordsOrTokensLogged: false }, null, 2));
}

verify().catch(error => { console.error('DATASET_VERIFICATION_FAILED', error.message); process.exitCode = 1; }).finally(() => pool.end());
