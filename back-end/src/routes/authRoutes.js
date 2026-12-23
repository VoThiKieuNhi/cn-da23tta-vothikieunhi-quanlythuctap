const router = require('express').Router();
const { login, loginAdmin, me, changePassword } = require('../controllers/authController');
const xacThuc = require('../middleware/xacThuc');
const phanQuyen = require('../middleware/phanQuyen');

router.post('/login', login);
router.post('/admin/login', loginAdmin);
router.post('/forgot-password-request', require('../controllers/passwordResetController').requestReset);
router.get('/me', xacThuc, me);
router.put('/change-password', xacThuc, changePassword);
router.get('/admin-only', xacThuc, phanQuyen('ADMIN'), (_req, res) => {
  res.json({ success: true, message: 'Ban co quyen ADMIN' });
});
router.get('/mentor-only', xacThuc, phanQuyen('MENTOR'), (_req,res)=>res.json({success:true}));

module.exports = router;
