const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const express = require('express');
process.env.JWT_SECRET = require('node:crypto').randomBytes(48).toString('hex');

const users = new Map();
const requests = [];
let sequence = 0, server, base;
const findUser = id => [...users.values()].find(user => String(user.id) === String(id));
const fakePool = {
  async query(sql, params = []) {
    if (sql.startsWith('/* session */')) {
      const user = findUser(params[0]);
      return { rows: user?.active ? [{ id: user.id, email: user.email, vai_tro: user.role, must_change_password: user.mustChangePassword }] : [] };
    }
    if (sql.includes("COUNT(*)::int AS count FROM password_reset_requests WHERE trang_thai='pending'")) return { rows: [{ count: requests.filter(r => r.trang_thai === 'pending').length }] };
    if (sql.startsWith('SELECT COUNT(*)::int AS total FROM password_reset_requests')) return { rows: [{ total: requests.filter(row => !params[0] || row.trang_thai === params[0]).length }] };
    if (sql.startsWith('SELECT r.id,')) return { rows: requests.filter(row => !sql.includes('WHERE r.id=$1') || String(row.id) === String(params[0])).map(row => ({ id: row.id, userId: row.user_id, email: row.email, vaiTro: row.vai_tro, trangThai: row.trang_thai, ngayYeuCau: row.ngay_yeu_cau, ngayXuLy: row.ngay_xu_ly, adminId: row.admin_id, ghiChu: row.ghi_chu, hoTen: findUser(row.user_id)?.name || row.email, nguoiXuLy: row.admin_id ? findUser(row.admin_id)?.email : null })) };
    if (sql.startsWith('SELECT COUNT(*)::int AS total FROM password_reset_requests')) return { rows: [{ total: 0, latest: null }] };
    throw new Error(`Unexpected pool query: ${sql}`);
  },
  async connect() { return fakeClient; },
};
const fakeClient = {
  async query(sql, params = []) {
    if (['BEGIN', 'COMMIT', 'ROLLBACK'].includes(sql)) return { rows: [] };
    if (sql.startsWith('SELECT nd.id,nd.email,nd.vai_tro')) {
      const user = [...users.values()].find(row => row.email.toLowerCase() === params[0].toLowerCase() && params[1].includes(row.role) && row.active && (row.role !== 'MENTOR' || row.mentorActive));
      return { rows: user ? [{ id: user.id, email: user.email, vai_tro: user.role }] : [] };
    }
    if (sql.startsWith('SELECT id FROM password_reset_requests')) return { rows: requests.filter(row => String(row.user_id) === String(params[0]) && row.trang_thai === 'pending').map(row => ({ id: row.id })) };
    if (sql.includes('MAX(ngay_yeu_cau)')) return { rows: [{ total: 0, latest: null }] };
    if (sql.startsWith('INSERT INTO password_reset_requests')) {
      const row = { id: ++sequence, user_id: params[0], email: params[1], vai_tro: params[2], trang_thai: 'pending', ngay_yeu_cau: new Date().toISOString(), ngay_xu_ly: null, admin_id: null, ghi_chu: null };
      requests.push(row); return { rows: [row], rowCount: 1 };
    }
    if (sql.startsWith('SELECT id,user_id,vai_tro,trang_thai')) {
      const row = requests.find(item => String(item.id) === String(params[0])); return { rows: row ? [row] : [] };
    }
    if (sql.startsWith('SELECT id,trang_thai FROM password_reset_requests')) {
      const row = requests.find(item => String(item.id) === String(params[0])); return { rows: row ? [row] : [] };
    }
    if (sql.startsWith('SELECT id FROM nguoi_dung')) {
      const user = findUser(params[0]); return { rows: user?.active && user.role === params[1] && params[2].includes(user.role) && (user.role !== 'MENTOR' || user.mentorActive) ? [{ id: user.id }] : [] };
    }
    if (sql.startsWith('UPDATE nguoi_dung SET mat_khau_hash=')) {
      const user = findUser(params[1]);
      if (!user?.active || !params[2].includes(user.role)) return { rows: [], rowCount: 0 };
      user.hash = params[0]; user.mustChangePassword = true; return { rows: [], rowCount: 1 };
    }
    if (sql.startsWith("UPDATE password_reset_requests SET trang_thai='resolved'")) {
      const row = requests.find(item => String(item.id) === String(params[2])); Object.assign(row, { trang_thai: 'resolved', ngay_xu_ly: new Date().toISOString(), admin_id: params[0], ghi_chu: params[1] }); return { rows: [], rowCount: 1 };
    }
    if (sql.startsWith("UPDATE password_reset_requests SET trang_thai='rejected'")) {
      const row = requests.find(item => String(item.id) === String(params[2])); Object.assign(row, { trang_thai: 'rejected', ngay_xu_ly: new Date().toISOString(), admin_id: params[0], ghi_chu: params[1] }); return { rows: [], rowCount: 1 };
    }
    if (sql.startsWith('SELECT r.id,')) {
      const row = requests.find(item => String(item.id) === String(params[0]));
      return { rows: row ? [{ ...row, userId: row.user_id, vaiTro: row.vai_tro, trangThai: row.trang_thai, ngayYeuCau: row.ngay_yeu_cau, ngayXuLy: row.ngay_xu_ly, adminId: row.admin_id, ghiChu: row.ghi_chu, hoTen: findUser(row.user_id)?.name || row.email, nguoiXuLy: row.admin_id ? findUser(row.admin_id)?.email : null }] : [] };
    }
    throw new Error(`Unexpected client query: ${sql}`);
  }, release() {},
};

