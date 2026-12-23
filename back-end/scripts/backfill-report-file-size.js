require('dotenv').config();
const fs = require('node:fs/promises');
const pool = require('../src/config/database');
const files = require('../src/services/reportFiles');

async function main() {
  let updated = 0, unavailable = 0;
  try {
    const rows = await pool.query(`SELECT id,duong_dan_file AS path FROM bao_cao_thuc_tap
      WHERE kich_thuoc_bytes IS NULL AND duong_dan_file IS NOT NULL ORDER BY id`);
    for (const row of rows.rows) {
      try {
        const target = await files.resolveFile(row.path);
        const stat = await fs.stat(target);
        if (!stat.isFile() || stat.size <= 0) { unavailable += 1; continue; }
        const result = await pool.query(`UPDATE bao_cao_thuc_tap SET kich_thuoc_bytes=$1
          WHERE id=$2 AND duong_dan_file=$3 AND kich_thuoc_bytes IS NULL`, [stat.size, row.id, row.path]);
        updated += result.rowCount;
      } catch (error) {
        if (error.code !== 'ENOENT') console.error('Report size metadata left unchanged for an inaccessible file.');
        unavailable += 1;
      }
    }
    console.log(`Report file sizes measured from stored files: ${updated} updated, ${unavailable} unavailable; no estimates written.`);
  } catch (error) {
    console.error('Report file size backfill failed:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'BACKFILL_ERROR');
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
