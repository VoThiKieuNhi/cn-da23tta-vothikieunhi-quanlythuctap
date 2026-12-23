require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs = require('node:fs');
const path = require('node:path');
const pool = require('../src/config/database');

function requireHostedOptIn() {
  if (process.env.HOSTED_DEMO_SEED !== 'true' || !process.env.DATABASE_URL) throw new Error('Set HOSTED_DEMO_SEED=true with a cloud DATABASE_URL.');
  const host = new URL(process.env.DATABASE_URL).hostname.toLowerCase();
  if (!host || ['localhost', '127.0.0.1', '::1'].includes(host)) throw new Error('Hosted reference seed refuses local database hosts.');
}

async function seedPublicReference() {
  const dryRun = process.argv.includes('--dry-run');
  if (!dryRun) requireHostedOptIn();
  const sqlPath = path.join(__dirname, '../seeds/tvu_reference_seed.sql');
  const statements = fs.readFileSync(sqlPath, 'utf8').split(/\r?\n/)
    .filter(line => /^INSERT INTO (nganh_hoc|lop_hoc|ma_mssv_nganh)\s/.test(line));
  if (statements.length < 100) throw new Error('Reference SQL did not contain the expected public catalog data.');
  if (dryRun) {
    console.log(`Dry run: ${statements.length} statements for study-program, class and MSSV reference tables; no rows imported.`);
    return;
  }
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    await client.query(statements.join('\n'));
    const result = await client.query(`SELECT COUNT(*)::int AS combinations
      FROM nganh_hoc n JOIN lop_hoc l ON l.nganh_id=n.id AND l.dang_hoat_dong
      JOIN ma_mssv_nganh m ON m.nganh_id=n.id AND m.khoa_nhap_hoc=l.khoa_nhap_hoc AND m.xac_minh
      WHERE n.dang_hoat_dong AND m.prefix_mssv ~ '^[0-9]{4}$'`);
    if (result.rows[0].combinations < 100) throw new Error('Fewer than 100 verified major/class/MSSV reference combinations are available.');
    await client.query('COMMIT');
    console.log(`Public catalog seeded (${result.rows[0].combinations} verified combinations). No accounts or faculty directory entries were imported.`);
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally { client.release(); }
}

if (require.main === module) seedPublicReference().catch(error => {
  console.error(error.message || 'Reference seed failed.');
  process.exitCode = 1;
}).finally(() => pool.end());

module.exports = { requireHostedOptIn, seedPublicReference };
