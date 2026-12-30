const pool=require('../config/database');
async function workspace(req,res){
 try {
  const student=(await pool.query('SELECT id,ma_sinh_vien AS "maSinhVien",ho_ten AS "hoTen",lop,nganh,so_dien_thoai AS "soDienThoai",to_char(ngay_sinh,\'YYYY-MM-DD\') AS "ngaySinh",gioi_tinh AS "gioiTinh",khoa_hoc AS "khoaHoc" FROM sinh_vien WHERE nguoi_dung_id=$1',[req.user.id])).rows[0];
  if(!student)return res.status(403).json({success:false,message:'Tài khoản chưa có hồ sơ sinh viên.'});
  const registration=(await pool.query(`SELECT dk.id,dk.trang_thai AS "trangThai",dk.ly_do_tu_choi AS "lyDoTuChoi",dk.trang_thai_kiem_duyet AS "trangThaiKiemDuyet",dk.ly_do_kiem_duyet AS "lyDoKiemDuyet",dk.hinh_thuc AS "hinhThuc",COALESCE(dn.ten_doanh_nghiep,dk.ten_doanh_nghiep_tu_tim) AS "tenDoanhNghiep",cb.ho_ten AS "canBoHuongDan",cb.chuc_vu AS "chucVuCanBo",dk.vi_tri_thuc_tap AS "viTriThucTap",
   dk.ngay_tao AS "ngayDangKy",to_char(dk.ngay_bat_dau,'YYYY-MM-DD') AS "ngayBatDau",to_char(dk.ngay_ket_thuc,'YYYY-MM-DD') AS "ngayKetThuc",
   COALESCE(dn.dia_chi,dk.dia_chi_doanh_nghiep_tu_tim) AS "diaChi",dt.hoc_ky AS "hocKy",dt.nam_hoc AS "namHoc"
   FROM dang_ky_thuc_tap dk LEFT JOIN doanh_nghiep dn ON dn.id=dk.doanh_nghiep_id LEFT JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id JOIN dot_thuc_tap dt ON dt.id=dk.dot_thuc_tap_id
   WHERE dk.sinh_vien_id=$1 ORDER BY dk.ngay_tao DESC,dk.id DESC LIMIT 1`,[student.id])).rows[0]||null;
  let lecturers=[],progress=[],reports=[],evaluations=[];
  if(registration){
   const results=await Promise.all([
    pool.query(`SELECT gv.id,gv.ho_ten AS "hoTen",gv.hoc_vi AS "hocVi",pc.ngay_phan_cong AS "ngayPhanCong" FROM phan_cong_giang_vien pc JOIN giang_vien gv ON gv.id=pc.giang_vien_id WHERE pc.dang_ky_thuc_tap_id=$1 ORDER BY pc.ngay_phan_cong DESC,pc.id DESC`,[registration.id]),
    pool.query(`SELECT id,so_tuan AS "soTuan",tieu_de AS "tieuDe",noi_dung AS "noiDung",to_char(ngay_bao_cao,'YYYY-MM-DD') AS "ngayBaoCao",nhan_xet_giang_vien AS "nhanXetGiangVien" FROM tien_do_thuc_tap WHERE dang_ky_thuc_tap_id=$1 ORDER BY so_tuan DESC,id DESC`,[registration.id]),
    pool.query(`SELECT id,ten_bao_cao AS "tenBaoCao",ten_file AS "tenFile",ngay_nop AS "ngayNop",trang_thai AS "trangThai" FROM bao_cao_thuc_tap WHERE dang_ky_thuc_tap_id=$1 ORDER BY ngay_nop DESC,id DESC`,[registration.id]),
    pool.query(`SELECT dg.id,dg.diem_chuyen_mon AS "diemChuyenMon",dg.diem_thai_do AS "diemThaiDo",dg.diem_bao_cao AS "diemBaoCao",dg.diem_tong AS "diemTong",dg.nhan_xet AS "nhanXet",dg.ngay_danh_gia AS "ngayDanhGia",gv.ho_ten AS "giangVien" FROM danh_gia_thuc_tap dg JOIN giang_vien gv ON gv.id=dg.giang_vien_id WHERE dg.dang_ky_thuc_tap_id=$1 ORDER BY dg.ngay_danh_gia DESC,dg.id DESC`,[registration.id]),
   ]);
   [lecturers,progress,reports,evaluations]=results.map(result=>result.rows);
  }
  res.json({success:true,data:{student,registration,lecturers,progress,reports,evaluations}});
 }catch(error){console.error('STUDENT WORKSPACE ERROR:',/^[0-9A-Z]{5}$/.test(error.code||'')?error.code:'DB_ERROR');res.status(500).json({success:false,message:'Không thể tải thông tin thực tập. Vui lòng thử lại.'});}
}
async function updateProfile(req,res){
 try{
  const input=require('../utils/studentProfileInput').profileInput(req.body);
  const result=await pool.query('UPDATE sinh_vien SET so_dien_thoai=$1,ngay_sinh=$2,gioi_tinh=$3 WHERE nguoi_dung_id=$4 RETURNING id',[input.soDienThoai,input.ngaySinh,input.gioiTinh,req.user.id]);
  if(!result.rows.length)return res.status(404).json({success:false,message:'Không tìm thấy hồ sơ sinh viên.'});
  res.json({success:true,message:'Cập nhật hồ sơ thành công.'});
 }catch(e){if(e.status===400)return res.status(400).json({success:false,message:e.message});res.status(500).json({success:false,message:'Không thể cập nhật hồ sơ. Vui lòng thử lại.'});}
}
module.exports={workspace,updateProfile};
