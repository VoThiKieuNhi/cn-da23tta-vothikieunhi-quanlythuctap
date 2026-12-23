require('dotenv').config();
const fs = require('node:fs/promises');
const path = require('node:path');
const pool = require('../src/config/database');

const sources = [
  ['bao_cao_thuc_tap', 'ten_file', 'duong_dan_file'],
  ['ho_so_tai_lieu_sinh_vien', 'ten_file', 'duong_dan_file'],
  ['tai_lieu_bieu_mau', 'ten_file', 'duong_dan_file'],
  ['dang_ky_thuc_tap', 'ten_file_xac_nhan', 'duong_dan_file_xac_nhan'],
];

function repairedName(name) {
  if (typeof name !== 'string' || /�/.test(name) || !/(?:Ã|Ä|Â|áº|á»)/.test(name)) return null;
  const candidate = Buffer.from(name, 'latin1').toString('utf8');
  if (candidate === name || candidate.includes('\uFFFD') || /[\u0000-\u001f\u007f]/.test(candidate)) return null;
  if (Buffer.from(candidate, 'utf8').toString('latin1') !== name) return null;
  return candidate;
}

async function existingUpload(relativePath) {
  if (typeof relativePath !== 'string' || !/^(?:reports\/report_[1-9]\d*_\d+_[0-9a-f-]{36}\.(?:pdf|doc|docx)|private-documents\/[a-z]+_\d+_[0-9a-f-]{36}\.(?:pdf|doc|docx|jpg|jpeg|png))$/i.test(relativePath)) return false;
  try {
    const filePath = path.resolve(__dirname, '..', 'uploads', ...relativePath.split('/'));
    const stat = await fs.lstat(filePath);
    return stat.isFile() && !stat.isSymbolicLink();
  } catch (error) { if (error.code === 'ENOENT') return false; throw error; }
}

async function main() {
  const repair = process.argv.includes('--repair');
  const db = await pool.query('SELECT current_database() AS name, current_setting($1) AS encoding', ['server_encoding']);
  if (repair && db.rows[0].name !== 'quan_ly_thuc_tap') throw new Error('Refusing to repair filenames outside quan_ly_thuc_tap.');

  const candidates = [];
  const needsReview = [];
  for (const [table, nameColumn, pathColumn] of sources) {
    const result = await pool.query(`SELECT id, ${nameColumn} AS name, ${pathColumn} AS stored_path FROM ${table} WHERE ${nameColumn} IS NOT NULL`);
    for (const row of result.rows) {
      const suspicious = typeof row.name === 'string' && /(?:Ã|Ä|Â|áº|á»|�)/.test(row.name);
      if (!suspicious) continue;
      const nextName = repairedName(row.name);
      if (!nextName) {
        needsReview.push({ table, id: row.id, name: row.name, reason: 'not safely reversible' });
        continue;
      }
      if (!(await existingUpload(row.stored_path))) {
        needsReview.push({ table, id: row.id, name: row.name, reason: 'physical upload missing or path not recognized' });
        continue;
      }
      candidates.push({ table, nameColumn, pathColumn, id: row.id, oldName: row.name, newName: nextName, storedPath: row.stored_path });
    }
  }

  console.log(JSON.stringify({ database: db.rows[0].name, serverEncoding: db.rows[0].encoding, candidates: candidates.map(({ table, id, oldName, newName }) => ({ table, id, oldName, newName })), needsReview }, null, 2));
  if (!repair || candidates.length === 0) return;

  const backupDirectory = path.resolve(__dirname, '../backups');
  await fs.mkdir(backupDirectory, { recursive: true });
  const backupFile = path.join(backupDirectory, `upload-filenames-${new Date().toISOString().replace(/[:.]/g, '-')}.json`);
  const backup = { database: db.rows[0].name, createdAt: new Date().toISOString(), records: candidates };
  await fs.writeFile(backupFile, `${JSON.stringify(backup, null, 2)}\n`, { encoding: 'utf8', flag: 'wx' });

  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    for (const item of candidates) {
      const result = await client.query(`UPDATE ${item.table} SET ${item.nameColumn}=$1 WHERE id=$2 AND ${item.nameColumn}=$3 AND ${item.pathColumn}=$4`, [item.newName, item.id, item.oldName, item.storedPath]);
      if (result.rowCount !== 1) throw new Error(`Concurrent change detected for ${item.table} id=${item.id}; transaction rolled back.`);
    }
    await client.query('COMMIT');
    console.log(JSON.stringify({ repaired: candidates.length, backupFile }));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally { client.release(); }
}

main().catch(error => { console.error(`Filename repair failed: ${error.code || error.message}`); process.exitCode = 1; }).finally(() => pool.end());
