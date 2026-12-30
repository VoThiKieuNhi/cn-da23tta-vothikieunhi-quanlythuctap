const { emailError, isValidPhone, isValidCompanyPhone, messages } = require('../utils/validators');
const pool = require('../config/database');
const bcrypt = require('bcryptjs');

const companyFields = `dn.id, dn.ten_doanh_nghiep AS "tenDoanhNghiep", dn.dia_chi AS "diaChi",
  dn.so_dien_thoai AS "soDienThoai", dn.email, dn.linh_vuc_hoat_dong AS "linhVucHoatDong",
  dn.nguoi_dai_dien AS "nguoiDaiDien", dn.ngay_tao AS "ngayTao",
  dn.ma_so_thue AS "maSoThue",dn.website,dn.dang_hoat_dong AS "dangHoatDong",
  (SELECT COUNT(*)::int FROM can_bo_huong_dan cb WHERE cb.doanh_nghiep_id=dn.id) AS "soCanBoHuongDan",
  (SELECT COUNT(*)::int FROM can_bo_huong_dan cb JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id AND nd.vai_tro='MENTOR' WHERE cb.doanh_nghiep_id=dn.id) AS "soTaiKhoanHuongDan"`;
const supervisorFields = `id, ho_ten AS "hoTen", chuc_vu AS "chucVu", email, so_dien_thoai AS "soDienThoai",dang_hoat_dong AS "dangHoatDong",nguoi_dung_id AS "nguoiDungId",la_mac_dinh AS "laMacDinh"`;
const companySpec = [['tenDoanhNghiep',200,true],['diaChi',null,true],['soDienThoai',20],['email',150],['linhVucHoatDong',200],['nguoiDaiDien',150],['maSoThue',30],['website',255]];
const supervisorSpec = [['hoTen',150,true],['chucVu',100],['email',150],['soDienThoai',20]];
const companyConflict = 'Không thể xóa doanh nghiệp đã phát sinh dữ liệu thực tập.';
const supervisorConflict = 'Không thể xóa cán bộ hướng dẫn đã được phân công cho sinh viên thực tập.';
const fail = (status,message) => Object.assign(new Error(message),{status});
function id(value) {
  if (!/^[1-9]\d{0,18}$/.test(value || '') || BigInt(value)>9223372036854775807n) throw fail(400,'ID không hợp lệ.');
  return value;
}
function validate(body,spec) {
  if (!body || typeof body!=='object' || Array.isArray(body)) throw fail(400,'Dữ liệu không hợp lệ.');
  const data={};
  for(const [key,max,required] of spec) {
    if(body[key]!=null && typeof body[key]!=='string') throw fail(400,`Trường ${key} không hợp lệ.`);
    const value=(body[key] || '').trim();
    if(required && !value) throw fail(400,`Vui lòng nhập ${key}.`);
    if(max && Array.from(value).length>max) throw fail(400,`Trường ${key} tối đa ${max} ký tự.`);
    data[key]=value || null;
  }
  if(data.email) {
    if(emailError(data.email,spec===supervisorSpec?'MENTOR':undefined)) throw fail(400,emailError(data.email,spec===supervisorSpec?'MENTOR':undefined));
    data.email=data.email.toLowerCase();
  }
  if(spec===supervisorSpec && data.soDienThoai && !isValidPhone(data.soDienThoai)) throw fail(400,messages.phone);
  if(spec===companySpec && data.soDienThoai && !isValidCompanyPhone(data.soDienThoai)) throw fail(400,'Số điện thoại doanh nghiệp không hợp lệ.');
  return data;
}
function errorResponse(res,error,conflict=companyConflict) {
  if(error.status) return res.status(error.status).json({success:false,message:error.message,...(error.field?{field:error.field}:{})});
  if(error.code==='23503') return res.status(409).json({success:false,message:conflict});
  if(error.code==='23505') {
    const constraint=error.constraint||'';
    const field=constraint==='uq_doanh_nghiep_ma_so_thue_normalized'?'maSoThue':constraint==='uq_doanh_nghiep_ten_chuan_hoa'?'tenDoanhNghiep':constraint.includes('can_bo_huong_dan_email')?'email':'email';
    const message=field==='maSoThue'?'Mã số thuế đã tồn tại.':field==='tenDoanhNghiep'?'Doanh nghiệp này đã có trong hệ thống.':'Email tài khoản cán bộ hướng dẫn đã được sử dụng.';
    return res.status(409).json({success:false,message,field});
  }
  console.error('COMPANY ADMIN ERROR:',/^[0-9A-Z]{5}$/.test(error.code || '')?error.code:'DB_ERROR');
  return res.status(500).json({success:false,message:'Không thể xử lý dữ liệu. Vui lòng thử lại.'});
}
async function transaction(work) {
  const client=await pool.connect();
  try { await client.query('BEGIN'); const result=await work(client); await client.query('COMMIT');return result; }
  catch(error){try{await client.query('ROLLBACK');}catch{/* preserve original failure */}throw error;}
  finally{client.release();}
}
async function requireCompany(client,companyId,lock=false) {
  const result=await client.query(`SELECT id FROM doanh_nghiep WHERE id=$1${lock?' FOR UPDATE':''}`,[companyId]);
  if(!result.rows.length) throw fail(404,'Không tìm thấy doanh nghiệp.');
}
async function readCompany(client,companyId) {
  const result=await client.query(`SELECT ${companyFields} FROM doanh_nghiep dn WHERE dn.id=$1`,[companyId]);
  if(!result.rows.length) throw fail(404,'Không tìm thấy doanh nghiệp.');
  return result.rows[0];
}
async function readSupervisors(client,companyId) {
  return (await client.query(`SELECT cb.id,cb.ho_ten AS "hoTen",cb.chuc_vu AS "chucVu",cb.email,cb.so_dien_thoai AS "soDienThoai",
      cb.dang_hoat_dong AS "dangHoatDong",cb.nguoi_dung_id AS "nguoiDungId",cb.la_mac_dinh AS "laMacDinh",nd.email AS "emailDangNhap",
      (nd.id IS NOT NULL) AS "daCapTaiKhoan",
      CASE WHEN nd.id IS NULL THEN NULL ELSE nd.dang_hoat_dong AND cb.dang_hoat_dong AND dn.dang_hoat_dong END AS "taiKhoanHoatDong"
    FROM can_bo_huong_dan cb JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id
    LEFT JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id AND nd.vai_tro='MENTOR'
    WHERE cb.doanh_nghiep_id=$1 ORDER BY cb.ngay_tao DESC,cb.id DESC`,[companyId])).rows;
}
async function setDefaultIfUnambiguous(client,companyId){
  await client.query(`UPDATE can_bo_huong_dan cb SET la_mac_dinh=false,ngay_cap_nhat=NOW()
    WHERE cb.doanh_nghiep_id=$1 AND cb.la_mac_dinh=true AND NOT (cb.dang_hoat_dong AND EXISTS(
      SELECT 1 FROM nguoi_dung nd JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id
      WHERE nd.id=cb.nguoi_dung_id AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true AND dn.dang_hoat_dong=true))`,[companyId]);
  const candidates=await client.query(`SELECT cb.id FROM can_bo_huong_dan cb
    JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true
    JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id AND dn.dang_hoat_dong=true
    WHERE cb.doanh_nghiep_id=$1 AND cb.dang_hoat_dong=true ORDER BY cb.ngay_tao,cb.id`,[companyId]);
  if(candidates.rows.length===1)await client.query('UPDATE can_bo_huong_dan SET la_mac_dinh=true,ngay_cap_nhat=NOW() WHERE id=$1 AND doanh_nghiep_id=$2',[candidates.rows[0].id,companyId]);
}
function normalizedCompanyName(value){return String(value||'').trim().replace(/\s+/gu,' ').toLocaleLowerCase('vi');}
function normalizedTaxCode(value){return String(value||'').trim().replace(/[\s-]+/gu,'').toLocaleUpperCase('en');}
async function lockCompanyIdentity(client,data){
  const keys=[`company-name:${normalizedCompanyName(data.tenDoanhNghiep)}`];
  const tax=normalizedTaxCode(data.maSoThue);if(tax)keys.push(`company-tax:${tax}`);
  for(const key of keys.sort())await client.query('SELECT pg_advisory_xact_lock(hashtextextended($1,0))',[key]);
}
async function checkCompanyDuplicates(client,data,companyId=null){
  const tax=normalizedTaxCode(data.maSoThue);
  if(tax){
    const duplicate=await client.query(`SELECT id FROM doanh_nghiep WHERE upper(regexp_replace(btrim(COALESCE(ma_so_thue,'')),'[[:space:]-]+','','g'))=$1 AND NULLIF(btrim(COALESCE(ma_so_thue,'')),'') IS NOT NULL AND ($2::bigint IS NULL OR id<>$2)`,[tax,companyId]);
    if(duplicate.rows.length)throw Object.assign(fail(409,'Mã số thuế đã tồn tại.'),{field:'maSoThue'});
  }
  const name=normalizedCompanyName(data.tenDoanhNghiep);
  const duplicate=await client.query(`SELECT id FROM doanh_nghiep WHERE lower(regexp_replace(btrim(ten_doanh_nghiep),'[[:space:]]+',' ','g'))=$1 AND ($2::bigint IS NULL OR id<>$2) AND ($3::text IS NULL OR NULLIF(upper(regexp_replace(btrim(COALESCE(ma_so_thue,'')),'[[:space:]-]+','','g')),'') IS NULL OR upper(regexp_replace(btrim(COALESCE(ma_so_thue,'')),'[[:space:]-]+','','g'))=$3)`,[name,companyId,tax||null]);
  if(duplicate.rows.length)throw Object.assign(fail(409,'Doanh nghiệp này đã có trong hệ thống.'),{field:'tenDoanhNghiep'});
}
async function checkSupervisorEmail(client,email,supervisorId=null,userId=null){
  if(!email)return;
  const profile=await client.query('SELECT id FROM can_bo_huong_dan WHERE lower(btrim(email))=lower(btrim($1)) AND ($2::bigint IS NULL OR id<>$2)',[email,supervisorId]);
  if(profile.rows.length)throw Object.assign(fail(409,'Email cán bộ hướng dẫn đã được sử dụng.'),{field:'email'});
  const account=await client.query('SELECT id FROM nguoi_dung WHERE lower(email)=lower($1) AND ($2::bigint IS NULL OR id<>$2)',[email,userId]);
  if(account.rows.length)throw Object.assign(fail(409,'Email tài khoản cán bộ hướng dẫn đã được sử dụng.'),{field:'email'});
}
async function list(req,res) {
  try {
    const q=req.query;
    for(const key of ['page','limit','search','linhVuc','trangThai']) if(q[key]!==undefined && typeof q[key]!=='string') throw fail(400,'Bộ lọc không hợp lệ.');
    const page=Number(q.page || 1),limit=Number(q.limit || 10);
    if(!Number.isInteger(page)||page<1||page>1000000||!Number.isInteger(limit)||limit<1||limit>100) throw fail(400,'Phân trang không hợp lệ.');
    if((q.search?.length || 0)>200 || (q.linhVuc?.length || 0)>200) throw fail(400,'Bộ lọc quá dài.');
    const values=[],clauses=[];
    if(q.search?.trim()) {values.push(`%${q.search.trim().replace(/[\\%_]/g,'\\$&')}%`);clauses.push('(dn.ten_doanh_nghiep ILIKE $1 OR dn.dia_chi ILIKE $1 OR dn.email ILIKE $1 OR dn.nguoi_dai_dien ILIKE $1 OR EXISTS (SELECT 1 FROM can_bo_huong_dan cb JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id AND nd.vai_tro=\'MENTOR\' WHERE cb.doanh_nghiep_id=dn.id AND nd.email ILIKE $1))');}
    if(q.linhVuc){values.push(q.linhVuc);clauses.push(`dn.linh_vuc_hoat_dong=$${values.length}`);}
    if(q.trangThai==='DANG_HOAT_DONG'||q.trangThai==='NGUNG_HOAT_DONG'){values.push(q.trangThai==='DANG_HOAT_DONG');clauses.push(`dn.dang_hoat_dong=$${values.length}`);}else if(q.trangThai)throw fail(400,'Trạng thái doanh nghiệp không hợp lệ.');
    const where=clauses.length?'WHERE '+clauses.join(' AND '):'';
    const [count,records,options]=await Promise.all([
      pool.query(`SELECT COUNT(*)::int AS total FROM doanh_nghiep dn ${where}`,values),
      pool.query(`SELECT ${companyFields} FROM doanh_nghiep dn ${where} ORDER BY dn.ngay_tao DESC,dn.id DESC LIMIT $${values.length+1} OFFSET $${values.length+2}`,[...values,limit,(page-1)*limit]),
      pool.query("SELECT DISTINCT linh_vuc_hoat_dong AS value FROM doanh_nghiep WHERE NULLIF(TRIM(linh_vuc_hoat_dong),'') IS NOT NULL ORDER BY value"),
    ]);
    const total=count.rows[0].total;
    res.json({success:true,data:records.rows,pagination:{page,limit,total,totalPages:Math.ceil(total/limit)},filters:{linhVuc:options.rows.map(x=>x.value)}});
  }catch(error){errorResponse(res,error);}
}
async function detail(req,res) {
  try{const companyId=id(req.params.id);const record=await readCompany(pool,companyId);record.canBoHuongDan=await readSupervisors(pool,companyId);res.json({success:true,data:record});}
  catch(error){errorResponse(res,error);}
}
async function create(req,res) {
  try {
    const d=validate(req.body,companySpec);
    const result=await transaction(async client=>{await lockCompanyIdentity(client,d);await checkCompanyDuplicates(client,d);return client.query(`INSERT INTO doanh_nghiep (ten_doanh_nghiep,dia_chi,so_dien_thoai,email,linh_vuc_hoat_dong,nguoi_dai_dien,ma_so_thue,website) VALUES ($1,$2,$3,$4,$5,$6,$7,$8) RETURNING id`,[d.tenDoanhNghiep,d.diaChi,d.soDienThoai,d.email,d.linhVucHoatDong,d.nguoiDaiDien,d.maSoThue,d.website]);});
    res.status(201).json({success:true,data:{id:result.rows[0].id},message:'Thêm doanh nghiệp thành công.'});
  }catch(error){errorResponse(res,error);}
}
async function update(req,res) {
  try {
    const companyId=id(req.params.id),d=validate(req.body,companySpec);
    const result=await transaction(async client=>{await requireCompany(client,companyId,true);await lockCompanyIdentity(client,d);await checkCompanyDuplicates(client,d,companyId);return client.query(`UPDATE doanh_nghiep SET ten_doanh_nghiep=$1,dia_chi=$2,so_dien_thoai=$3,email=$4,linh_vuc_hoat_dong=$5,nguoi_dai_dien=$6,ma_so_thue=$7,website=$8,ngay_cap_nhat=NOW() WHERE id=$9 RETURNING id`,[d.tenDoanhNghiep,d.diaChi,d.soDienThoai,d.email,d.linhVucHoatDong,d.nguoiDaiDien,d.maSoThue,d.website,companyId]);});
    if(!result.rows.length)throw fail(404,'Không tìm thấy doanh nghiệp.');
    res.json({success:true,data:{id:companyId},message:'Cập nhật doanh nghiệp thành công.'});
  }catch(error){errorResponse(res,error);}
}
async function remove(req,res) {
  try {
    const companyId=id(req.params.id);
    await transaction(async client=>{
      await requireCompany(client,companyId,true);
      // Lock child rows as well so new registrations cannot race the checks.
      await client.query('SELECT id FROM can_bo_huong_dan WHERE doanh_nghiep_id=$1 ORDER BY id FOR UPDATE',[companyId]);
      const used=await client.query(`SELECT dk.id FROM dang_ky_thuc_tap dk WHERE dk.doanh_nghiep_id=$1
        OR dk.can_bo_huong_dan_id IN (SELECT id FROM can_bo_huong_dan WHERE doanh_nghiep_id=$1) LIMIT 1`,[companyId]);
      if(used.rows.length)throw fail(409,companyConflict);
      await client.query('DELETE FROM can_bo_huong_dan WHERE doanh_nghiep_id=$1',[companyId]);
      await client.query('DELETE FROM doanh_nghiep WHERE id=$1',[companyId]);
    });
    res.json({success:true,message:'Xóa doanh nghiệp thành công.'});
  }catch(error){errorResponse(res,error);}
}
async function supervisors(req,res) {
  try{const companyId=id(req.params.companyId);await requireCompany(pool,companyId);res.json({success:true,data:await readSupervisors(pool,companyId)});}
  catch(error){errorResponse(res,error);}
}
async function saveSupervisor(req,res) {
  try {
    const companyId=id(req.params.companyId),supervisorId=req.params.supervisorId?id(req.params.supervisorId):null;
    const d=validate(req.body,supervisorSpec);
    if(req.body.password!==undefined||req.body.confirmPassword!==undefined)throw fail(400,'Admin không được nhập hoặc đặt lại mật khẩu cán bộ.');
    const createAccount=!supervisorId&&req.body.createAccount===true;
    if(createAccount){
      if(!d.email)throw fail(400,'Email đăng nhập là bắt buộc khi tạo tài khoản.');
      if(typeof req.body.dangHoatDong!=='boolean')throw fail(400,'Trạng thái tài khoản không hợp lệ.');
    }
    const record=await transaction(async client=>{
      await requireCompany(client,companyId,true);
      let result;
      if (supervisorId) {
        const current=(await client.query('SELECT id,nguoi_dung_id AS "nguoiDungId" FROM can_bo_huong_dan WHERE id=$1 AND doanh_nghiep_id=$2 FOR UPDATE',[supervisorId,companyId])).rows[0];
        if(!current) throw fail(404,'Không tìm thấy cán bộ hướng dẫn thuộc doanh nghiệp này.');
        await checkSupervisorEmail(client,d.email,supervisorId,current.nguoiDungId);
        if(current.nguoiDungId && !d.email) throw fail(400,'Cán bộ đã có tài khoản Mentor nên email đăng nhập không được để trống.');
        if(current.nguoiDungId) {
          const account=await client.query('UPDATE nguoi_dung SET email=$1 WHERE id=$2 AND vai_tro=\'MENTOR\' RETURNING id', [d.email,current.nguoiDungId]);
          if(!account.rows.length) throw fail(409,'Tài khoản Mentor liên kết không còn hợp lệ.');
        }
        result=await client.query(`UPDATE can_bo_huong_dan SET ho_ten=$1,chuc_vu=$2,email=$3,so_dien_thoai=$4,ngay_cap_nhat=NOW() WHERE id=$5 AND doanh_nghiep_id=$6 RETURNING ${supervisorFields}`,[d.hoTen,d.chucVu,d.email,d.soDienThoai,supervisorId,companyId]);
      } else {
        await checkSupervisorEmail(client,d.email);
        if(createAccount){
          const hash=await bcrypt.hash('12345678',12);
          const account=await client.query("INSERT INTO nguoi_dung(email,mat_khau_hash,vai_tro,dang_hoat_dong,must_change_password) VALUES($1,$2,'MENTOR',$3,false) RETURNING id",[d.email,hash,req.body.dangHoatDong]);
          result=await client.query(`INSERT INTO can_bo_huong_dan (nguoi_dung_id,ho_ten,chuc_vu,email,so_dien_thoai,doanh_nghiep_id,dang_hoat_dong) VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING ${supervisorFields}`,[account.rows[0].id,d.hoTen,d.chucVu,d.email,d.soDienThoai,companyId,req.body.dangHoatDong]);
        }else result=await client.query(`INSERT INTO can_bo_huong_dan (ho_ten,chuc_vu,email,so_dien_thoai,doanh_nghiep_id) VALUES ($1,$2,$3,$4,$5) RETURNING ${supervisorFields}`,[d.hoTen,d.chucVu,d.email,d.soDienThoai,companyId]);
      }
      if(!result.rows.length)throw fail(404,'Không tìm thấy cán bộ hướng dẫn thuộc doanh nghiệp này.');
      if(createAccount)await setDefaultIfUnambiguous(client,companyId);
      return result.rows[0];
    });
    res.status(supervisorId?200:201).json({success:true,data:record,message:'Lưu cán bộ hướng dẫn thành công.'});
  }catch(error){errorResponse(res,error,supervisorConflict);}
}
async function removeSupervisor(req,res) {
  try {
    const companyId=id(req.params.companyId),supervisorId=id(req.params.supervisorId);
    await transaction(async client=>{
      await requireCompany(client,companyId,true);
      const record=await client.query('SELECT id FROM can_bo_huong_dan WHERE id=$1 AND doanh_nghiep_id=$2 FOR UPDATE',[supervisorId,companyId]);
      if(!record.rows.length)throw fail(404,'Không tìm thấy cán bộ hướng dẫn thuộc doanh nghiệp này.');
      const used=await client.query('SELECT id FROM dang_ky_thuc_tap WHERE can_bo_huong_dan_id=$1 LIMIT 1',[supervisorId]);
      if(used.rows.length)throw fail(409,supervisorConflict);
      await client.query('DELETE FROM can_bo_huong_dan WHERE id=$1 AND doanh_nghiep_id=$2',[supervisorId,companyId]);
    });
    res.json({success:true,message:'Xóa cán bộ hướng dẫn thành công.'});
  }catch(error){errorResponse(res,error,supervisorConflict);}
}
async function activity(req,res){try{const companyId=id(req.params.id),active=req.body?.dangHoatDong;if(typeof active!=='boolean')throw fail(400,'Trạng thái không hợp lệ.');const result=await pool.query('UPDATE doanh_nghiep SET dang_hoat_dong=$1,ngay_cap_nhat=NOW() WHERE id=$2 RETURNING id,dang_hoat_dong AS "dangHoatDong"',[active,companyId]);if(!result.rows.length)throw fail(404,'Không tìm thấy doanh nghiệp.');res.json({success:true,data:result.rows[0]});}catch(e){errorResponse(res,e);}}
async function supervisorActivity(req,res){
  try{
    const companyId=id(req.params.companyId),supervisorId=id(req.params.supervisorId),active=req.body?.dangHoatDong;
    if(typeof active!=='boolean')throw fail(400,'Trang thai khong hop le.');
    const record=await transaction(async c=>{
      await requireCompany(c,companyId,true);
      const cb=(await c.query('UPDATE can_bo_huong_dan SET dang_hoat_dong=$1,ngay_cap_nhat=NOW() WHERE id=$2 AND doanh_nghiep_id=$3 RETURNING id,nguoi_dung_id AS "nguoiDungId",dang_hoat_dong AS "dangHoatDong"',[active,supervisorId,companyId])).rows[0];
      if(!cb)throw fail(404,'Can bo huong dan khong ton tai.');
      if(cb.nguoiDungId)await c.query('UPDATE nguoi_dung SET dang_hoat_dong=$1,ngay_cap_nhat=NOW() WHERE id=$2 AND vai_tro=$3',[active,cb.nguoiDungId,'MENTOR']);
      await setDefaultIfUnambiguous(c,companyId);
      return cb;
    });
    res.json({success:true,data:record});
  }catch(e){errorResponse(res,e,supervisorConflict);}
}
async function createMentorAccount(req,res){
  try{
    const companyId=id(req.params.companyId),supervisorId=id(req.params.supervisorId),rawEmail=req.body?.email;
    if(req.body?.password!==undefined||req.body?.confirmPassword!==undefined)throw fail(400,'Admin không được nhập hoặc đặt lại mật khẩu cán bộ.');
    if(typeof rawEmail!=='string'||!rawEmail.trim())throw fail(400,'Email Mentor bat buoc.');
    const email=rawEmail.trim().toLowerCase(),emailValidation=emailError(email,'MENTOR');
    if(emailValidation)throw fail(400,emailValidation);
    const active=req.body?.dangHoatDong===undefined?true:req.body.dangHoatDong;
    if(typeof active!=='boolean')throw fail(400,'Trang thai tai khoan khong hop le.');
    const result=await transaction(async c=>{
      await requireCompany(c,companyId,true);
      const cb=(await c.query('SELECT id,email,nguoi_dung_id AS "nguoiDungId" FROM can_bo_huong_dan WHERE id=$1 AND doanh_nghiep_id=$2 FOR UPDATE',[supervisorId,companyId])).rows[0];
      if(!cb)throw fail(404,'Can bo huong dan khong ton tai.');
      if(cb.email?.trim().toLowerCase()!==email)throw fail(400,'Email tai khoan phai trung email can bo huong dan.');
      if(cb.nguoiDungId)throw fail(409,'Tài khoản đã được cấp. Admin không thể thay đổi hoặc đặt lại mật khẩu.');
      await checkSupervisorEmail(c,email,supervisorId,cb.nguoiDungId);
      const user=(await c.query('SELECT id,vai_tro FROM nguoi_dung WHERE LOWER(email)=LOWER($1) FOR UPDATE',[email])).rows[0];
      if(user)throw Object.assign(fail(409,'Email tài khoản cán bộ hướng dẫn đã được sử dụng.'),{field:'email'});
      const hash=await bcrypt.hash('12345678',12);
      const created=(await c.query("INSERT INTO nguoi_dung(email,mat_khau_hash,vai_tro,dang_hoat_dong,must_change_password) VALUES($1,$2,'MENTOR',$3,false) RETURNING id,vai_tro,dang_hoat_dong",[email,hash,active])).rows[0];
      const userId=created.id;
      await c.query('UPDATE can_bo_huong_dan SET nguoi_dung_id=$1,dang_hoat_dong=$2,ngay_cap_nhat=NOW() WHERE id=$3 AND doanh_nghiep_id=$4',[userId,active,supervisorId,companyId]);
      await setDefaultIfUnambiguous(c,companyId);
      return {nguoiDungId:userId,email,vaiTro:'MENTOR',dangHoatDong:active,created:true};
    });
    res.status(result.created ? 201 : 200).json({success:true,data:result,message:'Da tao hoac cap nhat tai khoan Mentor.'});
  }catch(e){errorResponse(res,e,supervisorConflict);}
}
async function setDefaultSupervisor(req,res){
  try{
    const companyId=id(req.params.companyId),supervisorId=id(req.params.supervisorId);
    await transaction(async c=>{
      await requireCompany(c,companyId,true);
      const eligible=(await c.query(`SELECT cb.id FROM can_bo_huong_dan cb JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id AND dn.dang_hoat_dong=true WHERE cb.id=$1 AND cb.doanh_nghiep_id=$2 AND cb.dang_hoat_dong=true FOR UPDATE OF cb,nd`,[supervisorId,companyId])).rows[0];
      if(!eligible)throw fail(409,'Chỉ cán bộ có tài khoản Mentor đang hoạt động thuộc doanh nghiệp này mới được đặt làm mặc định.');
      await c.query('UPDATE can_bo_huong_dan SET la_mac_dinh=false,ngay_cap_nhat=NOW() WHERE doanh_nghiep_id=$1 AND la_mac_dinh=true',[companyId]);
      await c.query('UPDATE can_bo_huong_dan SET la_mac_dinh=true,ngay_cap_nhat=NOW() WHERE id=$1 AND doanh_nghiep_id=$2',[supervisorId,companyId]);
    });
    res.json({success:true,message:'Đã cập nhật cán bộ hướng dẫn mặc định của doanh nghiệp.'});
  }catch(e){errorResponse(res,e,supervisorConflict);}
}
async function companyStudents(req,res){try{const companyId=id(req.params.id);const rows=(await pool.query(`SELECT dk.id,sv.ma_sinh_vien AS "maSinhVien",sv.ho_ten AS "hoTen",sv.lop,dt.hoc_ky AS "hocKy",dt.nam_hoc AS "namHoc",dk.trang_thai AS "trangThai",cb.ho_ten AS "canBoHuongDan",dg.diem_tong::float8 AS "diemTong",CASE WHEN dg.id IS NULL THEN 'CHUA_DANH_GIA' ELSE 'DA_DANH_GIA' END AS "trangThaiDanhGia" FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id JOIN dot_thuc_tap dt ON dt.id=dk.dot_thuc_tap_id LEFT JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id LEFT JOIN LATERAL (SELECT d.id,d.diem_tong FROM danh_gia_thuc_tap d WHERE d.dang_ky_thuc_tap_id=dk.id ORDER BY d.ngay_danh_gia DESC NULLS LAST,d.id DESC LIMIT 1) dg ON true WHERE dk.doanh_nghiep_id=$1 ORDER BY dt.nam_hoc DESC,sv.ho_ten`,[companyId])).rows;res.json({success:true,data:rows});}catch(e){errorResponse(res,e);}}
module.exports={list,detail,create,update,remove,supervisors,saveSupervisor,removeSupervisor,activity,supervisorActivity,createMentorAccount,setDefaultSupervisor,companyStudents};
