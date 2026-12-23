const { test } = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
process.env.JWT_SECRET = require('node:crypto').randomBytes(48).toString('hex');

const accounts = new Map();
let lookups = 0;
const file = require.resolve('../src/config/database');
require.cache[file] = { id: file, filename: file, loaded: true, exports: { async query(sql, params) {
  if (sql.includes('FROM nguoi_dung WHERE LOWER(email)')) {
    lookups++;
    const account = accounts.get(String(params[0]).toLowerCase());
    return { rows: account ? [account] : [] };
  }
  if (sql.includes('FROM can_bo_huong_dan cb JOIN doanh_nghiep')) return { rows: [{ ok: 1 }] };
  if (sql.startsWith('UPDATE nguoi_dung SET failed_login_attempts=0')) return { rows: [] };
  if (sql.includes('SET failed_login_attempts=LEAST')) { const account=[...accounts.values()].find(x=>x.id===String(params[0]));account.failed_login_attempts=(account.failed_login_attempts||0)+1;if(account.failed_login_attempts>=5)account.login_locked_until=new Date(Date.now()+15*60*1000);return {rows:[{failed_login_attempts:account.failed_login_attempts}]}; }
  throw new Error(`Unexpected auth SQL: ${sql}`);
} } };
const { login, loginAdmin } = require('../src/controllers/authController');

async function request(body, admin = false) {
  let status = 200, result;
  const handler = admin ? loginAdmin : login;
  await handler({ body }, { status(value) { status = value; return this; }, json(value) { result = value; return this; } });
  return { status, result };
}

async function add(email, vai_tro, active = true) {
  accounts.set(email.toLowerCase(), {
    id: String(accounts.size + 1), email, vai_tro, dang_hoat_dong: active,
    mat_khau_hash: await bcrypt.hash('valid-password', 4), must_change_password:true,failed_login_attempts:0,login_locked_until:null,
  });
}

test('common login identifies role from the account; Admin remains on a separate endpoint', async t => {
  accounts.clear(); lookups = 0;
  await add('student@st.tvu.edu.vn', 'SINH_VIEN');
  await add('teacher@tvu.edu.vn', 'GIANG_VIEN');
  await add('admin@tvu.edu.vn', 'ADMIN');
  await add('sales@saigontechnology.com', 'MENTOR');
  await add('mentor@gmail.com', 'MENTOR');
  await add('disabled@company.vn', 'MENTOR', false);
  await add('misconfigured@gmail.com', 'SINH_VIEN');

  await t.test('common endpoint validates generic email format without requiring an institutional domain', async () => {
    const before = lookups;
    assert.equal((await request({ email: 'not-an-email', password: 'valid-password' })).status, 400);
    assert.equal(lookups, before);
    assert.equal((await request({ email: 'person@gmail.com', password: 'valid-password' })).status, 401);
    assert.equal(lookups, before + 1);
  });

  await t.test('student, lecturer and both Mentor email types authenticate without sending a role', async () => {
    for (const [email, role] of [
      ['student@st.tvu.edu.vn', 'SINH_VIEN'],
      ['teacher@tvu.edu.vn', 'GIANG_VIEN'],
      ['sales@saigontechnology.com', 'MENTOR'],
      ['mentor@gmail.com', 'MENTOR'],
    ]) {
      const response = await request({ email, password: 'valid-password' });
      assert.equal(response.status, 200, email);
      assert.equal(response.result.user.vaiTro, role);
      assert.equal(response.result.user.mustChangePassword, true);
      assert.ok(response.result.token);
    }
  });

  await t.test('client-supplied role cannot change database role or expose Admin login publicly', async () => {
    const student = await request({ email: 'student@st.tvu.edu.vn', password: 'valid-password', vaiTro: 'MENTOR' });
    assert.equal(student.status, 200);
    assert.equal(student.result.user.vaiTro, 'SINH_VIEN');

    const publicAdmin = await request({ email: 'admin@tvu.edu.vn', password: 'valid-password', vaiTro: 'ADMIN' });
    assert.equal(publicAdmin.status, 401);
    assert.equal(publicAdmin.result.token, undefined);

    const admin = await request({ email: 'admin@tvu.edu.vn', password: 'valid-password' }, true);
    assert.equal(admin.status, 200);
    assert.equal(admin.result.user.vaiTro, 'ADMIN');
    assert.equal(admin.result.user.mustChangePassword, false);
    const nonAdmin = await request({ email: 'teacher@tvu.edu.vn', password: 'valid-password' }, true);
    assert.equal(nonAdmin.status, 401);
    assert.equal(nonAdmin.result.token, undefined);
  });

  await t.test('unprovisioned, wrong-password, inactive and role-policy-invalid accounts are denied', async () => {
    assert.equal((await request({ email: 'nobody@gmail.com', password: 'valid-password' })).status, 401);
    assert.equal((await request({ email: 'mentor@gmail.com', password: 'wrong-password' })).status, 401);
    const inactive = await request({ email: 'disabled@company.vn', password: 'valid-password' });
    assert.equal(inactive.status, 403);
    assert.equal(inactive.result.token, undefined);
    const rolePolicy = await request({ email: 'misconfigured@gmail.com', password: 'valid-password' });
    assert.equal(rolePolicy.status, 403);
    assert.equal(rolePolicy.result.token, undefined);
  });

  await t.test('five failed passwords lock the account for fifteen minutes', async () => {
    const account=accounts.get('mentor@gmail.com');
    account.failed_login_attempts=0;account.login_locked_until=null;
    for(let attempt=1;attempt<=4;attempt++) assert.equal((await request({email:account.email,password:'wrong-password'})).status,401);
    const fifth=await request({email:account.email,password:'wrong-password'});
    assert.equal(fifth.status,429);
    assert.equal(account.failed_login_attempts,5);
    assert.ok(account.login_locked_until>Date.now());
    assert.equal((await request({email:account.email,password:'valid-password'})).status,429);
  });
});
