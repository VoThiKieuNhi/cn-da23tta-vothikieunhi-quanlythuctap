const pool=require('../config/database');
const eligibility=require('../services/registrationEligibility');
const {periodSource,tinhTrangThaiDotThucTap}=require('../utils/periodStatus');
const files=require('../services/privateDocumentFiles');
const {emailError,isValidPhone}=require('../utils/validators');
const fail=(status,message)=>Object.assign(new Error(message),{status});
const closed='Cổng đăng ký thực tập hiện không mở.';
function id(value){const text=String(value??'');if(!/^[1-9]\d{0,18}$/.test(text)||BigInt(text)>9223372036854775807n)throw fail(400,'ID không hợp lệ.');return text;}
function report(res,error){
 if(error.status)return res.status(error.status).json({success:false,message:error.message});
 if(error.code==='23505')return res.status(409).json({success:false,message:'Bạn đã đăng ký thực tập trong đợt này.'});
 if(error.code==='23503')return res.status(409).json({success:false,message:'Dữ liệu liên quan đã thay đổi. Vui lòng tải lại.'});
 console.error('STUDENT REGISTRATION ERROR:',/^[0-9A-Z]{5}$/.test(error.code||'')?error.code:'DB_ERROR');
 return res.status(500).json({success:false,message:'Không thể xử lý đăng ký thực tập. Vui lòng thử lại.'});
}
async function profile(client,userId,lock=false){
 const result=await client.query(`SELECT id,ma_sinh_vien AS "maSinhVien",ho_ten AS "hoTen",lop,nganh FROM sinh_vien WHERE nguoi_dung_id=$1${lock?' FOR UPDATE':''}`,[userId]);
 if(!result.rows.length)throw fail(403,'Tài khoản chưa có hồ sơ sinh viên.');return result.rows[0];
}
const periodFields=`dt.id,dt.hoc_ky AS "hocKy",dt.nam_hoc AS "namHoc",
 dt.ngay_bat_dau_dang_ky AS "thoiGianMoDangKy",dt.ngay_ket_thuc_dang_ky AS "thoiGianDongDangKy",
 to_char(dt.ngay_bat_dau_thuc_tap,'YYYY-MM-DD') AS "ngayBatDauThucTap",
 to_char(dt.ngay_ket_thuc_thuc_tap,'YYYY-MM-DD') AS "ngayKetThucThucTap",dt.trang_thai_tu_dong AS "trangThai"`;
