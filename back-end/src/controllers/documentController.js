const pool = require('../config/database');
const files = require('../services/privateDocumentFiles');
const notifications = require('../services/notificationService');

const fail = (status, message) => Object.assign(new Error(message), { status });
const categories = ['PHIEU_DANG_KY', 'DON_XIN_THUC_TAP', 'GIAY_GIOI_THIEU', 'GIAY_TIEP_NHAN', 'KE_HOACH', 'NHAT_KY', 'DE_CUONG', 'BAO_CAO_GIUA_KY', 'BAO_CAO_CUOI_KY', 'NHAN_XET_DOANH_NGHIEP', 'PHIEU_DANH_GIA', 'XAC_NHAN_HOAN_THANH', 'KHAC'];
const statuses = ['CHUA_NOP', 'DA_NOP', 'CHO_KIEM_TRA', 'DA_DUYET', 'CAN_BO_SUNG', 'TU_CHOI'];
const fields = `id,ten_tai_lieu AS "tenTaiLieu",mo_ta AS "moTa",loai_tai_lieu AS "loaiTaiLieu",doi_tuong AS "doiTuong",dot_thuc_tap_id AS "dotThucTapId",phien_ban AS "phienBan",ten_file AS "tenFile",kich_thuoc_bytes AS "kichThuocBytes",cong_bo AS "congBo",ngay_cong_bo AS "ngayCongBo",ngay_cap_nhat AS "ngayCapNhat"`;
const submissionFields = `h.id,h.sinh_vien_id AS "sinhVienId",sv.ma_sinh_vien AS "maSinhVien",sv.ho_ten AS "hoTen",h.dot_thuc_tap_id AS "dotThucTapId",dt.hoc_ky AS "hocKy",dt.nam_hoc AS "namHoc",h.tai_lieu_bieu_mau_id AS "taiLieuBieuMauId",h.loai_tai_lieu AS "loaiTaiLieu",h.ten_file AS "tenFile",h.trang_thai AS "trangThai",h.nhan_xet AS "nhanXet",h.ngay_nop AS "ngayNop"`;

