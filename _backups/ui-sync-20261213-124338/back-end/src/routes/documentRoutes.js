const router=require('express').Router();
const auth=require('../middleware/xacThuc');
const roles=require('../middleware/phanQuyen');
const documents=require('../controllers/documentController');
router.use(auth,roles('SINH_VIEN','GIANG_VIEN','MENTOR','ADMIN'));
router.get('/',documents.catalog);
router.get('/:kind/:id/download',documents.sharedDownload);
module.exports=router;
