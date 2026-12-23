require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    const duplicates = await pool.query(`SELECT 1 FROM dot_thuc_tap
      GROUP BY hoc_ky,nam_hoc,ngay_bat_dau_thuc_tap,ngay_ket_thuc_thuc_tap HAVING COUNT(*)>1 LIMIT 1`);
    if (duplicates.rowCount) throw new Error('DUPLICATE_PERIOD_SCHEDULE');
    const sql = fs.readFileSync(path.join(__dirname, '../migrations/018_period_schedule_uniqueness.sql'), 'utf8');
    await pool.query(sql);
    const result = await pool.query(`SELECT conname,pg_get_constraintdef(oid) AS definition
      FROM pg_constraint WHERE conrelid='dot_thuc_tap'::regclass AND conname='uq_dot_thuc_tap_schedule'`);
    if (!result.rowCount || !result.rows[0].definition.includes('ngay_bat_dau_thuc_tap')) throw new Error('MIGRATION_VERIFY_FAILED');
    console.log('Migration 018 applied and verified. Internship periods are unique by semester, school year, and exact date range.');
  } catch (error) {
    console.error('Migration 018 failed:', ['DUPLICATE_PERIOD_SCHEDULE','MIGRATION_VERIFY_FAILED'].includes(error.message) ? error.message : error.code || 'MIGRATION_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}
main();
