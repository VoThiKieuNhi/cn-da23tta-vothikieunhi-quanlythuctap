require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const pool = require('../src/config/database');

const selections = [
  { companyId: 13, mentorId: 17 },
  { companyId: 14, mentorId: 18 },
  { companyId: 15, mentorId: 19 },
  { companyId: 16, mentorId: 20 },
  { companyId: 17, mentorId: 21 },
];

async function main() {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const identity = (await client.query('SELECT current_database() AS name')).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap') throw new Error('Unexpected database; no changes made.');

    const checked = await client.query(`
      SELECT dn.id AS company_id, dn.ten_doanh_nghiep, dn.dang_hoat_dong AS company_active,
             cb.id AS mentor_id, cb.ho_ten, cb.email, cb.dang_hoat_dong AS mentor_active,
             nd.vai_tro, nd.dang_hoat_dong AS account_active,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d WHERE d.can_bo_huong_dan_id=cb.id) AS registrations,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d JOIN tien_do_thuc_tap t ON t.dang_ky_thuc_tap_id=d.id WHERE d.can_bo_huong_dan_id=cb.id) AS progress_entries,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d JOIN bao_cao_thuc_tap b ON b.dang_ky_thuc_tap_id=d.id WHERE d.can_bo_huong_dan_id=cb.id) AS reports,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d JOIN danh_gia_mentor e ON e.dang_ky_thuc_tap_id=d.id WHERE d.can_bo_huong_dan_id=cb.id) AS evaluations
      FROM can_bo_huong_dan cb
      JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id
      JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id
      WHERE (dn.id,cb.id) IN (VALUES (13,17),(14,18),(15,19),(16,20),(17,21))
      ORDER BY dn.id
      FOR UPDATE OF cb,nd
    `);
    if (checked.rows.length !== selections.length) throw new Error('One or more selected mentor profiles are missing; no changes made.');
    for (const target of selections) {
      const row = checked.rows.find(item => Number(item.company_id) === target.companyId && Number(item.mentor_id) === target.mentorId);
      if (!row || !row.company_active || !row.mentor_active || !row.account_active || row.vai_tro !== 'MENTOR') {
        throw new Error(`Selected mentor ${target.mentorId} is not an active MENTOR in company ${target.companyId}; no changes made.`);
      }
    }

    if (process.argv.includes('--apply')) {
      for (const target of selections) {
        await client.query('UPDATE can_bo_huong_dan SET la_mac_dinh=(id=$1) WHERE doanh_nghiep_id=$2', [target.mentorId, target.companyId]);
      }
    }
    const verified = await client.query(`
      SELECT dn.id AS company_id,dn.ten_doanh_nghiep,cb.id AS default_mentor_id,cb.ho_ten,cb.email,
             cb.dang_hoat_dong AS mentor_active,nd.dang_hoat_dong AS account_active,nd.vai_tro,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d WHERE d.can_bo_huong_dan_id=cb.id) AS registrations,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d JOIN tien_do_thuc_tap t ON t.dang_ky_thuc_tap_id=d.id WHERE d.can_bo_huong_dan_id=cb.id) AS progress_entries,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d JOIN bao_cao_thuc_tap b ON b.dang_ky_thuc_tap_id=d.id WHERE d.can_bo_huong_dan_id=cb.id) AS reports,
             (SELECT COUNT(*) FROM dang_ky_thuc_tap d JOIN danh_gia_mentor e ON e.dang_ky_thuc_tap_id=d.id WHERE d.can_bo_huong_dan_id=cb.id) AS evaluations
      FROM doanh_nghiep dn JOIN can_bo_huong_dan cb ON cb.doanh_nghiep_id=dn.id AND cb.la_mac_dinh=true
      JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id
      WHERE dn.id=ANY($1::int[]) ORDER BY dn.id
    `, [selections.map(item => item.companyId)]);
    if (process.argv.includes('--apply') && verified.rows.length !== selections.length) throw new Error('Default verification failed; transaction rolled back.');
    if (process.argv.includes('--apply')) await client.query('COMMIT');
    else await client.query('ROLLBACK');
    console.log(JSON.stringify({ database: identity.name, applied: process.argv.includes('--apply'), selections: checked.rows, verifiedDefaults: verified.rows }, null, 2));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    console.error('DEFAULT_MENTOR_SELECTION_FAILED:', error.message);
    process.exitCode = 1;
  } finally {
    client.release();
    await pool.end();
  }
}

main();
