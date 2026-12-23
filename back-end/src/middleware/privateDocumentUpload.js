const multer=require('multer'),files=require('../services/privateDocumentFiles');
const upload=multer({storage:multer.memoryStorage(),defParamCharset:'utf8',limits:{fileSize:files.MAX_SIZE,files:1,fields:12,fieldSize:20000,parts:13}}).single('file');
module.exports=(req,res,next)=>upload(req,res,error=>{if(!error)return next();res.status(error.code==='LIMIT_FILE_SIZE'?413:400).json({success:false,message:error.code==='LIMIT_FILE_SIZE'?'Tệp tối đa 10MB.':'Tải lên một tệp PDF, DOC, DOCX, JPG hoặc PNG.'});});
