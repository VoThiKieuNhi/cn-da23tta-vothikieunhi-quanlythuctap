const router = require('express').Router();
const auth = require('../middleware/xacThuc');
const roles = require('../middleware/phanQuyen');
const controller = require('../controllers/notificationController');

router.use(auth, roles('SINH_VIEN', 'GIANG_VIEN', 'MENTOR', 'ADMIN'));
router.get('/', controller.list);
router.patch('/read-all', controller.readAll);
router.patch('/:id/read', controller.read);

module.exports = router;
