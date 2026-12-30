require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    const identity = (await pool.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (identity?.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') throw new Error('Unexpected database identity or encoding.');
    const preflight = await pool.query(`
      SELECT COUNT(*)::int AS mismatched_company_links
      FROM dang_ky_thuc_tap dk
      JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
      WHERE dk.can_bo_huong_dan_id IS NOT NULL
        AND (dk.doanh_nghiep_id IS NULL OR cb.doanh_nghiep_id<>dk.doanh_nghiep_id)`);
    if (preflight.rows[0].mismatched_company_links !== 0) throw new Error('Cross-company Mentor assignments exist; migration was not applied.');
    const sql = fs.readFileSync(path.join(__dirname, '../migrations/025_mentor_company_integrity.sql'), 'utf8');
    await pool.query(sql);
    const verified = await pool.query(`
      SELECT
        EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid='public.dang_ky_thuc_tap'::regclass AND conname='fk_dang_ky_can_bo_same_company' AND convalidated) AS composite_foreign_key,
        EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='trg_validate_registration_company_mentor' AND NOT tgisinternal) AS active_mentor_trigger,
        to_regclass('public.uq_can_bo_huong_dan_id_company') IS NOT NULL AS mentor_company_unique_index,
        (SELECT COUNT(*)::int FROM dang_ky_thuc_tap dk JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id WHERE dk.can_bo_huong_dan_id IS NOT NULL AND (dk.doanh_nghiep_id IS NULL OR cb.doanh_nghiep_id<>dk.doanh_nghiep_id)) AS remaining_mismatches`);
    if (!verified.rows[0].composite_foreign_key || !verified.rows[0].active_mentor_trigger || !verified.rows[0].mentor_company_unique_index || verified.rows[0].remaining_mismatches !== 0) throw new Error('Migration verification failed.');
    console.log(JSON.stringify({ migration: '025_mentor_company_integrity', database: identity.name, preflight: preflight.rows[0], verified: verified.rows[0] }));
  } catch (error) {
    const known = ['Unexpected database identity or encoding.', 'Cross-company Mentor assignments exist; migration was not applied.', 'Migration verification failed.'];
    console.error('MENTOR_COMPANY_INTEGRITY_MIGRATION_FAILED:', known.includes(error.message) ? error.message : error.code || 'MIGRATION_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
