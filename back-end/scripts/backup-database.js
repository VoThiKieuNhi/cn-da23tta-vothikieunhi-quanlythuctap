require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const pool = require('../src/config/database');

async function main() {
  const identity = (await pool.query('SELECT current_database() AS name')).rows[0];
  if (identity.name !== 'quan_ly_thuc_tap') throw new Error('Database identity did not match; backup stopped.');
  const executable = process.env.PG_DUMP_PATH || 'C:\\Program Files\\PostgreSQL\\17\\bin\\pg_dump.exe';
  if (!fs.existsSync(executable)) throw new Error('pg_dump was not found; backup stopped.');
  const directory = path.resolve(__dirname, '../backups');
  fs.mkdirSync(directory, { recursive: true });
  const stamp = new Date().toISOString().replace(/[:.]/g, '-');
  const output = path.join(directory, `before-account-password-refresh-${stamp}.dump`);
  const result = spawnSync(executable, ['--format=custom', '--no-password', '--host', process.env.DB_HOST || '127.0.0.1', '--port', process.env.DB_PORT || '5432', '--username', process.env.DB_USER || '', '--dbname', identity.name, '--file', output], {
    env: { ...process.env, PGPASSWORD: process.env.DB_PASSWORD || '' },
    encoding: 'utf8',
    windowsHide: true,
  });
  if (result.status !== 0) {
    fs.rmSync(output, { force: true });
    throw new Error(`pg_dump failed${result.status == null ? '' : ` (${result.status})`}.`);
  }
  const stat = fs.statSync(output);
  if (stat.size < 1024) throw new Error('Backup file was unexpectedly small.');
  console.log(JSON.stringify({ database: identity.name, backup: output, bytes: stat.size, credentialsLogged: false }));
}

main().catch(error => { console.error('DATABASE_BACKUP_FAILED:', error.message); process.exitCode = 1; }).finally(() => pool.end());
