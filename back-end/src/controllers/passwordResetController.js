const bcrypt = require('bcryptjs');
const crypto = require('node:crypto');
const pool = require('../config/database');
const { isValidEmail } = require('../utils/validators');

const validRoles = ['SINH_VIEN', 'GIANG_VIEN', 'MENTOR'];
const ipRequests = new Map();
const requestMessage = 'Nếu email tồn tại trong hệ thống, yêu cầu sẽ được ghi nhận.';
const pendingMessage = 'Bạn đã có yêu cầu đặt lại mật khẩu đang chờ xử lý.';
const listSelect = `SELECT r.id, r.user_id AS "userId", r.email, r.vai_tro AS "vaiTro",
  r.trang_thai AS "trangThai", r.ngay_yeu_cau AS "ngayYeuCau", r.ngay_xu_ly AS "ngayXuLy",
  r.admin_id AS "adminId", r.ghi_chu AS "ghiChu",
  COALESCE(sv.ho_ten, gv.ho_ten, cb.ho_ten, nd.email) AS "hoTen",
  xu.email AS "nguoiXuLy"
  FROM password_reset_requests r
  JOIN nguoi_dung nd ON nd.id=r.user_id
  LEFT JOIN sinh_vien sv ON sv.nguoi_dung_id=r.user_id
  LEFT JOIN giang_vien gv ON gv.nguoi_dung_id=r.user_id
  LEFT JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=r.user_id
  LEFT JOIN nguoi_dung xu ON xu.id=r.admin_id`;
const listFrom = `FROM password_reset_requests r
  JOIN nguoi_dung nd ON nd.id=r.user_id
  LEFT JOIN sinh_vien sv ON sv.nguoi_dung_id=r.user_id
  LEFT JOIN giang_vien gv ON gv.nguoi_dung_id=r.user_id
  LEFT JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=r.user_id`;

function fail(status, message) { return Object.assign(new Error(message), { status }); }
function ipKey(req) { return String(req.ip || req.socket?.remoteAddress || 'unknown').slice(0, 120); }
function allowRequestFromIp(req) {
  const now = Date.now(), key = ipKey(req);
  for (const [ip, entry] of ipRequests) if (now - entry.start >= 15 * 60_000) ipRequests.delete(ip);
  const entry = ipRequests.get(key);
  const next = !entry ? { start: now, count: 1 } : { ...entry, count: entry.count + 1 };
  ipRequests.set(key, next);
  return next.count <= 15;
}
function cleanNote(value) {
  if (value == null || value === '') return null;
  if (typeof value !== 'string' || value.length > 1000) throw fail(400, 'Ghi chú không được vượt quá 1000 ký tự.');
  return value.trim() || null;
}
function sendError(res, error) {
  if (error.code === '23505') return res.status(409).json({ success: false, message: pendingMessage });
  return res.status(error.status || 500).json({ success: false, message: error.status ? error.message : 'Không thể xử lý yêu cầu đặt lại mật khẩu.' });
}

