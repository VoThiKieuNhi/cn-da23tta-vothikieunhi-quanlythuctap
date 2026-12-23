require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs/promises');
const path = require('node:path');
const pool = require('../src/config/database');

// Official company contacts verified from the organizations' own websites or documents.
// example.com addresses are deliberate test-only placeholders where no public contact was found.
const companyUpdates = [
  { id: 14, name: 'Mylan Optoelectronics', email: 'info@mylangroup.com', phone: '+84 743 746 787' },
  { id: 15, name: 'Công ty Cổ phần RYNAN Holdings', email: 'contact.rynan.holdings@example.com' },
  { id: 16, name: 'Công ty Cổ phần RYNAN Technologies Vietnam', email: 'contact.rynan.technologies@example.com' },
  { id: 17, name: 'Công ty Cổ phần RYNAN Smart Fertilizers', email: 'contact.rynan.smartfertilizers@example.com' },
  { id: 20, name: 'KMS Technology Việt Nam', email: 'info@kms-technology.com' },
  { id: 21, name: 'Rikkeisoft', email: 'contact@rikkeisoft.com' },
  { id: 26, name: 'NTT DATA (Vietnam) Ltd', email: 'contact.nttdata.vietnam@example.com' },
];

function academicTerm(start) {
  const date = new Date(`${start}T12:00:00+07:00`);
  const month = date.getMonth() + 1;
  const year = date.getFullYear();
  const schoolYearStart = month >= 8 ? year : year - 1;
  const semester = month >= 2 && month <= 7 ? 2 : 1;
  return { hocKy: `Học kỳ ${semester}`, namHoc: `${schoolYearStart}-${schoolYearStart + 1}` };
}

