require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    const sql = fs.readFileSync(path.join(__dirname, '../migrations/019_account_onboarding_and_login_protection.sql'), 'utf8');
    await pool.query(sql);
    const result = await pool.query(`SELECT
      EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=current_schema() AND table_name='giang_vien' AND column_name='ngay_sinh') AS lecturer_birth_date,
      EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=current_schema() AND table_name='nguoi_dung' AND column_name='must_change_password') AS onboarding_flag,
      EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=current_schema() AND table_name='nguoi_dung' AND column_name='login_locked_until') AS login_lock`);
    if (!result.rows[0].lecturer_birth_date || !result.rows[0].onboarding_flag || !result.rows[0].login_lock) throw new Error('MIGRATION_VERIFY_FAILED');
    console.log('Migration 019 applied and verified.');
  } catch (error) {
    console.error('Migration 019 failed:', error.message === 'MIGRATION_VERIFY_FAILED' ? error.message : error.code || 'MIGRATION_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}
main();