async function openPeriods(req,res){try{
 const student=await profile(pool,req.user.id);
 const result=await pool.query(`SELECT ${periodFields},
 EXISTS (SELECT 1 FROM dang_ky_thuc_tap dk WHERE dk.sinh_vien_id=$3 AND dk.dot_thuc_tap_id=dt.id) AS "alreadyRegistered",
 EXISTS (SELECT 1 FROM dang_ky_thuc_tap dk WHERE dk.sinh_vien_id=$3 AND dk.trang_thai IN ('CHO_DUYET','DA_DUYET','DANG_THUC_TAP')
 AND dk.ngay_bat_dau<=dt.ngay_ket_thuc_thuc_tap AND dk.ngay_ket_thuc>=dt.ngay_bat_dau_thuc_tap) AS overlaps
 FROM ${periodSource()} dt WHERE dt.trang_thai_tu_dong=$2 AND ${eligibility.majorEligible()}
 ORDER BY dt.ngay_bat_dau_dang_ky,dt.id`,[new Date(),'DANG_MO_DANG_KY',student.id]);
 res.json({success:true,data:result.rows.map(({alreadyRegistered,overlaps,...row})=>({...row,canRegister:!alreadyRegistered&&!overlaps,blockedReason:alreadyRegistered?'Bạn đã đăng ký đợt này.':overlaps?eligibility.overlapMessage:''}))});
}catch(error){report(res,error);}}
async function companies(req,res){try{
 await profile(pool,req.user.id);
 if(req.query.search!==undefined&&(typeof req.query.search!=='string'||req.query.search.length>200))throw fail(400,'Từ khóa không hợp lệ.');
 const search=`%${(req.query.search||'').trim().replace(/[\\%_]/g,'\\$&')}%`;
 const result=await pool.query(`SELECT dn.id,dn.ten_doanh_nghiep AS "tenDoanhNghiep",dn.dia_chi AS "diaChi",dn.linh_vuc_hoat_dong AS "linhVucHoatDong",dn.nguoi_dai_dien AS "nguoiDaiDien" FROM doanh_nghiep dn WHERE dn.dang_hoat_dong=true AND EXISTS (SELECT 1 FROM can_bo_huong_dan cb JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id WHERE cb.doanh_nghiep_id=dn.id AND cb.dang_hoat_dong=true AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true) AND (dn.ten_doanh_nghiep ILIKE $1 OR dn.dia_chi ILIKE $1 OR dn.linh_vuc_hoat_dong ILIKE $1) ORDER BY dn.ten_doanh_nghiep,dn.id`,[search]);
 res.json({success:true,data:result.rows});
}catch(error){report(res,error);}}
async function supervisors(req,res){try{
 await profile(pool,req.user.id);const companyId=id(req.params.companyId);
 if(!(await pool.query('SELECT id FROM doanh_nghiep WHERE id=$1 AND dang_hoat_dong=true',[companyId])).rows.length)throw fail(404,'Không tìm thấy doanh nghiệp.');
 const result=await pool.query('SELECT id,ho_ten AS "hoTen",chuc_vu AS "chucVu",email,so_dien_thoai AS "soDienThoai" FROM can_bo_huong_dan WHERE doanh_nghiep_id=$1 AND dang_hoat_dong=true ORDER BY ho_ten,id',[companyId]);
 res.json({success:true,data:result.rows});
}catch(error){report(res,error);}}
async function mine(req,res){try{
 const student=await profile(pool,req.user.id);
 const result=await pool.query(`SELECT dk.id,dk.dot_thuc_tap_id AS "dotThucTapId",dk.doanh_nghiep_id AS "doanhNghiepId",dk.can_bo_huong_dan_id AS "canBoHuongDanId",
 dt.hoc_ky AS "hocKy",dt.nam_hoc AS "namHoc",COALESCE(dn.ten_doanh_nghiep,dk.ten_doanh_nghiep_tu_tim) AS "tenDoanhNghiep",COALESCE(dn.dia_chi,dk.dia_chi_doanh_nghiep_tu_tim) AS "diaChiDoanhNghiep",dn.linh_vuc_hoat_dong AS "linhVucHoatDong",
 cb.ho_ten AS "canBoHuongDan",cb.chuc_vu AS "chucVuCanBo",dk.vi_tri_thuc_tap AS "viTriThucTap",
 to_char(dk.ngay_bat_dau,'YYYY-MM-DD') AS "ngayBatDau",to_char(dk.ngay_ket_thuc,'YYYY-MM-DD') AS "ngayKetThuc",
 dk.trang_thai AS "trangThai",dk.ly_do_tu_choi AS "lyDoTuChoi",dk.ngay_tao AS "ngayDangKy",dk.hinh_thuc AS "hinhThuc",dk.trang_thai_kiem_duyet AS "trangThaiKiemDuyet",dk.ly_do_kiem_duyet AS "lyDoKiemDuyet",dk.ten_file_xac_nhan AS "tenFileXacNhan",
 (dk.trang_thai='CHO_DUYET' AND dt.trang_thai_tu_dong='DANG_MO_DANG_KY') AS "coTheChinhSua"
 FROM dang_ky_thuc_tap dk JOIN ${periodSource()} dt ON dt.id=dk.dot_thuc_tap_id
 LEFT JOIN doanh_nghiep dn ON dn.id=dk.doanh_nghiep_id LEFT JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
 WHERE dk.sinh_vien_id=$2 ORDER BY dk.ngay_tao DESC,dk.id DESC`,[new Date(),student.id]);
 res.json({success:true,data:result.rows,student});
}catch(error){report(res,error);}}
function payload(body,create){
 if(!body||typeof body!=='object'||Array.isArray(body))throw fail(400,'Dữ liệu không hợp lệ.');
 if(Object.hasOwn(body,'canBoHuongDanId')||Object.hasOwn(body,'can_bo_huong_dan_id'))throw fail(400,'Sinh viên không được tự chọn cán bộ hướng dẫn doanh nghiệp.');
 const data={doanhNghiepId:id(body.doanhNghiepId)};
 if(create)data.dotThucTapId=id(body.dotThucTapId);
 if(typeof body.viTriThucTap!=='string'||!body.viTriThucTap.trim()||Array.from(body.viTriThucTap.trim()).length>200)throw fail(400,'Vị trí thực tập bắt buộc và tối đa 200 ký tự.');
 data.viTriThucTap=body.viTriThucTap.trim();return data;
}
async function period(client,periodId){
 const result=await client.query(`SELECT ngay_bat_dau_dang_ky AS "ngayBatDauDangKy",ngay_ket_thuc_dang_ky AS "ngayKetThucDangKy",to_char(ngay_bat_dau_thuc_tap,'YYYY-MM-DD') AS "ngayBatDauThucTap",to_char(ngay_ket_thuc_thuc_tap,'YYYY-MM-DD') AS "ngayKetThucThucTap" FROM dot_thuc_tap WHERE id=$1 FOR SHARE`,[periodId]);
 if(!result.rows.length)throw fail(404,'Không tìm thấy đợt thực tập.');return result.rows[0];
}
function requireOpen(dot){if(tinhTrangThaiDotThucTap(dot,new Date())!=='DANG_MO_DANG_KY')throw fail(409,closed);}
async function companySupervisor(client,data){
 const result=await client.query(`SELECT dn.id,EXISTS (SELECT 1 FROM can_bo_huong_dan cb JOIN nguoi_dung nd ON nd.id=cb.nguoi_dung_id WHERE cb.doanh_nghiep_id=dn.id AND cb.dang_hoat_dong=true AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true) AS "hasActiveMentor" FROM doanh_nghiep dn WHERE dn.id=$1 AND dn.dang_hoat_dong=true FOR SHARE OF dn`,[data.doanhNghiepId]);
 if(!result.rows.length)throw fail(404,'Không tìm thấy doanh nghiệp.');
 if(!result.rows[0].hasActiveMentor)throw fail(409,'Doanh nghiệp chưa có tài khoản cán bộ hướng dẫn đang hoạt động nên chưa thể đăng ký.');
}
async function mutate(req,res){
 let client;
 try{
  const create=req.method==='POST',remove=req.method==='DELETE';
  const registrationId=create?null:id(req.params.id),data=remove?null:payload(req.body,create);
  client=await pool.connect();await client.query('BEGIN');const student=await profile(client,req.user.id,true);
  let current;
  if(!create){
   current=(await client.query('SELECT id,dot_thuc_tap_id AS "dotThucTapId",trang_thai AS "trangThai" FROM dang_ky_thuc_tap WHERE id=$1 AND sinh_vien_id=$2 FOR UPDATE',[registrationId,student.id])).rows[0];
   if(!current)throw fail(404,'Không tìm thấy đăng ký của bạn.');
   if(current.trangThai!=='CHO_DUYET')throw fail(409,'Đăng ký đã được xử lý và không thể chỉnh sửa.');
  }
  const periodId=create?data.dotThucTapId:current.dotThucTapId,dot=await period(client,periodId);requireOpen(dot);
  if(create && (await client.query('SELECT id FROM dang_ky_thuc_tap WHERE sinh_vien_id=$1 AND dot_thuc_tap_id=$2',[student.id,periodId])).rows.length)throw fail(409,'Bạn đã đăng ký thực tập trong đợt này.');
  if(!remove)await eligibility.check(client,student.id,periodId,dot,registrationId);
  if(!remove)await companySupervisor(client,data);
  requireOpen(dot); // Recheck server clock after any lock waits.
  let result;
   if(create)result=await client.query(`INSERT INTO dang_ky_thuc_tap (sinh_vien_id,dot_thuc_tap_id,doanh_nghiep_id,can_bo_huong_dan_id,vi_tri_thuc_tap,ngay_bat_dau,ngay_ket_thuc,trang_thai,ly_do_tu_choi) VALUES ($1,$2,$3,NULL,$4,$5,$6,'CHO_DUYET',NULL) RETURNING id`,[student.id,periodId,data.doanhNghiepId,data.viTriThucTap,dot.ngayBatDauThucTap,dot.ngayKetThucThucTap]);
  else if(remove)result=await client.query('DELETE FROM dang_ky_thuc_tap WHERE id=$1 AND sinh_vien_id=$2 RETURNING id',[registrationId,student.id]);
   else result=await client.query('UPDATE dang_ky_thuc_tap SET doanh_nghiep_id=$1,vi_tri_thuc_tap=$2,ngay_cap_nhat=NOW() WHERE id=$3 AND sinh_vien_id=$4 RETURNING id',[data.doanhNghiepId,data.viTriThucTap,registrationId,student.id]);
  await client.query('COMMIT');res.status(create?201:200).json({success:true,data:result.rows[0],message:create?'Đăng ký thực tập đã được gửi và đang chờ duyệt.':remove?'Đã hủy đăng ký thực tập.':'Đã cập nhật đăng ký thực tập.'});
 }catch(error){if(client)try{await client.query('ROLLBACK');}catch{/* keep original error */}report(res,error);}finally{client?.release();}
}
async function selfFound(req,res){let stored;let client;try{const body=req.body||{};if(Object.hasOwn(body,'canBoHuongDanId')||Object.hasOwn(body,'can_bo_huong_dan_id'))throw fail(400,'Sinh viên không được tự chọn cán bộ hướng dẫn doanh nghiệp.');const periodId=id(body.dotThucTapId);const text=(key,label,max,required=true)=>{const value=body[key];if(typeof value!=='string'||required&&!value.trim()||value.length>max)throw fail(400,label+' không hợp lệ.');return value.trim()||null;};if(!req.file)throw fail(400,'Bắt buộc đính kèm giấy xác nhận tiếp nhận.');const ext=files.validate(req.file);if(!['.pdf','.jpg','.jpeg','.png'].includes(ext))throw fail(400,'Giấy xác nhận chỉ nhận PDF, JPG, JPEG hoặc PNG.');const name=text('tenDoanhNghiep','Tên doanh nghiệp',200);const address=text('diaChi','Địa chỉ doanh nghiệp',2000);const companyEmail=text('emailDoanhNghiep','Email doanh nghiệp',254,false);const companyPhone=text('soDienThoaiDoanhNghiep','Số điện thoại doanh nghiệp',20,false);if(companyEmail&&emailError(companyEmail))throw fail(400,emailError(companyEmail));if(companyPhone&&!/^[+\d() .-]{3,20}$/.test(companyPhone))throw fail(400,'Số điện thoại doanh nghiệp không hợp lệ.');if(!companyEmail&&!companyPhone)throw fail(400,'Cần email hoặc số điện thoại doanh nghiệp.');const mentorName=text('hoTenNguoiHuongDan','Họ tên người hướng dẫn',150);const mentorTitle=text('chucVuNguoiHuongDan','Chức vụ người hướng dẫn',100);const mentorEmail=text('emailNguoiHuongDan','Email người hướng dẫn',254,false);const mentorPhone=text('soDienThoaiNguoiHuongDan','Số điện thoại người hướng dẫn',20,false);if(mentorEmail&&emailError(mentorEmail))throw fail(400,emailError(mentorEmail));if(mentorPhone&&!isValidPhone(mentorPhone))throw fail(400,'Số điện thoại người hướng dẫn phải gồm đúng 10 chữ số.');if(!mentorEmail&&!mentorPhone)throw fail(400,'Cần email hoặc số điện thoại người hướng dẫn.');const position=text('viTriThucTap','Vị trí thực tập',200);const work=text('noiDungCongViec','Nội dung công việc dự kiến',10000);const student=await profile(pool,req.user.id);client=await pool.connect();await client.query('BEGIN');const dot=await period(client,periodId);requireOpen(dot);if((await client.query('SELECT id FROM dang_ky_thuc_tap WHERE sinh_vien_id=$1 AND dot_thuc_tap_id=$2 FOR UPDATE',[student.id,periodId])).rows.length)throw fail(409,'Bạn đã đăng ký thực tập trong đợt này.');await eligibility.check(client,student.id,periodId,dot);const overlap=await client.query(`SELECT id FROM dang_ky_thuc_tap WHERE sinh_vien_id=$1 AND trang_thai IN ('CHO_DUYET','DA_DUYET','DANG_THUC_TAP') AND ngay_bat_dau<=$3 AND ngay_ket_thuc>=$2 LIMIT 1`,[student.id,dot.ngayKetThucThucTap,dot.ngayBatDauThucTap]);if(overlap.rows.length)throw fail(409,eligibility.overlapMessage);const saved=await files.save(req.file,'acceptance');stored=saved.path;const row=(await client.query(`INSERT INTO dang_ky_thuc_tap(sinh_vien_id,dot_thuc_tap_id,vi_tri_thuc_tap,ngay_bat_dau,ngay_ket_thuc,trang_thai,hinh_thuc,trang_thai_kiem_duyet,ten_doanh_nghiep_tu_tim,dia_chi_doanh_nghiep_tu_tim,lien_he_doanh_nghiep_tu_tim,ten_nguoi_huong_dan_tu_tim,chuc_vu_nguoi_huong_dan_tu_tim,email_nguoi_huong_dan_tu_tim,sdt_nguoi_huong_dan_tu_tim,noi_dung_cong_viec_du_kien,ten_file_xac_nhan,duong_dan_file_xac_nhan) VALUES($1,$2,$3,$4,$5,'CHO_DUYET','TU_TIM_DOANH_NGHIEP','CHO_KIEM_DUYET',$6,$7,$8,$9,$10,$11,$12,$13,$14,$15) RETURNING id`,[student.id,periodId,position,dot.ngayBatDauThucTap,dot.ngayKetThucThucTap,name,address,[companyEmail,companyPhone].filter(Boolean).join(' · '),mentorName,mentorTitle,mentorEmail,mentorPhone,work,saved.name,saved.path])).rows[0];await client.query('COMMIT');stored=null;res.status(201).json({success:true,data:row,message:'Hồ sơ tự tìm doanh nghiệp đã gửi, chờ Admin kiểm tra.'});}catch(e){if(client)await client.query('ROLLBACK').catch(()=>{});if(stored)await files.cleanup(stored);report(res,e);}finally{client?.release();}}

module.exports={openPeriods,companies,supervisors,mine,mutate,selfFound};
