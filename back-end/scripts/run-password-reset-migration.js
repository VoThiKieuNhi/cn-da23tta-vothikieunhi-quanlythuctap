require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    const identity = (await pool.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (!identity?.name || identity.encoding !== 'UTF8') throw new Error('Unexpected database identity or encoding.');
    const sql = fs.readFileSync(path.join(__dirname, '../migrations/021_password_reset_requests.sql'), 'utf8');
    await pool.query(sql);
    const notificationSql = fs.readFileSync(path.join(__dirname, '../migrations/022_admin_password_reset_notifications.sql'), 'utf8');
    await pool.query(notificationSql);
    const check = await pool.query(`SELECT to_regclass('public.password_reset_requests') AS table_name,
      EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='nguoi_dung' AND column_name='must_change_password') AS has_change_flag`);
    if (!check.rows[0]?.table_name || !check.rows[0]?.has_change_flag) throw new Error('Migration verification failed.');
    const notificationCheck = await pool.query(`SELECT pg_get_constraintdef(oid) AS definition FROM pg_constraint WHERE conname='thong_bao_admin_da_doc_loai_check'`);
    if (!notificationCheck.rows[0]?.definition?.includes('PASSWORD_RESET_REQUEST')) throw new Error('Migration verification failed.');
    console.log(JSON.stringify({ migrations: ['021_password_reset_requests', '022_admin_password_reset_notifications'], database: identity.name, verified: true }));
  } catch (error) {
    console.error('PASSWORD_RESET_MIGRATION_FAILED:', error.message === 'Unexpected database identity or encoding.' || error.message === 'Migration verification failed.' ? error.message : error.code || 'MIGRATION_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
