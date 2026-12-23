require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs/promises');
const path = require('node:path');
const pool = require('../src/config/database');
const support = require('./demo-support');
const { lecturerDefinitions, mentorDefinitions, sampleStudentName, sampleStudentPhone, sampleFullName, lecturerEmailFromName } = require('./realistic-sample-profiles');

const fail = message => { throw new Error(message); };
const timestamp = () => new Date().toISOString().replace(/[:.]/g, '-');

async function main() {
  const apply = process.argv.includes('--apply');
  const verify = process.argv.includes('--verify');
  const backupArg = process.argv.find(arg => arg.startsWith('--backup='))?.slice('--backup='.length);
  if (apply && !backupArg) fail('Apply requires --backup=<verified PostgreSQL backup>.');
  const client = await pool.connect();
  let movedManifest = false, committed = false, tempManifest, oldManifestPath;
  try {
    const identity = (await client.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') fail('Database identity or UTF-8 encoding did not match.');
    if (apply) {
      const backup = await fs.stat(path.resolve(backupArg));
      if (!backup.isFile() || backup.size < 1024) fail('The verified PostgreSQL backup is missing or invalid.');
      if (!(await client.query('SELECT pg_try_advisory_lock(74120303) AS acquired')).rows[0].acquired) fail('Another sample-data maintenance operation is active.');
    }
    await client.query('BEGIN');
    if (apply) await client.query("SET LOCAL lock_timeout='5s'");

    const manifest = await support.readManifest();
    const manifestStudents = manifest?.records?.filter(record => record.table === 'sinh_vien') || [];
    const manifestLecturers = manifest?.records?.filter(record => record.table === 'giang_vien') || [];
    if (!manifest || manifest.profile !== 'multi-major-20-v2' || manifestStudents.length !== 20 || manifestLecturers.length !== 20 || JSON.stringify(manifest.database) !== JSON.stringify(await support.identity(client))) {
      fail('The demo manifest is missing or does not match this database and expected sample set.');
    }

    const studentRows = (await client.query(`SELECT sv.id,sv.nguoi_dung_id,sv.ma_sinh_vien,sv.ho_ten,sv.so_dien_thoai,sv.gioi_tinh,u.email,u.vai_tro,
      to_jsonb(sv)->>'ngay_tao' AS profile_created,to_jsonb(u)->>'ngay_tao' AS account_created
      FROM sinh_vien sv JOIN nguoi_dung u ON u.id=sv.nguoi_dung_id ORDER BY sv.id FOR UPDATE OF sv,u`)).rows;
    const lecturerRows = (await client.query(`SELECT g.id,g.nguoi_dung_id,g.ma_giang_vien,g.ho_ten,g.gioi_tinh,g.ngay_sinh,u.email,u.vai_tro,u.mat_khau_hash,
      to_jsonb(g)->>'ngay_tao' AS profile_created,to_jsonb(u)->>'ngay_tao' AS account_created
      FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id ORDER BY g.id FOR UPDATE OF g,u`)).rows;
    const mentorRows = (await client.query(`SELECT cb.id,cb.nguoi_dung_id,cb.ho_ten,cb.email,u.email AS login_email,u.vai_tro
      FROM can_bo_huong_dan cb JOIN nguoi_dung u ON u.id=cb.nguoi_dung_id ORDER BY cb.id FOR UPDATE OF cb,u`)).rows;

    const studentById = new Map(studentRows.map(row => [String(row.id), row]));
    const studentByPhone = new Map(studentRows.map(row => [row.so_dien_thoai, row]));
    const manifestByRoot = new Map(manifest.records.filter(record => ['nguoi_dung','sinh_vien','giang_vien'].includes(record.table)).map(record => [`${record.table}:${record.id}`, record]));
    const studentChanges = new Map();
    for (let index = 0; index < 100; index++) {
      const row = studentByPhone.get(sampleStudentPhone(index));
      if (!row || row.vai_tro !== 'SINH_VIEN') fail('A student seed fingerprint was missing or not a student account.');
      studentChanges.set(String(row.id), { row, name: sampleStudentName(index, row.gioi_tinh) });
    }
    let verifiedManifestStudents = 0;
    const excludedManifestStudents = [];
    manifestStudents.forEach((record, index) => {
      const row = studentById.get(record.id);
      const accountRecord = row && manifestByRoot.get(`nguoi_dung:${row.nguoi_dung_id}`);
      const profileMatches = row && row.profile_created === record.created && record.keys?.nguoi_dung_id === String(row.nguoi_dung_id) && record.keys?.ma_sinh_vien === row.ma_sinh_vien && row.vai_tro === 'SINH_VIEN';
      const accountMatches = row && accountRecord && accountRecord.created === row.account_created && accountRecord.keys?.email === row.email && accountRecord.keys?.vai_tro === row.vai_tro;
      if (!profileMatches || !accountMatches || studentChanges.has(String(row.id))) {
        excludedManifestStudents.push({ id: record.id, missing: !row, profileMatches: Boolean(profileMatches), accountMatches: Boolean(accountMatches), duplicateFingerprint: Boolean(row && studentChanges.has(String(row.id))), profileCreatedEqual: Boolean(row && row.profile_created === record.created), userIdEqual: Boolean(row && record.keys?.nguoi_dung_id === String(row.nguoi_dung_id)), studentCodeEqual: Boolean(row && record.keys?.ma_sinh_vien === row.ma_sinh_vien), profileRole: row?.vai_tro, accountRecordFound: Boolean(accountRecord), accountCreatedEqual: Boolean(row && accountRecord && accountRecord.created === row.account_created), accountEmailEqual: Boolean(row && accountRecord && accountRecord.keys?.email === row.email), accountRoleEqual: Boolean(row && accountRecord && accountRecord.keys?.vai_tro === row.vai_tro) });
        return;
      }
      studentChanges.set(String(row.id), { row, name: sampleStudentName(100 + index, row.gioi_tinh) });
      verifiedManifestStudents++;
    });
    if (studentChanges.size !== 100 + verifiedManifestStudents) fail('Manifest student filtering failed to protect a modified or manually created account.');

    const lecturerById = new Map(lecturerRows.map(row => [String(row.id), row]));
    const lecturerByCode = new Map(lecturerRows.map(row => [row.ma_giang_vien, row]));
    const lecturerChanges = new Map();
    let verifiedManifestLecturers = 0;
    manifestLecturers.forEach((record, index) => {
      const row = lecturerById.get(record.id);
      const accountRecord = row && manifestByRoot.get(`nguoi_dung:${row.nguoi_dung_id}`);
      const profileMatches = row && row.profile_created === record.created && record.keys?.nguoi_dung_id === String(row.nguoi_dung_id) && record.keys?.ma_giang_vien === row.ma_giang_vien && row.vai_tro === 'GIANG_VIEN';
      const accountMatches = row && accountRecord && accountRecord.created === row.account_created && accountRecord.keys?.email === row.email && accountRecord.keys?.vai_tro === row.vai_tro;
      if (!profileMatches || !accountMatches) return;
      lecturerChanges.set(String(row.id), { row, name: sampleFullName(120 + index, row.gioi_tinh) });
      verifiedManifestLecturers++;
    });
    lecturerDefinitions.forEach((definition, index) => {
      const row = lecturerByCode.get(definition.code);
      if (!row || row.vai_tro !== 'GIANG_VIEN' || lecturerChanges.has(String(row.id))) fail('A realistic lecturer code is missing, has the wrong role, or overlaps the manifest.');
      lecturerChanges.set(String(row.id), { row, name: sampleFullName(140 + index, row.gioi_tinh) });
    });
    if (lecturerChanges.size !== verifiedManifestLecturers + lecturerDefinitions.length) fail('Manifest lecturer filtering failed to protect a modified or manually created account.');

    const mentorByEmail = new Map(mentorRows.map(row => [row.login_email.toLowerCase(), row]));
    const mentorChanges = new Map();
    mentorDefinitions.forEach((definition, index) => {
      const row = mentorByEmail.get(definition.email.toLowerCase());
      if (!row || row.vai_tro !== 'MENTOR') fail('A known sample mentor account is missing or has the wrong role.');
      mentorChanges.set(String(row.id), { row, name: sampleFullName(155 + index, index % 3 === 1 ? 'NU' : 'NAM') });
    });
    if (mentorChanges.size !== 20) fail(`Expected 20 identified sample mentors; found ${mentorChanges.size}.`);

    const changes = [...studentChanges.values(), ...lecturerChanges.values(), ...mentorChanges.values()];
    const normalizedNames = changes.map(change => change.name.trim().toLocaleLowerCase('vi'));
    if (new Set(normalizedNames).size !== changes.length) fail('The generated sample full names are not globally unique.');
    const otherNames = [
      ...studentRows.filter(row => !studentChanges.has(String(row.id))).map(row => row.ho_ten),
      ...lecturerRows.filter(row => !lecturerChanges.has(String(row.id))).map(row => row.ho_ten),
      ...mentorRows.filter(row => !mentorChanges.has(String(row.id))).map(row => row.ho_ten),
    ].map(name => name.trim().toLocaleLowerCase('vi'));
    if (normalizedNames.some(name => otherNames.includes(name))) fail('A generated sample name duplicates an unclassified account name.');

    const emailChanges = new Map([...lecturerChanges.values()].map(({ row, name }) => [String(row.nguoi_dung_id), lecturerEmailFromName(name)]));
    const proposedEmails = [...emailChanges.values()].map(email => email.toLowerCase());
    if (new Set(proposedEmails).size !== proposedEmails.length) fail('Generated lecturer login emails are not unique.');
    if (proposedEmails.some(email => !/^[a-z0-9]+@tvu\.edu\.vn$/.test(email))) fail('Generated lecturer login email has an invalid format.');
    const temporaryEmails = new Map([...emailChanges.keys()].map(userId => [userId, `sample.refresh.${userId}@tvu.edu.vn`]));
    const conflicts = (await client.query(`SELECT id FROM nguoi_dung WHERE lower(email)=ANY($1::text[]) AND id<>ALL($2::bigint[])`, [[...proposedEmails, ...temporaryEmails.values()], [...emailChanges.keys()]])).rows;
    if (conflicts.length) fail('A proposed lecturer login email is already used by an account outside the identified sample set.');

    const namesByProfile = new Map();
    for (const [id, change] of studentChanges) namesByProfile.set(`sinh_vien:${id}`, change.name);
    for (const [id, change] of lecturerChanges) namesByProfile.set(`giang_vien:${id}`, change.name);
    for (const [id, change] of mentorChanges) namesByProfile.set(`can_bo_huong_dan:${id}`, change.name);
    const preview = changes.map(({ row, name }) => ({ id: String(row.id), name }));
    const summary = { students: studentChanges.size, lecturers: lecturerChanges.size, mentors: mentorChanges.size, manifestStudentsVerified: verifiedManifestStudents, manifestStudentsExcludedForChangedIdentity: excludedManifestStudents.length, manifestLecturersVerified: verifiedManifestLecturers, lecturersExcludedForModifiedManifestIdentity: manifestLecturers.length - verifiedManifestLecturers, lecturerEmailsChanged: emailChanges.size, unclassifiedRecordsUnchanged: true, passwordValuesLogged: false };

    if (verify) {
      const mismatchedNames = changes.filter(({ row, name }) => row.ho_ten !== name).length;
      const mismatchedLecturerEmails = [...lecturerChanges.values()].filter(({ row }) => row.email.toLowerCase() !== emailChanges.get(String(row.nguoi_dung_id)).toLowerCase()).length;
      if (mismatchedNames || mismatchedLecturerEmails) fail(`Post-update verification found ${mismatchedNames} name and ${mismatchedLecturerEmails} lecturer email mismatches.`);
      await client.query('ROLLBACK');
      console.log(JSON.stringify({ mode: 'verified', database: identity.name, summary, uniqueSampleNames: true, lecturerEmailsMatchNames: true, passwordsAndOtherAccountFieldsWereNotReadForOutput: true }, null, 2));
      return;
    }

    if (!apply) {
      await client.query('ROLLBACK');
      console.log(JSON.stringify({ mode: 'dry-run', database: identity.name, summary, excludedManifestStudents, ...(process.argv.includes('--summary-only') ? {} : { preview }) }, null, 2));
      return;
    }

    const manifestText = await fs.readFile(support.manifestPath, 'utf8');
    const updatedManifest = JSON.parse(manifestText);
    let updatedManifestAccounts = 0;
    for (const record of updatedManifest.records.filter(item => item.table === 'nguoi_dung')) {
      if (emailChanges.has(String(record.id))) {
        record.keys.email = emailChanges.get(String(record.id));
        updatedManifestAccounts++;
      }
    }
    if (updatedManifestAccounts !== verifiedManifestLecturers) fail(`Expected ${verifiedManifestLecturers} manifest lecturer email fingerprints; found ${updatedManifestAccounts}.`);

    const hashSnapshot = new Map(lecturerRows.filter(row => lecturerChanges.has(String(row.id))).map(row => [String(row.nguoi_dung_id), row.mat_khau_hash]));
    for (const [id, change] of studentChanges) await client.query('UPDATE sinh_vien SET ho_ten=$1 WHERE id=$2', [change.name, id]);
    for (const [userId, email] of temporaryEmails) await client.query("UPDATE nguoi_dung SET email=$1 WHERE id=$2 AND vai_tro='GIANG_VIEN'", [email, userId]);
    for (const [id, change] of lecturerChanges) {
      await client.query('UPDATE giang_vien SET ho_ten=$1 WHERE id=$2', [change.name, id]);
      await client.query('UPDATE nguoi_dung SET email=$1 WHERE id=$2 AND vai_tro=\'GIANG_VIEN\'', [emailChanges.get(String(change.row.nguoi_dung_id)), change.row.nguoi_dung_id]);
    }
    for (const [id, change] of mentorChanges) await client.query('UPDATE can_bo_huong_dan SET ho_ten=$1 WHERE id=$2', [change.name, id]);
    const preserved = (await client.query(`SELECT u.id,u.mat_khau_hash FROM nguoi_dung u WHERE u.id=ANY($1::bigint[])`, [[...hashSnapshot.keys()]])).rows;
    if (preserved.length !== hashSnapshot.size || preserved.some(row => row.mat_khau_hash !== hashSnapshot.get(String(row.id)))) fail('A lecturer password hash changed unexpectedly.');

    const manifestBackup = `${support.manifestPath}.${timestamp()}.bak`;
    await fs.copyFile(support.manifestPath, manifestBackup, require('node:fs').constants.COPYFILE_EXCL);
    tempManifest = `${support.manifestPath}.${process.pid}.tmp`;
    oldManifestPath = `${support.manifestPath}.${process.pid}.previous`;
    await fs.writeFile(tempManifest, `${JSON.stringify(updatedManifest, null, 2)}\n`, { encoding: 'utf8', flag: 'wx' });
    await fs.rename(support.manifestPath, oldManifestPath);
    movedManifest = true;
    await fs.rename(tempManifest, support.manifestPath);
    tempManifest = null;
    await client.query('COMMIT');
    committed = true;
    await fs.unlink(oldManifestPath);
    oldManifestPath = null;
    console.log(JSON.stringify({ mode: 'applied', database: identity.name, summary, manifestBackup, ...(process.argv.includes('--summary-only') ? {} : { preview }) }, null, 2));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    if (movedManifest && !committed && oldManifestPath) {
      await fs.unlink(support.manifestPath).catch(() => {});
      await fs.rename(oldManifestPath, support.manifestPath).catch(() => {});
    }
    if (tempManifest) await fs.unlink(tempManifest).catch(() => {});
    throw error;
  } finally {
    await client.query('SELECT pg_advisory_unlock(74120303)').catch(() => {});
    client.release();
  }
}

main().catch(error => { console.error('SAMPLE_NAME_REFRESH_STOPPED:', error.message); process.exitCode = 1; }).finally(() => pool.end());
