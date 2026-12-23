const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../config/database');
const jwtConfig = require('../config/jwt');
const { emailError } = require('../utils/validators');

const ipFailures = new Map();
const IP_WINDOW_MS = 15 * 60 * 1000;
const IP_FAILURE_LIMIT = 20;
function ipKey(req) { return String(req.ip || req.socket?.remoteAddress || 'unknown').slice(0, 120); }
function rememberIpFailure(req) {
  const now = Date.now(), key = ipKey(req);
  for (const [ip, entry] of ipFailures) if (now - entry.startedAt >= IP_WINDOW_MS) ipFailures.delete(ip);
  const current = ipFailures.get(key);
  const next = !current || now - current.startedAt >= IP_WINDOW_MS ? { startedAt: now, count: 1 } : { ...current, count: current.count + 1 };
  ipFailures.set(key, next);
  return next.count;
}

async function authenticate(req, res, allowedRoles) {
  let passwordHash;
  const { email, password } = req.body || {};
  const invalidEmail = emailError(email);
  if (invalidEmail) return res.status(400).json({ success: false, message: invalidEmail });
  if (typeof password !== 'string' || !password) return res.status(400).json({ success: false, message: 'Vui lòng nhập mật khẩu.' });

  try {
    const { rows } = await pool.query(
      'SELECT id, email, mat_khau_hash, vai_tro, dang_hoat_dong, COALESCE(must_change_password,false) AS must_change_password, failed_login_attempts, login_locked_until FROM nguoi_dung WHERE LOWER(email) = LOWER($1)',
      [email.trim().toLowerCase()]
    );
    const account = rows[0];
    if (!account) {
      const blocked = rememberIpFailure(req) >= IP_FAILURE_LIMIT;
      return res.status(blocked ? 429 : 401).json({ success: false, message: blocked ? 'Bạn đã đăng nhập sai quá nhiều lần. Vui lòng thử lại sau 15 phút.' : 'Email hoặc mật khẩu không chính xác.' });
    }
    passwordHash = account.mat_khau_hash;
    if (account.login_locked_until && new Date(account.login_locked_until).getTime() > Date.now()) {
      rememberIpFailure(req);
      return res.status(429).json({ success: false, message: 'Tài khoản tạm khóa do đăng nhập sai nhiều lần. Vui lòng thử lại sau 15 phút.' });
    }
    if (!await bcrypt.compare(password, account.mat_khau_hash)) {
      const failed = (await pool.query(`UPDATE nguoi_dung SET failed_login_attempts=LEAST(failed_login_attempts+1,10),
        login_locked_until=CASE WHEN failed_login_attempts+1>=5 THEN NOW()+INTERVAL '15 minutes' ELSE NULL END,
        ngay_cap_nhat=NOW() WHERE id=$1 RETURNING failed_login_attempts`, [account.id])).rows[0]?.failed_login_attempts || 0;
      const blocked = rememberIpFailure(req) >= IP_FAILURE_LIMIT;
      const locked = failed >= 5 || blocked;
      return res.status(locked ? 429 : 401).json({ success: false, message: locked ? 'Đăng nhập sai quá nhiều lần. Tài khoản tạm khóa 15 phút.' : 'Email hoặc mật khẩu không chính xác.' });
    }
    if (!account.dang_hoat_dong) return res.status(403).json({ success: false, message: 'Tài khoản đã bị vô hiệu hóa.' });
    if (!allowedRoles.includes(account.vai_tro)) {
      return res.status(401).json({ success: false, message: 'Email hoặc mật khẩu không chính xác.' });
    }
    const roleEmailError = emailError(email, account.vai_tro);
    if (roleEmailError) return res.status(403).json({ success: false, message: roleEmailError });

    if (account.vai_tro === 'MENTOR') {
      const mentor = (await pool.query(
        `SELECT 1 FROM can_bo_huong_dan cb JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id
         WHERE cb.nguoi_dung_id=$1 AND cb.dang_hoat_dong=true AND dn.dang_hoat_dong=true`,
        [account.id]
      )).rows[0];
      if (!mentor) return res.status(403).json({ success: false, message: 'Tài khoản Mentor chưa được kích hoạt.' });
    }

    await pool.query('UPDATE nguoi_dung SET failed_login_attempts=0,login_locked_until=NULL WHERE id=$1', [account.id]);
    ipFailures.delete(ipKey(req));

    const user = { id: account.id, email: account.email, vaiTro: account.vai_tro, mustChangePassword: account.vai_tro !== 'ADMIN' && account.must_change_password === true };
    const { secret, expiresIn } = jwtConfig();
    const token = jwt.sign(user, secret, { algorithm: 'HS256', expiresIn });
    return res.json({ success: true, message: 'Đăng nhập thành công.', token, user });
  } catch (error) {
    const redact = value => {
      let safe = String(value ?? 'UNKNOWN');
      for (const secret of [password, passwordHash, process.env.JWT_SECRET, process.env.DB_PASSWORD, process.env.ADMIN_PASSWORD]) {
        if (typeof secret === 'string' && secret) safe = safe.split(secret).join('[REDACTED]');
      }
      return safe.replace(/eyJ[A-Za-z0-9_-]*\.[A-Za-z0-9_-]*\.[A-Za-z0-9_-]*/g, '[REDACTED_TOKEN]');
    };
    console.error('LOGIN ERROR MESSAGE:', redact(error.message));
    console.error('LOGIN ERROR CODE:', redact(error.code));
    return res.status(500).json({ success: false, message: 'Không thể đăng nhập. Vui lòng kiểm tra kết nối hệ thống.' });
  }
}

