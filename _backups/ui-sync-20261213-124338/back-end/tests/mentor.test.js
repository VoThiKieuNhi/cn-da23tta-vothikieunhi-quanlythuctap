const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const express = require('express');
const jwt = require('jsonwebtoken');

process.env.JWT_SECRET = crypto.randomBytes(48).toString('hex');
const calls = [];
let server;
const mentor = { id: '6', active: true, status: 'DANG_THUC_TAP' };
const client = {
  async query(sql, params = []) {
    calls.push({ sql, params });
    if (sql.startsWith('/* session */')) return { rows: [{ id: params[0], email: 'mentor@company.test', vai_tro: params[1] }] };
    if (sql === 'BEGIN' || sql === 'COMMIT' || sql === 'ROLLBACK') return { rows: [] };
    if (sql.includes('JOIN can_bo_huong_dan mentorAssigned')) {
      if (params[0] === '6' && params[1] === '9') return { rows: [{ registrationId: '9', canBoHuongDanId: '12', mentorActive: mentor.active, trangThai: mentor.status }] };
      return { rows: [] };
    }
    if (sql.includes('FROM danh_gia_mentor WHERE dang_ky_thuc_tap_id=$1 AND can_bo_huong_dan_id=$2 FOR UPDATE')) return { rows: [] };
    if (sql.startsWith('SELECT id, so_tuan AS')) return { rows: [{ id: '15', soTuan: 1, tieuDe: 'Week one', noiDung: 'Progress', nhanXetGiangVien: 'Lecturer note', nhanXetMentor: null }] };
    if (sql.startsWith('UPDATE tien_do_thuc_tap SET nhan_xet_mentor=')) return { rows: [{ id: params[2], nhanXetMentor: params[0], ngayNhanXetMentor: '2026-12-05' }] };
    if (sql.startsWith('INSERT INTO danh_gia_mentor')) return { rows: [{ assessmentId: '45', trangThai: params[3], congBo: false, ngayGui: params[3] === 'SUBMITTED' ? '2026-12-05' : null }] };
    if (sql.startsWith('SELECT') && (sql.includes('FROM danh_gia_mentor') || sql.includes('FROM dang_ky_thuc_tap'))) return { rows: [] };
    throw new Error(`Unexpected SQL: ${sql}`);
  },
  release() {},
};
const db = { ...client, async connect() { return client; } };
const dbPath = require.resolve('../src/config/database');
require.cache[dbPath] = { id: dbPath, filename: dbPath, loaded: true, exports: db };

before(async () => {
  const app = express();
  app.use(express.json());
  app.use('/api/mentor', require('../src/routes/mentorRoutes'));
  app.use('/api/lecturer', require('../src/routes/lecturerRoutes'));
  app.use('/api/student', require('../src/routes/studentRoutes'));
  server = await new Promise(resolve => {
    const instance = app.listen(0, '127.0.0.1', () => resolve(instance));
  });
});
after(() => { server.close(); server.closeAllConnections(); });

