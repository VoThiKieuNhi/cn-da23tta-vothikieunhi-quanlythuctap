require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    const identity = (await pool.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') throw new Error('Unexpected database identity or encoding.');
    const sql = fs.readFileSync(path.join(__dirname, '../migrations/020_optional_password_change.sql'), 'utf8');
    await pool.query(sql);
    const result = (await pool.query(`SELECT COUNT(*) FILTER (WHERE must_change_password) AS required_accounts,
      COUNT(*) AS total_accounts FROM nguoi_dung`)).rows[0];
    if (Number(result.required_accounts) !== 0) throw new Error('Legacy password-change flags remain enabled.');
    console.log(JSON.stringify({ migration: '020_optional_password_change', database: identity.name, totalAccounts: Number(result.total_accounts), requiredAccounts: 0 }));
  } catch (error) {
    console.error('OPTIONAL_PASSWORD_CHANGE_MIGRATION_FAILED:', error.message === 'Unexpected database identity or encoding.' ? error.message : error.code || error.message);
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
