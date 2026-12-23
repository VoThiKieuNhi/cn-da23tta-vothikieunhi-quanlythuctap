const jwt = require('jsonwebtoken');
const jwtConfig = require('../config/jwt');
const pool = require('../config/database');

async function xacThuc(req, res, next) {
  const match = /^Bearer\s+(\S+)$/i.exec(req.get('Authorization') || '');
  if (!match) return res.status(401).json({ success: false, message: 'Vui long gui Bearer token.' });
  let secret;
  try {
    ({ secret } = jwtConfig());
  } catch {
    return res.status(500).json({ success: false, message: 'Cau hinh JWT tren server chua hop le.' });
  }
  let payload;
  try {
    payload = jwt.verify(match[1], secret, { algorithms: ['HS256'] });
    if (!payload || !/^[1-9]\d{0,18}$/.test(String(payload.id)) || BigInt(payload.id)>9223372036854775807n || typeof payload.email !== 'string' ||
        !['ADMIN', 'SINH_VIEN', 'GIANG_VIEN', 'MENTOR'].includes(payload.vaiTro) || typeof payload.exp !== 'number') {
      throw new Error('Invalid claims');
    }
  } catch {
    return res.status(401).json({ success: false, message: 'Token khong hop le hoac da het han.' });
  }
  try {
    const account = (await pool.query(`/* session */ SELECT nd.id,nd.email,nd.vai_tro,COALESCE(nd.must_change_password,false) AS must_change_password FROM nguoi_dung nd WHERE nd.id=$1 AND nd.vai_tro=$2 AND nd.dang_hoat_dong=true AND (nd.vai_tro<>'MENTOR' OR EXISTS (SELECT 1 FROM can_bo_huong_dan cb JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id WHERE cb.nguoi_dung_id=nd.id AND cb.dang_hoat_dong=true AND dn.dang_hoat_dong=true))`, [payload.id,payload.vaiTro])).rows[0];
    if (!account) return res.status(401).json({success:false,message:'Phiên đăng nhập không còn hợp lệ. Vui lòng đăng nhập lại.'});
    req.user = { id:account.id,email:account.email,vaiTro:account.vai_tro,mustChangePassword:account.must_change_password === true };
    const authPath = req.baseUrl?.endsWith('/auth') && (
      (req.method === 'GET' && req.path === '/me') ||
      (req.method === 'PUT' && req.path === '/change-password')
    );
    if (req.user.mustChangePassword && req.user.vaiTro !== 'ADMIN' && !authPath) {
      return res.status(403).json({ success:false, code:'PASSWORD_CHANGE_REQUIRED', mustChangePassword:true, message:'Vui lòng đổi mật khẩu tạm thời trước khi tiếp tục.' });
    }
    return next();
  } catch {
    return res.status(503).json({success:false,message:'Không thể xác thực tài khoản. Vui lòng thử lại.'});
  }
}

module.exports = xacThuc;
