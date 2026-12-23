const test = require('node:test');
const assert = require('node:assert/strict');
const { lecturerDefinitions, mentorDefinitions, sampleStudentName, sampleStudentPhone, sampleFullName } = require('../scripts/realistic-sample-profiles');

test('sample identities use natural names, unique non-sequential phones and reserved mentor test emails', () => {
  const names = Array.from({ length: 100 }, (_, index) => sampleStudentName(index));
  const phones = Array.from({ length: 100 }, (_, index) => sampleStudentPhone(index));
  assert.equal(new Set(names).size, 100);
  assert.equal(new Set(phones).size, 100);
  assert.ok(names.every(name => !/^(Sinh viên|Giảng viên)\s+\d+/i.test(name)));
  assert.ok(phones.every(phone => /^0\d{9}$/.test(phone)));
  assert.ok(phones.some((phone, index) => index > 0 && Number(phone) !== Number(phones[index - 1]) + 1));
  assert.equal(mentorDefinitions.length, 20);
  assert.equal(new Set(mentorDefinitions.map(item => item.email)).size, 20);
  assert.ok(mentorDefinitions.every(item => /^[a-z]+(?:\.[a-z]+)+@mentor\.example\.test$/.test(item.email)));
  assert.ok(mentorDefinitions.every(item => item.sourceEmail.includes('mentor.seed.')));
  const completeSampleNames = [
    ...Array.from({ length: 120 }, (_, index) => sampleStudentName(index, index % 3 === 1 ? 'NU' : 'NAM')),
    ...Array.from({ length: 20 }, (_, index) => sampleFullName(120 + index, index % 3 === 1 ? 'NU' : 'NAM')),
    ...lecturerDefinitions.map(item => item.name),
    ...mentorDefinitions.map(item => item.name),
  ];
  assert.equal(completeSampleNames.length, 175);
  assert.equal(new Set(completeSampleNames).size, completeSampleNames.length);
  assert.equal(new Set(lecturerDefinitions.map(item => item.email)).size, lecturerDefinitions.length);
  assert.ok(lecturerDefinitions.every(item => /^[a-z]+@tvu\.edu\.vn$/.test(item.email)));
  assert.ok(completeSampleNames.some(name => name.startsWith('Thạch ')));
  assert.ok(completeSampleNames.some(name => name.startsWith('Kim ')));
  assert.ok(completeSampleNames.some(name => name.startsWith('Sơn ')));
});
