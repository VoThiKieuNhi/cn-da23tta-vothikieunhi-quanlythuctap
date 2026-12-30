require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const fs=require('node:fs');
const path=require('node:path');
const pool=require('../src/config/database');

async function main(){
  try{
    const identity=(await pool.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if(!identity?.name||identity.encoding!=='UTF8')throw new Error('Unexpected database identity or encoding.');
    const sql=fs.readFileSync(path.join(__dirname,'../migrations/024_default_company_mentor.sql'),'utf8');
    await pool.query(sql);
    const verified=await pool.query(`SELECT
      EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='can_bo_huong_dan' AND column_name='la_mac_dinh') AS has_default_column,
      to_regclass('public.uq_can_bo_huong_dan_default_company') IS NOT NULL AS has_unique_index,
      EXISTS(SELECT 1 FROM can_bo_huong_dan WHERE la_mac_dinh=true GROUP BY doanh_nghiep_id HAVING COUNT(*)>1) AS duplicate_defaults`);
    if(!verified.rows[0].has_default_column||!verified.rows[0].has_unique_index||verified.rows[0].duplicate_defaults)throw new Error('Migration verification failed.');
    console.log(JSON.stringify({migration:'024_default_company_mentor',database:identity.name,verified:verified.rows[0]}));
  }catch(error){
    console.error('DEFAULT_COMPANY_MENTOR_MIGRATION_FAILED:',error.message==='Unexpected database identity or encoding.'||error.message==='Migration verification failed.'?error.message:error.code||'MIGRATION_ERROR');
    process.exitCode=1;
  }finally{await pool.end();}
}
main();
