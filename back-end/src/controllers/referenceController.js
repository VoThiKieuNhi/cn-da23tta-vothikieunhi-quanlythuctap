const pool=require('../config/database');
const ref=require('../services/referenceService');
const {emailError}=require('../utils/validators');
function handle(res,error){if(error.status)return res.status(error.status).json({success:false,message:error.message});console.error('REFERENCE ERROR:',/^[0-9A-Z]{5}$/.test(error.code||'')?error.code:'DB_ERROR');res.status(500).json({success:false,message:'Không thể tải danh mục TVU. Vui lòng thử lại.'});}
async function majors(_req,res){try{
 const rows=(await pool.query(`SELECT n.id,n.ma_nganh AS "maNganh",n.ten_nganh AS "tenNganh",n.nhom_nganh AS "nhomNganh",n.ghi_chu_lop AS "ghiChuLop",COALESCE((SELECT json_agg(json_build_object('cohort',m.khoa_nhap_hoc,'prefix',m.prefix_mssv)) FROM ma_mssv_nganh m WHERE m.nganh_id=n.id AND m.xac_minh=true),'[]'::json) AS "mssvRules",COALESCE((SELECT array_agg(y.khoa ORDER BY y.khoa) FROM (SELECT l.khoa_nhap_hoc AS khoa FROM lop_hoc l WHERE l.nganh_id=n.id AND l.dang_hoat_dong AND l.khoa_nhap_hoc IS NOT NULL UNION SELECT m.khoa_nhap_hoc FROM ma_mssv_nganh m WHERE m.nganh_id=n.id UNION SELECT l.khoa_nhap_hoc FROM lop_hoc l WHERE l.dang_hoat_dong AND l.khoa_nhap_hoc IS NOT NULL UNION SELECT m.khoa_nhap_hoc FROM ma_mssv_nganh m WHERE m.xac_minh) y WHERE y.khoa IS NOT NULL),ARRAY[]::smallint[]) AS cohorts FROM nganh_hoc n WHERE n.dang_hoat_dong ORDER BY n.ten_nganh,n.id`)).rows;
 res.json({success:true,data:rows});
}catch(e){handle(res,e);}}
async function classes(req,res){try{res.json({success:true,data:await ref.classes(pool,req.params.majorId,req.query.cohort)});}catch(e){handle(res,e);}}
async function createClass(req,res){try{
 const majorId=ref.id(req.body?.nganhId),cohort=ref.cohort(req.body?.khoaHoc),raw= req.body?.maLop;
 if(typeof raw!=='string')throw ref.fail('Vui lòng nhập mã lớp do Admin xác nhận.');
 const maLop=raw.trim().toUpperCase();
 if(!/^[A-Z0-9][A-Z0-9._-]{1,49}$/.test(maLop))throw ref.fail('Mã lớp chỉ được gồm chữ Latin, số, dấu chấm, gạch ngang hoặc gạch dưới.');
 const major=(await pool.query('SELECT id FROM nganh_hoc WHERE id=$1 AND dang_hoat_dong',[majorId])).rows[0];
 if(!major)throw ref.fail('Không tìm thấy ngành đang hoạt động.',404);
 const result=await pool.query(`INSERT INTO lop_hoc(ma_lop,nganh_id,khoa_nhap_hoc,dang_hoat_dong,ghi_chu,nguon)
   VALUES($1,$2,$3,true,'Mã lớp do Admin nhập; chưa xác minh với danh mục chính thức.','ADMIN')
   ON CONFLICT (ma_lop) DO NOTHING RETURNING id,ma_lop AS "maLop",nganh_id AS "nganhId",khoa_nhap_hoc AS "khoaHoc",ghi_chu AS "ghiChu"`,[maLop,majorId,cohort]);
 if(!result.rowCount)throw ref.fail('Mã lớp đã tồn tại; không tạo lớp trùng. Kiểm tra ngành và khóa đang gắn với mã này.',409);
 res.status(201).json({success:true,data:result.rows[0],message:'Đã thêm lớp do Admin nhập. Mã lớp chưa được xác minh là mã chính thức của TVU.'});
}catch(e){handle(res,e);}}
async function faculties(_req,res){try{res.json({success:true,data:(await pool.query('SELECT khoa_don_vi AS "khoaDonVi",COUNT(*)::int AS "soGiangVien" FROM danh_muc_giang_vien_tvu WHERE dang_hoat_dong GROUP BY khoa_don_vi ORDER BY khoa_don_vi')).rows});}catch(e){handle(res,e);}}
async function lecturers(req,res){try{const faculty=req.query.faculty??'',search=req.query.search??'',availableOnly=req.query.availableOnly??'false',exceptId=req.query.exceptId??null;if(typeof faculty!=='string'||faculty.length>255||typeof search!=='string'||search.length>200||!['true','false'].includes(availableOnly))throw ref.fail('Bộ lọc giảng viên không hợp lệ.');const except=exceptId==null?null:ref.id(exceptId);const pattern='%'+search.trim().replace(/[\\%_]/g,'\\$&')+'%';res.json({success:true,data:(await pool.query(`SELECT ${ref.lecturerFields} FROM danh_muc_giang_vien_tvu dm WHERE dm.dang_hoat_dong AND ($1='' OR dm.khoa_don_vi=$1) AND dm.ho_ten ILIKE $2 AND ($3::boolean=false OR NOT EXISTS (SELECT 1 FROM giang_vien gv WHERE gv.danh_muc_giang_vien_id=dm.id AND ($4::bigint IS NULL OR gv.id<>$4))) ORDER BY dm.ho_ten,dm.id`,[faculty,pattern,availableOnly==='true',except])).rows});}catch(e){handle(res,e);}}
async function lecturer(req,res){try{res.json({success:true,data:await ref.lecturer(pool,req.params.id)});}catch(e){handle(res,e);}}
async function resolveEmail(req,res){try{
 const error=emailError(req.query.email,'SINH_VIEN');if(error)throw ref.fail(error);
 const email=req.query.email.trim().toLowerCase();
 const student=(await pool.query(`SELECT sv.id,sv.ma_sinh_vien AS "maSinhVien",sv.ho_ten AS "hoTen",nd.email,to_char(sv.ngay_sinh,'YYYY-MM-DD') AS "ngaySinh",sv.gioi_tinh AS "gioiTinh",sv.so_dien_thoai AS "soDienThoai",sv.lop,sv.nganh,sv.khoa_hoc AS "khoaHoc" FROM sinh_vien sv JOIN nguoi_dung nd ON nd.id=sv.nguoi_dung_id WHERE LOWER(nd.email)=$1 AND nd.vai_tro='SINH_VIEN'`,[email])).rows[0]||null;
 const local=email.split('@')[0];
 if(!/^\d{9}$/.test(local))return res.json({success:true,existingStudent:Boolean(student),student,maSinhVien:student?.maSinhVien??null,khoaHoc:student?.khoaHoc??null,majors:[],classes:[],message:'Email không chứa MSSV 9 số; vui lòng chọn thông tin từ danh mục.'});
 const year=ref.cohort(local.slice(4,6));
 const majors=(await pool.query(`SELECT DISTINCT n.id,n.ma_nganh AS "maNganh",n.ten_nganh AS "tenNganh" FROM ma_mssv_nganh m JOIN nganh_hoc n ON n.id=m.nganh_id WHERE m.prefix_mssv=$1 AND m.khoa_nhap_hoc=$2 AND m.xac_minh=true AND n.dang_hoat_dong ORDER BY n.ten_nganh`,[local.slice(0,4),year])).rows;
 const classRows=(await Promise.all(majors.map(n=>ref.classes(pool,n.id,year)))).flat();
 res.json({success:true,existingStudent:Boolean(student),student,maSinhVien:local,khoaHoc:year,majors,classes:classRows,message:majors.length===1?null:majors.length?'Có nhiều ngành phù hợp; vui lòng chọn ngành chính xác.':'Chưa có quy tắc prefix đã xác minh; vui lòng chọn ngành và lớp từ danh mục.'});
}catch(e){handle(res,e);}}
module.exports={majors,classes,createClass,faculties,lecturers,lecturer,resolveEmail};