async function request(path, method = 'GET', body, role = 'MENTOR', user = '6') {
  const headers = { 'Content-Type': 'application/json' };
  if (role) headers.Authorization = `Bearer ${jwt.sign({ id: user, email: 'test@company.test', vaiTro: role }, process.env.JWT_SECRET, { expiresIn: '1m' })}`;
  const response = await fetch(`http://127.0.0.1:${server.address().port}/api${path}`, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
  return { status: response.status, body: await response.json() };
}

const partial = { chuyenCan: 8 };
const complete = { chuyenCan: 8, thaiDoLamViec: 8, tinhThanTrachNhiem: 8, kyNangChuyenMon: 8, kyNangGiaoTiep: 8, lamViecNhom: 8, hoanThanhCongViec: 8 };

test('Mentor assessment authorization, drafts, final submission, history and published visibility', async t => {
  await t.test('only Mentor routes accept the Mentor role and forged registration IDs are hidden', async () => {
    calls.length = 0;
    assert.equal((await request('/mentor/students', 'GET', undefined, 'SINH_VIEN')).status, 403);
    assert.equal((await request('/mentor/students/999/evaluation')).status, 404);
    assert.equal((await request('/mentor/students', 'GET', undefined, null)).status, 401);
  });

  await t.test('draft can be incomplete; SQL only updates assessment for the current mentor', async () => {
    calls.length = 0;
    const response = await request('/mentor/students/9/evaluation', 'PUT', partial);
    assert.equal(response.status, 200);
    assert.equal(response.body.data.trangThai, 'DRAFT');
    const insert = calls.find(call => call.sql.startsWith('INSERT INTO danh_gia_mentor'));
    assert.ok(insert);
    assert.equal(insert.params[1], '12');
    assert.doesNotMatch(insert.sql, /ON CONFLICT/);
  });

  await t.test('mentor progress read and comments are isolated from lecturer notes and owned registration', async () => {
    calls.length = 0;
    const progress = await request('/mentor/students/9/progress');
    assert.equal(progress.status, 200);
    assert.equal(progress.body.data.progress[0].nhanXetGiangVien, 'Lecturer note');
    assert.equal(progress.body.data.progress[0].nhanXetMentor, null);
    const saved = await request('/mentor/students/9/progress/15/comment', 'PUT', { nhanXet: 'Good progress' });
    assert.equal(saved.status, 200);
    assert.equal(saved.body.data.nhanXetMentor, 'Good progress');
    const update = calls.find(call => call.sql.startsWith('UPDATE tien_do_thuc_tap SET nhan_xet_mentor='));
    assert.match(update.sql, /WHERE id=\$3 AND dang_ky_thuc_tap_id=\$4/);
    assert.equal((await request('/mentor/students/9/progress/15/comment', 'PUT', { nhanXet: ' ' })).status, 400);
    assert.equal((await request('/mentor/students/9/progress/15/comment', 'PUT', { nhanXet: 'No' }, 'MENTOR', '7')).status, 404);
  });

  await t.test('official submission requires every criterion and validates scores from zero to ten', async () => {
    calls.length = 0;
    assert.equal((await request('/mentor/students/9/evaluation', 'POST', partial)).status, 400);
    assert.equal(calls.filter(call => !call.sql.startsWith('/* session */')).length, 0);
    for (const score of [-0.1, 10.1, '8', NaN]) {
      assert.equal((await request('/mentor/students/9/evaluation', 'POST', { ...complete, chuyenCan: score })).status, 400);
    }
    const response = await request('/mentor/students/9/evaluation', 'POST', { ...complete, chuyenCan: 0 });
    assert.equal(response.status, 200);
    assert.equal(response.body.data.trangThai, 'SUBMITTED');
  });

  await t.test('student published-results query is period-wide and excludes drafts/unpublished rows', async () => {
    calls.length = 0;
    const response = await request('/student/mentor-evaluation', 'GET', undefined, 'SINH_VIEN', '22');
    assert.equal(response.status, 200);
    const query = calls.find(call => call.sql.includes('FROM danh_gia_mentor dm JOIN dang_ky_thuc_tap'));
    assert.match(query.sql, /dm\.trang_thai='SUBMITTED'/);
    assert.match(query.sql, /dm\.cong_bo=true/);
    assert.doesNotMatch(query.sql, /LIMIT 1/);
  });

  await t.test('lecturer Mentor-evaluation SQL uses distinct assessment-author alias', async () => {
    calls.length = 0;
    assert.equal((await request('/lecturer/mentor-evaluations', 'GET', undefined, 'GIANG_VIEN', '33')).status, 200);
    const query = calls.find(call => call.sql.includes('mentorAuthor'));
    assert.ok(query);
    assert.match(query.sql, /mentorAuthor/);
    assert.equal((query.sql.match(/JOIN can_bo_huong_dan cb\b/g) || []).length, 0);
  });

  await t.test('admin history query uses a dedicated author alias and exposes assessment IDs', async () => {
    calls.length = 0;
    const controller = require('../src/controllers/mentorController');
    let status = 200, body;
    await controller.adminList({}, { status(value) { status = value; return this; }, json(value) { body = value; return this; } });
    const query = calls.find(call => call.sql.includes('mentorAuthor'));
    assert.equal(status, 200);
    assert.deepEqual(body.data, []);
    assert.match(query.sql, /mentorAuthor/);
    assert.match(query.sql, /assessmentId/);
    assert.equal((query.sql.match(/JOIN can_bo_huong_dan cb\b/g) || []).length, 0);
  });
});