function respond(res, error) {
  if (error.status) return res.status(error.status).json({ success: false, message: error.message });
  console.error('DOCUMENT ERROR:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'DB_ERROR');
  return res.status(500).json({ success: false, message: 'Không thể xử lý tài liệu. Vui lòng thử lại.' });
}

function text(value, label, max, required = true) {
  if (typeof value !== 'string' || (required && !value.trim()) || value.length > max) throw fail(400, `${label} không hợp lệ.`);
  return value.trim() || null;
}

function safe(row) {
  if (!row) return row;
  const { storedPath, ...result } = row;
  return result;
}

async function catalog(req, res) {
  try {
    const admin = req.user.vaiTro === 'ADMIN';
    const role = req.user.vaiTro;
    const search = typeof req.query.search === 'string' ? req.query.search.trim() : '';
    if (search.length > 200) throw fail(400, 'Từ khóa quá dài.');
    const rows = (await pool.query(`
      SELECT ${fields},tb.duong_dan_file AS "storedPath"
      FROM tai_lieu_bieu_mau tb
      WHERE ($1=true OR (tb.cong_bo=true AND tb.doi_tuong IN ($2,'TAT_CA')))
        AND ($1=true OR tb.dot_thuc_tap_id IS NULL OR EXISTS (
          SELECT 1 FROM dang_ky_thuc_tap dk
          JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
          WHERE sv.nguoi_dung_id=$3 AND dk.dot_thuc_tap_id=tb.dot_thuc_tap_id
            AND dk.trang_thai IN ('DA_DUYET','DANG_THUC_TAP','HOAN_THANH')
        ))
        AND ($4='' OR tb.ten_tai_lieu ILIKE $5 OR tb.loai_tai_lieu ILIKE $5 OR COALESCE(tb.mo_ta,'') ILIKE $5)
      ORDER BY tb.loai_tai_lieu,tb.ten_tai_lieu,tb.phien_ban DESC`, [admin, role, req.user.id, search, `%${search}%`])).rows;
    res.json({ success: true, data: rows.map(safe) });
  } catch (error) { respond(res, error); }
}

async function saveCatalog(req, res) {
  let newPath;
  try {
    const id = req.params.id ? String(req.params.id) : null;
    if (id && !/^[1-9]\d{0,18}$/.test(id)) throw fail(400, 'ID không hợp lệ.');
    const name = text(req.body?.tenTaiLieu, 'Tên tài liệu', 255);
    const description = text(req.body?.moTa || '', 'Mô tả', 20000, false);
    const type = text(req.body?.loaiTaiLieu, 'Loại tài liệu', 40);
    if (!categories.includes(type)) throw fail(400, 'Loại tài liệu không hợp lệ.');
    const audience = req.body?.doiTuong || 'SINH_VIEN';
    if (!['SINH_VIEN', 'GIANG_VIEN', 'MENTOR', 'TAT_CA'].includes(audience)) throw fail(400, 'Đối tượng xem không hợp lệ.');
    const period = req.body?.dotThucTapId ? String(req.body.dotThucTapId) : null;
    if (period && !/^[1-9]\d{0,18}$/.test(period)) throw fail(400, 'Đợt thực tập không hợp lệ.');
    const publish = req.body?.congBo === 'true' || req.body?.congBo === true;
    if (req.file) { files.validate(req.file); const saved = await files.save(req.file, 'template'); newPath = saved.path; req.fileData = saved; }
    else if (!id) throw fail(400, 'Vui lòng tải tệp biểu mẫu.');

    const connection = await pool.connect();
    let row;
    try {
      await connection.query('BEGIN');
      let existing;
      if (id) existing = (await connection.query('SELECT id,duong_dan_file AS "storedPath",phien_ban FROM tai_lieu_bieu_mau WHERE id=$1 FOR UPDATE', [id])).rows[0];
      if (id && !existing) throw fail(404, 'Không tìm thấy tài liệu.');
      const upload = req.fileData;
      if (!id) {
        row = (await connection.query(`INSERT INTO tai_lieu_bieu_mau(ten_tai_lieu,mo_ta,loai_tai_lieu,doi_tuong,dot_thuc_tap_id,ten_file,duong_dan_file,kich_thuoc_bytes,cong_bo,ngay_cong_bo,nguoi_tao_id)
          VALUES($1,$2,$3,$4,$5,$6,$7,$8,$9,CASE WHEN $9 THEN CURRENT_TIMESTAMP ELSE NULL END,$10) RETURNING ${fields}`,
        [name, description, type, audience, period, upload.name, upload.path, upload.size, publish, req.user.id])).rows[0];
      } else {
        row = (await connection.query(`UPDATE tai_lieu_bieu_mau SET ten_tai_lieu=$1,mo_ta=$2,loai_tai_lieu=$3,doi_tuong=$4,dot_thuc_tap_id=$5,
          ten_file=COALESCE($6,ten_file),duong_dan_file=COALESCE($7,duong_dan_file),kich_thuoc_bytes=COALESCE($8,kich_thuoc_bytes),
          phien_ban=phien_ban+CASE WHEN $7::text IS NULL THEN 0 ELSE 1 END,cong_bo=$9,
          ngay_cong_bo=CASE WHEN $9 THEN CASE WHEN $7::text IS NOT NULL OR cong_bo=false THEN CURRENT_TIMESTAMP ELSE COALESCE(ngay_cong_bo,CURRENT_TIMESTAMP) END ELSE NULL END,ngay_cap_nhat=CURRENT_TIMESTAMP
          WHERE id=$10 RETURNING ${fields}`,
        [name, description, type, audience, period, upload?.name || null, upload?.path || null, upload?.size || null, publish, id])).rows[0];
      }
      await connection.query('COMMIT');
    } catch (error) { await connection.query('ROLLBACK').catch(() => {}); throw error; }
    finally { connection.release(); }
    newPath = null;
    res.status(id ? 200 : 201).json({ success: true, data: row });
  } catch (error) { if (newPath) await files.cleanup(newPath); respond(res, error); }
}

async function removeCatalog(req, res) {
  let connection;
  let storedPath = null;
  try {
    const templateId = String(req.params.id);
    if (!/^[1-9]\d{0,18}$/.test(templateId)) throw fail(400, 'ID biểu mẫu không hợp lệ.');
    connection = await pool.connect();
    await connection.query('BEGIN');
    const template = (await connection.query(
      'SELECT id,ten_tai_lieu AS "tenTaiLieu",cong_bo AS "congBo",duong_dan_file AS "storedPath" FROM tai_lieu_bieu_mau WHERE id=$1 FOR UPDATE',
      [templateId],
    )).rows[0];
    if (!template) throw fail(404, 'Không tìm thấy biểu mẫu.');
    const submissions = (await connection.query(
      'SELECT EXISTS(SELECT 1 FROM ho_so_tai_lieu_sinh_vien WHERE tai_lieu_bieu_mau_id=$1) AS used',
      [templateId],
    )).rows[0].used;

    if (submissions) {
      if (template.congBo) {
        await connection.query(
          'UPDATE tai_lieu_bieu_mau SET cong_bo=false,ngay_cong_bo=NULL,ngay_cap_nhat=CURRENT_TIMESTAMP WHERE id=$1',
          [templateId],
        );
      }
      await connection.query('COMMIT');
      return res.json({
        success: true,
        archived: true,
        message: template.congBo
          ? 'Biểu mẫu đã có hồ sơ liên quan nên được ngừng công bố, dữ liệu hồ sơ và tệp được giữ nguyên.'
          : 'Biểu mẫu đã có hồ sơ liên quan; dữ liệu và tệp được giữ nguyên.',
      });
    }

    await connection.query('DELETE FROM tai_lieu_bieu_mau WHERE id=$1', [templateId]);
    await connection.query('COMMIT');
    const sharedPath = (await pool.query(
      'SELECT EXISTS(SELECT 1 FROM tai_lieu_bieu_mau WHERE duong_dan_file=$1) AS shared',
      [template.storedPath],
    )).rows[0].shared;
    if (!sharedPath) storedPath = template.storedPath;
    if (storedPath) await files.cleanup(storedPath);
    return res.json({ success: true, archived: false, message: 'Đã xóa biểu mẫu.' });
  } catch (error) {
    if (connection) await connection.query('ROLLBACK').catch(() => {});
    return respond(res, error);
  } finally {
    connection?.release();
  }
}

async function studentSubmissions(req, res) {
  try {
    const rows = (await pool.query(`SELECT ${submissionFields} FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id JOIN dot_thuc_tap dt ON dt.id=h.dot_thuc_tap_id WHERE sv.nguoi_dung_id=$1 ORDER BY h.ngay_nop DESC,h.id DESC`, [req.user.id])).rows;
    res.json({ success: true, data: rows });
  } catch (error) { respond(res, error); }
}

async function adminSubmissions(req, res) {
  try {
    const rows = (await pool.query(`SELECT ${submissionFields} FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id JOIN dot_thuc_tap dt ON dt.id=h.dot_thuc_tap_id ORDER BY h.ngay_nop DESC,h.id DESC LIMIT 500`)).rows;
    res.json({ success: true, data: rows });
  } catch (error) { respond(res, error); }
}

async function submit(req, res) {
  let stored;
  try {
    if (!req.file) throw fail(400, 'Vui lòng đính kèm tệp.');
    files.validate(req.file);
    const type = text(req.body?.loaiTaiLieu, 'Loại tài liệu', 40);
    if (!categories.includes(type)) throw fail(400, 'Loại tài liệu không hợp lệ.');
    const period = String(req.body?.dotThucTapId || '');
    if (!/^[1-9]\d{0,18}$/.test(period)) throw fail(400, 'Vui lòng chọn đợt thực tập hợp lệ.');
    const profile = (await pool.query('SELECT id FROM sinh_vien WHERE nguoi_dung_id=$1', [req.user.id])).rows[0];
    if (!profile) throw fail(403, 'Tài khoản chưa có hồ sơ sinh viên.');
    const registration = (await pool.query(`SELECT id FROM dang_ky_thuc_tap WHERE sinh_vien_id=$1 AND dot_thuc_tap_id=$2 AND trang_thai IN ('DA_DUYET','DANG_THUC_TAP','HOAN_THANH')`, [profile.id, period])).rows[0];
    if (!registration) throw fail(409, 'Chỉ nộp tài liệu cho đợt thực tập đã được duyệt.');
    const template = req.body.taiLieuBieuMauId ? String(req.body.taiLieuBieuMauId) : null;
    if (template && !/^[1-9]\d{0,18}$/.test(template)) throw fail(400, 'Biểu mẫu không hợp lệ.');
    if (template && !(await pool.query(`SELECT id FROM tai_lieu_bieu_mau WHERE id=$1 AND cong_bo=true AND loai_tai_lieu=$2 AND doi_tuong IN ('SINH_VIEN','TAT_CA') AND (dot_thuc_tap_id IS NULL OR dot_thuc_tap_id=$3)`, [template, type, period])).rows.length) throw fail(404, 'Không tìm thấy biểu mẫu phù hợp đã công bố.');
    const saved = await files.save(req.file, 'submission');
    stored = saved.path;
    const row = (await pool.query(`INSERT INTO ho_so_tai_lieu_sinh_vien(sinh_vien_id,dot_thuc_tap_id,dang_ky_thuc_tap_id,tai_lieu_bieu_mau_id,loai_tai_lieu,ten_file,duong_dan_file,trang_thai)
      VALUES($1,$2,$3,$4,$5,$6,$7,'DA_NOP') RETURNING id,loai_tai_lieu AS "loaiTaiLieu",ten_file AS "tenFile",trang_thai AS "trangThai",ngay_nop AS "ngayNop"`, [profile.id, period, registration.id, template, type, saved.name, saved.path])).rows[0];
    stored = null;
    res.status(201).json({ success: true, data: row });
  } catch (error) { if (stored) await files.cleanup(stored); respond(res, error); }
}

async function review(req, res) {
  try {
    const id = String(req.params.id);
    const status = req.body?.trangThai;
    const comment = req.body?.nhanXet;
    if (!/^[1-9]\d{0,18}$/.test(id) || !statuses.slice(2).includes(status) || typeof comment !== 'string' || comment.length > 10000) throw fail(400, 'Trạng thái hoặc nhận xét không hợp lệ.');
    if (['CAN_BO_SUNG', 'TU_CHOI'].includes(status) && !comment.trim()) throw fail(400, 'Vui lòng ghi lý do.');
    const row = (await pool.query(`UPDATE ho_so_tai_lieu_sinh_vien h SET trang_thai=$1,nguoi_kiem_tra_id=$2,nhan_xet=$3,ngay_cap_nhat=CURRENT_TIMESTAMP
      FROM sinh_vien sv WHERE h.id=$4 AND sv.id=h.sinh_vien_id
      RETURNING h.id,h.trang_thai AS "trangThai",h.nhan_xet AS "nhanXet",h.ten_file AS "tenFile",h.ngay_cap_nhat AS "ngayCapNhat",sv.nguoi_dung_id AS "userId",h.loai_tai_lieu AS "loaiTaiLieu"`, [status, req.user.id, comment.trim() || null, id])).rows[0];
    if (!row) throw fail(404, 'Không tìm thấy hồ sơ tài liệu.');
    const statusLabels = { DA_DUYET: 'đã được duyệt', CAN_BO_SUNG: 'cần bổ sung', TU_CHOI: 'đã bị từ chối', CHO_KIEM_TRA: 'đang được kiểm tra' };
    notifications.notifyUser(row.userId, {
      type: 'DOCUMENT_REVIEW', eventKey: `document:${row.id}:${row.trangThai}:${new Date(row.ngayCapNhat).toISOString()}`,
      title: `Hồ sơ ${statusLabels[row.trangThai]}`, message: row.nhanXet || `Hồ sơ ${row.tenFile} ${statusLabels[row.trangThai]}.`,
      link: '/student/documents', createdAt: row.ngayCapNhat,
    }).catch(error => console.error('DOCUMENT NOTICE ERROR:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'DB_ERROR'));
    res.json({ success: true, data: row });
  } catch (error) { respond(res, error); }
}

async function download(req, res) {
  try {
    const id = String(req.params.id);
    if (!/^[1-9]\d{0,18}$/.test(id)) throw fail(400, 'ID không hợp lệ.');
    let row;
    if (req.params.kind === 'template') {
      row = (await pool.query(`SELECT duong_dan_file AS "storedPath",ten_file AS "tenFile",cong_bo FROM tai_lieu_bieu_mau WHERE id=$1`, [id])).rows[0];
      if (!row || (req.user.vaiTro !== 'ADMIN' && !row.cong_bo)) throw fail(404, 'Không tìm thấy tài liệu.');
    } else if (req.params.kind === 'submission') {
      row = (await pool.query(`SELECT h.duong_dan_file AS "storedPath",h.ten_file AS "tenFile",sv.nguoi_dung_id AS "ownerId" FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id WHERE h.id=$1`, [id])).rows[0];
      if (!row) throw fail(404, 'Không tìm thấy hồ sơ.');
      if (req.user.vaiTro === 'SINH_VIEN' && String(row.ownerId) !== String(req.user.id)) throw fail(404, 'Không tìm thấy hồ sơ.');
      if (req.user.vaiTro === 'GIANG_VIEN' || req.user.vaiTro === 'MENTOR') {
        const assignment = req.user.vaiTro === 'GIANG_VIEN'
          ? `JOIN phan_cong_giang_vien pc ON pc.dang_ky_thuc_tap_id=h.dang_ky_thuc_tap_id JOIN giang_vien p ON p.id=pc.giang_vien_id AND p.nguoi_dung_id=$2`
          : `JOIN can_bo_huong_dan p ON p.id=(SELECT dk.can_bo_huong_dan_id FROM dang_ky_thuc_tap dk WHERE dk.id=h.dang_ky_thuc_tap_id) AND p.nguoi_dung_id=$2 AND p.dang_hoat_dong=true`;
        const allowed = (await pool.query(`SELECT 1 FROM ho_so_tai_lieu_sinh_vien h ${assignment} WHERE h.id=$1`, [id, req.user.id])).rows[0];
        if (!allowed) throw fail(404, 'Không tìm thấy hồ sơ.');
      }
    } else throw fail(404, 'Không tìm thấy tài liệu.');
    const contents = await files.read(row.storedPath);
    res.set({ 'X-Content-Type-Options': 'nosniff', 'Cache-Control': 'private, no-store' });
    res.attachment(row.tenFile).send(contents);
  } catch (error) { respond(res, error); }
}

async function detailSubmission(req, res) {
  try {
    const id = String(req.params.id);
    if (!/^[1-9]\d{0,18}$/.test(id)) throw fail(400, 'ID không hợp lệ.');
    const row = (await pool.query(`SELECT ${submissionFields},h.duong_dan_file AS "storedPath",sv.nguoi_dung_id AS "ownerId" FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id JOIN dot_thuc_tap dt ON dt.id=h.dot_thuc_tap_id WHERE h.id=$1`, [id])).rows[0];
    if (!row || (req.user.vaiTro === 'SINH_VIEN' && String(row.ownerId) !== String(req.user.id))) throw fail(404, 'Không tìm thấy hồ sơ.');
    res.json({ success: true, data: safe(row) });
  } catch (error) { respond(res, error); }
}

async function sharedDownload(req, res) {
  try {
    const id = String(req.params.id);
    const role = req.user.vaiTro;
    if (!/^[1-9]\d{0,18}$/.test(id)) throw fail(400, 'ID không hợp lệ.');
    let row;
    if (req.params.kind === 'template') {
      row = (await pool.query(`SELECT duong_dan_file AS "storedPath",ten_file AS "tenFile",cong_bo,doi_tuong AS "doiTuong",dot_thuc_tap_id AS "dotThucTapId" FROM tai_lieu_bieu_mau WHERE id=$1`, [id])).rows[0];
      if (!row || (role !== 'ADMIN' && (!row.cong_bo || !['TAT_CA', role].includes(row.doiTuong)))) throw fail(404, 'Không tìm thấy tài liệu.');
      if (role === 'SINH_VIEN' && row.dotThucTapId) {
        const eligible = (await pool.query(`SELECT 1 FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE sv.nguoi_dung_id=$1 AND dk.dot_thuc_tap_id=$2 AND dk.trang_thai IN ('DA_DUYET','DANG_THUC_TAP','HOAN_THANH')`, [req.user.id, row.dotThucTapId])).rows[0];
        if (!eligible) throw fail(404, 'Không tìm thấy tài liệu.');
      }
    } else if (req.params.kind === 'submission') {
      row = (await pool.query(`SELECT h.duong_dan_file AS "storedPath",h.ten_file AS "tenFile",sv.nguoi_dung_id AS "ownerId" FROM ho_so_tai_lieu_sinh_vien h JOIN sinh_vien sv ON sv.id=h.sinh_vien_id WHERE h.id=$1`, [id])).rows[0];
      if (!row || (role === 'SINH_VIEN' && String(row.ownerId) !== String(req.user.id))) throw fail(404, 'Không tìm thấy hồ sơ.');
      if (role === 'GIANG_VIEN' || role === 'MENTOR') {
        const allowed = role === 'GIANG_VIEN'
          ? await pool.query(`SELECT 1 FROM ho_so_tai_lieu_sinh_vien h JOIN phan_cong_giang_vien pc ON pc.dang_ky_thuc_tap_id=h.dang_ky_thuc_tap_id JOIN giang_vien gv ON gv.id=pc.giang_vien_id WHERE h.id=$1 AND gv.nguoi_dung_id=$2`, [id, req.user.id])
          : await pool.query(`SELECT 1 FROM ho_so_tai_lieu_sinh_vien h JOIN dang_ky_thuc_tap dk ON dk.id=h.dang_ky_thuc_tap_id JOIN can_bo_huong_dan cb ON cb.id=dk.can_bo_huong_dan_id WHERE h.id=$1 AND cb.nguoi_dung_id=$2 AND cb.dang_hoat_dong=true`, [id, req.user.id]);
        if (!allowed.rows[0]) throw fail(404, 'Không tìm thấy hồ sơ.');
      }
    } else throw fail(404, 'Không tìm thấy tài liệu.');
    const contents = await files.read(row.storedPath);
    res.set({ 'X-Content-Type-Options': 'nosniff', 'Cache-Control': 'private, no-store' });
    res.attachment(row.tenFile).send(contents);
  } catch (error) { respond(res, error); }
}

module.exports = { catalog, saveCatalog, removeCatalog, studentSubmissions, adminSubmissions, submit, review, download, sharedDownload, detailSubmission, categories, statuses };
