require('dotenv').config();
const crypto = require('node:crypto');
const bcrypt = require('bcryptjs');
const pool = require('../src/config/database');
const { login } = require('../src/controllers/authController');

async function main() {
  const client = await pool.connect();
  const originalQuery = pool.query;
  let status = 200;
  let body;
  const response = {
    status(code) { status = code; return this; },
    json(value) { body = value; return this; },
  };
  const suffix = crypto.randomUUID().replaceAll('-', '');
  const password = 'temporary-mentor-login-check';
  try {
    const company = (await client.query('SELECT id FROM doanh_nghiep WHERE dang_hoat_dong=true ORDER BY id LIMIT 1')).rows[0];
    if (!company) throw new Error('NO_ACTIVE_COMPANY');
    await client.query('BEGIN');
    const addAccount = async (email, role, active=true) => {
      const hash = await bcrypt.hash(password, 4);
      return (await client.query(`INSERT INTO nguoi_dung(email,mat_khau_hash,vai_tro,dang_hoat_dong)
        VALUES($1,$2,$3,$4) RETURNING id`, [email, hash, role, active])).rows[0].id;
    };
    for (const email of [`mentor.${suffix}@gmail.com`, `mentor.${suffix}@saigontechnology.com`]) {
      const accountId = await addAccount(email, 'MENTOR');
      await client.query(`INSERT INTO can_bo_huong_dan(ho_ten,chuc_vu,email,doanh_nghiep_id,nguoi_dung_id,dang_hoat_dong)
        VALUES('Temporary login check','Mentor',$1,$2,$3,true)`, [email, company.id, accountId]);
    }
    await addAccount(`disabled.${suffix}@company.vn`, 'MENTOR', false);
    await addAccount(`lecturer.${suffix}@tvu.edu.vn`, 'GIANG_VIEN');

    pool.query = client.query.bind(client);
    const check = async (email, role, suppliedPassword=password, expectedStatus) => {
      status=200;body=undefined;
      await login({body:{email,password:suppliedPassword,vaiTro:role}},response);
      if(status!==expectedStatus) throw new Error(`UNEXPECTED_LOGIN_STATUS_${status}_EXPECTED_${expectedStatus}`);
      return body;
    };
    for (const email of [`mentor.${suffix}@gmail.com`, `mentor.${suffix}@saigontechnology.com`]) {
      const result = await check(email, 'MENTOR', password, 200);
      if(result.user.vaiTro!=='MENTOR' || !result.token) throw new Error('MENTOR_LOGIN_RESPONSE_INVALID');
    }
    await check(`unprovisioned.${suffix}@gmail.com`, 'MENTOR', password, 401);
    await check(`mentor.${suffix}@gmail.com`, 'MENTOR', 'wrong-password', 401);
    await check(`disabled.${suffix}@company.vn`, 'MENTOR', password, 403);
    const mismatch = await check(`lecturer.${suffix}@tvu.edu.vn`, 'MENTOR', password, 403);
    if(mismatch.code!=='LOGIN_ROLE_MISMATCH') throw new Error('ROLE_MISMATCH_NOT_REPORTED');
    await check('not-an-email', 'MENTOR', password, 400);
    console.log('Actual PostgreSQL login check passed: Gmail, company domain, unprovisioned, inactive, wrong role, wrong password and malformed email.');
  } catch (error) {
    console.error('Mentor database login check failed:', ['NO_ACTIVE_COMPANY','MENTOR_LOGIN_RESPONSE_INVALID','ROLE_MISMATCH_NOT_REPORTED'].includes(error.message) || error.message.startsWith('UNEXPECTED_LOGIN_STATUS_') ? error.message : error.code || 'DB_OR_AUTH_ERROR');
    process.exitCode = 1;
  } finally {
    pool.query = originalQuery;
    await client.query('ROLLBACK').catch(() => {});
    client.release();
    await pool.end();
  }
}

main();
