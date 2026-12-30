const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const path = require('node:path');
const express = require('express');
const files = require('../src/services/privateDocumentFiles');
const upload = require('../src/middleware/privateDocumentUpload');

test('private document uploads validate extension, size, content signature and safe storage paths', async () => {
  const pdf = { originalname: '../Giấy tiếp nhận.pdf', buffer: Buffer.from('%PDF-1.4\nprivate demo') };
  assert.equal(files.validate(pdf), '.pdf');
  assert.throws(() => files.validate({ ...pdf, originalname: 'fake.pdf', buffer: Buffer.from('not a PDF') }), { status: 400 });
  assert.throws(() => files.validate({ ...pdf, originalname: 'payload.exe' }), { status: 400 });
  assert.throws(() => files.validate({ ...pdf, buffer: Buffer.alloc(files.MAX_SIZE + 1, 1) }), { status: 413 });

  const docx = Buffer.concat([Buffer.from('504b0304', 'hex'), Buffer.from('docx [Content_Types].xml')]);
  assert.equal(files.validate({ originalname: 'template.docx', buffer: docx }), '.docx');
  assert.throws(() => files.validate({ originalname: 'broken.docx', buffer: Buffer.from('PK\u0003\u0004missing package parts') }), { status: 400 });

  const saved = await files.save(pdf, 'submission');
  try {
    assert.match(saved.path, /^private-documents\/submission_\d+_[0-9a-f-]{36}\.pdf$/);
    assert.equal(saved.name, 'Giấy tiếp nhận.pdf');
    assert.ok(path.isAbsolute(await files.resolve(saved.path)));
    await assert.rejects(files.resolve('../acceptance.pdf'), { status: 400 });
  } finally { await files.cleanup(saved.path); }
});

test('private multipart upload and download preserve Vietnamese filename as UTF-8', async t => {
  const app = express();
  let saved;
  app.post('/upload', upload, async (req, res) => {
    saved = await files.save(req.file, 'submission');
    res.json(saved);
  });
  app.get('/download', async (_req, res) => {
    const target = await files.resolve(saved.path);
    res.download(target, saved.name);
  });
  const server = app.listen(0, '127.0.0.1');
  await new Promise(resolve => server.once('listening', resolve));
  t.after(async () => {
    await new Promise(resolve => server.close(resolve));
    server.closeAllConnections();
    if (saved) await files.cleanup(saved.path);
  });

  const body = new FormData();
  body.append('file', new Blob([Buffer.from('%PDF-1.4\nfile')], { type: 'application/pdf' }), 'Báo cáo thực tập.pdf');
  const base = `http://127.0.0.1:${server.address().port}`;
  const uploaded = await fetch(`${base}/upload`, { method: 'POST', body });
  assert.equal(uploaded.status, 200);
  const metadata = await uploaded.json();
  assert.equal(metadata.name, 'Báo cáo thực tập.pdf');
  assert.match(metadata.path, /^private-documents\/submission_/);

  const downloaded = await fetch(`${base}/download`);
  assert.equal(downloaded.status, 200);
  assert.match(downloaded.headers.get('content-disposition'), /filename\*=UTF-8''B%C3%A1o%20c%C3%A1o%20th%E1%BB%B1c%20t%E1%BA%ADp\.pdf/);
  assert.deepEqual(Buffer.from(await downloaded.arrayBuffer()), Buffer.from('%PDF-1.4\nfile'));
});

test('reference-form seed contains eleven editable Word files accepted by the private-document pipeline', async () => {
  const directory = path.join(__dirname, '../seeds/document-templates');
  const names = (await fs.readdir(directory)).filter(name => name.endsWith('.docx')).sort();
  assert.equal(names.length, 11);
  for (const name of names) {
    const buffer = await fs.readFile(path.join(directory, name));
    assert.equal(files.validate({ originalname: name, buffer }), '.docx', name);
    assert.ok(buffer.length > 1500, `${name} should contain a substantive Word document`);
  }
});

test('restored demo document aliases download only the matching tracked template files', async () => {
  const directory = path.join(__dirname, '../seeds/document-templates');
  const names = (await fs.readdir(directory)).filter(name => name.endsWith('.docx')).sort();
  assert.equal(names.length, 11);
  for (let index = 0; index < names.length; index++) {
    const alias = `demo/forms/form-${index + 1}.docx`;
    assert.deepEqual(await files.read(alias), await fs.readFile(path.join(directory, names[index])));
    await assert.rejects(files.resolve(alias), { status: 400 });
  }
  await assert.rejects(files.read('demo/forms/form-12.docx'), { status: 400 });
  await assert.rejects(files.read('demo/forms/../form-1.docx'), { status: 400 });
});
