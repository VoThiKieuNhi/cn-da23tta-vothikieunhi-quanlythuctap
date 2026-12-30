require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const pool = require('../src/config/database');
const bcrypt = require('bcryptjs');
const fs = require('node:fs');
const path = require('node:path');
const reportFiles = require('../src/services/reportFiles');

async function main() {
  const student = (await pool.query(`
    SELECT sv.id,sv.ma_sinh_vien,sv.ho_ten,sv.lop,sv.nganh,sv.khoa_hoc,nd.email,nd.dang_hoat_dong
    FROM sinh_vien sv JOIN nguoi_dung nd ON nd.id=sv.nguoi_dung_id
    WHERE lower(nd.email)=lower($1)
  `, ['110123033@st.tvu.edu.vn'])).rows[0] || null;
  let readiness = [];
  let registrations = [];
  if (student) {
    readiness = (await pool.query(`
      SELECT dt.id,dt.hoc_ky,dt.nam_hoc,dt.ngay_bat_dau_dang_ky,dt.ngay_ket_thuc_dang_ky,
        dt.ngay_bat_dau_thuc_tap,dt.ngay_ket_thuc_thuc_tap,
        (NOT EXISTS(SELECT 1 FROM dot_thuc_tap_nganh x WHERE x.dot_thuc_tap_id=dt.id)
          OR EXISTS(SELECT 1 FROM dot_thuc_tap_nganh x JOIN nganh_hoc n ON n.id=x.nganh_hoc_id
                    WHERE x.dot_thuc_tap_id=dt.id AND n.ten_nganh=sv.nganh)) AS major_eligible,
        EXISTS(SELECT 1 FROM dang_ky_thuc_tap dk WHERE dk.sinh_vien_id=sv.id AND dk.dot_thuc_tap_id=dt.id) AS registered,
        EXISTS(SELECT 1 FROM dang_ky_thuc_tap dk WHERE dk.sinh_vien_id=sv.id AND dk.trang_thai IN('CHO_DUYET','DA_DUYET','DANG_THUC_TAP')
          AND dk.ngay_bat_dau<=dt.ngay_ket_thuc_thuc_tap AND dk.ngay_ket_thuc>=dt.ngay_bat_dau_thuc_tap) AS overlap
      FROM sinh_vien sv CROSS JOIN dot_thuc_tap dt
      WHERE sv.id=$1 AND dt.ngay_bat_dau_dang_ky::date<=DATE '2026-12-29' AND dt.ngay_ket_thuc_dang_ky::date>=DATE '2026-12-29'
      ORDER BY dt.id
    `, [student.id])).rows;
    registrations = (await pool.query(`
      SELECT dk.id,dk.trang_thai,dk.hinh_thuc,dk.dot_thuc_tap_id,dt.hoc_ky,dt.nam_hoc,dk.ngay_bat_dau,dk.ngay_ket_thuc,
        dn.ten_doanh_nghiep,cb.ho_ten AS can_bo,dk.trang_thai_kiem_duyet
      FROM dang_ky_thuc_tap dk JOIN dot_thuc_tap dt ON dt.id=dk.dot_thuc_tap_id
      LEFT JOIN doanh_nghiep dn ON dn.id=dk.doanh_nghiep_id LEFT JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
      WHERE dk.sinh_vien_id=$1 ORDER BY dk.id
    `, [student.id])).rows;
  }
  const counts = await pool.query(`
    SELECT (SELECT COUNT(*)::int FROM dang_ky_thuc_tap WHERE trang_thai='CHO_DUYET') AS pending_registrations,
      (SELECT COUNT(*)::int FROM dang_ky_thuc_tap WHERE hinh_thuc='TU_TIM_DOANH_NGHIEP' AND trang_thai_kiem_duyet='CHO_KIEM_DUYET') AS self_found_pending,
      (SELECT COUNT(*)::int FROM dang_ky_thuc_tap WHERE can_bo_huong_dan_id IS NOT NULL) AS assigned,
      (SELECT COUNT(*)::int FROM dang_ky_thuc_tap dk JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id LEFT JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id WHERE dk.can_bo_huong_dan_id IS NOT NULL AND nd.id IS NULL) AS assignments_without_accounts
  `);
  const candidates = await pool.query(`
    SELECT nd.vai_tro,nd.email,nd.dang_hoat_dong,nd.mat_khau_hash,
      sv.ho_ten AS student_name,sv.ngay_sinh AS student_dob,
      gv.ho_ten AS lecturer_name,gv.ngay_sinh AS lecturer_dob,
      cb.ho_ten AS mentor_name,dn.ten_doanh_nghiep AS company_name
    FROM nguoi_dung nd
    LEFT JOIN sinh_vien sv ON sv.nguoi_dung_id=nd.id
    LEFT JOIN giang_vien gv ON gv.nguoi_dung_id=nd.id
    LEFT JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=nd.id
    LEFT JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id
    WHERE nd.dang_hoat_dong=true AND (
      (nd.vai_tro='SINH_VIEN' AND lower(nd.email)=lower($1))
      OR (nd.vai_tro='GIANG_VIEN' AND nd.id=(SELECT nguoi_dung_id FROM giang_vien WHERE nguoi_dung_id IS NOT NULL ORDER BY id LIMIT 1))
      OR (nd.vai_tro='MENTOR' AND nd.id=(SELECT nguoi_dung_id FROM can_bo_huong_dan WHERE nguoi_dung_id IS NOT NULL AND email LIKE '%@mentor.example.test' ORDER BY id LIMIT 1))
      OR ($2::text IS NOT NULL AND nd.vai_tro='ADMIN' AND lower(nd.email)=lower($2))
    ) ORDER BY CASE nd.vai_tro WHEN 'ADMIN' THEN 0 WHEN 'SINH_VIEN' THEN 1 WHEN 'GIANG_VIEN' THEN 2 ELSE 3 END,nd.id
  `, ['110123033@st.tvu.edu.vn', process.env.ADMIN_EMAIL || null]);
  const accounts = [];
  for (const row of candidates.rows) {
    let password = null;
    if (row.vai_tro === 'SINH_VIEN' && row.student_dob) password = datePassword(row.student_dob);
    if (row.vai_tro === 'GIANG_VIEN' && row.lecturer_dob) password = datePassword(row.lecturer_dob);
    if (row.vai_tro === 'MENTOR') password = '12345678';
    if (row.vai_tro === 'ADMIN' && process.env.ADMIN_EMAIL?.toLowerCase() === row.email.toLowerCase() && process.env.ADMIN_PASSWORD) password = process.env.ADMIN_PASSWORD;
    const passwordVerified = password ? await bcrypt.compare(password, row.mat_khau_hash) : false;
    accounts.push({ role: row.vai_tro, email: row.email, name: row.student_name || row.lecturer_name || row.mentor_name || null, company: row.company_name || null, active: row.dang_hoat_dong, passwordVerified, passwordMethod: passwordVerified ? (row.vai_tro === 'ADMIN' ? 'configured current Admin password' : row.vai_tro === 'MENTOR' ? '12345678' : 'birth-date policy') : 'not verified; no password changed' });
  }
  const companies = (await pool.query(`SELECT dn.id,dn.ten_doanh_nghiep,
    COUNT(cb.id) FILTER (WHERE cb.dang_hoat_dong AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong)::int AS active_mentor_accounts,
    COUNT(cb.id) FILTER (WHERE cb.dang_hoat_dong AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong AND cb.la_mac_dinh)::int AS defaults
    FROM doanh_nghiep dn LEFT JOIN can_bo_huong_dan cb ON cb.doanh_nghiep_id=dn.id
    LEFT JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id WHERE dn.dang_hoat_dong=true
    GROUP BY dn.id,dn.ten_doanh_nghiep ORDER BY dn.id`)).rows;
  const workflow = await pool.query(`SELECT
    (SELECT COUNT(*)::int FROM tien_do_thuc_tap) AS progress_entries,
    (SELECT COUNT(*)::int FROM tien_do_thuc_tap WHERE nhan_xet_giang_vien IS NOT NULL OR nhan_xet_mentor IS NOT NULL) AS progress_with_feedback,
    (SELECT COUNT(*)::int FROM bao_cao_thuc_tap WHERE trang_thai='DA_NOP') AS report_submitted,
    (SELECT COUNT(*)::int FROM bao_cao_thuc_tap WHERE trang_thai='CAN_CHINH_SUA') AS report_revision,
    (SELECT COUNT(*)::int FROM bao_cao_thuc_tap WHERE trang_thai='DA_DUYET') AS report_approved,
    (SELECT COUNT(*)::int FROM danh_gia_mentor WHERE trang_thai='SUBMITTED') AS mentor_submitted,
    (SELECT COUNT(*)::int FROM danh_gia_mentor WHERE trang_thai='DRAFT') AS mentor_draft,
    (SELECT COUNT(*)::int FROM danh_gia_mentor WHERE cong_bo=true) AS mentor_published,
    (SELECT COUNT(*)::int FROM danh_gia_thuc_tap) AS lecturer_evaluations,
    (SELECT COUNT(*)::int FROM danh_gia_thuc_tap WHERE cong_bo=true) AS lecturer_published,
    (SELECT COUNT(*)::int FROM password_reset_requests WHERE trang_thai='pending') AS password_reset_pending`);
  const reportPaths = (await pool.query('SELECT id,duong_dan_file FROM bao_cao_thuc_tap ORDER BY id')).rows;
  const reportFilesCheck = { total: reportPaths.length, missing: reportPaths.filter(row => {
    const name = path.basename(row.duong_dan_file || '');
    return !name || !/^report_[1-9]\d*_\d+_[0-9a-f-]{36}\.(pdf|doc|docx)$/.test(name) || !fs.existsSync(path.join(reportFiles.ROOT, name));
  }).map(row => row.id) };
  console.log(JSON.stringify({ student, readiness, registrations, counts: counts.rows[0], accounts, companies, workflow: workflow.rows[0], reportFilesCheck }, null, 2));
}
function datePassword(value) {
  const date = value instanceof Date ? value : new Date(`${value}T00:00:00+07:00`);
  return `${String(date.getDate()).padStart(2,'0')}${String(date.getMonth()+1).padStart(2,'0')}${date.getFullYear()}`;
}
main().catch(error => { console.error('READINESS_AUDIT_FAILED:', error.code || 'DB_ERROR'); process.exitCode = 1; }).finally(() => pool.end());
