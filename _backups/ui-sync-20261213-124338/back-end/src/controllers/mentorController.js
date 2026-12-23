const pool = require('../config/database');

const fail = (status, message) => Object.assign(new Error(message), { status });
const keys = ['chuyenCan', 'thaiDoLamViec', 'tinhThanTrachNhiem', 'kyNangChuyenMon', 'kyNangGiaoTiep', 'lamViecNhom', 'hoanThanhCongViec'];
const fields = `dk.id AS "registrationId", sv.ma_sinh_vien AS "maSinhVien", sv.ho_ten AS "hoTen", sv.lop, sv.nganh, dn.ten_doanh_nghiep AS "tenDoanhNghiep", dk.vi_tri_thuc_tap AS "viTriThucTap", dt.hoc_ky AS "hocKy", dt.nam_hoc AS "namHoc", dk.trang_thai AS "trangThai"`;
const baseJoin = `FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id LEFT JOIN doanh_nghiep dn ON dn.id=dk.doanh_nghiep_id JOIN dot_thuc_tap dt ON dt.id=dk.dot_thuc_tap_id`;

function safeError(res, error) {
  if (error.status) return res.status(error.status).json({ success: false, message: error.message });
  console.error('MENTOR ERROR:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'DB_ERROR');
  return res.status(500).json({ success: false, message: 'Không thể xử lý đánh giá Mentor.' });
}

function parseId(value) {
  const result = String(value ?? '');
  if (!/^[1-9]\d{0,18}$/.test(result) || BigInt(result) > 9223372036854775807n) throw fail(400, 'ID không hợp lệ.');
  return result;
}

function input(body) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw fail(400, 'Dữ liệu đánh giá không hợp lệ.');
  const scores = {};
  for (const key of keys) {
    const value = body[key];
    if (value === undefined || value === null || value === '') scores[key] = null;
    else if (typeof value !== 'number' || !Number.isFinite(value) || value < 0 || value > 10) throw fail(400, `Điểm ${key} phải từ 0 đến 10.`);
    else scores[key] = value;
  }
  if (body.nhanXet != null && (typeof body.nhanXet !== 'string' || body.nhanXet.length > 10000)) throw fail(400, 'Nhận xét tối đa 10000 ký tự.');
  return { scores, nhanXet: body.nhanXet?.trim() || null };
}

async function assigned(client, userId, registrationId, lock = false) {
  const row = (await client.query(`SELECT ${fields}, mentorAssigned.id AS "canBoHuongDanId", mentorAssigned.dang_hoat_dong AS "mentorActive" ${baseJoin} JOIN can_bo_huong_dan mentorAssigned ON mentorAssigned.id=dk.can_bo_huong_dan_id WHERE mentorAssigned.nguoi_dung_id=$1 AND dk.id=$2 ${lock ? 'FOR UPDATE OF dk' : ''}`, [userId, registrationId])).rows[0];
  if (!row || !row.mentorActive) throw fail(404, 'Không tìm thấy sinh viên được phân công.');
  return row;
}

async function list(req, res) {
  try {
    const rows = (await pool.query(`SELECT ${fields}, dm.id AS "assessmentId", dm.trang_thai AS "trangThaiDanhGiaMentor", dm.cong_bo AS "congBo" ${baseJoin} JOIN can_bo_huong_dan mentorAssigned ON mentorAssigned.id=dk.can_bo_huong_dan_id AND mentorAssigned.nguoi_dung_id=$1 AND mentorAssigned.dang_hoat_dong=true LEFT JOIN danh_gia_mentor dm ON dm.dang_ky_thuc_tap_id=dk.id AND dm.can_bo_huong_dan_id=mentorAssigned.id ORDER BY dt.nam_hoc DESC, sv.ho_ten, dk.id`, [req.user.id])).rows;
    res.json({ success: true, data: rows });
  } catch (error) { safeError(res, error); }
}

async function progress(req, res) {
  try {
    const registrationId = parseId(req.params.registrationId);
    const student = await assigned(pool, req.user.id, registrationId);
    const rows = (await pool.query(`SELECT id, so_tuan AS "soTuan", tieu_de AS "tieuDe", noi_dung AS "noiDung", to_char(ngay_bao_cao,'YYYY-MM-DD') AS "ngayBaoCao", nhan_xet_giang_vien AS "nhanXetGiangVien", nhan_xet_mentor AS "nhanXetMentor", ngay_nhan_xet_mentor AS "ngayNhanXetMentor" FROM tien_do_thuc_tap WHERE dang_ky_thuc_tap_id=$1 ORDER BY so_tuan,id`, [registrationId])).rows;
    res.json({ success: true, data: { student, progress: rows } });
  } catch (error) { safeError(res, error); }
}

