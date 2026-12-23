require('dotenv').config();
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    const duplicates = await pool.query(`
      SELECT lower(email) FROM nguoi_dung
      GROUP BY lower(email) HAVING count(*)>1 LIMIT 1
    `);
    if (duplicates.rowCount) throw new Error('DUPLICATE_EMAILS');
    const violations = await pool.query(`
      SELECT id FROM nguoi_dung
      WHERE (vai_tro='SINH_VIEN' AND lower(email) NOT LIKE '%@st.tvu.edu.vn')
        OR (vai_tro IN ('ADMIN','GIANG_VIEN') AND lower(email) NOT LIKE '%@tvu.edu.vn')
      LIMIT 1
    `);
    if (violations.rowCount) throw new Error('ROLE_EMAIL_VIOLATION');
    const sql = fs.readFileSync(path.join(__dirname, '../migrations/017_role_email_policy.sql'), 'utf8');
    await pool.query(sql);
    const check = await pool.query(`
      SELECT conname FROM pg_constraint
      WHERE conrelid='nguoi_dung'::regclass AND conname='ck_nguoi_dung_email_role' AND convalidated
    `);
    const index = await pool.query(`SELECT to_regclass('public.uq_nguoi_dung_email_lower') AS name`);
    if (!check.rowCount || !index.rows[0].name) throw new Error('MIGRATION_VERIFY_FAILED');
    console.log('Migration 017 applied and verified.');
  } catch (error) {
    console.error('Migration 017 failed:', ['DUPLICATE_EMAILS','ROLE_EMAIL_VIOLATION','MIGRATION_VERIFY_FAILED'].includes(error.message) ? error.message : error.code || 'MIGRATION_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
