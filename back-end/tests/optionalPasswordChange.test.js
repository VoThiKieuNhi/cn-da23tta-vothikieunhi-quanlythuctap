const { test } = require('node:test');
const assert = require('node:assert/strict');
const jwt = require('jsonwebtoken');
process.env.JWT_SECRET = require('node:crypto').randomBytes(48).toString('hex');

const file = require.resolve('../src/config/database');
require.cache[file] = {
  id: file,
  filename: file,
  loaded: true,
  exports: {
    async query(sql, params) {
      assert.match(sql, /\/\* session \*\//);
      assert.match(sql, /must_change_password/);
      return { rows: [{ id: params[0], email: 'sample@example.test', vai_tro: params[1], must_change_password: true }] };
    },
  },
};
const authenticate = require('../src/middleware/xacThuc');

test('must_change_password blocks protected routes but permits identity and password change; Admin is excluded', async () => {
  for (const role of ['SINH_VIEN', 'GIANG_VIEN', 'MENTOR', 'ADMIN']) {
    const token = jwt.sign({ id: '42', email: 'sample@example.test', vaiTro: role }, process.env.JWT_SECRET, { expiresIn: '1m' });
    const call = async (method, path, baseUrl = '/api/private') => {
      const req = { get: () => `Bearer ${token}`, path, method, baseUrl };
      let status, body, continued = false;
      const res = { status(value) { status = value; return this; }, json(value) { body = value; return this; } };
      await authenticate(req, res, () => { continued = true; });
      return { req, status, body, continued };
    };
    const protectedCall = await call('GET', '/dashboard-data');
    assert.equal(protectedCall.continued, role === 'ADMIN', role);
    assert.equal(protectedCall.status, role === 'ADMIN' ? undefined : 403, role);
    if (role !== 'ADMIN') assert.equal(protectedCall.body.code, 'PASSWORD_CHANGE_REQUIRED');
    const identity = await call('GET', '/me', '/api/auth');
    assert.equal(identity.continued, true, role);
    assert.equal(identity.req.user.mustChangePassword, true, role);
    const change = await call('PUT', '/change-password', '/api/auth');
    assert.equal(change.continued, true, role);
  }
});
