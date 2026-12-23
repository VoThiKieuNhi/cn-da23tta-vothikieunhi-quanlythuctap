require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const bcrypt = require('bcryptjs');
const pool = require('../src/config/database');

const passwordForDate = value => `${value.slice(8, 10)}${value.slice(5, 7)}${value.slice(0, 4)}`;

async function main() {
  const client = await pool.connect();
  try {
    const identity = (await client.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') throw new Error('Unexpected database identity or encoding.');
    const students = (await client.query(`SELECT sv.ma_sinh_vien,to_char(sv.ngay_sinh,'YYYY-MM-DD') AS ngay_sinh,u.email,u.mat_khau_hash,u.vai_tro,u.dang_hoat_dong
      FROM sinh_vien sv JOIN nguoi_dung u ON u.id=sv.nguoi_dung_id ORDER BY sv.id`)).rows;
    const lecturers = (await client.query(`SELECT g.ma_giang_vien,to_char(g.ngay_sinh,'YYYY-MM-DD') AS ngay_sinh,u.email,u.mat_khau_hash,u.vai_tro,u.dang_hoat_dong
      FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id ORDER BY g.id`)).rows;
    const mentors = (await client.query(`SELECT u.email,u.mat_khau_hash,u.vai_tro,u.dang_hoat_dong
      FROM nguoi_dung u WHERE u.vai_tro='MENTOR' ORDER BY u.id`)).rows;
    const admins = (await client.query("SELECT COUNT(*)::int AS count FROM nguoi_dung WHERE vai_tro='ADMIN'")).rows[0].count;
    const matches = async (rows, expectedRole, candidate) => Promise.all(rows.map(async row => {
      if (!row.ngay_sinh && expectedRole !== 'MENTOR') return false;
      if (row.vai_tro !== expectedRole || !row.dang_hoat_dong) return false;
      if (expectedRole === 'SINH_VIEN' && !/^\d{9}$/.test(row.ma_sinh_vien)) return false;
      return bcrypt.compare(candidate(row), row.mat_khau_hash);
    })).then(results => results.filter(Boolean).length);
    const [studentPass, lecturerPass, mentorPass] = await Promise.all([
      matches(students, 'SINH_VIEN', row => passwordForDate(row.ngay_sinh)),
      matches(lecturers, 'GIANG_VIEN', row => passwordForDate(row.ngay_sinh)),
      matches(mentors, 'MENTOR', () => '12345678'),
    ]);
    const { login, loginAdmin } = require('../src/controllers/authController');
    const tryLogin = async (handler, email, password, expectedRole) => {
      let statusCode = 200, body;
      const response = {
        status(code) { statusCode = code; return this; },
        json(value) { body = value; return this; },
      };
      await handler({ body: { email, password }, ip: '127.0.0.1' }, response);
      return statusCode === 200 && body?.success === true && body?.user?.vaiTro === expectedRole && !Object.hasOwn(body.user, 'mustChangePassword');
    };
    const studentLogin = students[0] && await tryLogin(login, students[0].email, passwordForDate(students[0].ngay_sinh), 'SINH_VIEN');
    const lecturerLogin = lecturers[0] && await tryLogin(login, lecturers[0].email, passwordForDate(lecturers[0].ngay_sinh), 'GIANG_VIEN');
    const mentorLogin = mentors[0] && await tryLogin(login, mentors[0].email, '12345678', 'MENTOR');
    const adminCredentialsAvailable = Boolean(process.env.ADMIN_EMAIL && process.env.ADMIN_PASSWORD);
    const adminLogin = adminCredentialsAvailable
      ? await tryLogin(loginAdmin, process.env.ADMIN_EMAIL, process.env.ADMIN_PASSWORD, 'ADMIN')
      : null;
    const summary = {
      students: `${studentPass}/${students.length}`,
      lecturers: `${lecturerPass}/${lecturers.length}`,
      mentors: `${mentorPass}/${mentors.length}`,
      sampleRoleLogins: { student: Boolean(studentLogin), lecturer: Boolean(lecturerLogin), mentor: Boolean(mentorLogin) },
      adminsPreserved: admins === 1,
      adminLogin: adminCredentialsAvailable ? Boolean(adminLogin) : 'not checked (ADMIN_EMAIL/ADMIN_PASSWORD unavailable)',
      noPasswordsLogged: true,
    };
    console.log(JSON.stringify(summary, null, 2));
    if (studentPass !== 122 || lecturerPass !== lecturers.length || mentorPass !== mentors.length || admins !== 1 || !studentLogin || !lecturerLogin || !mentorLogin || adminLogin === false) process.exitCode = 2;
  } finally {
    client.release();
    await pool.end();
  }
}

main().catch(error => { console.error('ACCOUNT_PASSWORD_REFRESH_VERIFY_FAILED:', error.message); process.exitCode = 1; });