async function requestReset(req, res) {
  const email = typeof req.body?.email === 'string' ? req.body.email.trim().toLowerCase() : '';
  if (!isValidEmail(email)) return res.status(400).json({ success: false, message: 'Vui lòng nhập địa chỉ email hợp lệ.' });
  if (!allowRequestFromIp(req)) return res.status(429).json({ success: false, message: requestMessage });
  let client;
  try {
    client = await pool.connect();
    await client.query('BEGIN');
    const account = (await client.query(`SELECT nd.id,nd.email,nd.vai_tro
      FROM nguoi_dung nd
      WHERE LOWER(nd.email)=LOWER($1) AND nd.vai_tro=ANY($2::text[]) AND nd.dang_hoat_dong=true
        AND (nd.vai_tro<>'MENTOR' OR EXISTS (
          SELECT 1 FROM can_bo_huong_dan cb JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id
          WHERE cb.nguoi_dung_id=nd.id AND cb.dang_hoat_dong=true AND dn.dang_hoat_dong=true
        ))
      FOR UPDATE OF nd`, [email, validRoles])).rows[0];
    if (!account) {
      await client.query('ROLLBACK');
      return res.status(202).json({ success: true, message: requestMessage });
    }
    const pending = (await client.query("SELECT id FROM password_reset_requests WHERE user_id=$1 AND trang_thai='pending' LIMIT 1", [account.id])).rows[0];
    if (pending) {
      await client.query('ROLLBACK');
      return res.status(409).json({ success: false, message: pendingMessage });
    }
    const recent = (await client.query(`SELECT COUNT(*)::int AS total, MAX(ngay_yeu_cau) AS latest
      FROM password_reset_requests WHERE user_id=$1 AND ngay_yeu_cau>NOW()-INTERVAL '24 hours'`, [account.id])).rows[0];
    if (Number(recent.total) >= 5 || (recent.latest && Date.now() - new Date(recent.latest).getTime() < 15 * 60_000)) {
      await client.query('ROLLBACK');
      return res.status(202).json({ success: true, message: requestMessage });
    }
    await client.query(`INSERT INTO password_reset_requests(user_id,email,vai_tro)
      VALUES($1,$2,$3)`, [account.id, account.email, account.vai_tro]);
    await client.query('COMMIT');
    return res.status(202).json({ success: true, message: requestMessage });
  } catch (error) {
    if (client) await client.query('ROLLBACK').catch(() => {});
    return sendError(res, error);
  } finally { client?.release(); }
}

function parseListQuery(query) {
  const page = Math.max(1, Math.min(100_000, Number.parseInt(query.page, 10) || 1));
  const limit = Math.max(1, Math.min(100, Number.parseInt(query.limit, 10) || 20));
  const status = typeof query.status === 'string' ? query.status : '';
  if (status && !['pending', 'resolved', 'rejected'].includes(status)) throw fail(400, 'Trạng thái lọc không hợp lệ.');
  const search = typeof query.search === 'string' ? query.search.trim().slice(0, 160) : '';
  const values = [], clauses = [];
  if (status) { values.push(status); clauses.push(`r.trang_thai=$${values.length}`); }
  if (search) {
    values.push(`%${search.replace(/[\\%_]/g, '\\$&')}%`);
    const p = `$${values.length}`;
    clauses.push(`(r.email ILIKE ${p} OR sv.ho_ten ILIKE ${p} OR gv.ho_ten ILIKE ${p} OR cb.ho_ten ILIKE ${p})`);
  }
  return { page, limit, values, where: clauses.length ? `WHERE ${clauses.join(' AND ')}` : '' };
}

async function list(req, res) {
  try {
    const { page, limit, values, where } = parseListQuery(req.query || {});
    const pendingCount = Number((await pool.query("SELECT COUNT(*)::int AS count FROM password_reset_requests WHERE trang_thai='pending'")).rows[0]?.count || 0);
    if (req.query?.countOnly === '1') return res.json({ success: true, data: [], pendingCount, total: 0, page: 1, limit });
    const total = Number((await pool.query(`SELECT COUNT(*)::int AS total ${listFrom} ${where}`, values)).rows[0]?.total || 0);
    const offset = (page - 1) * limit;
    const pageValues = [...values, limit, offset];
    const rows = (await pool.query(`${listSelect} ${where} ORDER BY r.ngay_yeu_cau DESC,r.id DESC LIMIT $${pageValues.length - 1} OFFSET $${pageValues.length}`, pageValues)).rows;
    res.json({ success: true, data: rows, pendingCount, total, page, limit });
  } catch (error) { sendError(res, error); }
}

async function detail(req, res) {
  try {
    const id = String(req.params.id || '');
    if (!/^[1-9]\d{0,18}$/.test(id) || BigInt(id) > 9223372036854775807n) throw fail(400, 'Mã yêu cầu không hợp lệ.');
    const row = (await pool.query(`${listSelect} WHERE r.id=$1`, [id])).rows[0];
    if (!row) throw fail(404, 'Không tìm thấy yêu cầu đặt lại mật khẩu.');
    res.json({ success: true, data: row });
  } catch (error) { sendError(res, error); }
}

