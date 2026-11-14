const service = require('../services/adminNotificationService');
function failure(res,error) {
 if(error.status) return res.status(error.status).json({success:false,message:error.message});
 console.error('ADMIN NOTIFICATION ERROR:', /^[0-9A-Z]{5}$/.test(error.code||'')?error.code:'DB_ERROR');
 if(process.env.NODE_ENV!=='production') {
   let message=String(error.message||'Unknown error');
   for(const secret of [process.env.DB_PASSWORD,process.env.JWT_SECRET,process.env.ADMIN_PASSWORD]) {
     if(secret) message=message.split(secret).join('[REDACTED]');
   }
   console.error('ADMIN NOTIFICATION ERROR MESSAGE:',message.replace(/eyJ[A-Za-z0-9_-]*\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+/g,'[REDACTED_TOKEN]'));
 }
 return res.status(500).json({success:false,message:'Không thể tải hoặc cập nhật thông báo. Vui lòng thử lại.'});
}
exports.list=async(req,res)=>{try {res.json(await service.list(req.user.id));}catch(e){failure(res,e);}};
exports.read=async(req,res)=>{try {res.json(await service.mark(req.user.id,req.params.id));}catch(e){failure(res,e);}};
exports.readAll=async(req,res)=>{try {res.json(await service.mark(req.user.id));}catch(e){failure(res,e);}};
