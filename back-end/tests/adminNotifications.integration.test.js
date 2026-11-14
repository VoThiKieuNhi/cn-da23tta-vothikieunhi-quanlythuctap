const { test } = require('node:test');
const assert = require('node:assert/strict');
// Opt-in PostgreSQL integration: all fixtures live in transaction-local TEMP tables.
test('admin notifications: PostgreSQL and HTTP contracts', { skip: process.env.TEST_NOTIFICATION_DB !== '1' }, async t => {
  require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
  const pool = require('../src/config/database'), client = await pool.connect();
  let server;
  try {
    await client.query('BEGIN');
    await client.query(`
      CREATE TEMP TABLE nguoi_dung(id bigint PRIMARY KEY,email text,vai_tro text,dang_hoat_dong boolean) ON COMMIT DROP;
      CREATE TEMP TABLE giang_vien(id bigint PRIMARY KEY,ho_ten text) ON COMMIT DROP;
      INSERT INTO giang_vien VALUES (1,'Fixture lecturer');
      CREATE TEMP TABLE sinh_vien(id bigint PRIMARY KEY,ho_ten text,ma_sinh_vien text) ON COMMIT DROP;
      CREATE TEMP TABLE dang_ky_thuc_tap(id bigint PRIMARY KEY,sinh_vien_id bigint,trang_thai text,ngay_tao timestamp,ngay_cap_nhat timestamp,dot_thuc_tap_id bigint DEFAULT 1) ON COMMIT DROP;
      CREATE TEMP TABLE phan_cong_giang_vien(id bigint PRIMARY KEY,dang_ky_thuc_tap_id bigint UNIQUE,giang_vien_id bigint DEFAULT 1) ON COMMIT DROP;
      CREATE TEMP TABLE dot_thuc_tap(id bigint PRIMARY KEY,hoc_ky text,nam_hoc text,ngay_bat_dau_dang_ky timestamptz,ngay_ket_thuc_dang_ky timestamptz,ngay_bat_dau_thuc_tap date DEFAULT CURRENT_DATE+10,ngay_ket_thuc_thuc_tap date DEFAULT CURRENT_DATE+90) ON COMMIT DROP;
      CREATE TEMP TABLE thong_bao_admin_da_doc (LIKE public.thong_bao_admin_da_doc INCLUDING ALL) ON COMMIT DROP;
      INSERT INTO nguoi_dung VALUES (1,'admin@test','ADMIN',true),(2,'admin2@test','ADMIN',true),(3,'student@test','SINH_VIEN',true),(4,'lecturer@test','GIANG_VIEN',true);
      INSERT INTO sinh_vien VALUES (1,'Fixture student','110123001');
      INSERT INTO dang_ky_thuc_tap(id,sinh_vien_id,trang_thai,ngay_tao,ngay_cap_nhat) VALUES (1,1,'CHO_DUYET',NOW(),NOW()),(2,1,'DA_DUYET',NOW(),NOW()),(3,1,'DA_DUYET',NOW(),NOW());
      INSERT INTO phan_cong_giang_vien(id,dang_ky_thuc_tap_id) VALUES (1,3);
      INSERT INTO dot_thuc_tap(id,hoc_ky,nam_hoc,ngay_bat_dau_dang_ky,ngay_ket_thuc_dang_ky) VALUES
        (1,'HK1','2026',NOW()-INTERVAL '1 day',NOW()+INTERVAL '3 days'),
        (2,'HK2','2026',NOW()-INTERVAL '1 day',NOW()+INTERVAL '3 days 1 second'),
        (3,'HK3','2026',NOW()-INTERVAL '3 days',NOW()-INTERVAL '1 second'),
        (4,'HK4','2026',NOW()+INTERVAL '1 day',NOW()+INTERVAL '2 days');
    `);
    require.cache[require.resolve('../src/config/database')].exports = { query: (...args) => client.query(...args) };
    const express = require('express'), jwt = require('jsonwebtoken');
    const app = express(); app.use(express.json()); app.use('/api/admin', require('../src/routes/adminRoutes'));
    server = await new Promise(resolve => { const s=app.listen(0,'127.0.0.1',()=>resolve(s)); });
    const base=`http://127.0.0.1:${server.address().port}/api/admin/notifications`;
    async function request(method='GET',suffix='',id=1,role='ADMIN') {
      const headers = id ? {Authorization:'Bearer '+jwt.sign({id,email:'fixture@test',vaiTro:role},process.env.JWT_SECRET,{expiresIn:'1m'})} : {};
      const response=await fetch(base+suffix,{method,headers}); return {status:response.status,body:await response.json()};
    }
    await t.test('pending registration is actionable',async()=>{const r=await request();assert.equal(r.status,200);assert.ok(r.body.items.some(n=>n.id==='REGISTRATION_PENDING:all'&&n.link==='/admin/registrations'));});
    await t.test('approved without lecturer only',async()=>{const r=await request();assert.deepEqual(r.body.items.filter(n=>n.type==='UNASSIGNED_STUDENT').map(n=>n.id),['ASSIGNMENT_PENDING:all']);});
    await t.test('pending jobs are grouped and badge counts jobs instead of groups',async()=>{
      await client.query("INSERT INTO dang_ky_thuc_tap(id,sinh_vien_id,trang_thai,ngay_tao,ngay_cap_nhat) VALUES (10,1,'CHO_DUYET',NOW(),NOW()),(11,1,'CHO_DUYET',NOW(),NOW())");
      const r=await request(),group=r.body.items.filter(n=>n.type==='PENDING_REGISTRATION');
      assert.equal(group.length,1);assert.equal(group[0].count,3);assert.equal(r.body.unreadCount,4);
      await client.query('DELETE FROM pg_temp.dang_ky_thuc_tap WHERE id IN (10,11)');
    });
    await t.test('closing window includes 72h, excludes future opening, expired and over 72h',async()=>{const r=await request();assert.deepEqual(r.body.items.filter(n=>n.type==='INTERNSHIP_PERIOD_CLOSING').map(n=>n.id),['INTERNSHIP_PERIOD_CLOSING:1']);});
    await t.test('all endpoints require JWT and ADMIN',async()=>{for(const [method,suffix] of [['GET',''],['PATCH','/read-all'],['PATCH','/REGISTRATION_PENDING:1/read']]) {assert.equal((await request(method,suffix,null)).status,401);for(const [id,role] of [[3,'SINH_VIEN'],[4,'GIANG_VIEN']]) assert.equal((await request(method,suffix,id,role)).status,403);}});
    await t.test('mark one persists on subsequent GET',async()=>{assert.equal((await request()).body.unreadCount,2);assert.equal((await request('PATCH','/REGISTRATION_PENDING:all/read')).body.unreadCount,1);assert.equal((await request()).body.unreadCount,1);});
    await t.test('read state isolated between admins',async()=>{assert.equal((await request('GET','',2)).body.unreadCount,2);});
    await t.test('repeated reads and refresh do not duplicate',async()=>{await request('PATCH','/REGISTRATION_PENDING:1/read');await request();assert.equal((await client.query('SELECT COUNT(*)::int AS n FROM thong_bao_admin_da_doc')).rows[0].n,1);assert.equal((await request()).body.items.length,3);});
    await t.test('mark all read returns zero',async()=>{assert.equal((await request('PATCH','/read-all')).body.unreadCount,0);assert.equal((await request()).body.unreadCount,0);});
    await t.test('invalid/unknown IDs rejected without receipts',async()=>{assert.equal((await request('PATCH','/BAD:1/read')).status,400);assert.equal((await request('PATCH','/REGISTRATION_PENDING:999/read')).status,404);});
    await t.test('capacity counts each period separately and does not inflate badge',async()=>{
      await client.query("INSERT INTO dang_ky_thuc_tap SELECT n,1,'HOAN_THANH',NOW(),NOW(),CASE WHEN n=109 THEN 2 ELSE 1 END FROM generate_series(101,109) n; INSERT INTO phan_cong_giang_vien SELECT n,n,1 FROM generate_series(101,109) n");
      assert.equal((await request()).body.items.filter(n=>n.type==='LECTURER_CAPACITY').length,0);
      await client.query('UPDATE dang_ky_thuc_tap SET dot_thuc_tap_id=1 WHERE id=109');
      const r=await request();assert.equal(r.body.unreadCount,0);
      const full=r.body.items.filter(n=>n.type==='LECTURER_CAPACITY');assert.equal(full.length,1);assert.equal(full[0].count,10);assert.equal(full[0].link,'/admin/assignments');
      await client.query('DELETE FROM pg_temp.phan_cong_giang_vien WHERE id>=101');
    });
    await t.test('closing exactly now is excluded',async()=>{await client.query('UPDATE dot_thuc_tap SET ngay_ket_thuc_dang_ky=NOW() WHERE id=1');assert.equal((await request()).body.items.some(n=>n.type==='INTERNSHIP_PERIOD_CLOSING'),false);});
    await t.test('resolved work disappears; empty state has zero count',async()=>{await client.query("UPDATE dang_ky_thuc_tap SET trang_thai='HOAN_THANH'; UPDATE dot_thuc_tap SET ngay_ket_thuc_dang_ky=NOW()-INTERVAL '1 second'");assert.deepEqual((await request()).body,{unreadCount:0,items:[]});});
  } finally {
    if(server){server.closeAllConnections();await new Promise(resolve=>server.close(resolve));}
    await client.query('ROLLBACK');client.release();await pool.end();
  }
});
