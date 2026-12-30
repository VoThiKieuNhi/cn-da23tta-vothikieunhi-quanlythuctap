const pool = require('../config/database');
const { statusSql } = require('../utils/periodStatus');

const sources = {
  ADMIN: `
    SELECT 'REGISTRATION_PENDING'::text AS type,dk.id::text AS event_key,
      'Đăng ký thực tập mới'::text AS title,
      sv.ho_ten || ' - ' || sv.ma_sinh_vien || ' vừa gửi đăng ký thực tập.' AS message,
      '/admin/registrations'::text AS link,dk.ngay_tao AT TIME ZONE 'Asia/Ho_Chi_Minh' AS created_at,
      'REGISTRATION_PENDING'::text AS legacy_type,dk.id AS legacy_id
    FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
    WHERE dk.trang_thai='CHO_DUYET'
    UNION ALL
    SELECT 'ASSIGNMENT_PENDING',dk.id::text,'Sinh viên chưa được phân công giảng viên',
      sv.ho_ten || ' - ' || sv.ma_sinh_vien || ' đã được duyệt nhưng chưa có giảng viên hướng dẫn.',
      '/admin/assignments',dk.ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh','ASSIGNMENT_PENDING',dk.id
    FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
    WHERE dk.trang_thai='DA_DUYET' AND NOT EXISTS(SELECT 1 FROM phan_cong_giang_vien pc WHERE pc.dang_ky_thuc_tap_id=dk.id)
    UNION ALL
    SELECT 'DOCUMENT_SUBMITTED',h.id::text,'Sinh viên đã nộp hồ sơ tài liệu',
      sv.ho_ten || ' đã nộp ' || h.ten_file || ' để xét duyệt.',
      '/admin/documents',h.ngay_nop AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL::text,NULL::bigint
    FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id
    WHERE h.trang_thai IN ('DA_NOP','CHO_KIEM_TRA')
    UNION ALL
    SELECT 'INTERNSHIP_PERIOD_CLOSING',dt.id::text,'Đợt thực tập sắp đóng đăng ký',
      dt.hoc_ky || ' - ' || dt.nam_hoc || ' sẽ đóng đăng ký vào ' || to_char(dt.ngay_ket_thuc_dang_ky AT TIME ZONE 'Asia/Ho_Chi_Minh','DD/MM/YYYY HH24:MI') ||
      ' (sau ' || CEIL(EXTRACT(EPOCH FROM (dt.ngay_ket_thuc_dang_ky-NOW()))/86400)::text || ' ngày).',
      '/admin/internship-periods',GREATEST(dt.ngay_bat_dau_dang_ky,dt.ngay_ket_thuc_dang_ky-INTERVAL '3 days') AT TIME ZONE 'Asia/Ho_Chi_Minh',
      'INTERNSHIP_PERIOD_CLOSING',dt.id
    FROM dot_thuc_tap dt WHERE (${statusSql('dt','NOW()')})='DANG_MO_DANG_KY' AND dt.ngay_ket_thuc_dang_ky>NOW()
      AND dt.ngay_ket_thuc_dang_ky<=NOW()+INTERVAL '3 days'
    UNION ALL
    SELECT 'LECTURER_CAPACITY',gv.id::text || ':' || dk.dot_thuc_tap_id::text,'Giảng viên đủ 10/10',
      'Giảng viên ' || gv.ho_ten || ' đã đạt giới hạn ' || COUNT(*)::text || '/10 sinh viên (' || dt.hoc_ky || ' - ' || dt.nam_hoc || ').',
      '/admin/assignments',NOW(),NULL::text,NULL::bigint
    FROM phan_cong_giang_vien pc JOIN giang_vien gv ON gv.id=pc.giang_vien_id
      JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id JOIN dot_thuc_tap dt ON dt.id=dk.dot_thuc_tap_id
    GROUP BY gv.id,gv.ho_ten,dk.dot_thuc_tap_id,dt.hoc_ky,dt.nam_hoc HAVING COUNT(*)>=10
  `,
  SINH_VIEN: `
    SELECT 'REGISTRATION_REVIEW'::text AS type,dk.id::text || ':' || dk.trang_thai_kiem_duyet AS event_key,
      CASE dk.trang_thai_kiem_duyet WHEN 'CAN_BO_SUNG' THEN 'Hồ sơ đăng ký cần bổ sung' WHEN 'TU_CHOI' THEN 'Hồ sơ đăng ký bị từ chối' ELSE 'Hồ sơ đăng ký đã được duyệt' END AS title,
      COALESCE(NULLIF(dk.ly_do_kiem_duyet,''),NULLIF(dk.ly_do_tu_choi,''),'Trạng thái hồ sơ đăng ký của bạn đã được cập nhật.') AS message,
      '/student/internship-registration'::text AS link,COALESCE(dk.ngay_kiem_duyet,dk.ngay_cap_nhat) AT TIME ZONE 'Asia/Ho_Chi_Minh' AS created_at,
      NULL::text AS legacy_type,NULL::bigint AS legacy_id
    FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
    WHERE sv.nguoi_dung_id=$1 AND dk.trang_thai_kiem_duyet IN ('CAN_BO_SUNG','TU_CHOI','DA_DUYET')
    UNION ALL
    SELECT 'MENTOR_ASSIGNED','mentor-assigned:' || dk.id::text || ':' || cb.id::text,
      'Doanh nghiệp đã phân công cán bộ hướng dẫn',cb.ho_ten || ' được liên kết làm cán bộ hướng dẫn tại doanh nghiệp của bạn.',
      '/student/internship-registration',dk.ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
      JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
    WHERE sv.nguoi_dung_id=$1 AND dk.trang_thai IN ('DA_DUYET','DANG_THUC_TAP','HOAN_THANH')
    UNION ALL
    SELECT 'LECTURER_FEEDBACK','progress:' || td.id::text || ':' || td.ngay_cap_nhat::text,
      'Giảng viên nhận xét tiến độ tuần ' || td.so_tuan::text,td.nhan_xet_giang_vien,
      '/student/progress',td.ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM tien_do_thuc_tap td JOIN dang_ky_thuc_tap dk ON dk.id=td.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
    WHERE sv.nguoi_dung_id=$1 AND NULLIF(BTRIM(td.nhan_xet_giang_vien),'') IS NOT NULL
    UNION ALL
    SELECT 'MENTOR_FEEDBACK','mentor-progress:' || td.id::text || ':' || td.ngay_cap_nhat::text,
      'Cán bộ doanh nghiệp nhận xét tiến độ tuần ' || td.so_tuan::text,td.nhan_xet_mentor,
      '/student/progress',COALESCE(td.ngay_nhan_xet_mentor,td.ngay_cap_nhat) AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM tien_do_thuc_tap td JOIN dang_ky_thuc_tap dk ON dk.id=td.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
    WHERE sv.nguoi_dung_id=$1 AND NULLIF(BTRIM(td.nhan_xet_mentor),'') IS NOT NULL
    UNION ALL
    SELECT 'REPORT_REVIEW','report:' || bc.id::text || ':' || bc.trang_thai || ':' || bc.ngay_cap_nhat::text,
      CASE bc.trang_thai WHEN 'DA_DUYET' THEN 'Báo cáo đã được duyệt' WHEN 'CAN_CHINH_SUA' THEN 'Báo cáo cần chỉnh sửa' ELSE 'Trạng thái báo cáo đã cập nhật' END,
      COALESCE(NULLIF(bc.nhan_xet_giang_vien,''),bc.ten_bao_cao),'/student/reports',bc.ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM bao_cao_thuc_tap bc JOIN dang_ky_thuc_tap dk ON dk.id=bc.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
    WHERE sv.nguoi_dung_id=$1 AND bc.trang_thai IN ('DA_DUYET','CAN_CHINH_SUA','TU_CHOI')
    UNION ALL
    SELECT 'EVALUATION_PUBLISHED','evaluation:' || dg.id::text || ':' || COALESCE(dg.ngay_cong_bo::text,dg.ngay_cap_nhat::text),
      'Kết quả thực tập đã được công bố','Kết quả đánh giá của bạn đã sẵn sàng để xem.',
      '/student/evaluation',COALESCE(dg.ngay_cong_bo,dg.ngay_cap_nhat) AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM danh_gia_thuc_tap dg JOIN dang_ky_thuc_tap dk ON dk.id=dg.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
    WHERE sv.nguoi_dung_id=$1 AND dg.cong_bo=true
    UNION ALL
    SELECT 'DOCUMENT_REVIEW','document:' || h.id::text || ':' || h.trang_thai || ':' || h.ngay_cap_nhat::text,
      CASE h.trang_thai WHEN 'DA_DUYET' THEN 'Hồ sơ tài liệu đã được duyệt' WHEN 'CAN_BO_SUNG' THEN 'Hồ sơ tài liệu cần bổ sung' ELSE 'Hồ sơ tài liệu đã bị từ chối' END,
      COALESCE(NULLIF(h.nhan_xet,''),h.ten_file),'/student/documents',h.ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id
    WHERE sv.nguoi_dung_id=$1 AND h.trang_thai IN ('DA_DUYET','CAN_BO_SUNG','TU_CHOI')
    UNION ALL
    SELECT 'LECTURER_ASSIGNED','assignment:' || pc.id::text || ':' || pc.ngay_phan_cong::text,
      'Đã phân công giảng viên hướng dẫn',gv.ho_ten || ' được phân công hướng dẫn bạn.',
      '/student/progress',pc.ngay_phan_cong AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM phan_cong_giang_vien pc JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id JOIN giang_vien gv ON gv.id=pc.giang_vien_id
    WHERE sv.nguoi_dung_id=$1
  `,
  GIANG_VIEN: `
    SELECT 'REPORT_SUBMITTED'::text AS type,'report:' || bc.id::text || ':' || bc.ngay_nop::text AS event_key,
      'Sinh viên đã nộp báo cáo'::text AS title,sv.ho_ten || ' vừa nộp ' || bc.ten_bao_cao || '.' AS message,
      '/lecturer/reports'::text AS link,bc.ngay_nop AT TIME ZONE 'Asia/Ho_Chi_Minh' AS created_at,NULL::text AS legacy_type,NULL::bigint AS legacy_id
    FROM bao_cao_thuc_tap bc JOIN dang_ky_thuc_tap dk ON dk.id=bc.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
      JOIN phan_cong_giang_vien pc ON pc.dang_ky_thuc_tap_id=dk.id JOIN giang_vien gv ON gv.id=pc.giang_vien_id
    WHERE gv.nguoi_dung_id=$1 AND bc.trang_thai='DA_NOP'
    UNION ALL
    SELECT 'PROGRESS_SUBMITTED','progress:' || td.id::text || ':' || td.ngay_tao::text,
      'Sinh viên cập nhật tiến độ tuần ' || td.so_tuan::text,sv.ho_ten || ': ' || td.tieu_de,
      '/lecturer/students',td.ngay_tao AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM tien_do_thuc_tap td JOIN dang_ky_thuc_tap dk ON dk.id=td.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
      JOIN phan_cong_giang_vien pc ON pc.dang_ky_thuc_tap_id=dk.id JOIN giang_vien gv ON gv.id=pc.giang_vien_id
    WHERE gv.nguoi_dung_id=$1
    UNION ALL
    SELECT 'DOCUMENT_SUBMITTED','document:' || h.id::text || ':' || h.ngay_nop::text,
      'Sinh viên nộp hồ sơ tài liệu',sv.ho_ten || ' đã nộp ' || h.ten_file || '.',
      '/lecturer/students',h.ngay_nop AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id JOIN dang_ky_thuc_tap dk ON dk.id=h.dang_ky_thuc_tap_id
      JOIN phan_cong_giang_vien pc ON pc.dang_ky_thuc_tap_id=dk.id JOIN giang_vien gv ON gv.id=pc.giang_vien_id
    WHERE gv.nguoi_dung_id=$1 AND h.trang_thai IN ('DA_NOP','CHO_KIEM_TRA')
  `,
  MENTOR: `
    SELECT 'MENTOR_STUDENT_ASSIGNED'::text AS type,'registration:' || dk.id::text || ':' || dk.ngay_cap_nhat::text AS event_key,
      'Sinh viên được phân công hướng dẫn'::text AS title,sv.ho_ten || ' (' || sv.ma_sinh_vien || ') đã được phân công cho bạn.' AS message,
      '/mentor/students'::text AS link,dk.ngay_cap_nhat AT TIME ZONE 'Asia/Ho_Chi_Minh' AS created_at,NULL::text AS legacy_type,NULL::bigint AS legacy_id
    FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
    WHERE cb.nguoi_dung_id=$1 AND cb.dang_hoat_dong=true
    UNION ALL
    SELECT 'MENTOR_PROGRESS','progress:' || td.id::text || ':' || td.ngay_tao::text,
      'Sinh viên cập nhật tiến độ tuần ' || td.so_tuan::text,sv.ho_ten || ': ' || td.tieu_de,
      '/mentor/students',td.ngay_tao AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM tien_do_thuc_tap td JOIN dang_ky_thuc_tap dk ON dk.id=td.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
    WHERE cb.nguoi_dung_id=$1 AND cb.dang_hoat_dong=true
    UNION ALL
    SELECT 'MENTOR_DOCUMENT_SUBMITTED','document:' || h.id::text || ':' || h.ngay_nop::text,
      'Sinh viên nộp hồ sơ tài liệu',sv.ho_ten || ' đã nộp ' || h.ten_file || '.',
      '/mentor/students',h.ngay_nop AT TIME ZONE 'Asia/Ho_Chi_Minh',NULL,NULL
    FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id JOIN dang_ky_thuc_tap dk ON dk.id=h.dang_ky_thuc_tap_id JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id
    WHERE cb.nguoi_dung_id=$1 AND cb.dang_hoat_dong=true AND h.trang_thai IN ('DA_NOP','CHO_KIEM_TRA')
  `,
};

