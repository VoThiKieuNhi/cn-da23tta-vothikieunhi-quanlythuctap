require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const pool = require('../src/config/database');
const { companyDefinitions, lecturerDefinitions, mentorDefinitions, sampleStudentName, sampleStudentPhone } = require('./realistic-sample-profiles');

const fail = message => { throw Object.assign(new Error(message), { safe: true }); };

async function refresh() {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    await client.query("SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh'");
    await client.query('SELECT pg_advisory_xact_lock(74120301)');
    const identity = (await client.query("SELECT current_database() AS name,current_setting('server_encoding') AS encoding")).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' || identity.encoding !== 'UTF8') fail('Database hoặc encoding không khớp; đã hủy cập nhật.');

    const studentNames = Array.from({ length: 100 }, (_, i) => sampleStudentName(i));
    const expectedPhones = Array.from({ length: 100 }, (_, i) => sampleStudentPhone(i));
    const students = (await client.query(`SELECT sv.id,sv.ma_sinh_vien,sv.ho_ten,sv.so_dien_thoai,u.email,u.vai_tro
      FROM sinh_vien sv JOIN nguoi_dung u ON u.id=sv.nguoi_dung_id
      WHERE sv.so_dien_thoai=ANY($1::text[]) OR (sv.so_dien_thoai ~ '^0909[0-9]{6}$' AND sv.ho_ten=ANY($2::text[]))
      ORDER BY sv.ho_ten FOR UPDATE OF sv,u`, [expectedPhones, studentNames])).rows;
    if (students.length !== 100 || students.some(row => !studentNames.includes(row.ho_ten) || row.email !== `${row.ma_sinh_vien}@st.tvu.edu.vn` || row.vai_tro !== 'SINH_VIEN')) fail('Không nhận diện chính xác đủ 100 hồ sơ sinh viên mẫu; đã hủy.');
    const sampleStudentIds = students.map(row => row.id);
    const samplePhones = students.map(row => sampleStudentPhone(studentNames.indexOf(row.ho_ten)));
    if (new Set(samplePhones).size !== 100) fail('Số điện thoại sinh viên mẫu bị trùng; đã hủy.');
    const phoneConflicts = (await client.query(`SELECT so_dien_thoai FROM sinh_vien WHERE so_dien_thoai=ANY($1::text[]) AND id<>ALL($2::bigint[]) LIMIT 1`, [samplePhones, sampleStudentIds])).rows;
    if (phoneConflicts.length) fail('Số điện thoại dự kiến đã thuộc hồ sơ khác; đã hủy.');

    const companies = (await client.query("SELECT id,ten_doanh_nghiep FROM doanh_nghiep WHERE id BETWEEN 13 AND 27 ORDER BY id FOR UPDATE")).rows;
    if (companies.length !== 15 || companies.some((row, i) => ![
      `Công ty mô phỏng Mekong ${String(i + 1).padStart(2, '0')}`, companyDefinitions[i].name,
    ].includes(row.ten_doanh_nghiep))) fail('Các ID 13–27 không còn khớp chính xác bộ doanh nghiệp mẫu; đã hủy để tránh sửa nhầm.');
    const conflicts = (await client.query(`SELECT id,ten_doanh_nghiep FROM doanh_nghiep WHERE lower(ten_doanh_nghiep)=ANY($1::text[]) AND id NOT BETWEEN 13 AND 27`, [companyDefinitions.map(c => c.name.toLowerCase())])).rows;
    if (conflicts.length) fail(`Có doanh nghiệp cùng tên ngoài các ID đích (${conflicts.map(x => x.id).join(', ')}); đã hủy để không tạo trùng.`);

    const lecturers = (await client.query(`SELECT g.id AS profile_id,g.nguoi_dung_id,g.ma_giang_vien,u.email,u.vai_tro
      FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id
      WHERE u.email ~* '^seed[.]lecturer[.][0-9]+@tvu[.]edu[.]vn$' OR lower(u.email)=ANY($1::text[])
      ORDER BY g.id FOR UPDATE OF g,u`, [lecturerDefinitions.map(item => item.email.toLowerCase())])).rows;
    if (lecturers.length !== 15 || lecturers.some((row, i) => {
      if (row.vai_tro !== 'GIANG_VIEN') return true;
      const oldSeedNumber = row.email.match(/^seed[.]lecturer[.](\d+)@tvu[.]edu[.]vn$/i)?.[1];
      return oldSeedNumber ? Number(oldSeedNumber) !== i + 5 : row.email.toLowerCase() !== lecturerDefinitions[i].email.toLowerCase();
    })) fail('Không nhận diện chính xác đủ 15 tài khoản giảng viên mới; đã hủy.');
    const emailConflicts = (await client.query(`SELECT email FROM nguoi_dung WHERE lower(email)=ANY($1::text[]) AND id<>ALL($2::bigint[])`, [lecturerDefinitions.map(x => x.email.toLowerCase()), lecturers.map(x => x.nguoi_dung_id)])).rows;
    if (emailConflicts.length) fail(`Một email giảng viên mẫu đã được dùng (${emailConflicts[0].email}); đã hủy.`);
    const codeConflicts = (await client.query(`SELECT ma_giang_vien FROM giang_vien WHERE ma_giang_vien=ANY($1::text[]) AND id<>ALL($2::bigint[])`, [lecturerDefinitions.map(x => x.code), lecturers.map(x => x.profile_id)])).rows;
    if (codeConflicts.length) fail(`Một mã giảng viên mẫu đã được dùng (${codeConflicts[0].ma_giang_vien}); đã hủy.`);

    const mentorEmails = mentorDefinitions.flatMap(item => [item.sourceEmail.toLowerCase(), item.email.toLowerCase()]);
    const mentorRows = (await client.query(`SELECT c.id AS profile_id,c.nguoi_dung_id,c.email AS profile_email,u.email,u.vai_tro,c.doanh_nghiep_id
      FROM can_bo_huong_dan c JOIN nguoi_dung u ON u.id=c.nguoi_dung_id
      WHERE lower(u.email)=ANY($1::text[]) OR lower(c.email)=ANY($1::text[])
      ORDER BY c.id FOR UPDATE OF c,u`, [mentorEmails])).rows;
    const mentorBySource = new Map(mentorRows.map(row => [row.email.toLowerCase(), row]));
    if (mentorRows.length !== 20 || mentorDefinitions.some(item => {
      const row = mentorBySource.get(item.sourceEmail.toLowerCase()) || mentorBySource.get(item.email.toLowerCase());
      return !row || row.vai_tro !== 'MENTOR' || row.profile_email.toLowerCase() !== row.email.toLowerCase();
    })) fail('Không nhận diện chính xác đủ 20 tài khoản Mentor mẫu; đã hủy.');
    const mentorAccountIds = mentorRows.map(row => row.nguoi_dung_id);
    const mentorEmailConflicts = (await client.query(`SELECT email FROM nguoi_dung WHERE lower(email)=ANY($1::text[]) AND id<>ALL($2::bigint[]) LIMIT 1`, [mentorDefinitions.map(item => item.email.toLowerCase()), mentorAccountIds])).rows;
    if (mentorEmailConflicts.length) fail('Email cán bộ hướng dẫn mẫu đã được tài khoản khác sử dụng; đã hủy.');

    if (process.argv.includes('--dry-run')) {
      await client.query('ROLLBACK');
      console.log(JSON.stringify({ mode: 'dry-run', database: identity.name, encoding: identity.encoding, targetCompanyIds: companies.map(x => x.id), targetStudentProfiles: students.length, targetLecturerProfileIds: lecturers.map(x => x.profile_id), companyNameConflicts: conflicts.length, lecturerEmailConflicts: emailConflicts.length, lecturerCodeConflicts: codeConflicts.length, mentorAccountsToRefresh: mentorDefinitions.length, noChangesWritten: true }, null, 2));
      return;
    }

    for (let i = 0; i < companyDefinitions.length; i++) {
      const company = companyDefinitions[i];
      await client.query(`UPDATE doanh_nghiep SET ten_doanh_nghiep=$1,dia_chi=$2,so_dien_thoai=$3,email=$4,
        linh_vuc_hoat_dong=$5,nguoi_dai_dien=$6,website=$7,ngay_cap_nhat=NOW() WHERE id=$8`,
      [company.name, company.address, company.phone, company.email, company.field, company.representative, company.website, companies[i].id]);
    }

    for (let i = 0; i < lecturerDefinitions.length; i++) {
      const profile = lecturerDefinitions[i];
      const account = lecturers[i];
      await client.query('UPDATE nguoi_dung SET email=$1 WHERE id=$2', [profile.email, account.nguoi_dung_id]);
      await client.query(`UPDATE giang_vien SET ma_giang_vien=$1,ho_ten=$2,so_dien_thoai=$3,bo_mon=$4,hoc_vi=$5,
        danh_muc_giang_vien_id=NULL,chuc_vu=$6,linh_vuc=$7 WHERE id=$8`,
      [profile.code, profile.name, profile.phone, profile.department, profile.degree, profile.title, profile.field, account.profile_id]);
    }

    for (let i = 0; i < mentorDefinitions.length; i++) {
      const mentor = mentorDefinitions[i];
      const account = mentorBySource.get(mentor.sourceEmail.toLowerCase()) || mentorBySource.get(mentor.email.toLowerCase());
      const profile = await client.query(`UPDATE can_bo_huong_dan SET ho_ten=$1,so_dien_thoai=$2,chuc_vu=$3,email=$4
        WHERE id=$5 AND nguoi_dung_id=$6 AND lower(email)=lower($7)`, [mentor.name, mentor.phone, mentor.position, mentor.email, account.profile_id, account.nguoi_dung_id, account.email]);
      const user = await client.query(`UPDATE nguoi_dung SET email=$1 WHERE id=$2 AND vai_tro='MENTOR' AND lower(email)=lower($3)`, [mentor.email, account.nguoi_dung_id, account.email]);
      if (profile.rowCount !== 1 || user.rowCount !== 1) fail(`Không cập nhật được đúng một hồ sơ Mentor mẫu ${i + 1}; đã hủy.`);
    }

    for (const student of students) {
      const index = studentNames.indexOf(student.ho_ten);
      await client.query('UPDATE sinh_vien SET so_dien_thoai=$1 WHERE id=$2', [sampleStudentPhone(index), student.id]);
    }

    const simulated = await client.query(`UPDATE dang_ky_thuc_tap SET vi_tri_thuc_tap=regexp_replace(vi_tri_thuc_tap,'^Dữ liệu kiểm thử - ','')
      WHERE doanh_nghiep_id BETWEEN 13 AND 27 AND vi_tri_thuc_tap LIKE 'Dữ liệu kiểm thử - %'`);
    const reports = await client.query(`UPDATE bao_cao_thuc_tap b SET ten_bao_cao='Báo cáo thực tập - ' || sv.ho_ten,
      ten_file='Bao_cao_thuc_tap_' || sv.ma_sinh_vien || '.pdf'
      FROM dang_ky_thuc_tap dk JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id
      WHERE b.dang_ky_thuc_tap_id=dk.id AND sv.id=ANY($1::bigint[])
        AND b.ten_bao_cao LIKE 'Báo cáo thực tập mô phỏng %'`, [sampleStudentIds]);
    await client.query(`UPDATE thong_bao_nguoi_dung SET
      tieu_de=CASE WHEN tieu_de='Đã bổ sung bộ dữ liệu mô phỏng' THEN 'Đã cập nhật dữ liệu thực tập' ELSE tieu_de END,
      noi_dung=CASE
        WHEN khoa_su_kien='dataset-v1-dataset-summary' THEN 'Danh sách hồ sơ, báo cáo và đánh giá đã được cập nhật.'
        ELSE replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(noi_dung,'Tài khoản mô phỏng đã sẵn sàng.','Tài khoản đã sẵn sàng.'),'Kết quả mô phỏng đã được công bố','Kết quả đã được công bố'),'đánh giá mô phỏng.','đánh giá.'),'Hồ sơ báo cáo mô phỏng','Báo cáo'), 'Đợt mô phỏng','đợt thực tập'), 'CHO_DUYET','chờ duyệt'), 'DA_DUYET','đã duyệt'), 'DANG_THUC_TAP','đang thực tập'), 'HOAN_THANH','hoàn thành'), 'TU_CHOI','từ chối')
      END
      WHERE khoa_su_kien LIKE 'dataset-v1-%'`);
    await client.query('COMMIT');
    console.log(JSON.stringify({ database: identity.name, encoding: identity.encoding, updated: { companies: companies.length, students: students.length, lecturers: lecturers.length, mentors: mentorDefinitions.length, internshipPositionsCleaned: simulated.rowCount, reportTitles: reports.rowCount }, idsPreserved: true, accountHashesChanged: false, businessLinksChanged: false }, null, 2));
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally { client.release(); }
}

if (require.main === module) refresh().catch(error => { console.error(error.safe ? error.message : `Cập nhật dữ liệu dừng an toàn (${error.code || 'ERROR'}); transaction đã rollback.`); process.exitCode = 1; }).finally(() => pool.end());
module.exports = refresh;
