const service = require('../services/notificationService');

function failure(res, error) {
  if (error.status) return res.status(error.status).json({ success: false, message: error.message });
  console.error('NOTIFICATION ERROR:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'DB_ERROR');
  return res.status(500).json({ success: false, message: 'Không thể tải hoặc cập nhật thông báo.' });
}

exports.list = async (req, res) => {
  try { res.json(await service.list(req.user.id, req.user.vaiTro)); } catch (error) { failure(res, error); }
};
exports.read = async (req, res) => {
  try { res.json(await service.markRead(req.user.id, req.user.vaiTro, req.params.id)); } catch (error) { failure(res, error); }
};
exports.readAll = async (req, res) => {
  try { res.json(await service.markAllRead(req.user.id, req.user.vaiTro)); } catch (error) { failure(res, error); }
};