function validateRole(role) {
  if (!Object.hasOwn(sources, role)) throw Object.assign(new Error('Vai trò không hợp lệ.'), { status: 403 });
}

async function list(userId, role) {
  validateRole(role);
  await pool.query(`WITH current_events AS (${sources[role]})
    INSERT INTO thong_bao_nguoi_dung(nguoi_dung_id,loai,khoa_su_kien,tieu_de,noi_dung,duong_dan,ngay_tao,ngay_doc)
    SELECT $1,e.type,e.event_key,e.title,e.message,e.link,COALESCE(e.created_at,NOW()),
      CASE WHEN e.type='LECTURER_CAPACITY' THEN COALESCE(r.ngay_doc,NOW()) ELSE r.ngay_doc END
    FROM current_events e LEFT JOIN thong_bao_admin_da_doc r
      ON $2='ADMIN' AND r.nguoi_dung_id=$1 AND r.loai=e.legacy_type AND r.tham_chieu_id=e.legacy_id
    ON CONFLICT(nguoi_dung_id,loai,khoa_su_kien) DO NOTHING`, [userId, role]);
  const [items, count] = await Promise.all([
    pool.query(`SELECT id,loai AS type,tieu_de AS title,noi_dung AS message,duong_dan AS link,ngay_tao AS "createdAt",ngay_doc AS "readAt",(ngay_doc IS NOT NULL) AS "isRead"
      FROM thong_bao_nguoi_dung WHERE nguoi_dung_id=$1 ORDER BY ngay_tao DESC,id DESC LIMIT 100`, [userId]),
    pool.query('SELECT COUNT(*)::int AS count FROM thong_bao_nguoi_dung WHERE nguoi_dung_id=$1 AND ngay_doc IS NULL', [userId]),
  ]);
  return { success: true, unreadCount: count.rows[0].count, items: items.rows };
}

