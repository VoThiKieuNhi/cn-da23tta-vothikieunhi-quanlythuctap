const { test } = require('node:test');
const assert = require('node:assert/strict');
const uploadedFilename = require('../src/utils/uploadedFilename');

test('uploaded display filename preserves UTF-8 names, extension, and blocks client paths', () => {
  assert.equal(uploadedFilename('Báo cáo thực tập.docx'), 'Báo cáo thực tập.docx');
  assert.equal(uploadedFilename('C:\\fakepath\\Giấy tiếp nhận.PDF'), 'Giấy tiếp nhận.PDF');
  assert.equal(uploadedFilename('../hồ sơ\u0000.png'), 'hồ sơ.png');
  assert.equal(uploadedFilename(''), 'tai-lieu');
  const longName = `${'ế'.repeat(300)}.docx`;
  assert.equal(uploadedFilename(longName).endsWith('.docx'), true);
  assert.equal(Array.from(uploadedFilename(longName)).length, 255);
});