const databasePath = require.resolve('../src/config/database');
require.cache[databasePath] = { id: databasePath, filename: databasePath, loaded: true, exports: fakePool };
before(async () => {
  users.clear(); requests.length = 0; sequence = 0;
  for (const user of [
    { id: '1', email: 'student@st.tvu.edu.vn', role: 'SINH_VIEN', name: 'Trần Minh An', active: true },
    { id: '2', email: 'lecturer@tvu.edu.vn', role: 'GIANG_VIEN', name: 'Nguyễn Ngọc Hà', active: true },
    { id: '3', email: 'mentor@company.vn', role: 'MENTOR', name: 'Lê Hoàng Nam', active: true, mentorActive: true },
    { id: '4', email: 'inactive@st.tvu.edu.vn', role: 'SINH_VIEN', name: 'Người dùng khóa', active: false },
    { id: '9', email: 'admin@tvu.edu.vn', role: 'ADMIN', name: 'Quản trị viên', active: true },
  ]) users.set(user.email, { ...user, hash: await bcrypt.hash('InitialPassword1', 4), mustChangePassword: false });
  const app = express(); app.use(express.json());
  app.use('/api/auth', require('../src/routes/authRoutes'));
  app.use('/api/admin', require('../src/routes/adminRoutes'));
  const xacThuc = require('../src/middleware/xacThuc');
  app.get('/api/private-probe', xacThuc, (_req, res) => res.json({ success: true }));
  await new Promise(resolve => { server = app.listen(0, '127.0.0.1', resolve); });
  base = `http://127.0.0.1:${server.address().port}`;
});
after(() => { server.close(); server.closeAllConnections(); });

function token(id, role) { return jwt.sign({ id: String(id), email: findUser(id).email, vaiTro: role }, process.env.JWT_SECRET, { expiresIn: '5m' }); }
async function request(path, { method = 'GET', body, userId, role } = {}) {
  const response = await fetch(base + path, { method, headers: { ...(body ? { 'Content-Type': 'application/json' } : {}), ...(userId ? { Authorization: `Bearer ${token(userId, role)}` } : {}) }, ...(body ? { body: JSON.stringify(body) } : {}) });
  return { status: response.status, body: await response.json() };
}

test('forgot-password request and Admin resolution workflow', async t => {
  await t.test('valid account request is stored; unknown and inactive emails receive the same generic response', async () => {
    const success = await request('/api/auth/forgot-password-request', { method: 'POST', body: { email: 'STUDENT@st.tvu.edu.vn' } });
    const unknown = await request('/api/auth/forgot-password-request', { method: 'POST', body: { email: 'unknown@st.tvu.edu.vn' } });
    const inactive = await request('/api/auth/forgot-password-request', { method: 'POST', body: { email: 'inactive@st.tvu.edu.vn' } });
    assert.equal(success.status, 202); assert.deepEqual(success.body, unknown.body); assert.deepEqual(success.body, inactive.body);
    assert.equal(requests.length, 1); assert.equal(requests[0].trang_thai, 'pending');
  });
  await t.test('bad email is rejected; a second pending request is not created', async () => {
    assert.equal((await request('/api/auth/forgot-password-request', { method: 'POST', body: { email: 'bad' } })).status, 400);
    const duplicate = await request('/api/auth/forgot-password-request', { method: 'POST', body: { email: 'student@st.tvu.edu.vn' } });
    assert.equal(duplicate.status, 409); assert.match(duplicate.body.message, /đang chờ xử lý/); assert.equal(requests.length, 1);
  });
  await t.test('admin protection, listing, and pending badge count', async () => {
    assert.equal((await request('/api/admin/password-reset-requests')).status, 401);
    assert.equal((await request('/api/admin/password-reset-requests', { userId: '1', role: 'SINH_VIEN' })).status, 403);
    const list = await request('/api/admin/password-reset-requests', { userId: '9', role: 'ADMIN' });
    assert.equal(list.status, 200); assert.equal(list.body.data.length, 1); assert.equal(list.body.pendingCount, 1);
    assert.equal((await request('/api/admin/password-reset-requests?countOnly=1', { userId: '9', role: 'ADMIN' })).body.pendingCount, 1);
  });
  await t.test('admin approval returns one temporary password, hashes it, marks resolved, and forces change', async () => {
    const approved = await request('/api/admin/password-reset-requests/1/approve', { method: 'POST', userId: '9', role: 'ADMIN', body: {} });
    assert.equal(approved.status, 200); assert.match(approved.body.temporaryPassword, /^[A-Za-z0-9_-]{10}$/);
    assert.equal(approved.body.data.trangThai, 'resolved');
    const student = findUser('1'); assert.notEqual(student.hash, approved.body.temporaryPassword);
    assert.equal(await bcrypt.compare(approved.body.temporaryPassword, student.hash), true);
    assert.equal(student.mustChangePassword, true);
    const detail = await request('/api/admin/password-reset-requests/1', { userId: '9', role: 'ADMIN' });
    assert.equal(detail.body.temporaryPassword, undefined); assert.equal(detail.body.data.trangThai, 'resolved');
    assert.equal((await request('/api/private-probe', { userId: '1', role: 'SINH_VIEN' })).status, 403);
  });
  await t.test('admin can reject a new request and persist handler/time', async () => {
    const submitted = await request('/api/auth/forgot-password-request', { method: 'POST', body: { email: 'lecturer@tvu.edu.vn' } });
    assert.equal(submitted.status, 202);
    const rejected = await request('/api/admin/password-reset-requests/2/reject', { method: 'POST', userId: '9', role: 'ADMIN', body: { ghiChu: 'Không thể xác minh.' } });
    assert.equal(rejected.status, 200); assert.equal(rejected.body.data.trangThai, 'rejected');
    assert.ok(rejected.body.data.ngayXuLy); assert.equal(rejected.body.data.adminId, '9');
  });
});
