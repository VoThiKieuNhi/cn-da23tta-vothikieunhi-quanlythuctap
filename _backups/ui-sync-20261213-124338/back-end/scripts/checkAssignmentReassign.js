// Exercise the actual controller/SQL; outer transaction always rolls back.
require('dotenv').config({path:require('node:path').join(__dirname,'../.env'),quiet:true});
const assert=require('node:assert/strict'),pool=require('../src/config/database');
async function run(){const c=await pool.connect();const original=pool.connect;
 try{await c.query('BEGIN');
  const row=(await c.query("SELECT dk.id,dk.dot_thuc_tap_id,pc.giang_vien_id FROM dang_ky_thuc_tap dk JOIN phan_cong_giang_vien pc ON pc.dang_ky_thuc_tap_id=dk.id WHERE dk.trang_thai='DANG_THUC_TAP' AND NOT EXISTS(SELECT 1 FROM danh_gia_thuc_tap dg WHERE dg.dang_ky_thuc_tap_id=dk.id) ORDER BY dk.id LIMIT 1")).rows[0];assert.ok(row,'Need an active unevaluated registration');
  const target=(await c.query("SELECT gv.id FROM giang_vien gv JOIN nguoi_dung nd ON nd.id=gv.nguoi_dung_id WHERE gv.id<>$1 AND nd.dang_hoat_dong=true AND nd.vai_tro='GIANG_VIEN' AND (SELECT COUNT(*) FROM phan_cong_giang_vien pc JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id WHERE pc.giang_vien_id=gv.id AND dk.dot_thuc_tap_id=$2)<10 ORDER BY gv.id LIMIT 1",[row.giang_vien_id,row.dot_thuc_tap_id])).rows[0];assert.ok(target);
  const count=async id=>(await c.query('SELECT COUNT(*)::int AS n FROM phan_cong_giang_vien pc JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id WHERE pc.giang_vien_id=$1 AND dk.dot_thuc_tap_id=$2',[id,row.dot_thuc_tap_id])).rows[0].n;
  const beforeOld=await count(row.giang_vien_id),beforeNew=await count(target.id);
  pool.connect=async()=>({release(){},query(sql,params){return c.query(sql==='BEGIN'?'SAVEPOINT reassignment_check':sql==='COMMIT'?'RELEASE SAVEPOINT reassignment_check':sql==='ROLLBACK'?'ROLLBACK TO SAVEPOINT reassignment_check':sql,params);}});
  const controller=require('../src/controllers/assignmentAdminController');
  const change=async(id,teacher)=>{const r={statusCode:200,status(code){this.statusCode=code;return this;},json(body){this.body=body;}};await controller.create({method:'PUT',params:{id:String(id)},body:{giangVienId:String(teacher)}},r);return r;};
  assert.equal((await change(row.id,target.id)).statusCode,200);assert.equal(await count(row.giang_vien_id),beforeOld-1);assert.equal(await count(target.id),beforeNew+1);
  assert.equal((await c.query('SELECT COUNT(*)::int AS n FROM phan_cong_giang_vien WHERE dang_ky_thuc_tap_id=$1',[row.id])).rows[0].n,1);
  assert.equal((await change(row.id,row.giang_vien_id)).statusCode,200);assert.equal(await count(row.giang_vien_id),beforeOld);
  const evaluated=(await c.query('SELECT dang_ky_thuc_tap_id AS id FROM danh_gia_thuc_tap ORDER BY id LIMIT 1')).rows[0];assert.ok(evaluated);assert.equal((await change(evaluated.id,target.id)).statusCode,409);
  console.log('PASS: actual PostgreSQL reassign active, old/new capacity, single assignment, restore lecturer, evaluated history locked. All mutations rolled back.');
 }finally{pool.connect=original;await c.query('ROLLBACK');c.release();await pool.end();}}
run().catch(e=>{console.error('REASSIGN CHECK FAILED:',e.code||e.message);process.exitCode=1;});
