require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const pool = require('../src/config/database');
const jwtConfig = require('../src/config/jwt');
const xacThuc = require('../src/middleware/xacThuc');

const fail = message => { throw new Error(message); };
const datePassword = date => `${date.slice(8,10)}${date.slice(5,7)}${date.slice(0,4)}`;
const uniquePhone = () => `0${String(Math.floor(Math.random() * 1_000_000_000)).padStart(9, '0')}`;

async function main() {
  const identity = (await pool.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
  const isolatedQaDatabase = process.env.TEST_ACCOUNT_ONBOARDING_DB === '1' && /^htql_qa_\d+$/.test(identity.name);
  if ((identity.name !== 'quan_ly_thuc_tap' && !isolatedQaDatabase) || identity.encoding !== 'UTF8') fail('DB identity/encoding mismatch; integration test stopped.');
  const admin = (await pool.query("SELECT id,email FROM nguoi_dung WHERE vai_tro='ADMIN' AND dang_hoat_dong=true ORDER BY id LIMIT 1")).rows[0];
  const studentRef = (await pool.query(`SELECT n.ten_nganh,l.ma_lop,l.khoa_nhap_hoc,m.prefix_mssv
    FROM nganh_hoc n JOIN lop_hoc l ON l.nganh_id=n.id AND l.dang_hoat_dong
    JOIN ma_mssv_nganh m ON m.nganh_id=n.id AND m.khoa_nhap_hoc=l.khoa_nhap_hoc AND m.xac_minh
    WHERE n.dang_hoat_dong AND m.prefix_mssv ~ '^[0-9]{4}$' ORDER BY n.id,l.khoa_nhap_hoc,l.ma_lop LIMIT 1`)).rows[0];
  const lecturerRef = (await pool.query('SELECT id FROM danh_muc_giang_vien_tvu WHERE dang_hoat_dong ORDER BY id LIMIT 1')).rows[0];
  const company = (await pool.query('SELECT id FROM doanh_nghiep WHERE dang_hoat_dong=true ORDER BY id LIMIT 1')).rows[0];
  if (!admin || !studentRef || !lecturerRef || !company) fail('Required Admin or verified reference rows are missing.');

  const suffix = `${Date.now()}${Math.floor(Math.random()*1000)}`;
  const cohort = String(studentRef.khoa_nhap_hoc);
  let studentCode;
  for (let serial=990; serial<=999; serial++) {
    const candidate = `${studentRef.prefix_mssv}${cohort.slice(-2)}${String(serial).padStart(3,'0')}`;
    const taken = (await pool.query(`SELECT 1 FROM sinh_vien WHERE ma_sinh_vien=$1 UNION ALL SELECT 1 FROM nguoi_dung WHERE lower(email)=lower($2) LIMIT 1`, [candidate, `${candidate}@st.tvu.edu.vn`])).rowCount;
    if (!taken) { studentCode = candidate; break; }
  }
  if (!studentCode) fail('Could not allocate a free MSSV for the temporary integration account.');
  const studentEmail = `${studentCode}@st.tvu.edu.vn`;
  const lecturerEmail = `onboard.test.${suffix}@tvu.edu.vn`;
  const mentorEmail = `onboard.test.${suffix}@example.test`;
  const lecturerCode = `ONB-${suffix}`;
  const studentDob='2002-03-04',lecturerDob='1980-05-06';
  const changedPassword='Changed-onboarding-123';
  const tokenSecret=jwtConfig().secret;
  const adminToken=jwt.sign({id:admin.id,email:admin.email,vaiTro:'ADMIN'},tokenSecret,{algorithm:'HS256',expiresIn:'5m'});
  const temporary={studentEmail,lecturerEmail,mentorEmail,lecturerCode,studentCode,supervisorId:null};
  let server;
  const outcomes=[];
  try {
    const app=express();app.use(express.json());app.use('/api/admin',require('../src/routes/adminRoutes'));app.use('/api/auth',require('../src/routes/authRoutes'));app.get('/api/onboarding-probe',xacThuc,(_req,res)=>res.json({success:true}));
    server=app.listen(0,'127.0.0.1');await new Promise(resolve=>server.once('listening',resolve));
    const origin=`http://127.0.0.1:${server.address().port}`;
    async function call(method,path,data,token) {
      const response=await fetch(origin+path,{method,headers:{'content-type':'application/json',...(token?{authorization:`Bearer ${token}`}:{})},...(data?{body:JSON.stringify(data)}:{})});
      const body=await response.json();return {status:response.status,body};
    }
    const studentBirthPassword=datePassword(studentDob);
    const studentCreate=await call('POST','/api/admin/students',{maSinhVien:studentCode,hoTen:'Nguyen Thi Kiem Thu',email:studentEmail,ngaySinh:studentDob,gioiTinh:'NU',soDienThoai:uniquePhone(),lop:studentRef.ma_lop,nganh:studentRef.ten_nganh,khoaHoc:cohort,dangHoatDong:true},adminToken);
    if(studentCreate.status!==201)fail(`Student create failed: HTTP ${studentCreate.status}.`);outcomes.push('student:create');
    const lecturerCreate=await call('POST','/api/admin/lecturers',{maGiangVien:lecturerCode,email:lecturerEmail,soDienThoai:uniquePhone(),ngaySinh:lecturerDob,gioiTinh:'NAM',referenceLecturerId:String(lecturerRef.id),dangHoatDong:true},adminToken);
    if(lecturerCreate.status!==201)fail(`Lecturer create failed: HTTP ${lecturerCreate.status}.`);outcomes.push('lecturer:create');
    const mentorCreate=await call('POST',`/api/admin/companies/${company.id}/supervisors`,{hoTen:'Can Bo Kiem Thu',chucVu:'Cán bộ hướng dẫn kiểm thử',email:mentorEmail,soDienThoai:uniquePhone(),createAccount:true,dangHoatDong:true},adminToken);
    if(mentorCreate.status!==201)fail(`Mentor create failed: HTTP ${mentorCreate.status}.`);
    temporary.supervisorId=mentorCreate.body.data?.id;outcomes.push('mentor:create');

    for (const [role,email,password] of [['SINH_VIEN',studentEmail,studentBirthPassword],['GIANG_VIEN',lecturerEmail,datePassword(lecturerDob)],['MENTOR',mentorEmail,'12345678']]) {
      const login=await call('POST','/api/auth/login',{email,password});
      if(login.status!==200||login.body.user?.vaiTro!==role||login.body.user?.mustChangePassword===true)fail(`${role} login failed or remained blocked for a password change: HTTP ${login.status}.`);
      const immediatelyUsable=await call('GET','/api/onboarding-probe',null,login.body.token);
      if(immediatelyUsable.status!==200)fail(`${role} was blocked from using the application after login.`);
      const change=await call('PUT','/api/auth/change-password',{currentPassword:password,newPassword:changedPassword,confirmPassword:changedPassword},login.body.token);
      if(change.status!==200)fail(`${role} password change failed: HTTP ${change.status}.`);
      const unlocked=await call('GET','/api/onboarding-probe',null,login.body.token);
      if(unlocked.status!==200)fail(`${role} session stayed locked after password change.`);
      const oldLogin=await call('POST','/api/auth/login',{email,password});
      const newLogin=await call('POST','/api/auth/login',{email,password:changedPassword});
      if(oldLogin.status!==401||newLogin.status!==200||newLogin.body.user?.mustChangePassword===true)fail(`${role} voluntary password replacement verification failed.`);
      const stored=(await pool.query('SELECT mat_khau_hash,must_change_password FROM nguoi_dung WHERE lower(email)=lower($1)',[email])).rows[0];
      if(!stored||await bcrypt.compare(changedPassword,stored.mat_khau_hash)!==true||stored.must_change_password!==false)fail(`${role} bcrypt persistence verification failed.`);
      outcomes.push(`${role.toLowerCase()}:login-without-gate-voluntary-password-change`);
    }
    const adminEmail = isolatedQaDatabase ? admin.email : process.env.ADMIN_EMAIL;
    const adminPassword = isolatedQaDatabase ? process.env.TEST_ADMIN_PASSWORD : process.env.ADMIN_PASSWORD;
    if (adminEmail && adminPassword) {
      const adminLogin = await call('POST','/api/auth/admin/login',{email:adminEmail,password:adminPassword});
      if (adminLogin.status !== 200 || adminLogin.body.user?.vaiTro !== 'ADMIN') fail(`Admin login failed: HTTP ${adminLogin.status}.`);
      const adminProbe = await call('GET','/api/onboarding-probe',null,adminLogin.body.token);
      if (adminProbe.status !== 200) fail('Admin was blocked from application routes after login.');
      outcomes.push('admin:separate-login-without-gate');
    }
    console.log(JSON.stringify({database:identity.name,outcomes,temporaryAccountsRemoved:true,passwordsOrTokensLogged:false}));
  } finally {
    if(server)await new Promise(resolve=>server.close(resolve));
    if(temporary.mentorEmail)await pool.query(`DELETE FROM can_bo_huong_dan WHERE email=$1 AND ho_ten='Can Bo Kiem Thu'
      AND NOT EXISTS(SELECT 1 FROM dang_ky_thuc_tap WHERE can_bo_huong_dan_id=can_bo_huong_dan.id)`,[temporary.mentorEmail]).catch(()=>{});
    if(temporary.studentCode)await pool.query('DELETE FROM sinh_vien WHERE ma_sinh_vien=$1 AND nguoi_dung_id IN (SELECT id FROM nguoi_dung WHERE email=$2)',[temporary.studentCode,temporary.studentEmail]).catch(()=>{});
    if(temporary.lecturerCode)await pool.query('DELETE FROM giang_vien WHERE ma_giang_vien=$1 AND nguoi_dung_id IN (SELECT id FROM nguoi_dung WHERE email=$2)',[temporary.lecturerCode,temporary.lecturerEmail]).catch(()=>{});
    for(const email of [temporary.studentEmail,temporary.lecturerEmail,temporary.mentorEmail]) await pool.query('DELETE FROM nguoi_dung WHERE lower(email)=lower($1)',[email]).catch(()=>{});
    await pool.end();
  }
}

main().catch(error=>{console.error('ACCOUNT_ONBOARDING_DB_TEST_FAILED:',error.message);process.exitCode=1;});
