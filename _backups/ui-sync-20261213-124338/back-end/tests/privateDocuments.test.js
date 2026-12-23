const { test } = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const files = require('../src/services/privateDocumentFiles');

test('private document uploads validate extension, size, content signature and safe storage paths', async () => {
  const pdf = { originalname: '../acceptance.pdf', buffer: Buffer.from('%PDF-1.4\nprivate demo') };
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
    assert.equal(saved.name, 'acceptance.pdf');
    assert.ok(path.isAbsolute(await files.resolve(saved.path)));
    await assert.rejects(files.resolve('../acceptance.pdf'), { status: 400 });
  } finally { await files.cleanup(saved.path); }
});
