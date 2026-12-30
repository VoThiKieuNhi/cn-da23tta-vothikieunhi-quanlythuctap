require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const bcrypt = require('bcryptjs');
const pool = require('../src/config/database');

function datePassword(value) {
  const text = String(value).slice(0, 10);
  const [year, month, day] = text.split('-');
  return `${day}${month}${year}`;
}

async function chooseStudent() {
  const { rows } = await pool.query(`SELECT nd.id,nd.email,nd.mat_khau_hash,sv.ho_ten,sv.ngay_sinh
    FROM nguoi_dung nd JOIN sinh_vien sv ON sv.nguoi_dung_id=nd.id
    WHERE nd.vai_tro='SINH_VIEN' AND nd.dang_hoat_dong=true AND sv.ngay_sinh IS NOT NULL
    ORDER BY nd.id`);
  for (const row of rows) if (await bcrypt.compare(datePassword(row.ngay_sinh), row.mat_khau_hash)) return { ...row, password: datePassword(row.ngay_sinh) };
  throw new Error('No active student account matched its configured date-of-birth password; no login request sent.');
}

async function main() {
  try {
    const admin = (await pool.query(`SELECT id,email,mat_khau_hash FROM nguoi_dung
      WHERE vai_tro='ADMIN' AND dang_hoat_dong=true AND lower(email)=lower($1)`, [process.env.ADMIN_EMAIL || 'admin@tvu.edu.vn'])).rows[0];
    if (!admin || !process.env.ADMIN_PASSWORD || !(await bcrypt.compare(process.env.ADMIN_PASSWORD, admin.mat_khau_hash))) throw new Error('Admin current password could not be pre-verified; no login request sent.');
    const lecturer = (await pool.query(`SELECT nd.id,nd.email,nd.mat_khau_hash,gv.ngay_sinh FROM nguoi_dung nd
      JOIN giang_vien gv ON gv.nguoi_dung_id=nd.id WHERE nd.vai_tro='GIANG_VIEN' AND nd.dang_hoat_dong=true
      AND gv.ngay_sinh IS NOT NULL ORDER BY gv.id LIMIT 1`)).rows[0];
    if (!lecturer || !(await bcrypt.compare(datePassword(lecturer.ngay_sinh), lecturer.mat_khau_hash))) throw new Error('Lecturer birth-date password could not be pre-verified; no login request sent.');
    const mentor = (await pool.query(`SELECT nd.id,nd.email,nd.mat_khau_hash FROM nguoi_dung nd
      JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=nd.id WHERE nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true
      AND cb.dang_hoat_dong=true AND cb.email LIKE '%@mentor.example.test' ORDER BY cb.id LIMIT 1`)).rows[0];
    if (!mentor || !(await bcrypt.compare('12345678', mentor.mat_khau_hash))) throw new Error('Mentor bootstrap password could not be pre-verified; no login request sent.');
    const student = await chooseStudent();
    const targets = [
      { role: 'ADMIN', email: admin.email, password: process.env.ADMIN_PASSWORD, endpoint: '/api/auth/admin/login' },
      { role: 'SINH_VIEN', email: student.email, password: student.password, endpoint: '/api/auth/login' },
      { role: 'GIANG_VIEN', email: lecturer.email, password: datePassword(lecturer.ngay_sinh), endpoint: '/api/auth/login' },
      { role: 'MENTOR', email: mentor.email, password: '12345678', endpoint: '/api/auth/login' },
    ];
    const results = [];
    let studentToken = null;
    for (const target of targets) {
      const response = await fetch(`http://127.0.0.1:${process.env.PORT || 5000}${target.endpoint}`, {
        method: 'POST', headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ email: target.email, password: target.password }),
      });
      const body = await response.json().catch(() => ({}));
      results.push({ role: target.role, email: target.email, status: response.status, loginSucceeded: response.ok && body.success === true, returnedRole: body.user?.vaiTro || null, tokenReturned: Boolean(body.token) });
      if (target.role === 'SINH_VIEN') studentToken = body.token || null;
    }
    let companyList = null;
    if (studentToken) {
      const response = await fetch(`http://127.0.0.1:${process.env.PORT || 5000}/api/student/companies`, { headers: { authorization: `Bearer ${studentToken}` } });
      const body = await response.json().catch(() => ({}));
      companyList = { status: response.status, count: Array.isArray(body.data) ? body.data.length : 0, success: response.ok && body.success === true };
    }
    console.log(JSON.stringify({ api: 'http://127.0.0.1:5000', results, studentCompanyList: companyList }, null, 2));
    if (results.some(result => !result.loginSucceeded || result.returnedRole !== result.role || !result.tokenReturned)) process.exitCode = 1;
  } catch (error) {
    console.error('DEMO_LOGIN_API_CHECK_FAILED:', error.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
}

main();
