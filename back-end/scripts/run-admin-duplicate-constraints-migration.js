require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

async function main() {
  try {
    const identity = (await pool.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (!identity?.name || identity.encoding !== 'UTF8') throw new Error('Unexpected database identity or encoding.');
    const preflight = await pool.query(`
      SELECT
        EXISTS (SELECT 1 FROM giang_vien WHERE danh_muc_giang_vien_id IS NOT NULL GROUP BY danh_muc_giang_vien_id HAVING COUNT(*) > 1) AS duplicate_catalog_lecturer,
        EXISTS (SELECT 1 FROM can_bo_huong_dan WHERE NULLIF(btrim(email),'') IS NOT NULL GROUP BY lower(btrim(email)) HAVING COUNT(*) > 1) AS duplicate_supervisor_email,
        EXISTS (SELECT 1 FROM doanh_nghiep WHERE NULLIF(btrim(ma_so_thue),'') IS NOT NULL GROUP BY upper(replace(regexp_replace(btrim(ma_so_thue),'[[:space:]]+','','g'),'-','')) HAVING COUNT(*) > 1) AS duplicate_tax_code,
        EXISTS (
          SELECT 1 FROM doanh_nghiep a JOIN doanh_nghiep b ON a.id < b.id
          WHERE lower(regexp_replace(btrim(a.ten_doanh_nghiep),'[[:space:]]+',' ','g')) = lower(regexp_replace(btrim(b.ten_doanh_nghiep),'[[:space:]]+',' ','g'))
            AND (NULLIF(upper(replace(regexp_replace(btrim(COALESCE(a.ma_so_thue,'')),'[[:space:]]+','','g'),'-','')),'') IS NULL
              OR NULLIF(upper(replace(regexp_replace(btrim(COALESCE(b.ma_so_thue,'')),'[[:space:]]+','','g'),'-','')),'') IS NULL
              OR upper(replace(regexp_replace(btrim(COALESCE(a.ma_so_thue,'')),'[[:space:]]+','','g'),'-','')) = upper(replace(regexp_replace(btrim(COALESCE(b.ma_so_thue,'')),'[[:space:]]+','','g'),'-','')))
        ) AS duplicate_company_identity`);
    if (Object.values(preflight.rows[0]).some(Boolean)) throw new Error('Duplicate preflight failed; migration was not applied.');
    const sql = fs.readFileSync(path.join(__dirname, '../migrations/023_admin_duplicate_constraints.sql'), 'utf8');
    await pool.query(sql);
    const verified = await pool.query(`SELECT
      to_regclass('public.uq_giang_vien_danh_muc_id') IS NOT NULL AS lecturer_catalog_unique,
      to_regclass('public.uq_doanh_nghiep_ma_so_thue_normalized') IS NOT NULL AS company_tax_unique,
      to_regclass('public.uq_can_bo_huong_dan_email_lower') IS NOT NULL AS supervisor_email_unique,
      EXISTS (SELECT 1 FROM pg_trigger WHERE tgname='trg_reject_duplicate_company_name' AND NOT tgisinternal) AS company_name_trigger`);
    if (Object.values(verified.rows[0]).some(value => value !== true)) throw new Error('Migration verification failed.');
    console.log(JSON.stringify({ migration: '023_admin_duplicate_constraints', database: identity.name, preflight: preflight.rows[0], verified: verified.rows[0] }));
  } catch (error) {
    console.error('ADMIN_DUPLICATE_MIGRATION_FAILED:', error.message === 'Unexpected database identity or encoding.' || error.message === 'Duplicate preflight failed; migration was not applied.' || error.message === 'Migration verification failed.' ? error.message : error.code || 'MIGRATION_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