async function commentProgress(req, res) {
  let client;
  try {
    const registrationId = parseId(req.params.registrationId);
    const progressId = parseId(req.params.progressId);
    const comment = req.body?.nhanXet;
    if (typeof comment !== 'string' || !comment.trim() || Array.from(comment.trim()).length > 20000) throw fail(400, 'Nhận xét bắt buộc và tối đa 20000 ký tự.');
    client = await pool.connect();
    await client.query('BEGIN');
    await assigned(client, req.user.id, registrationId, true);
    const row = (await client.query(`UPDATE tien_do_thuc_tap SET nhan_xet_mentor=$1, nguoi_nhan_xet_mentor_id=$2, ngay_nhan_xet_mentor=CURRENT_TIMESTAMP, ngay_cap_nhat=CURRENT_TIMESTAMP WHERE id=$3 AND dang_ky_thuc_tap_id=$4 RETURNING id, nhan_xet_mentor AS "nhanXetMentor", ngay_nhan_xet_mentor AS "ngayNhanXetMentor"`, [comment.trim(), req.user.id, progressId, registrationId])).rows[0];
    if (!row) throw fail(404, 'Không tìm thấy dòng tiến độ của sinh viên được phân công.');
    await client.query('COMMIT');
    res.json({ success: true, data: row, message: 'Đã lưu nhận xét tiến độ.' });
  } catch (error) {
    if (client) await client.query('ROLLBACK').catch(() => {});
    safeError(res, error);
  } finally { client?.release(); }
}

async function detail(req, res) {
  try {
    const registrationId = parseId(req.params.registrationId);
    const student = await assigned(pool, req.user.id, registrationId);
    const evaluation = (await pool.query(`SELECT id AS "assessmentId", du_thao AS scores, trang_thai AS "trangThai", nhan_xet_chung AS "nhanXet", ngay_gui AS "ngayGui" FROM danh_gia_mentor WHERE dang_ky_thuc_tap_id=$1 AND can_bo_huong_dan_id=$2`, [registrationId, student.canBoHuongDanId])).rows[0] || null;
    res.json({ success: true, data: { student, evaluation } });
  } catch (error) { safeError(res, error); }
}

async function write(req, res) {
  let client;
  try {
    const registrationId = parseId(req.params.registrationId);
    const data = input(req.body);
    const submit = req.method === 'POST' || req.body?.submit === true;
    if (submit && keys.some(key => data.scores[key] === null)) throw fail(400, 'Vui lòng nhập đầy đủ 7 tiêu chí trước khi gửi đánh giá chính thức.');
    client = await pool.connect();
    await client.query('BEGIN');
    const student = await assigned(client, req.user.id, registrationId, true);
    if (!['DA_DUYET', 'DANG_THUC_TAP', 'HOAN_THANH'].includes(student.trangThai)) throw fail(409, 'Chỉ đánh giá sinh viên có đăng ký đã được duyệt.');
    const existing = (await client.query(`SELECT id, trang_thai AS "trangThai" FROM danh_gia_mentor WHERE dang_ky_thuc_tap_id=$1 AND can_bo_huong_dan_id=$2 FOR UPDATE`, [registrationId, student.canBoHuongDanId])).rows[0];
    if (existing?.trangThai === 'SUBMITTED') throw fail(409, 'Đánh giá của bạn đã được gửi chính thức và không thể chỉnh sửa.');
    const status = submit ? 'SUBMITTED' : 'DRAFT';
    const saved = existing
      ? (await client.query(`UPDATE danh_gia_mentor SET du_thao=$1::jsonb, trang_thai=$2, nhan_xet_chung=$3, nguoi_gui_id=$4, ngay_gui=CASE WHEN $2='SUBMITTED' THEN CURRENT_TIMESTAMP ELSE NULL END, ngay_cap_nhat=CURRENT_TIMESTAMP WHERE id=$5 AND can_bo_huong_dan_id=$6 RETURNING id AS "assessmentId", trang_thai AS "trangThai", cong_bo AS "congBo", ngay_gui AS "ngayGui"`, [JSON.stringify(data.scores), status, data.nhanXet, req.user.id, existing.id, student.canBoHuongDanId])).rows[0]
      : (await client.query(`INSERT INTO danh_gia_mentor(dang_ky_thuc_tap_id, can_bo_huong_dan_id, du_thao, trang_thai, nhan_xet_chung, nguoi_gui_id, ngay_gui) VALUES($1,$2,$3::jsonb,$4,$5,$6,CASE WHEN $4='SUBMITTED' THEN CURRENT_TIMESTAMP ELSE NULL END) RETURNING id AS "assessmentId", trang_thai AS "trangThai", cong_bo AS "congBo", ngay_gui AS "ngayGui"`, [registrationId, student.canBoHuongDanId, JSON.stringify(data.scores), status, data.nhanXet, req.user.id])).rows[0];
    await client.query('COMMIT');
    res.json({ success: true, data: saved, message: submit ? 'Đã gửi đánh giá Mentor; đang chờ Admin công bố.' : 'Đã lưu bản nháp.' });
  } catch (error) {
    if (client) await client.query('ROLLBACK').catch(() => {});
    safeError(res, error);
  } finally { client?.release(); }
}