async function markRead(userId, role, id) {
  if (!/^[1-9]\d{0,18}$/.test(String(id)) || BigInt(id) > 9223372036854775807n) throw Object.assign(new Error('ID thông báo không hợp lệ.'), { status: 400 });
  const result = await pool.query('UPDATE thong_bao_nguoi_dung SET ngay_doc=COALESCE(ngay_doc,NOW()) WHERE id=$1 AND nguoi_dung_id=$2 RETURNING id', [id, userId]);
  if (!result.rowCount) throw Object.assign(new Error('Không tìm thấy thông báo.'), { status: 404 });
  return list(userId, role);
}

async function markAllRead(userId, role) {
  validateRole(role);
  await pool.query('UPDATE thong_bao_nguoi_dung SET ngay_doc=NOW() WHERE nguoi_dung_id=$1 AND ngay_doc IS NULL', [userId]);
  return list(userId, role);
}

async function notifyUser(userId, event) {
  if (!userId) return;
  await pool.query(`INSERT INTO thong_bao_nguoi_dung(nguoi_dung_id,loai,khoa_su_kien,tieu_de,noi_dung,duong_dan,ngay_tao)
    VALUES($1,$2,$3,$4,$5,$6,COALESCE($7,NOW())) ON CONFLICT(nguoi_dung_id,loai,khoa_su_kien) DO NOTHING`,
  [userId,event.type,event.eventKey,event.title,event.message,event.link,event.createdAt||null]);
}

async function notifyRegistrationStakeholders(registrationId, event) {
  const recipients = await pool.query(`SELECT u.id,u.vai_tro FROM nguoi_dung u WHERE u.vai_tro='ADMIN'
    UNION SELECT gv.nguoi_dung_id,'GIANG_VIEN' FROM phan_cong_giang_vien pc JOIN giang_vien gv ON gv.id=pc.giang_vien_id WHERE pc.dang_ky_thuc_tap_id=$1 AND gv.nguoi_dung_id IS NOT NULL
    UNION SELECT cb.nguoi_dung_id,'MENTOR' FROM dang_ky_thuc_tap dk JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id WHERE dk.id=$1 AND cb.nguoi_dung_id IS NOT NULL`, [registrationId]);
  await Promise.all(recipients.rows.map(user => notifyUser(user.id, {
    ...event,
    link: user.vai_tro === 'ADMIN' ? '/admin/documents' : user.vai_tro === 'MENTOR' ? '/mentor/students' : '/lecturer/students',
  })));
}

module.exports = { list, markRead, markAllRead, validateRole, sources, notifyUser, notifyRegistrationStakeholders };
