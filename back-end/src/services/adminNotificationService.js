const pool = require('../config/database');
const { statusSql } = require('../utils/periodStatus');
// Actionable work only. Stable type/reference keys prevent duplicate notifications.
const source = `WITH notices AS (
 SELECT 'REGISTRATION_PENDING'::text AS type, dk.id AS reference_id,
 'Có đăng ký thực tập mới cần duyệt'::text AS title,
 sv.ho_ten || ' - ' || sv.ma_sinh_vien || ' vừa gửi đăng ký thực tập.' AS message,
 dk.ngay_tao AT TIME ZONE 'Asia/Ho_Chi_Minh' AS created_at,
 '/admin/registrations'::text AS target
 FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE dk.trang_thai='CHO_DUYET'
 UNION ALL
 SELECT 'ASSIGNMENT_PENDING',dk.id,'Sinh viên chưa được phân công giảng viên',
 sv.ho_ten || ' - ' || sv.ma_sinh_vien || ' đã được duyệt nhưng chưa có giảng viên hướng dẫn.',
 dk.ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh','/admin/assignments'
 FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
 WHERE dk.trang_thai='DA_DUYET' AND NOT EXISTS(SELECT 1 FROM phan_cong_giang_vien pc WHERE pc.dang_ky_thuc_tap_id=dk.id)
 UNION ALL
 SELECT 'INTERNSHIP_PERIOD_CLOSING',dt.id,'Đợt thực tập sắp đóng đăng ký',
 dt.hoc_ky || ' - ' || dt.nam_hoc || ' sẽ đóng đăng ký vào ' ||
 to_char(dt.ngay_ket_thuc_dang_ky AT TIME ZONE 'Asia/Ho_Chi_Minh','DD/MM/YYYY HH24:MI') ||
 ' (sau ' || CEIL(EXTRACT(EPOCH FROM (dt.ngay_ket_thuc_dang_ky-NOW()))/86400)::text || ' ngày).',
 GREATEST(dt.ngay_bat_dau_dang_ky,dt.ngay_ket_thuc_dang_ky - INTERVAL '3 days'),'/admin/internship-periods'
 FROM dot_thuc_tap dt WHERE (${statusSql('dt','NOW()')})='DANG_MO_DANG_KY' AND dt.ngay_ket_thuc_dang_ky>NOW()
 AND dt.ngay_ket_thuc_dang_ky<=NOW()+INTERVAL '3 days'
 UNION ALL
 SELECT 'PASSWORD_RESET_REQUEST',pr.id,'Yêu cầu quên mật khẩu',
 'Có yêu cầu đặt lại mật khẩu mới từ ' || COALESCE(sv.ho_ten,gv.ho_ten,cb.ho_ten,nd.email) || '.',
 pr.ngay_yeu_cau AT TIME ZONE 'Asia/Ho_Chi_Minh','/admin/password-reset-requests'
 FROM password_reset_requests pr JOIN nguoi_dung nd ON nd.id=pr.user_id
 LEFT JOIN sinh_vien sv ON sv.nguoi_dung_id=pr.user_id
 LEFT JOIN giang_vien gv ON gv.nguoi_dung_id=pr.user_id
 LEFT JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=pr.user_id
 WHERE pr.trang_thai='pending'
)`;
async function list(userId) {
 const {rows} = await pool.query(`${source}
 SELECT n.type || ':' || n.reference_id AS id,n.type,n.title,n.message,n.created_at AS "createdAt",n.target,
 (r.nguoi_dung_id IS NOT NULL) AS "isRead" FROM notices n
 LEFT JOIN thong_bao_admin_da_doc r ON r.nguoi_dung_id=$1 AND r.loai=n.type AND r.tham_chieu_id=n.reference_id
 ORDER BY n.created_at DESC,n.type,n.reference_id DESC`,[userId]);
 const items=[];
 for(const [internal,type,title,description,link] of [
   ['REGISTRATION_PENDING','PENDING_REGISTRATION','Đăng ký chờ duyệt','đăng ký thực tập đang chờ duyệt.','/admin/registrations'],
   ['ASSIGNMENT_PENDING','UNASSIGNED_STUDENT','Chưa phân công giảng viên','sinh viên chưa được phân công giảng viên hướng dẫn.','/admin/assignments'],
 ]) {
   const group=rows.filter(n=>n.type===internal);
   if(group.length) items.push({id:internal+':all',type,title,message:`Có ${group.length} ${description}`,count:group.length,link,createdAt:group[0].createdAt,isRead:group.every(n=>n.isRead)});
 }
 items.push(...rows.filter(n=>n.type==='INTERNSHIP_PERIOD_CLOSING').map(n=>({...n,link:n.target,count:1})));
 const capacity=await pool.query(`SELECT gv.id,gv.ho_ten,dk.dot_thuc_tap_id,dt.hoc_ky,dt.nam_hoc,COUNT(*)::int AS total
   FROM phan_cong_giang_vien pc JOIN giang_vien gv ON gv.id=pc.giang_vien_id
   JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id JOIN dot_thuc_tap dt ON dt.id=dk.dot_thuc_tap_id
   GROUP BY gv.id,gv.ho_ten,dk.dot_thuc_tap_id,dt.hoc_ky,dt.nam_hoc HAVING COUNT(*)>=10
   ORDER BY dk.dot_thuc_tap_id,gv.id`);
 items.push(...capacity.rows.map(r=>({id:`LECTURER_CAPACITY:${r.id}:${r.dot_thuc_tap_id}`,type:'LECTURER_CAPACITY',title:'Giảng viên đủ 10/10',message:`Giảng viên ${r.ho_ten} đã đạt giới hạn ${r.total}/10 sinh viên (${r.hoc_ky} - ${r.nam_hoc}).`,count:r.total,link:'/admin/assignments',isRead:true,informational:true})));
 const resetRows=rows.filter(n=>n.type==='PASSWORD_RESET_REQUEST');
 const pendingPasswordResetCount=resetRows.length;
 const unreadCount=rows.filter(n=>!n.isRead).length;
 return {unreadCount,pendingPasswordResetCount,notificationCount:unreadCount-resetRows.filter(n=>!n.isRead).length+pendingPasswordResetCount,items:items.concat(resetRows.map(n=>({...n,link:n.target,count:1})))};
}
async function mark(userId, id) {
 const group=id?.match(/^(REGISTRATION_PENDING|ASSIGNMENT_PENDING):all$/);
 const match = id?.match(/^(REGISTRATION_PENDING|ASSIGNMENT_PENDING|INTERNSHIP_PERIOD_CLOSING|PASSWORD_RESET_REQUEST):([1-9]\d{0,18})$/);
 if(id && !group && (!match || BigInt(match[2])>9223372036854775807n)) throw Object.assign(new Error('ID thông báo không hợp lệ.'),{status:400});
 // One statement snapshots the eligible work and upserts only this user's receipts.
 const result = await pool.query(`${source} INSERT INTO thong_bao_admin_da_doc (nguoi_dung_id,loai,tham_chieu_id)
 SELECT $1,type,reference_id FROM notices ${group?'WHERE type=$2':id?'WHERE type=$2 AND reference_id=$3':''}
 ON CONFLICT (nguoi_dung_id,loai,tham_chieu_id) DO UPDATE SET ngay_doc=thong_bao_admin_da_doc.ngay_doc
 RETURNING tham_chieu_id`, group?[userId,group[1]]:id?[userId,match[1],match[2]]:[userId]);
 if(id && !result.rowCount) throw Object.assign(new Error('Thông báo không còn cần xử lý.'),{status:404});
 return list(userId);
}
module.exports={list,mark};