async function publish(req, res) {
  try {
    const assessmentId = parseId(req.params.assessmentId || req.params.registrationId);
    const publishResult = req.body?.congBo;
    if (typeof publishResult !== 'boolean') throw fail(400, 'Trạng thái công bố không hợp lệ.');
    const result = await pool.query(`UPDATE danh_gia_mentor SET cong_bo=$1, ngay_cap_nhat=CURRENT_TIMESTAMP WHERE id=$2 AND trang_thai='SUBMITTED' RETURNING id AS "assessmentId", dang_ky_thuc_tap_id AS "registrationId", cong_bo AS "congBo"`, [publishResult, assessmentId]);
    if (!result.rows.length) throw fail(404, 'Không tìm thấy đánh giá Mentor đã gửi.');
    res.json({ success: true, data: result.rows[0] });
  } catch (error) { safeError(res, error); }
}

async function adminList(req, res) {
  try {
    const rows = (await pool.query(`SELECT ${fields}, dm.id AS "assessmentId", dm.can_bo_huong_dan_id AS "mentorId", dm.du_thao AS scores, dm.trang_thai AS "trangThaiDanhGiaMentor", dm.cong_bo AS "congBo", dm.nhan_xet_chung AS "nhanXet", dm.ngay_gui AS "ngayGui", mentorAuthor.ho_ten AS mentor ${baseJoin} JOIN danh_gia_mentor dm ON dm.dang_ky_thuc_tap_id=dk.id JOIN can_bo_huong_dan mentorAuthor ON mentorAuthor.id=dm.can_bo_huong_dan_id ORDER BY dm.ngay_gui DESC NULLS LAST, dm.id DESC`)).rows;
    res.json({ success: true, data: rows });
  } catch (error) { safeError(res, error); }
}

async function lecturerList(req, res) {
  try {
    const rows = (await pool.query(`SELECT ${fields}, dm.id AS "assessmentId", dm.can_bo_huong_dan_id AS "mentorId", dm.du_thao AS scores, dm.nhan_xet_chung AS "nhanXet", dm.ngay_gui AS "ngayGui", mentorAuthor.ho_ten AS mentor ${baseJoin} JOIN phan_cong_giang_vien pc ON pc.dang_ky_thuc_tap_id=dk.id JOIN giang_vien gv ON gv.id=pc.giang_vien_id JOIN danh_gia_mentor dm ON dm.dang_ky_thuc_tap_id=dk.id JOIN can_bo_huong_dan mentorAuthor ON mentorAuthor.id=dm.can_bo_huong_dan_id WHERE gv.nguoi_dung_id=$1 AND dm.trang_thai='SUBMITTED' ORDER BY dm.ngay_gui DESC NULLS LAST, dm.id DESC`, [req.user.id])).rows;
    res.json({ success: true, data: rows });
  } catch (error) { safeError(res, error); }
}

async function student(req, res) {
  try {
    const rows = (await pool.query(`SELECT ${fields}, dm.id AS "assessmentId", dm.du_thao AS scores, dm.nhan_xet_chung AS "nhanXet", dm.ngay_gui AS "ngayGui", mentorAuthor.ho_ten AS mentor FROM danh_gia_mentor dm JOIN dang_ky_thuc_tap dk ON dk.id=dm.dang_ky_thuc_tap_id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id LEFT JOIN doanh_nghiep dn ON dn.id=dk.doanh_nghiep_id JOIN dot_thuc_tap dt ON dt.id=dk.dot_thuc_tap_id JOIN can_bo_huong_dan mentorAuthor ON mentorAuthor.id=dm.can_bo_huong_dan_id WHERE sv.nguoi_dung_id=$1 AND dm.trang_thai='SUBMITTED' AND dm.cong_bo=true ORDER BY dt.nam_hoc DESC, dt.hoc_ky DESC, dm.ngay_gui DESC NULLS LAST, dm.id DESC`, [req.user.id])).rows;
    res.json({ success: true, data: rows });
  } catch (error) { safeError(res, error); }
}

module.exports = { list, progress, commentProgress, detail, write, publish, adminList, lecturerList, student, keys };
