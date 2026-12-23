const pool=require('../config/database');
const service=require('../services/adminReportService');
const summaryTypes=['overview','by-major','by-company','by-lecturer','registration-status','report-status','evaluation'];
async function snapshot(work){const c=await pool.connect();try{await c.query('BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY');const result=await work(c);await c.query('COMMIT');return result;}catch(e){await c.query('ROLLBACK').catch(()=>{});throw e;}finally{c.release();}}
async function summary(c,q){const data={};for(const type of summaryTypes)data[type]=await service.query(c,type,q);return data;}
function error(res,e){if(e.status)return res.status(e.status).json({success:false,message:e.message});console.error('ADMIN REPORT ERROR:',/^[0-9A-Z]{5}$/.test(e.code||'')?e.code:'DB_ERROR');if(!res.headersSent)res.status(500).json({success:false,message:'Không thể tải báo cáo thống kê. Vui lòng thử lại.'});}
const endpoint=type=>async(req,res)=>{try{service.filter(req.query);const data=await snapshot(c=>type==='options'?service.options(c):type==='summary'?summary(c,req.query):service.query(c,type,req.query));res.json({success:true,...(type==='students'?data:{data})});}catch(e){error(res,e);}};
async function exportExcel(req,res){try{
  service.filter(req.query);
  const data=await snapshot(async c=>({overview:await service.query(c,'overview',req.query),students:await service.query(c,'students',req.query,true),companies:await service.query(c,'export-companies',req.query),lecturers:await service.query(c,'export-lecturers',req.query),progress:await service.query(c,'export-progress',req.query),reports:await service.query(c,'export-reports',req.query),options:await service.options(c)}));
  const book=require('../services/adminReportWorkbook').build(data,req.query);
  const date=new Intl.DateTimeFormat('en-CA',{timeZone:'Asia/Ho_Chi_Minh',year:'numeric',month:'2-digit',day:'2-digit'}).format(new Date());
  const buffer=await book.xlsx.writeBuffer();res.set('Content-Type','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');res.set('Access-Control-Expose-Headers','Content-Disposition');res.set('Content-Disposition',`attachment; filename="bao_cao_thuc_tap_${date}.xlsx"`);res.send(Buffer.from(buffer));
}catch(e){error(res,e);}}
module.exports={endpoint,exportExcel};
