require('dotenv').config();
const express = require('express');
const jwt = require('jsonwebtoken');
const pool = require('../src/config/database');
const files = require('../src/services/privateDocumentFiles');
const documents = require('../src/controllers/documentController');
const jwtConfig = require('../src/config/jwt');

async function invoke(handler, req) {
  const result = { status: 200, body: null, contents: null, filename: null };
  const res = {
    status(code) { result.status = code; return this; },
    json(body) { result.body = body; return this; },
    set() { return this; },
    attachment(name) { result.filename = name; return this; },
    send(contents) { result.contents = Buffer.from(contents); return this; },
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
      const contents = await files.read(row.path);
      if (contents.length !== Number(row.size)) throw new Error('stored form metadata mismatch');
      try { files.validate({ originalname: row.name, buffer: contents }); }
      catch { throw new Error(`invalid stored form ${row.id}`); }
    }
    const student = await pool.query("SELECT id,email FROM nguoi_dung WHERE vai_tro='SINH_VIEN' AND dang_hoat_dong=true AND COALESCE(must_change_password,false)=false ORDER BY id LIMIT 1");
    if (!student.rowCount) throw new Error('no active student account for catalog smoke test');
    const req = { user: { id: student.rows[0].id, vaiTro: 'SINH_VIEN' }, query: {} };
    const catalog = await invoke(documents.catalog, req);
    if (catalog.status !== 200 || catalog.body.data.length !== 11) throw new Error('student catalog did not return the published forms');
    const first = catalog.body.data[0];
    const firstSeed = seeded.rows.find(row => String(row.id) === String(first.id));
    const download = await invoke(documents.sharedDownload, { user: req.user, params: { kind: 'template', id: String(first.id) } });
    if (download.status !== 200 || !download.contents?.length || download.filename !== first.tenFile) throw new Error('published template download failed');
    const app = express(); app.use('/api/documents', require('../src/routes/documentRoutes'));
    const server = await new Promise(resolve => { const listener = app.listen(0, '127.0.0.1', () => resolve(listener)); });
    try {
      const token = jwt.sign({ id: student.rows[0].id, email: student.rows[0].email, vaiTro: 'SINH_VIEN' }, jwtConfig().secret, { expiresIn: '2m' });
      const response = await fetch(`http://127.0.0.1:${server.address().port}/api/documents/template/${first.id}/download`, { headers: { Authorization: `Bearer ${token}` } });
      const bytes = Buffer.from(await response.arrayBuffer());
      if (!response.ok || bytes.length !== Number(firstSeed.size)) throw new Error(`HTTP student download failed (${response.status}, ${bytes.length} bytes)`);
      files.validate({ originalname: firstSeed.name, buffer: bytes });
      console.log('PostgreSQL catalog: 11 published forms; stored files: 11 valid; authenticated student HTTP download: OK');
    } finally { await new Promise(resolve => server.close(resolve)); }
  } catch (error) {
    console.error('Reference form database check failed:', error.code || 'CHECK_FAILED', error.message);
    process.exitCode = 1;
  } finally { await pool.end(); }
})();
