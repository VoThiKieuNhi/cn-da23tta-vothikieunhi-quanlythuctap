require('dotenv').config();
const fs = require('node:fs/promises');
const express = require('express');
const jwt = require('jsonwebtoken');
const pool = require('../src/config/database');
const files = require('../src/services/privateDocumentFiles');
const documents = require('../src/controllers/documentController');
const jwtConfig = require('../src/config/jwt');

async function invoke(handler, req) {
  const result = { status: 200, body: null, download: null };
  const res = {
    status(code) { result.status = code; return this; },
    json(body) { result.body = body; return this; },
    set() { return this; },
    download(file, name) { result.download = { file, name }; return this; },
  };
  await handler(req, res);
  return result;
}

(async () => {
  try {
    const seeded = await pool.query(`SELECT id,ten_file AS name,duong_dan_file AS path,kich_thuoc_bytes AS size,cong_bo
      FROM tai_lieu_bieu_mau WHERE ma_seed LIKE 'DEMO_FORM_%' ORDER BY ma_seed`);
    if (seeded.rowCount !== 11 || seeded.rows.some(row => !row.cong_bo)) throw new Error('expected 11 published forms');
    for (const row of seeded.rows) {
      const path = await files.resolve(row.path);
      const stat = await fs.stat(path);
      if (!stat.isFile() || stat.size !== Number(row.size)) throw new Error('stored form metadata mismatch');
      files.validate({ originalname: row.name, buffer: await fs.readFile(path) });
    }
    const student = await pool.query("SELECT id,email FROM nguoi_dung WHERE vai_tro='SINH_VIEN' AND dang_hoat_dong=true ORDER BY id LIMIT 1");
    if (!student.rowCount) throw new Error('no active student account for catalog smoke test');
    const req = { user: { id: student.rows[0].id, vaiTro: 'SINH_VIEN' }, query: {} };
    const catalog = await invoke(documents.catalog, req);
    if (catalog.status !== 200 || catalog.body.data.length !== 11) throw new Error('student catalog did not return the published forms');
    const first = catalog.body.data[0];
    const firstSeed = seeded.rows.find(row => String(row.id) === String(first.id));
    const download = await invoke(documents.sharedDownload, { user: req.user, params: { kind: 'template', id: String(first.id) } });
    if (download.status !== 200 || !download.download || !(await fs.stat(download.download.file)).isFile()) throw new Error('published template download failed');
    const app = express(); app.use('/api/documents', require('../src/routes/documentRoutes'));
    const server = await new Promise(resolve => { const listener = app.listen(0, '127.0.0.1', () => resolve(listener)); });
    try {
      const token = jwt.sign({ id: student.rows[0].id, email: student.rows[0].email, vaiTro: 'SINH_VIEN' }, jwtConfig().secret, { expiresIn: '2m' });
      const response = await fetch(`http://127.0.0.1:${server.address().port}/api/documents/template/${first.id}/download`, { headers: { Authorization: `Bearer ${token}` } });
      const bytes = Buffer.from(await response.arrayBuffer());
      files.validate({ originalname: firstSeed.name, buffer: bytes });
      if (!response.ok || bytes.length !== Number(firstSeed.size)) throw new Error('HTTP student download bytes did not match database file metadata');
      console.log('PostgreSQL catalog: 11 published forms; stored files: 11 valid; authenticated student HTTP download: OK');
    } finally { await new Promise(resolve => server.close(resolve)); }
  } catch (error) {
    console.error('Reference form database check failed:', error.code || 'CHECK_FAILED', error.message);
    process.exitCode = 1;
  } finally { await pool.end(); }
})();
