require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const bcrypt = require('bcryptjs');
const pool = require('../src/config/database');
const { lecturerDefinitions, mentorDefinitions, sampleStudentName, sampleStudentPhone, sampleStudentBirthDate } = require('./realistic-sample-profiles');

const fail = message => { throw new Error(message); };
const ddMMyyyy = date => `${date.slice(8, 10)}${date.slice(5, 7)}${date.slice(0, 4)}`;

async function backfill() {
  const client = await pool.connect();
  const dryRun = process.argv.includes('--dry-run');
  const stats = { studentSamplesMatched: 0, studentBirthDatesFilled: 0, studentInitialPasswordsUpdated: 0, lecturerSamplesMatched: 0, lecturerBirthDatesFilled: 0, lecturerInitialPasswordsUpdated: 0, mentorSamplesMatched: 0, mentorInitialFlagsUpdated: 0 };
  try {
    await client.query('BEGIN');
    await client.query("SET LOCAL lock_timeout='5s'");
    await client.query("SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh'");
    const lock = (await client.query('SELECT pg_try_advisory_xact_lock(74120301) AS acquired')).rows[0].acquired;
    if (!lock) fail('Another seed or maintenance transaction is active; no account data was changed.');
    const identity = (await client.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') fail('Database identity or UTF-8 encoding did not match; no account data was changed.');

    for (let i = 0; i < 100; i++) {
      const rows = (await client.query(`SELECT sv.id,sv.nguoi_dung_id,sv.ma_sinh_vien,sv.khoa_hoc,to_char(sv.ngay_sinh,'YYYY-MM-DD') AS ngay_sinh,sv.gioi_tinh,nd.email,nd.vai_tro,nd.mat_khau_hash,nd.must_change_password
        FROM sinh_vien sv JOIN nguoi_dung nd ON nd.id=sv.nguoi_dung_id
        WHERE sv.ho_ten=$1 AND sv.so_dien_thoai=$2 AND nd.email=sv.ma_sinh_vien||'@st.tvu.edu.vn' AND nd.vai_tro='SINH_VIEN'
        FOR UPDATE OF sv,nd`, [sampleStudentName(i), sampleStudentPhone(i)])).rows;
      if (!rows.length) continue;
      if (rows.length !== 1 || !/^\d{9}$/.test(rows[0].ma_sinh_vien) || !rows[0].khoa_hoc) fail('Ambiguous or incomplete synthetic student fingerprint; transaction stopped without committing.');
      const sample = rows[0]; stats.studentSamplesMatched++;
      const expectedDate = sampleStudentBirthDate(i, sample.khoa_hoc);
      const birthDate = sample.ngay_sinh || expectedDate;
      if (!sample.ngay_sinh) {
        if (!dryRun) await client.query('UPDATE sinh_vien SET ngay_sinh=$1 WHERE id=$2 AND ngay_sinh IS NULL', [expectedDate, sample.id]);
        stats.studentBirthDatesFilled++;
      }
      if (!sample.gioi_tinh && !dryRun) await client.query('UPDATE sinh_vien SET gioi_tinh=$1 WHERE id=$2 AND gioi_tinh IS NULL', [i % 3 === 1 ? 'NU' : 'NAM', sample.id]);
      if (await bcrypt.compare(sample.ma_sinh_vien, sample.mat_khau_hash)) {
        if (!dryRun) await client.query('UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,failed_login_attempts=0,login_locked_until=NULL,ngay_cap_nhat=NOW() WHERE id=$2', [await bcrypt.hash(ddMMyyyy(birthDate), 12), sample.nguoi_dung_id]);
        stats.studentInitialPasswordsUpdated++;
      }
    }

    for (const lecturer of lecturerDefinitions) {
      const sample = (await client.query(`SELECT g.id,g.nguoi_dung_id,g.ho_ten,g.ma_giang_vien,to_char(g.ngay_sinh,'YYYY-MM-DD') AS ngay_sinh,g.gioi_tinh,u.email,u.vai_tro,u.mat_khau_hash,u.must_change_password
        FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id
        WHERE lower(u.email)=lower($1) AND g.ma_giang_vien=$2 AND g.ho_ten=$3 AND u.vai_tro='GIANG_VIEN'
        FOR UPDATE OF g,u`, [lecturer.email, lecturer.code, lecturer.name])).rows[0];
      if (!sample) continue;
      stats.lecturerSamplesMatched++;
      const birthDate = sample.ngay_sinh || lecturer.ngaySinh;
      if (!sample.ngay_sinh) {
        if (!dryRun) await client.query('UPDATE giang_vien SET ngay_sinh=$1 WHERE id=$2 AND ngay_sinh IS NULL', [lecturer.ngaySinh, sample.id]);
        stats.lecturerBirthDatesFilled++;
      }
      if (!sample.gioi_tinh && !dryRun) await client.query('UPDATE giang_vien SET gioi_tinh=$1 WHERE id=$2 AND gioi_tinh IS NULL', [lecturer.gioiTinh, sample.id]);
      const previousInitial = await bcrypt.compare('12345678', sample.mat_khau_hash);
      const birthInitial = await bcrypt.compare(ddMMyyyy(birthDate), sample.mat_khau_hash);
      if (previousInitial) {
        if (!dryRun) await client.query('UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,failed_login_attempts=0,login_locked_until=NULL,ngay_cap_nhat=NOW() WHERE id=$2', [await bcrypt.hash(ddMMyyyy(birthDate), 12), sample.nguoi_dung_id]);
        stats.lecturerInitialPasswordsUpdated++;
      }
    }

    for (const mentor of mentorDefinitions) {
      const sample = (await client.query(`SELECT c.id,u.id AS user_id,u.mat_khau_hash,u.must_change_password
        FROM can_bo_huong_dan c JOIN nguoi_dung u ON u.id=c.nguoi_dung_id
        WHERE lower(c.email)=lower($1) AND lower(u.email)=lower($1) AND c.ho_ten=$2 AND u.vai_tro='MENTOR'
        FOR UPDATE OF c,u`, [mentor.email, mentor.name])).rows[0];
      if (!sample) continue;
      stats.mentorSamplesMatched++;
      if (await bcrypt.compare('12345678', sample.mat_khau_hash) && sample.must_change_password) {
        if (!dryRun) await client.query('UPDATE nguoi_dung SET must_change_password=false WHERE id=$1', [sample.user_id]);
        stats.mentorInitialFlagsCleared++;
      }
    }

    if (dryRun) await client.query('ROLLBACK'); else await client.query('COMMIT');
    console.log(JSON.stringify({ mode: dryRun ? 'dry-run' : 'applied', database: identity.name, encoding: identity.encoding, stats, passwordValuesLogged: false }, null, 2));
    return stats;
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally { client.release(); }
}

if (require.main === module) backfill().catch(error => { console.error('ACCOUNT_BACKFILL_STOPPED:', error.message); process.exitCode = 1; }).finally(() => pool.end());
module.exports = backfill;
