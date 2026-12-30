require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const pool = require('../src/config/database');

async function main() {
  const result = await pool.query(`
    SELECT dn.id, dn.ten_doanh_nghiep, cb.id AS can_bo_id, cb.ho_ten,
           nd.email, cb.la_mac_dinh
    FROM doanh_nghiep dn
    LEFT JOIN can_bo_huong_dan cb
      ON cb.doanh_nghiep_id = dn.id AND cb.dang_hoat_dong = true
    LEFT JOIN nguoi_dung nd
      ON nd.id = cb.nguoi_dung_id AND nd.vai_tro = 'MENTOR' AND nd.dang_hoat_dong = true
    WHERE dn.dang_hoat_dong = true
    ORDER BY dn.id, cb.id
  `);
  const companies = new Map();
  for (const row of result.rows) {
    if (!companies.has(row.id)) companies.set(row.id, { id: row.id, name: row.ten_doanh_nghiep, candidates: [] });
    if (row.can_bo_id && row.email) companies.get(row.id).candidates.push({ id: row.can_bo_id, name: row.ho_ten, email: row.email, isDefault: row.la_mac_dinh });
  }
  console.log(JSON.stringify([...companies.values()], null, 2));
}

main().catch(error => { console.error('MENTOR_AUDIT_FAILED:', error.code || 'DB_ERROR'); process.exitCode = 1; }).finally(() => pool.end());
