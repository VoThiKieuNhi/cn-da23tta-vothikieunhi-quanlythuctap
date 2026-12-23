require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const bcrypt = require('bcryptjs');
const crypto = require('node:crypto');
const pool = require('../src/config/database');
const support = require('./demo-support');
const { lecturerDefinitions, sampleStudentName, sampleStudentPhone, sampleStudentBirthDate } = require('./realistic-sample-profiles');

const fail = message => { throw new Error(message); };
const datePassword = date => `${date.slice(8, 10)}${date.slice(5, 7)}${date.slice(0, 4)}`;
const seededLecturerDob = index => `${1974 + index}-${String(index % 9 + 1).padStart(2, '0')}-${String((index * 3) % 27 + 1).padStart(2, '0')}`;
const randomSampleLecturerDob = code => {
  const bytes = crypto.createHash('sha256').update(code).digest();
  const year = 1968 + (bytes[0] % 20), month = bytes[1] % 12 + 1, day = bytes[2] % 28 + 1;
  return `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
};
const stats = () => ({ students: 0, studentBirthDatesAdded: 0, lecturers: 0, lecturerBirthDatesAdded: 0, randomSampleLecturerBirthDatesAdded: 0, mentors: 0, adminsUnchanged: 0, unresolvedStudentBirthDates: 0, unresolvedLecturerBirthDates: 0, studentSampleFingerprintMismatches: 0, lecturerSampleFingerprintMismatches: 0, invalidMentorLinks: 0 });

async function main() {
  const apply = process.argv.includes('--apply');
  const randomMissingLecturerDobs = process.argv.includes('--random-missing-lecturer-dobs');
  const backupArg = process.argv.find(arg => arg.startsWith('--backup='))?.slice('--backup='.length);
  const summary = stats();
  const client = await pool.connect();
  try {
    const identity = (await client.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') fail('Database identity or encoding did not match; no account data was changed.');
    if (apply) {
      if (!backupArg) fail('Applying requires --backup=<verified backup path>.');
      const backup = require('node:fs').statSync(require('node:path').resolve(backupArg));
      if (!backup.isFile() || backup.size < 1024) fail('Backup file was missing or invalid; no account data was changed.');
      const lock = (await client.query('SELECT pg_try_advisory_lock(74120302) AS acquired')).rows[0].acquired;
      if (!lock) fail('Another account maintenance operation is active; no account data was changed.');
      await client.query('BEGIN');
      await client.query("SET LOCAL lock_timeout='5s'");
      await client.query("SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh'");
    } else {
      await client.query('BEGIN');
      await client.query("SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh'");
    }

    const manifest = await support.readManifest();
    const demoStudents = manifest?.records?.filter(record => record.table === 'sinh_vien') || [];
    const demoLecturers = manifest?.records?.filter(record => record.table === 'giang_vien') || [];
    if (manifest && (manifest.profile !== 'multi-major-20-v2' || demoStudents.length !== 20 || demoLecturers.length !== 20 || JSON.stringify(manifest.database) !== JSON.stringify(await support.identity(client)))) {
      fail('Demo manifest did not match this database or expected sample set; no account data was changed.');
    }

    const studentRows = (await client.query(`SELECT sv.id,sv.nguoi_dung_id,sv.ma_sinh_vien,sv.ho_ten,sv.so_dien_thoai,sv.khoa_hoc,sv.lop,sv.nganh,
      to_char(sv.ngay_sinh,'YYYY-MM-DD') AS ngay_sinh,u.email,u.vai_tro
      FROM sinh_vien sv JOIN nguoi_dung u ON u.id=sv.nguoi_dung_id ORDER BY sv.id ${apply ? 'FOR UPDATE OF sv,u' : ''}`)).rows;
    if (studentRows.length !== 122 || studentRows.some(row => row.vai_tro !== 'SINH_VIEN' || !/^\d{9}$/.test(row.ma_sinh_vien) || row.email !== `${row.ma_sinh_vien}@st.tvu.edu.vn` || !row.lop?.trim() || !row.nganh?.trim() || !row.khoa_hoc)) {
      fail('Expected 122 complete student profiles with matching account identity, class, major, and cohort; no account data was changed.');
    }
    const studentBirthFills = new Map();
    for (let index = 0; index < 100; index++) {
      const matches = studentRows.filter(row => row.ho_ten === sampleStudentName(index) && row.so_dien_thoai === sampleStudentPhone(index));
      if (matches.length > 1) fail('Ambiguous synthetic student fingerprint; no account data was changed.');
      if (matches.length && !matches[0].ngay_sinh) studentBirthFills.set(String(matches[0].id), sampleStudentBirthDate(index, matches[0].khoa_hoc));
    }
    demoStudents.forEach((record, index) => {
      const row = studentRows.find(item => String(item.id) === record.id);
      if (!row || !record.keys || record.keys.ma_sinh_vien !== row.ma_sinh_vien || record.keys.nguoi_dung_id !== row.nguoi_dung_id || row.email !== `${row.ma_sinh_vien}@st.tvu.edu.vn` || row.vai_tro !== 'SINH_VIEN' || row.ma_sinh_vien.slice(4, 6) !== String(row.khoa_hoc).slice(-2)) { summary.studentSampleFingerprintMismatches++; return; }
      if (!row.ngay_sinh && !studentBirthFills.has(String(row.id))) studentBirthFills.set(String(row.id), sampleStudentBirthDate(index, row.khoa_hoc));
    });
    summary.unresolvedStudentBirthDates = studentRows.filter(row => !row.ngay_sinh && !studentBirthFills.has(String(row.id))).length;
    const studentUpdates = studentRows.map(row => ({ ...row, ngay_sinh: row.ngay_sinh || studentBirthFills.get(String(row.id)) })).filter(row => row.ngay_sinh);
    summary.students = studentUpdates.length;
    summary.studentBirthDatesAdded = studentBirthFills.size;

    const lecturerRows = (await client.query(`SELECT g.id,g.nguoi_dung_id,g.ma_giang_vien,g.ho_ten,g.danh_muc_giang_vien_id,
      to_char(g.ngay_sinh,'YYYY-MM-DD') AS ngay_sinh,u.email,u.vai_tro
      FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id ORDER BY g.id ${apply ? 'FOR UPDATE OF g,u' : ''}`)).rows;
    const lecturerBirthFills = new Map();
    for (const definition of lecturerDefinitions) {
      const matches = lecturerRows.filter(row => row.email.toLowerCase() === definition.email.toLowerCase() && row.ma_giang_vien === definition.code && row.ho_ten === definition.name);
      if (matches.length > 1) fail('Ambiguous synthetic lecturer fingerprint; no account data was changed.');
      if (matches.length && !matches[0].ngay_sinh) lecturerBirthFills.set(String(matches[0].id), definition.ngaySinh);
    }
    for (const row of lecturerRows) {
      if (row.ngay_sinh) continue;
      const emailMatch = row.email.match(/^demo\.gv(\d{2})@tvu\.edu\.vn$/i);
      const codeMatch = row.ma_giang_vien.match(/^DEMO-GV(\d{2})$/i);
      if (!emailMatch && !codeMatch) continue;
      if (emailMatch && codeMatch && emailMatch[1] !== codeMatch[1]) fail('Conflicting synthetic lecturer markers; no account data was changed.');
      const index = Number((emailMatch || codeMatch)[1]);
      if (index < 1 || index > 20) fail('Synthetic lecturer marker was outside the known sample range; no account data was changed.');
      lecturerBirthFills.set(String(row.id), seededLecturerDob(index - 1));
    }
    demoLecturers.forEach((record, index) => {
      const row = lecturerRows.find(item => String(item.id) === record.id);
      if (!row || !record.keys || record.keys.ma_giang_vien !== row.ma_giang_vien || record.keys.nguoi_dung_id !== row.nguoi_dung_id || row.vai_tro !== 'GIANG_VIEN') { summary.lecturerSampleFingerprintMismatches++; return; }
      if (!row.ngay_sinh) lecturerBirthFills.set(String(row.id), seededLecturerDob(index));
    });
    const diemHanh = lecturerRows.filter(row => row.email.toLowerCase() === 'diemhanh@tvu.edu.vn' && row.ma_giang_vien === 'DEMO-DIEMHANH' && row.ho_ten === 'Điểm Hạnh');
    if (diemHanh.length > 1) fail('Ambiguous synthetic lecturer fingerprint; no account data was changed.');
    if (diemHanh.length && !diemHanh[0].ngay_sinh) lecturerBirthFills.set(String(diemHanh[0].id), '1980-01-02');
    if (randomMissingLecturerDobs) {
      const unresolvedSamples = lecturerRows.filter(row => !row.ngay_sinh && !lecturerBirthFills.has(String(row.id)));
      if (unresolvedSamples.length !== 4) fail('Expected exactly four remaining lecturer profiles for the explicitly requested random sample dates; no account data was changed.');
      for (const row of unresolvedSamples) lecturerBirthFills.set(String(row.id), randomSampleLecturerDob(row.ma_giang_vien));
      summary.randomSampleLecturerBirthDatesAdded = unresolvedSamples.length;
    }
    summary.unresolvedLecturerBirthDates = lecturerRows.filter(row => !row.ngay_sinh && !lecturerBirthFills.has(String(row.id))).length;
    const lecturerUpdates = lecturerRows.map(row => ({ ...row, ngay_sinh: row.ngay_sinh || lecturerBirthFills.get(String(row.id)) })).filter(row => row.ngay_sinh);
    summary.lecturers = lecturerUpdates.length;
    summary.lecturerBirthDatesAdded = lecturerBirthFills.size;

    const mentorRows = (await client.query(`SELECT u.id,u.email,u.vai_tro,u.dang_hoat_dong,cb.email AS supervisor_email,cb.dang_hoat_dong AS supervisor_active,
      dn.dang_hoat_dong AS company_active
      FROM nguoi_dung u LEFT JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=u.id LEFT JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id
      WHERE u.vai_tro='MENTOR' ORDER BY u.id ${apply ? 'FOR UPDATE OF u' : ''}`)).rows;
    summary.mentors = mentorRows.length;
    summary.invalidMentorLinks = mentorRows.filter(row => !row.supervisor_email || row.email.toLowerCase() !== row.supervisor_email.toLowerCase() || !row.dang_hoat_dong || !row.supervisor_active || !row.company_active).length;
    const adminCount = (await client.query("SELECT COUNT(*)::int AS total FROM nguoi_dung WHERE vai_tro='ADMIN'")).rows[0].total;
    summary.adminsUnchanged = adminCount;
    if (summary.unresolvedStudentBirthDates || summary.unresolvedLecturerBirthDates || summary.invalidMentorLinks) {
      await client.query('ROLLBACK');
      console.log(JSON.stringify({ mode: 'blocked-preflight', database: identity.name, summary, passwordValuesLogged: false }, null, 2));
      process.exitCode = 2;
      return;
    }

    if (apply) {
      for (const row of studentBirthFills.entries()) await client.query('UPDATE sinh_vien SET ngay_sinh=$1 WHERE id=$2 AND ngay_sinh IS NULL', [row[1], row[0]]);
      for (const row of lecturerBirthFills.entries()) await client.query('UPDATE giang_vien SET ngay_sinh=$1 WHERE id=$2 AND ngay_sinh IS NULL', [row[1], row[0]]);
      for (const row of studentUpdates) await client.query('UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,failed_login_attempts=0,login_locked_until=NULL,ngay_cap_nhat=NOW() WHERE id=$2 AND vai_tro=$3', [await bcrypt.hash(datePassword(row.ngay_sinh), 12), row.nguoi_dung_id, 'SINH_VIEN']);
      for (const row of lecturerUpdates) await client.query('UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,failed_login_attempts=0,login_locked_until=NULL,ngay_cap_nhat=NOW() WHERE id=$2 AND vai_tro=$3', [await bcrypt.hash(datePassword(row.ngay_sinh), 12), row.nguoi_dung_id, 'GIANG_VIEN']);
      for (const row of mentorRows) await client.query("UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,failed_login_attempts=0,login_locked_until=NULL,ngay_cap_nhat=NOW() WHERE id=$2 AND vai_tro='MENTOR'", [await bcrypt.hash('12345678', 12), row.id]);
      await client.query('COMMIT');
    } else await client.query('ROLLBACK');
    console.log(JSON.stringify({ mode: apply ? 'applied' : 'dry-run', database: identity.name, summary, adminPasswordsChanged: false, passwordValuesLogged: false }, null, 2));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    await client.query('SELECT pg_advisory_unlock(74120302)').catch(() => {});
    client.release();
  }
}

main().catch(error => { console.error('ACCOUNT_PASSWORD_REFRESH_STOPPED:', error.message); process.exitCode = 1; }).finally(() => pool.end());
