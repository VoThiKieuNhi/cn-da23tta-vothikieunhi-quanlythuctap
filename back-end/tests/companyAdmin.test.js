const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
process.env.JWT_SECRET = require('node:crypto').randomBytes(48).toString('hex');
let calls=[], mode, server, base, released;
const db = {
  async query(sql,params=[]) {
 if(sql.startsWith('/* session */')) { const a=arguments[1]; return {rows:[{id:a[0],email:'session@example.test',vai_tro:a[1]}]}; }

    calls.push({sql,params});
    if(['BEGIN','COMMIT','ROLLBACK'].includes(sql)) return {rows:[]};
    if(sql.startsWith('SELECT pg_advisory_xact_lock')) return {rows:[{}]};
    if(sql.startsWith('SELECT id FROM doanh_nghiep WHERE upper(regexp_replace')) return {rows:mode==='duplicate-tax'?[{id:'7'}]:[]};
    if(sql.startsWith('SELECT id FROM doanh_nghiep WHERE lower(regexp_replace')) return {rows:mode==='duplicate-company'?[{id:'7'}]:[]};
    if(sql.startsWith('SELECT id FROM can_bo_huong_dan WHERE lower(btrim(email))')) return {rows:mode==='duplicate-supervisor'?[{id:'7'}]:[]};
    if(sql.startsWith('SELECT id FROM nguoi_dung WHERE lower(email)')) return {rows:mode==='duplicate-supervisor-account'||mode==='existing-other-role'||mode==='existing-inactive'?[{id:'8'}]:[]};
    if(sql.startsWith('SELECT COUNT(*)::int AS total FROM doanh_nghiep')) return {rows:[{total:1}]};
    if(sql.startsWith('SELECT DISTINCT linh_vuc_hoat_dong')) return {rows:[]};
    if(sql.startsWith('SELECT dn.id, dn.ten_doanh_nghiep')) return {rows:[{id:'1',tenDoanhNghiep:'Company',email:'contact@example.test',soTaiKhoanHuongDan:1,soCanBoHuongDan:1}]};
    if(sql.startsWith('SELECT cb.id,cb.ho_ten')) return {rows:[{id:'2',hoTen:'Mentor Name',chucVu:'Supervisor',email:'mentor@example.test',emailDangNhap:'mentor@example.test',soDienThoai:'0912345678',dangHoatDong:true,nguoiDungId:'9',daCapTaiKhoan:true,taiKhoanHoatDong:true}]};
    if(sql.startsWith('SELECT cb.id FROM can_bo_huong_dan cb')) return {rows:params.length===2?[{id:'2'}]:mode==='multiple-mentors'?[{id:'2'},{id:'3'}]:[{id:'2'}]};
    if(sql.startsWith('UPDATE can_bo_huong_dan cb SET la_mac_dinh')) return {rows:[],rowCount:0};
    if(sql.startsWith('UPDATE can_bo_huong_dan SET la_mac_dinh')) return {rows:[],rowCount:1};
    if(sql.startsWith('SELECT id FROM doanh_nghiep')) return {rows:mode==='missing'?[]:[{id:'1'}]};
    if(sql.startsWith('SELECT id,nguoi_dung_id AS')) return {rows:mode==='wrong-parent'?[]:[{id:'2',nguoiDungId:mode==='linked-supervisor'?'9':null}]};
    if(sql.startsWith('SELECT id,email,nguoi_dung_id AS')) return {rows:mode==='wrong-parent'?[]:[{id:'2',email:'sales@saigontechnology.com',nguoiDungId:null}]};
    if(sql.startsWith('SELECT id,vai_tro,dang_hoat_dong FROM nguoi_dung')) return {rows:mode==='existing-other-role'?[{id:'8',vai_tro:'GIANG_VIEN',dang_hoat_dong:true}]:mode==='existing-inactive'?[{id:'8',vai_tro:'MENTOR',dang_hoat_dong:false}]:[]};
    if(sql.startsWith('SELECT id,vai_tro FROM nguoi_dung')) return {rows:mode==='existing-other-role'?[{id:'8',vai_tro:'GIANG_VIEN'}]:mode==='existing-inactive'?[{id:'8',vai_tro:'MENTOR'}]:[]};
    if(sql.startsWith('SELECT id FROM can_bo_huong_dan')) return {rows:mode==='wrong-parent'?[]:[{id:'2'}]};
    if(sql.includes('FROM dang_ky_thuc_tap')) return {rows:mode==='used'?[{id:'3'}]:[]};
    if(sql.startsWith('UPDATE can_bo_huong_dan SET nguoi_dung_id')) return {rows:[{id:'2'}]};
    if(sql.startsWith('UPDATE nguoi_dung SET email=')) return {rows:[{id:'9'}]};
    if(sql.startsWith('UPDATE can_bo_huong_dan')) {
      assert.match(sql,/WHERE id=\$5 AND doanh_nghiep_id=\$6/);
      assert.deepEqual(params.slice(-2),['2','1']);
      return {rows:mode==='wrong-parent'?[]:[{id:'2'}]};
    }
    if(sql.startsWith('INSERT INTO nguoi_dung')) return {rows:[{id:'8',vai_tro:'MENTOR',dang_hoat_dong:true}]};
    if(sql.startsWith('INSERT INTO doanh_nghiep')&&mode==='duplicate-tax-race')throw Object.assign(new Error('private'),{code:'23505',constraint:'uq_doanh_nghiep_ma_so_thue_normalized'});
    if(sql.startsWith('INSERT') || sql.startsWith('UPDATE doanh_nghiep')) return {rows:[{id:'1'}]};
    if(sql.startsWith('DELETE')) {
      if(mode==='delete-failure' && sql.startsWith('DELETE FROM doanh_nghiep')) throw Object.assign(new Error('private'),{code:'23503'});
      return {rows:[],rowCount:1};
    }
    throw new Error('Unexpected test query');
  },
  async connect(){return {...db,release(){released=true;}};},
};
const file=require.resolve('../src/config/database');
require.cache[file]={id:file,filename:file,loaded:true,exports:db};
before(async()=>{const app=express();app.use(express.json());app.use('/api/admin',require('../src/routes/adminRoutes'));await new Promise(resolve=>{server=app.listen(0,'127.0.0.1',resolve);});base=`http://127.0.0.1:${server.address().port}/api/admin/companies`;});
after(()=>{server.close();server.closeAllConnections();});
function reset(value='ok'){mode=value;calls=[];released=false;}
async function request(method,path='',data,role='ADMIN') {
  const headers={'Content-Type':'application/json'};
  if(role) headers.Authorization=`Bearer ${jwt.sign({id:1,email:'test@example.test',vaiTro:role},process.env.JWT_SECRET,{expiresIn:'1m'})}`;
  const r=await fetch(base+path,{method,headers,...(data?{body:JSON.stringify(data)}:{})});
  return {status:r.status,body:await r.json()};
}
test('company authorization and data integrity',async t=>{
  await t.test('landline and hotline remain text on company create/edit; supervisor uses personal phone',async()=>{
    for(const phone of ['028 3736 2323','024 7109 6686','0767 496 612','1900 1234','+84 28 3736 2323'])for(const method of ['POST','PUT']){
      reset();assert.equal((await request(method,method==='PUT'?'/1':'',{tenDoanhNghiep:'Company',diaChi:'Address',soDienThoai:phone})).status,method==='POST'?201:200);
      assert.equal(calls.find(c=>/^(INSERT|UPDATE)/.test(c.sql)).params[2],phone);
    }
    reset();assert.equal((await request('POST','/1/supervisors',{hoTen:'Test',soDienThoai:'028 3736 2323'})).status,400);
  });
  await t.test('all ten endpoints require ADMIN',async()=>{
    for(const [method,path] of [['GET',''],['POST',''],['GET','/1'],['PUT','/1'],['DELETE','/1'],['GET','/1/supervisors'],['POST','/1/supervisors'],['PUT','/1/supervisors/2'],['DELETE','/1/supervisors/2'],['PUT','/1/supervisors/2/default']])
      for(const [role,status] of [[null,401],['SINH_VIEN',403],['GIANG_VIEN',403]]) {reset();assert.equal((await request(method,path,undefined,role)).status,status);assert.equal(calls.length,0);}
  });
  await t.test('validation runs before SQL',async()=>{
    for(const body of [{},{tenDoanhNghiep:'X',diaChi:'Y',email:'invalid'},{tenDoanhNghiep:'X',diaChi:'Y',soDienThoai:'abc'}]) {reset();assert.equal((await request('POST','',body)).status,400);assert.equal(calls.length,0);}
    reset();assert.equal((await request('GET','?page=0')).status,400);assert.equal(calls.length,0);
  });
  await t.test('Admin company list searches Mentor login email and returns account counts without credentials',async()=>{
    reset();const response=await request('GET','?search=mentor%40example.test');assert.equal(response.status,200);assert.equal(response.body.data[0].soTaiKhoanHuongDan,1);
    const listQuery=calls.find(c=>c.sql.startsWith('SELECT dn.id, dn.ten_doanh_nghiep'));
    assert.match(listQuery.sql,/EXISTS \(SELECT 1 FROM can_bo_huong_dan cb JOIN nguoi_dung nd/);assert.deepEqual(listQuery.params,['%mentor@example.test%',10,0]);
    assert.doesNotMatch(listQuery.sql,/mat_khau_hash|password_hash/);
  });
  await t.test('Admin company detail returns linked login email and effective account status only',async()=>{
    reset();const response=await request('GET','/1');assert.equal(response.status,200);assert.equal(response.body.data.canBoHuongDan[0].emailDangNhap,'mentor@example.test');assert.equal(response.body.data.canBoHuongDan[0].taiKhoanHoatDong,true);
    const mentorQuery=calls.find(c=>c.sql.startsWith('SELECT cb.id,cb.ho_ten'));assert.ok(mentorQuery);assert.match(mentorQuery.sql,/LEFT JOIN nguoi_dung nd/);assert.doesNotMatch(mentorQuery.sql,/mat_khau_hash|password_hash/);
    assert.equal(Object.keys(response.body.data.canBoHuongDan[0]).some(key=>/password|hash/i.test(key)),false);
  });
  await t.test('Admin can select an active Mentor account as company default',async()=>{
    reset();const result=await request('PUT','/1/supervisors/2/default');assert.equal(result.status,200);assert.equal(calls.at(-1).sql,'COMMIT');assert.ok(calls.some(c=>c.sql.startsWith('UPDATE can_bo_huong_dan SET la_mac_dinh=false')));assert.ok(calls.some(c=>c.sql.startsWith('UPDATE can_bo_huong_dan SET la_mac_dinh=true')));
  });
  await t.test('company creation binds untrusted text',async()=>{
    reset();const name="O'Reilly $1";assert.equal((await request('POST','',{tenDoanhNghiep:name,diaChi:'Address'})).status,201);const insert=calls.find(c=>c.sql.startsWith('INSERT INTO doanh_nghiep'));assert.equal(insert.params[0],name);assert.ok(!insert.sql.includes(name));
  });
  await t.test('editing a company excludes itself from normalized name and tax duplicate checks',async()=>{reset();const r=await request('PUT','/1',{tenDoanhNghiep:'Company',diaChi:'Address',maSoThue:'1234567890'});assert.equal(r.status,200);const tax=calls.find(c=>c.sql.startsWith('SELECT id FROM doanh_nghiep WHERE upper(regexp_replace'));const name=calls.find(c=>c.sql.startsWith('SELECT id FROM doanh_nghiep WHERE lower(regexp_replace'));assert.deepEqual(tax.params,['1234567890','1']);assert.deepEqual(name.params,['company','1','1234567890']);});
  await t.test('company name, tax and supervisor email duplicates return field-specific 409',async()=>{
    for(const [state,field,message] of [['duplicate-tax','maSoThue','Mã số thuế đã tồn tại.'],['duplicate-company','tenDoanhNghiep','Doanh nghiệp này đã có trong hệ thống.']]){
      reset(state);const r=await request('POST','',{tenDoanhNghiep:'Company',diaChi:'Address',maSoThue:'1234567890'});assert.equal(r.status,409);assert.equal(r.body.field,field);assert.equal(r.body.message,message);assert.equal(calls.at(-1).sql,'ROLLBACK');assert.ok(!calls.some(c=>c.sql.startsWith('INSERT INTO doanh_nghiep')));
    }
    reset('duplicate-supervisor');const r=await request('POST','/1/supervisors',{hoTen:'Test',email:'same@example.test'});assert.equal(r.status,409);assert.equal(r.body.field,'email');assert.equal(calls.at(-1).sql,'ROLLBACK');assert.ok(!calls.some(c=>c.sql.startsWith('INSERT')));
  });
  await t.test('database tax unique-index race returns 409 without a partial company',async()=>{reset('duplicate-tax-race');const r=await request('POST','',{tenDoanhNghiep:'Company',diaChi:'Address',maSoThue:'1234567890'});assert.equal(r.status,409);assert.equal(r.body.field,'maSoThue');assert.equal(r.body.message,'Mã số thuế đã tồn tại.');assert.equal(calls.at(-1).sql,'ROLLBACK');});
  await t.test('missing company prevents supervisor creation',async()=>{reset('missing');assert.equal((await request('POST','/1/supervisors',{hoTen:'Test'})).status,404);assert.equal(calls.at(-1).sql,'ROLLBACK');assert.ok(!calls.some(c=>c.sql.startsWith('INSERT')));});
  for(const method of ['PUT','DELETE']) await t.test(method+' cannot access another company supervisor',async()=>{reset('wrong-parent');assert.equal((await request(method,'/1/supervisors/2',{hoTen:'Test'})).status,404);assert.equal(calls.at(-1).sql,'ROLLBACK');assert.ok(!calls.some(c=>c.sql.startsWith('DELETE')));});
  await t.test('supervisor creation commits and releases connection',async()=>{reset();assert.equal((await request('POST','/1/supervisors',{hoTen:'Test'})).status,201);assert.equal(calls.at(-1).sql,'COMMIT');assert.equal(released,true);assert.equal(calls.find(c=>c.sql.startsWith('INSERT')).params.at(-1),'1');});
  await t.test('Admin provisions Mentor with fixed bcrypt bootstrap password and immediate access',async()=>{
    reset();const response=await request('POST','/1/supervisors/2/account',{email:'sales@saigontechnology.com',dangHoatDong:true});
    assert.equal(response.status,201);assert.equal(response.body.data.vaiTro,'MENTOR');assert.equal(calls.at(-1).sql,'COMMIT');
    const insert=calls.find(c=>c.sql.startsWith('INSERT INTO nguoi_dung'));
    assert.equal(insert.params[0],'sales@saigontechnology.com');assert.ok(await bcrypt.compare('12345678',insert.params[1]));assert.match(insert.sql,/must_change_password/);assert.match(insert.sql,/false/);
    assert.ok(calls.some(c=>c.sql.startsWith('UPDATE can_bo_huong_dan SET nguoi_dung_id')));
    assert.ok(calls.some(c=>c.sql.startsWith('UPDATE can_bo_huong_dan SET la_mac_dinh=true')));
  });
  await t.test('updating a linked supervisor email also updates the Mentor login email transactionally',async()=>{
    reset('linked-supervisor');const response=await request('PUT','/1/supervisors/2',{hoTen:'Mentor Name',email:'mentor@gmail.com'});
    assert.equal(response.status,200);assert.equal(calls.find(c=>c.sql.startsWith('UPDATE nguoi_dung SET email=')).params[0],'mentor@gmail.com');assert.equal(calls.at(-1).sql,'COMMIT');
  });
  await t.test('Mentor account creation rejects malformed email and an email already held by another role',async()=>{
    reset();assert.equal((await request('POST','/1/supervisors/2/account',{email:'not-email',dangHoatDong:true})).status,400);assert.equal(calls.length,0);
    reset();assert.equal((await request('POST','/1/supervisors/2/account',{email:'sales@saigontechnology.com',password:'mentor-password'})).status,400);assert.equal(calls.length,0);
    reset('existing-other-role');assert.equal((await request('POST','/1/supervisors/2/account',{email:'sales@saigontechnology.com',dangHoatDong:true})).status,409);assert.ok(!calls.some(c=>c.sql.startsWith('INSERT INTO nguoi_dung')));
    reset('existing-inactive');assert.equal((await request('POST','/1/supervisors/2/account',{email:'sales@saigontechnology.com',dangHoatDong:true})).status,409);assert.ok(!calls.some(c=>c.sql.startsWith('UPDATE can_bo_huong_dan SET nguoi_dung_id')));
  });
  await t.test('company deletion checks direct and indirect registration references',async()=>{reset('used');assert.equal((await request('DELETE','/1')).status,409);const check=calls.find(c=>c.sql.includes('FROM dang_ky_thuc_tap'));assert.match(check.sql,/dk.doanh_nghiep_id=\$1/);assert.match(check.sql,/OR dk.can_bo_huong_dan_id IN/);assert.ok(!calls.some(c=>c.sql.startsWith('DELETE')));assert.equal(calls.at(-1).sql,'ROLLBACK');});
  await t.test('used supervisor cannot be deleted',async()=>{reset('used');assert.equal((await request('DELETE','/1/supervisors/2')).status,409);assert.ok(!calls.some(c=>c.sql.startsWith('DELETE')));});
  await t.test('unused company deletes children before parent',async()=>{reset();assert.equal((await request('DELETE','/1')).status,200);const deletes=calls.filter(c=>c.sql.startsWith('DELETE'));assert.match(deletes[0].sql,/can_bo_huong_dan/);assert.match(deletes[1].sql,/doanh_nghiep WHERE/);assert.equal(calls.at(-1).sql,'COMMIT');assert.equal(released,true);});
  await t.test('parent failure rolls back child deletion',async()=>{reset('delete-failure');assert.equal((await request('DELETE','/1')).status,409);assert.equal(calls.at(-1).sql,'ROLLBACK');assert.equal(released,true);});
  await t.test('unused supervisor deletes only within its company',async()=>{reset();assert.equal((await request('DELETE','/1/supervisors/2')).status,200);const deletion=calls.find(c=>c.sql.startsWith('DELETE'));assert.deepEqual(deletion.params,['2','1']);assert.match(deletion.sql,/AND doanh_nghiep_id=\$2/);});
});