function login(req, res) {
  return authenticate(req, res, ['SINH_VIEN', 'GIANG_VIEN', 'MENTOR']);
}

function loginAdmin(req, res) {
  return authenticate(req, res, ['ADMIN']);
}

async function me(req, res) {
  try {
    const { rows } = await pool.query(
      'SELECT id, email, vai_tro, dang_hoat_dong, COALESCE(must_change_password,false) AS must_change_password FROM nguoi_dung WHERE id = $1', [req.user.id]
    );
    const account = rows[0];
    if (!account) return res.status(401).json({ success: false, message: 'Tài khoản không tồn tại.' });
    if (!account.dang_hoat_dong) return res.status(403).json({ success: false, message: 'Tài khoản đã bị vô hiệu hóa.' });
    return res.json({ success: true, user: {
      id: account.id, email: account.email, vaiTro: account.vai_tro, dangHoatDong: account.dang_hoat_dong,
      mustChangePassword: account.vai_tro !== 'ADMIN' && account.must_change_password === true,
    } });
  } catch {
    return res.status(500).json({ success: false, message: 'Không thể lấy thông tin tài khoản.' });
  }
}

async function changePassword(req, res) {
  const { currentPassword, newPassword, confirmPassword } = req.body || {};
  const { passwordError } = require('../utils/validators');
  if (typeof currentPassword !== 'string' || !currentPassword) {
    const message = 'Vui lòng nhập mật khẩu hiện tại.';
    return res.status(400).json({ success: false, message, errors: { currentPassword: message } });
  }
  const invalid = passwordError(newPassword);
  if (invalid) return res.status(400).json({ success: false, message: invalid, errors: { newPassword: invalid } });
  if (typeof confirmPassword !== 'string' || confirmPassword !== newPassword) return res.status(400).json({ success: false, message: 'Xác nhận mật khẩu mới không khớp.', errors: { confirmPassword: 'Xác nhận mật khẩu mới không khớp.' } });
  let client;
  try {
    client = await pool.connect();
    await client.query('BEGIN');
    const account = (await client.query('SELECT mat_khau_hash FROM nguoi_dung WHERE id=$1 AND dang_hoat_dong=true FOR UPDATE', [req.user.id])).rows[0];
    if (!account) throw Object.assign(new Error('Tài khoản không khả dụng.'), { status: 401 });
    if (!await bcrypt.compare(currentPassword, account.mat_khau_hash)) throw Object.assign(new Error('Mật khẩu hiện tại không chính xác.'), { status: 400, field: 'currentPassword' });
    if (await bcrypt.compare(newPassword, account.mat_khau_hash)) throw Object.assign(new Error('Mật khẩu mới phải khác mật khẩu hiện tại.'), { status: 400, field: 'newPassword' });
    const hash = await bcrypt.hash(newPassword, 12);
    await client.query('UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,failed_login_attempts=0,login_locked_until=NULL,ngay_cap_nhat=NOW() WHERE id=$2', [hash, req.user.id]);
    await client.query('COMMIT');
    res.json({ success: true, message: 'Đổi mật khẩu thành công.' });
  } catch (error) {
    if (client) await client.query('ROLLBACK').catch(() => {});
    res.status(error.status || 500).json({ success: false, message: error.status ? error.message : 'Không thể đổi mật khẩu. Vui lòng thử lại.', ...(error.field ? { errors: { [error.field]: error.message } } : {}) });
  } finally { client?.release(); }
}

module.exports = { login, loginAdmin, me, changePassword };