function createTemporaryPassword() { return crypto.randomBytes(12).toString('base64url').slice(0, 10); }

async function approve(req, res) {
  let client;
  try {
    const id = String(req.params.id || '');
    if (!/^[1-9]\d{0,18}$/.test(id) || BigInt(id) > 9223372036854775807n) throw fail(400, 'Mã yêu cầu không hợp lệ.');
    const note = cleanNote(req.body?.ghiChu);
    client = await pool.connect();
    await client.query('BEGIN');
    const request = (await client.query('SELECT id,user_id,vai_tro,trang_thai FROM password_reset_requests WHERE id=$1 FOR UPDATE', [id])).rows[0];
    if (!request) throw fail(404, 'Không tìm thấy yêu cầu đặt lại mật khẩu.');
    if (request.trang_thai !== 'pending') throw fail(409, 'Yêu cầu này đã được xử lý.');
    const account = (await client.query(`SELECT id FROM nguoi_dung WHERE id=$1 AND vai_tro=$2 AND vai_tro=ANY($3::text[]) AND dang_hoat_dong=true FOR UPDATE`, [request.user_id, request.vai_tro, validRoles])).rows[0];
    if (!account) throw fail(409, 'Tài khoản không còn hoạt động hoặc không đủ điều kiện đặt lại mật khẩu.');
    const temporaryPassword = createTemporaryPassword();
    const passwordHash = await bcrypt.hash(temporaryPassword, 12);
    const updated = await client.query(`UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=true,
      failed_login_attempts=0,login_locked_until=NULL,ngay_cap_nhat=NOW()
      WHERE id=$2 AND vai_tro=ANY($3::text[]) AND dang_hoat_dong=true`, [passwordHash, request.user_id, validRoles]);
    if (updated.rowCount !== 1) throw fail(409, 'Tài khoản không còn hoạt động hoặc không đủ điều kiện đặt lại mật khẩu.');
    await client.query(`UPDATE password_reset_requests SET trang_thai='resolved',ngay_xu_ly=NOW(),admin_id=$1,ghi_chu=$2 WHERE id=$3`, [req.user.id, note, id]);
    const resolved = (await client.query(`${listSelect} WHERE r.id=$1`, [id])).rows[0];
    await client.query('COMMIT');
    return res.json({ success: true, data: resolved, temporaryPassword, message: 'Đã đặt lại mật khẩu. Hãy cung cấp mật khẩu tạm cho người dùng ngay.' });
  } catch (error) {
    if (client) await client.query('ROLLBACK').catch(() => {});
    return sendError(res, error);
  } finally { client?.release(); }
}

async function reject(req, res) {
  let client;
  try {
    const id = String(req.params.id || '');
    if (!/^[1-9]\d{0,18}$/.test(id) || BigInt(id) > 9223372036854775807n) throw fail(400, 'Mã yêu cầu không hợp lệ.');
    const note = cleanNote(req.body?.ghiChu);
    client = await pool.connect();
    await client.query('BEGIN');
    const request = (await client.query('SELECT id,trang_thai FROM password_reset_requests WHERE id=$1 FOR UPDATE', [id])).rows[0];
    if (!request) throw fail(404, 'Không tìm thấy yêu cầu đặt lại mật khẩu.');
    if (request.trang_thai !== 'pending') throw fail(409, 'Yêu cầu này đã được xử lý.');
    await client.query(`UPDATE password_reset_requests SET trang_thai='rejected',ngay_xu_ly=NOW(),admin_id=$1,ghi_chu=$2 WHERE id=$3`, [req.user.id, note, id]);
    const rejected = (await client.query(`${listSelect} WHERE r.id=$1`, [id])).rows[0];
    await client.query('COMMIT');
    return res.json({ success: true, data: rejected, message: 'Đã từ chối yêu cầu đặt lại mật khẩu.' });
  } catch (error) {
    if (client) await client.query('ROLLBACK').catch(() => {});
    return sendError(res, error);
  } finally { client?.release(); }
}

module.exports = { requestReset, list, detail, approve, reject };
