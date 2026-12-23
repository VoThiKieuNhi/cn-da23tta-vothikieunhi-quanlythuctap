require('dotenv').config();
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  const sql = fs.readFileSync(path.join(__dirname, '../migrations/016_report_file_size.sql'), 'utf8');
  try {
    await pool.query(sql);
    const result = await pool.query(`SELECT column_name FROM information_schema.columns WHERE table_schema='public' AND table_name='bao_cao_thuc_tap' AND column_name='kich_thuoc_bytes'`);
    if (!result.rowCount) throw new Error('report file size column missing after migration');
    console.log('Migration 016 verified: bao_cao_thuc_tap.kich_thuoc_bytes is available.');
  } catch (error) {
    console.error('Migration 016 failed:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'MIGRATION_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