async function main() {
  const apply = process.argv.includes('--apply');
  const client = await pool.connect();
  try {
    const identity = (await client.query(`SELECT current_database() AS name,current_setting('server_encoding') AS encoding`)).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') throw new Error('Database or encoding did not match expected local system; no changes made.');

    const periods = (await client.query(`SELECT p.*,COUNT(DISTINCT r.id)::int AS registration_count,
      ARRAY(SELECT n.ten_nganh FROM dot_thuc_tap_nganh x JOIN nganh_hoc n ON n.id=x.nganh_hoc_id WHERE x.dot_thuc_tap_id=p.id ORDER BY n.ten_nganh) AS scope
      FROM dot_thuc_tap p LEFT JOIN dang_ky_thuc_tap r ON r.dot_thuc_tap_id=p.id
      GROUP BY p.id ORDER BY p.id`)).rows;
    const periodPlans = periods.map(row => ({ id: row.id, previous: { hocKy: row.hoc_ky, namHoc: row.nam_hoc }, next: academicTerm(row.ngay_bat_dau_thuc_tap), registrations: row.registration_count, scope: row.scope.length ? row.scope : 'Tất cả ngành' }));

    const targetIds = periodPlans.filter(plan => plan.previous.hocKy !== plan.next.hocKy || plan.previous.namHoc !== plan.next.namHoc).map(plan => plan.id);
    const backupRows = (await client.query(`SELECT p.*,COALESCE((SELECT json_agg(x ORDER BY x.nganh_hoc_id) FROM dot_thuc_tap_nganh x WHERE x.dot_thuc_tap_id=p.id),'[]'::json) AS major_links,
      COALESCE((SELECT json_agg(json_build_object('id',r.id,'sinh_vien_id',r.sinh_vien_id,'trang_thai',r.trang_thai) ORDER BY r.id) FROM dang_ky_thuc_tap r WHERE r.dot_thuc_tap_id=p.id),'[]'::json) AS registration_links
      FROM dot_thuc_tap p WHERE p.id=ANY($1::bigint[]) ORDER BY p.id`, [targetIds])).rows;
    const companies = (await client.query(`SELECT id,ten_doanh_nghiep,email,so_dien_thoai,website FROM doanh_nghiep WHERE id=ANY($1::bigint[]) ORDER BY id`, [companyUpdates.map(item => item.id)])).rows;
    if (companies.length !== companyUpdates.length || companies.some(row => row.ten_doanh_nghiep !== companyUpdates.find(item => item.id === Number(row.id))?.name)) throw new Error('The target company records did not match their expected names; no changes made.');
    const missingEmailUpdates = companyUpdates.filter(item => !companies.find(row => Number(row.id) === item.id).email?.trim());
    const emailConflicts = (await client.query(`SELECT id,email FROM doanh_nghiep WHERE lower(email)=ANY($1::text[]) AND id<>ALL($2::bigint[])`, [missingEmailUpdates.map(item => item.email.toLowerCase()), missingEmailUpdates.map(item => item.id)])).rows;
    const unexpectedConflicts = emailConflicts.filter(row => !(Number(row.id) === 13 && row.email.toLowerCase() === 'info@mylangroup.com'));
    if (unexpectedConflicts.length) throw new Error(`A planned contact address already belongs to another company (record IDs: ${unexpectedConflicts.map(row => row.id).join(', ')}); no changes made.`);

    const duplicateSchedules = (await client.query(`SELECT lower(trim(p.hoc_ky)) AS semester,replace(p.nam_hoc,' ','') AS school_year,
      COALESCE((SELECT string_agg(n.ten_nganh,',' ORDER BY n.ten_nganh) FROM dot_thuc_tap_nganh x JOIN nganh_hoc n ON n.id=x.nganh_hoc_id WHERE x.dot_thuc_tap_id=p.id),'*') AS scope,
      p.ngay_bat_dau_dang_ky,p.ngay_ket_thuc_dang_ky,p.ngay_bat_dau_thuc_tap,p.ngay_ket_thuc_thuc_tap,
      array_agg(p.id ORDER BY p.id) AS ids,count(*)::int AS count
      FROM dot_thuc_tap p GROUP BY 1,2,3,4,5,6,7 HAVING count(*)>1 ORDER BY ids`)).rows;
    const sameTermScope = (await client.query(`SELECT p.hoc_ky,p.nam_hoc,
      COALESCE((SELECT string_agg(n.ten_nganh,', ' ORDER BY n.ten_nganh) FROM dot_thuc_tap_nganh x JOIN nganh_hoc n ON n.id=x.nganh_hoc_id WHERE x.dot_thuc_tap_id=p.id),'Tất cả ngành') AS scope,
      array_agg(p.id ORDER BY p.id) AS ids,count(*)::int AS count
      FROM dot_thuc_tap p GROUP BY 1,2,3 HAVING count(*)>1 ORDER BY p.nam_hoc,p.hoc_ky`)).rows;
    const overlappingSchedules = (await client.query(`SELECT a.id AS first_id,b.id AS second_id,a.hoc_ky,a.nam_hoc,
      a.ngay_bat_dau_thuc_tap AS first_start,a.ngay_ket_thuc_thuc_tap AS first_end,
      b.ngay_bat_dau_thuc_tap AS second_start,b.ngay_ket_thuc_thuc_tap AS second_end,
      (SELECT COUNT(*)::int FROM dang_ky_thuc_tap r WHERE r.dot_thuc_tap_id=a.id) AS first_registrations,
      (SELECT COUNT(*)::int FROM dang_ky_thuc_tap r WHERE r.dot_thuc_tap_id=b.id) AS second_registrations
      FROM dot_thuc_tap a JOIN dot_thuc_tap b ON b.id>a.id AND b.hoc_ky=a.hoc_ky AND b.nam_hoc=a.nam_hoc
        AND a.ngay_bat_dau_thuc_tap<=b.ngay_ket_thuc_thuc_tap AND b.ngay_bat_dau_thuc_tap<=a.ngay_ket_thuc_thuc_tap
        AND NOT EXISTS (SELECT 1 FROM dot_thuc_tap_nganh x WHERE x.dot_thuc_tap_id=a.id)
        AND NOT EXISTS (SELECT 1 FROM dot_thuc_tap_nganh x WHERE x.dot_thuc_tap_id=b.id)
      ORDER BY a.nam_hoc,a.hoc_ky,a.id,b.id`)).rows;
    const snapshot = {
      capturedAt: new Date().toISOString(), database: identity.name, encoding: identity.encoding,
      note: 'Pre-update logical snapshot of target internship periods, their major and registration links, and target company contacts. IDs and linked data are retained.',
      periods: backupRows, companies,
    };
    let backupFile = null;
    if (apply) {
      const dir = path.join(__dirname, '../backups');
      await fs.mkdir(dir, { recursive: true });
      backupFile = path.join(dir, `periods-companies-before-${new Date().toISOString().replace(/[:.]/g, '-')}.json`);
      await fs.writeFile(backupFile, `${JSON.stringify(snapshot, null, 2)}\n`, { encoding: 'utf8', flag: 'wx' });
      await client.query('BEGIN');
      try {
        for (const plan of periodPlans) {
          if (plan.previous.hocKy !== plan.next.hocKy || plan.previous.namHoc !== plan.next.namHoc) {
            await client.query('UPDATE dot_thuc_tap SET hoc_ky=$1,nam_hoc=$2,ngay_cap_nhat=CURRENT_TIMESTAMP WHERE id=$3', [plan.next.hocKy, plan.next.namHoc, plan.id]);
          }
        }
        for (const item of missingEmailUpdates) {
          const original = companies.find(row => Number(row.id) === item.id);
          await client.query('UPDATE doanh_nghiep SET email=$1,so_dien_thoai=COALESCE(NULLIF(so_dien_thoai,\'\'),$2),ngay_cap_nhat=CURRENT_TIMESTAMP WHERE id=$3 AND email IS NOT DISTINCT FROM $4', [item.email, item.phone || null, item.id, original.email]);
        }
        const verification = (await client.query(`SELECT p.id,p.hoc_ky,p.nam_hoc,
          (SELECT COUNT(*)::int FROM dang_ky_thuc_tap d WHERE d.dot_thuc_tap_id=p.id) AS registration_count
          FROM dot_thuc_tap p ORDER BY p.id`)).rows;
        if (verification.length !== periods.length || verification.some((row, index) => String(row.id) !== String(periods[index].id) || row.hoc_ky !== periodPlans[index].next.hocKy || row.nam_hoc !== periodPlans[index].next.namHoc || row.registration_count !== periods[index].registration_count) || verification.some(row => !['Học kỳ 1','Học kỳ 2'].includes(row.hoc_ky))) throw new Error('Post-update period verification failed; transaction rolled back.');
        await client.query('COMMIT');
      } catch (error) { await client.query('ROLLBACK'); throw error; }
    }

    console.log(JSON.stringify({ mode: apply ? 'applied' : 'dry-run', database: identity.name, encoding: identity.encoding,
      periods: periodPlans, duplicateExactSchedules: duplicateSchedules, sameTermAndScopeGroups: sameTermScope, overlappingAllMajorSchedules: overlappingSchedules,
      companyContacts: companies.map(row => { const planned = companyUpdates.find(item => item.id === Number(row.id)); return { id: row.id, company: row.ten_doanh_nghiep, emailBefore: row.email, emailAfter: row.email?.trim() ? row.email : planned.email, phoneBefore: row.so_dien_thoai, phoneAfter: row.so_dien_thoai?.trim() ? row.so_dien_thoai : planned.phone || null, source: planned.email.endsWith('@example.com') ? 'test placeholder (example.com)' : 'official public contact' }; }),
      backupFile, idsAndRelationsPreserved: true, statusColumnsChanged: false }, null, 2));
  } finally { client.release(); await pool.end(); }
}

main().catch(error => { console.error(`Update stopped safely: ${error.message}`); process.exitCode = 1; });
