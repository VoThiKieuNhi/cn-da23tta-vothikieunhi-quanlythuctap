require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const bcrypt = require('bcryptjs');
const pool = require('../src/config/database');
const reference = require('../src/services/referenceService');
const reportFiles = require('../src/services/reportFiles');
const { tinhTrangThaiDotThucTap } = require('../src/utils/periodStatus');
const { companyDefinitions, lecturerDefinitions, mentorDefinitions, sampleStudentName, sampleStudentPhone, sampleStudentBirthDate } = require('./realistic-sample-profiles');

const fail = message => Object.assign(new Error(message), { seedSafe: true });
function isExplicitHostedDemoTarget(identity) {
  if (process.env.HOSTED_DEMO_SEED !== 'true' || !process.env.DATABASE_URL) return false;
  try {
    const host = new URL(process.env.DATABASE_URL).hostname.toLowerCase();
    return Boolean(host) && !['localhost', '127.0.0.1', '::1'].includes(host) && identity.name !== 'quan_ly_thuc_tap';
  } catch { return false; }
}
const plusDays = (date, days) => {
  const [year, month, day] = String(date).slice(0, 10).split('-').map(Number);
  const d = new Date(Date.UTC(year, month - 1, day + days));
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}-${String(d.getUTCDate()).padStart(2, '0')}`;
};
const stamp = (date, hour = 9) => `${date}T${String(hour).padStart(2, '0')}:00:00+07:00`;
const schoolYear = date => {
  const [year, month] = String(date).slice(0, 10).split('-').map(Number);
  const start = month >= 8 ? year : year - 1;
  return `${start}-${start + 1}`;
};
function makePdf(index) {
  const stream = `BT /F1 18 Tf 48 780 Td (INTERNSHIP REPORT - SIMULATED DATA ${String(index).padStart(2, '0')}) Tj 0 -32 Td /F1 11 Tf (Generated for system demonstration. No real student records.) Tj ET`;
  const objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
    `<< /Length ${Buffer.byteLength(stream)} >>\nstream\n${stream}\nendstream`,
    '<< /Title (Simulated internship report) >>',
  ];
  let body = '%PDF-1.4\n';
  const offsets = [0];
  objects.forEach((object, i) => { offsets.push(Buffer.byteLength(body)); body += `${i + 1} 0 obj\n${object}\nendobj\n`; });
  const xref = Buffer.byteLength(body);
  body += `xref\n0 ${objects.length + 1}\n0000000000 65535 f \n${offsets.slice(1).map(x => `${String(x).padStart(10, '0')} 00000 n \n`).join('')}trailer\n<< /Size ${objects.length + 1} /Root 1 0 R /Info 6 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
  return Buffer.from(body, 'ascii');
}

async function seedRealisticDataset({ dryRun = process.argv.includes('--dry-run') } = {}) {
  const client = await pool.connect();
  const createdFiles = [];
  let committed = false;
  const stats = { sinhVien: 0, giangVien: 0, doanhNghiep: 0, mentor: 0, dotThucTap: 0, dangKy: 0, phanCong: 0, tienDo: 0, baoCao: 0, danhGiaGiangVien: 0, danhGiaMentor: 0, thongBao: 0 };
  try {
    await client.query('BEGIN');
    await client.query("SET LOCAL TIME ZONE 'Asia/Ho_Chi_Minh'");
    await client.query('SELECT pg_advisory_xact_lock(74120301)');
    const identity = (await client.query("SELECT current_database() AS name, current_setting('server_encoding') AS encoding, CURRENT_DATE::text AS today, NOW() AS now FROM pg_database WHERE datname=current_database()")).rows[0];
    if (identity.name !== 'quan_ly_thuc_tap' && !isExplicitHostedDemoTarget(identity)) throw fail('Seed chỉ chạy trên database quan_ly_thuc_tap. Với cloud, cần URL remote và HOSTED_DEMO_SEED=true.');
    if (identity.encoding !== 'UTF8') throw fail('Database không dùng UTF8; dừng seed để tránh lỗi tiếng Việt.');
    const existingCounts = {};
    for (const [key, table] of Object.entries({ sinhVien: 'sinh_vien', giangVien: 'giang_vien', doanhNghiep: 'doanh_nghiep', mentor: 'can_bo_huong_dan', dotThucTap: 'dot_thuc_tap', dangKy: 'dang_ky_thuc_tap', phanCong: 'phan_cong_giang_vien', tienDo: 'tien_do_thuc_tap', baoCao: 'bao_cao_thuc_tap', danhGiaGiangVien: 'danh_gia_thuc_tap', danhGiaMentor: 'danh_gia_mentor' })) {
      existingCounts[key] = (await client.query(`SELECT COUNT(*)::int AS n FROM ${table}`)).rows[0].n;
    }

    const references = (await client.query(`SELECT n.id AS major_id,n.ten_nganh,l.ma_lop,l.khoa_nhap_hoc,m.prefix_mssv,
      row_number() OVER(PARTITION BY n.id ORDER BY l.khoa_nhap_hoc,l.ma_lop) AS major_choice
      FROM nganh_hoc n JOIN lop_hoc l ON l.nganh_id=n.id AND l.dang_hoat_dong
      JOIN ma_mssv_nganh m ON m.nganh_id=n.id AND m.khoa_nhap_hoc=l.khoa_nhap_hoc AND m.xac_minh=true
      WHERE n.dang_hoat_dong AND m.prefix_mssv ~ '^[0-9]{4}$'
      ORDER BY major_choice,n.id,l.khoa_nhap_hoc,l.ma_lop`)).rows;
    if (references.length < 100) throw fail(`Chỉ có ${references.length} tổ hợp ngành/lớp/prefix đã xác minh; cần ít nhất 100 tổ hợp tham chiếu để phân bố hồ sơ an toàn.`);

    const occupiedRows = (await client.query(`SELECT sv.id,sv.nguoi_dung_id,sv.ma_sinh_vien,sv.ho_ten,sv.so_dien_thoai,sv.lop,sv.nganh,sv.khoa_hoc,to_char(sv.ngay_sinh,'YYYY-MM-DD') AS ngay_sinh,sv.gioi_tinh,nd.email,nd.vai_tro,nd.mat_khau_hash,nd.must_change_password
      FROM sinh_vien sv JOIN nguoi_dung nd ON nd.id=sv.nguoi_dung_id`)).rows;
    const occupiedByCode = new Map(occupiedRows.map(row => [row.ma_sinh_vien, row]));
    const allocated = new Set();
    const serials = new Map();
    const students = [];
    for (let i = 0; i < 100; i++) {
      const ref = references[i % references.length];
      const cohort = String(ref.khoa_nhap_hoc);
      const prefix = `${ref.prefix_mssv}${cohort.slice(-2)}`;
      const group = `${prefix}:${cohort}`;
      let serial = serials.get(group) || 1;
      let selected;
      while (serial <= 999) {
        const code = `${prefix}${String(serial).padStart(3, '0')}`;
        const expected = { code, email: `${code}@st.tvu.edu.vn`, name: sampleStudentName(i), phone: sampleStudentPhone(i), className: ref.ma_lop, major: ref.ten_nganh, cohort, ngaySinh: sampleStudentBirthDate(i, cohort), gioiTinh: i % 3 === 1 ? 'NU' : 'NAM' };
        const present = occupiedByCode.get(code);
        if (!allocated.has(code) && !present) { selected = expected; break; }
        if (!allocated.has(code) && present && present.email.toLowerCase() === expected.email && present.vai_tro === 'SINH_VIEN' && present.ho_ten === expected.name && present.lop === expected.className && present.nganh === expected.major && String(present.khoa_hoc) === cohort) { selected = { ...expected, id: String(present.id), userId: String(present.nguoi_dung_id), existing: true }; break; }
        serial++;
      }
      if (!selected) throw fail(`Không tìm được MSSV còn trống cho lớp tham chiếu ${ref.ma_lop}.`);
      allocated.add(selected.code);
      serials.set(group, serial + 1);
      await reference.validateStudent(client, { maSinhVien: selected.code, email: selected.email, nganh: selected.major, lop: selected.className, khoaHoc: selected.cohort });
      if (selected.existing) {
        const current = occupiedByCode.get(selected.code);
        if (!current.ngay_sinh && !current.gioi_tinh) {
          await client.query('UPDATE sinh_vien SET ngay_sinh=COALESCE(ngay_sinh,$1),gioi_tinh=COALESCE(gioi_tinh,$2) WHERE id=$3', [selected.ngaySinh, selected.gioiTinh, selected.id]);
        } else if (!current.ngay_sinh) await client.query('UPDATE sinh_vien SET ngay_sinh=$1 WHERE id=$2 AND ngay_sinh IS NULL', [selected.ngaySinh, selected.id]);
        else if (!current.gioi_tinh) await client.query('UPDATE sinh_vien SET gioi_tinh=$1 WHERE id=$2 AND gioi_tinh IS NULL', [selected.gioiTinh, selected.id]);
        if (current.so_dien_thoai !== selected.phone) {
          const collision = (await client.query('SELECT 1 FROM sinh_vien WHERE so_dien_thoai=$1 AND id<>$2 LIMIT 1', [selected.phone, selected.id])).rowCount;
          if (collision) throw fail(`Số điện thoại mẫu bị trùng với hồ sơ khác; đã dừng an toàn.`);
          await client.query('UPDATE sinh_vien SET so_dien_thoai=$1 WHERE id=$2', [selected.phone, selected.id]);
        }
        if (current.mat_khau_hash && await bcrypt.compare(selected.code, current.mat_khau_hash)) {
          const birthDate = current.ngay_sinh || selected.ngaySinh;
          const initialPassword = `${birthDate.slice(8,10)}${birthDate.slice(5,7)}${birthDate.slice(0,4)}`;
          await client.query('UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,ngay_cap_nhat=NOW() WHERE id=$2', [await bcrypt.hash(initialPassword,12), current.nguoi_dung_id]);
        }
      }
      students.push({ ...selected, ref });
    }

    if (companyDefinitions.length !== 15 || lecturerDefinitions.length !== 15 || mentorDefinitions.length !== 20) throw fail('Danh sách hồ sơ mẫu không đúng số lượng đã xác định.');
    const today = identity.today;
    const phases = [
      { start: plusDays(today, -180), end: plusDays(today, -100), regStart: plusDays(today, -220), regEnd: plusDays(today, -190), status: 'DA_KET_THUC' },
      { start: plusDays(today, -25), end: plusDays(today, 65), regStart: plusDays(today, -70), regEnd: plusDays(today, -35), status: 'DANG_THUC_TAP' },
      { start: plusDays(today, 80), end: plusDays(today, 160), regStart: plusDays(today, -100), regEnd: plusDays(today, -75), status: 'CHO_BAT_DAU' },
      { start: plusDays(today, 180), end: plusDays(today, 260), regStart: plusDays(today, -5), regEnd: plusDays(today, 12), status: 'DANG_MO_DANG_KY' },
      { start: plusDays(today, 350), end: plusDays(today, 430), regStart: plusDays(today, 270), regEnd: plusDays(today, 295), status: 'SAP_MO' },
    ].map(phase => {
      const dateValues = { ngayBatDauDangKy: stamp(phase.regStart, 8), ngayKetThucDangKy: stamp(phase.regEnd, 17), ngayBatDauThucTap: phase.start, ngayKetThucThucTap: phase.end };
      const computedStatus = tinhTrangThaiDotThucTap(dateValues, new Date(identity.now));
      if (computedStatus !== phase.status) throw fail(`Lịch đợt thực tập ${phase.start} không tạo đúng trạng thái ${phase.status}.`);
      const month = Number(phase.start.slice(5, 7));
      const hocKy = month >= 2 && month <= 7 ? 'Học kỳ 2' : 'Học kỳ 1';
      return { ...phase, hocKy, year: schoolYear(phase.start), ...dateValues, computedStatus };
    });

    if (dryRun) {
      await client.query('ROLLBACK');
      const requestedAdditions = { sinhVien: 100, giangVien: 15, doanhNghiep: 15, mentor: 20, dotThucTap: 5, dangKy: 80, phanCong: 60, tienDo: 180, baoCao: 40, danhGiaGiangVien: 30, danhGiaMentor: 30 };
      const projectedTotals = Object.fromEntries(Object.entries(requestedAdditions).map(([key, value]) => [key, (existingCounts[key] || 0) + value]));
      console.log(JSON.stringify({ mode: 'dry-run', database: identity.name, encoding: identity.encoding, current: existingCounts, requestedAdditions, projectedTotals, majorsRepresented: new Set(students.map(s => s.major)).size, classesRepresented: new Set(students.map(s => s.className)).size, periods: phases.map(p => ({ semester: p.hocKy, status: p.computedStatus, academicYear: p.year })), passwordsWillBeHashed: true, filesWillBeCreated: true }, null, 2));
      return { dryRun: true };
    }

    const account = async (email, role, password, previousPasswords = []) => {
      const existing = (await client.query('SELECT id,vai_tro,dang_hoat_dong,mat_khau_hash FROM nguoi_dung WHERE lower(email)=lower($1) FOR UPDATE', [email])).rows[0];
      if (existing) {
        if (existing.vai_tro !== role || !existing.dang_hoat_dong) throw fail(`Email tài khoản mô phỏng bị trùng hoặc vô hiệu hóa (${role}); không thay đổi tài khoản đó.`);
        let isKnownInitial = false;
        for (const initial of previousPasswords) if (await bcrypt.compare(initial, existing.mat_khau_hash)) { isKnownInitial = true; break; }
        if (isKnownInitial) await client.query('UPDATE nguoi_dung SET mat_khau_hash=$1,must_change_password=false,ngay_cap_nhat=NOW() WHERE id=$2', [await bcrypt.hash(password,12), existing.id]);
        return { id: String(existing.id), created: false };
      }
      const hash = await bcrypt.hash(password, 12);
      const row = (await client.query('INSERT INTO nguoi_dung(email,mat_khau_hash,vai_tro,dang_hoat_dong,must_change_password) VALUES($1,$2,$3,true,false) RETURNING id', [email, hash, role])).rows[0];
      return { id: String(row.id), created: true };
    };
    const studentIds = [];
    for (const student of students) {
      if (student.existing) { studentIds.push(student.id); continue; }
      const studentPassword = `${student.ngaySinh.slice(8,10)}${student.ngaySinh.slice(5,7)}${student.ngaySinh.slice(0,4)}`;
      const user = await account(student.email, 'SINH_VIEN', studentPassword);
      const found = (await client.query('SELECT id FROM sinh_vien WHERE ma_sinh_vien=$1 OR nguoi_dung_id=$2', [student.code, user.id])).rows[0];
      if (found) throw fail('MSSV đã thuộc hồ sơ khác; dừng để bảo vệ dữ liệu.');
      if (!user.created) throw fail('Email MSSV đã có tài khoản nhưng chưa khớp hồ sơ sinh viên mô phỏng; không gắn tài khoản hiện hữu vào dữ liệu mới.');
      const row = await client.query(`INSERT INTO sinh_vien(nguoi_dung_id,ma_sinh_vien,ho_ten,ngay_sinh,gioi_tinh,so_dien_thoai,lop,nganh,khoa_hoc)
        VALUES($1,$2,$3,$4,$5,$6,$7,$8,$9) RETURNING id`, [user.id, student.code, student.name, student.ngaySinh, student.gioiTinh, student.phone, student.className, student.major, student.cohort]);
      student.id = String(row.rows[0].id); student.userId = user.id; stats.sinhVien++;
    }

    const lecturerIds = [];
    for (const lecturer of lecturerDefinitions) {
      const existingProfile = (await client.query(`SELECT to_char(g.ngay_sinh,'YYYY-MM-DD') AS "ngaySinh" FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id WHERE lower(u.email)=lower($1) OR g.ma_giang_vien=$2 ORDER BY g.id LIMIT 1`, [lecturer.email, lecturer.code])).rows[0];
      const lecturerBirthDate = existingProfile?.ngaySinh || lecturer.ngaySinh;
      const lecturerPassword = `${lecturerBirthDate.slice(8,10)}${lecturerBirthDate.slice(5,7)}${lecturerBirthDate.slice(0,4)}`;
      const user = await account(lecturer.email, 'GIANG_VIEN', lecturerPassword, ['12345678']);
      const existing = (await client.query('SELECT id,nguoi_dung_id FROM giang_vien WHERE nguoi_dung_id=$1 OR ma_giang_vien=$2', [user.id, lecturer.code])).rows[0];
      if (existing) {
        if (String(existing.nguoi_dung_id) !== user.id) throw fail('Mã giảng viên mẫu đã thuộc tài khoản khác.');
        await client.query(`UPDATE giang_vien SET ma_giang_vien=$1,ho_ten=$2,so_dien_thoai=$3,bo_mon=$4,hoc_vi=$5,
          danh_muc_giang_vien_id=NULL,chuc_vu=$6,linh_vuc=$7,ngay_sinh=COALESCE(ngay_sinh,$8),gioi_tinh=COALESCE(gioi_tinh,$9) WHERE id=$10`, [lecturer.code, lecturer.name, lecturer.phone, lecturer.department, lecturer.degree, lecturer.title, lecturer.field, lecturer.ngaySinh, lecturer.gioiTinh, existing.id]);
        lecturerIds.push(String(existing.id)); continue;
      }
      if (!user.created) throw fail('Email giảng viên mô phỏng đã có tài khoản nhưng chưa khớp hồ sơ tham chiếu; không liên kết tài khoản hiện hữu.');
      const row = (await client.query(`INSERT INTO giang_vien(nguoi_dung_id,ma_giang_vien,ho_ten,so_dien_thoai,bo_mon,hoc_vi,danh_muc_giang_vien_id,chuc_vu,linh_vuc,ngay_sinh,gioi_tinh)
        VALUES($1,$2,$3,$4,$5,$6,NULL,$7,$8,$9,$10) RETURNING id`, [user.id, lecturer.code, lecturer.name, lecturer.phone, lecturer.department, lecturer.degree, lecturer.title, lecturer.field, lecturer.ngaySinh, lecturer.gioiTinh])).rows[0];
      lecturerIds.push(String(row.id)); stats.giangVien++;
    }

    const companyIds = [];
    for (const company of companyDefinitions) {
      const existing = (await client.query('SELECT id,ten_doanh_nghiep FROM doanh_nghiep WHERE lower(ten_doanh_nghiep)=lower($1)', [company.name])).rows[0];
      if (existing) {
        if (existing.ten_doanh_nghiep !== company.name) throw fail('Tên doanh nghiệp đã tồn tại khác cách viết; cần kiểm tra thủ công để tránh tạo trùng.');
        companyIds.push(String(existing.id)); continue;
      }
      const row = (await client.query(`INSERT INTO doanh_nghiep(ten_doanh_nghiep,dia_chi,so_dien_thoai,email,linh_vuc_hoat_dong,nguoi_dai_dien,website,dang_hoat_dong)
        VALUES($1,$2,$3,$4,$5,$6,$7,true) RETURNING id`, [company.name, company.address, company.phone, company.email, company.field, company.representative, company.website])).rows[0];
      companyIds.push(String(row.id)); stats.doanhNghiep++;
    }

    const mentors = [];
    for (let i = 0; i < mentorDefinitions.length; i++) {
      const mentor = mentorDefinitions[i];
      const companyId = companyIds[mentor.companyIndex];
      const user = await account(mentor.email, 'MENTOR', '12345678', ['12345678']);
      const existing = (await client.query('SELECT id,doanh_nghiep_id,nguoi_dung_id FROM can_bo_huong_dan WHERE nguoi_dung_id=$1 OR lower(email)=lower($2)', [user.id, mentor.email])).rows[0];
      if (existing) {
        if (String(existing.doanh_nghiep_id) !== companyId || String(existing.nguoi_dung_id) !== user.id) throw fail('Tài khoản Mentor mô phỏng đã liên kết doanh nghiệp khác.');
        await client.query('UPDATE can_bo_huong_dan SET ho_ten=$1,chuc_vu=$2,so_dien_thoai=$3 WHERE id=$4', [mentor.name, mentor.position, mentor.phone, existing.id]);
        mentors.push({ ...mentor, id: String(existing.id), userId: user.id, companyId }); continue;
      }
      if (!user.created) throw fail('Email Mentor mô phỏng đã có tài khoản nhưng chưa có liên kết đúng doanh nghiệp; không gắn tài khoản hiện hữu.');
      const row = (await client.query(`INSERT INTO can_bo_huong_dan(doanh_nghiep_id,ho_ten,chuc_vu,email,so_dien_thoai,nguoi_dung_id,dang_hoat_dong)
        VALUES($1,$2,$3,$4,$5,$6,true) RETURNING id`, [companyId, mentor.name, mentor.position, mentor.email, mentor.phone, user.id])).rows[0];
      mentors.push({ ...mentor, id: String(row.id), userId: user.id, companyId }); stats.mentor++;
    }

    const periods = [];
    for (const phase of phases) {
      const candidates = (await client.query(`SELECT id,to_char(ngay_bat_dau_dang_ky,'YYYY-MM-DD') AS reg_start,to_char(ngay_ket_thuc_dang_ky,'YYYY-MM-DD') AS reg_end,to_char(ngay_bat_dau_thuc_tap,'YYYY-MM-DD') AS internship_start,to_char(ngay_ket_thuc_thuc_tap,'YYYY-MM-DD') AS internship_end,trang_thai_tu_dong AS current_status FROM (SELECT p.*,${require('../src/utils/periodStatus').statusSql('p','now()')} AS trang_thai_tu_dong FROM dot_thuc_tap p) periods WHERE hoc_ky=$1 AND nam_hoc=$2 ORDER BY id`, [phase.hocKy, phase.year])).rows;
      const existing = candidates.find(candidate => candidate.current_status === phase.computedStatus);
      if (existing) { periods.push({ ...phase, id: String(existing.id), regStart: existing.reg_start, regEnd: existing.reg_end, start: existing.internship_start, end: existing.internship_end, ngayBatDauThucTap: existing.internship_start, ngayKetThucThucTap: existing.internship_end }); continue; }
      const row = (await client.query(`INSERT INTO dot_thuc_tap(hoc_ky,nam_hoc,ngay_bat_dau_dang_ky,ngay_ket_thuc_dang_ky,ngay_bat_dau_thuc_tap,ngay_ket_thuc_thuc_tap,trang_thai)
        VALUES($1,$2,$3,$4,$5,$6,$7) RETURNING id`, [phase.hocKy, phase.year, phase.ngayBatDauDangKy, phase.ngayKetThucDangKy, phase.ngayBatDauThucTap, phase.ngayKetThucThucTap, phase.computedStatus])).rows[0];
      periods.push({ ...phase, id: String(row.id) }); stats.dotThucTap++;
    }

    const regSpecs = [];
    for (let i = 0; i < 80; i++) {
      const phaseIndex = i < 20 ? 0 : i < 45 ? 1 : i < 60 ? 2 : 3;
      const status = i < 20 ? 'HOAN_THANH' : i < 45 ? 'DANG_THUC_TAP' : i < 60 ? 'DA_DUYET' : i < 70 ? 'CHO_DUYET' : 'TU_CHOI';
      const student = students[i]; const mentor = mentors[i % mentors.length]; const phase = periods[phaseIndex];
      regSpecs.push({ i, student, mentor, phase, status });
    }
    const registrations = [];
    for (const spec of regSpecs) {
      let row = (await client.query('SELECT id,sinh_vien_id,dot_thuc_tap_id,doanh_nghiep_id,can_bo_huong_dan_id,ngay_bat_dau,ngay_ket_thuc,trang_thai FROM dang_ky_thuc_tap WHERE sinh_vien_id=$1 AND dot_thuc_tap_id=$2', [spec.student.id, spec.phase.id])).rows[0];
      if (!row) {
        const registrationDate = plusDays(spec.phase.regStart, Math.min(2, Math.max(0, Math.floor((spec.i % 20) / 7))));
        row = (await client.query(`INSERT INTO dang_ky_thuc_tap(sinh_vien_id,dot_thuc_tap_id,doanh_nghiep_id,can_bo_huong_dan_id,vi_tri_thuc_tap,ngay_bat_dau,ngay_ket_thuc,trang_thai,hinh_thuc,ngay_tao,ngay_cap_nhat)
          VALUES($1,$2,$3,$4,$5,$6,$7,$8,'DOANH_NGHIEP_LIEN_KET',$9::timestamp,$10::timestamp) RETURNING id,sinh_vien_id,dot_thuc_tap_id,doanh_nghiep_id,can_bo_huong_dan_id,ngay_bat_dau,ngay_ket_thuc,trang_thai`, [spec.student.id, spec.phase.id, spec.mentor.companyId, spec.mentor.id, `Thực tập chuyên ngành ${spec.student.major}`, spec.phase.ngayBatDauThucTap, spec.phase.ngayKetThucThucTap, spec.status, `${registrationDate} 09:00:00`, `${registrationDate} 09:00:00`])).rows[0];
        stats.dangKy++;
      }
      registrations.push({ ...spec, id: String(row.id), studentId: String(row.sinh_vien_id), periodId: String(row.dot_thuc_tap_id), companyId: String(row.doanh_nghiep_id), mentorId: row.can_bo_huong_dan_id == null ? null : String(row.can_bo_huong_dan_id), status: row.trang_thai, start: String(row.ngay_bat_dau).slice(0, 10), end: String(row.ngay_ket_thuc).slice(0, 10) });
    }

    const lecturerLoad = new Map();
    const initialLoads = (await client.query(`SELECT pc.giang_vien_id,dk.dot_thuc_tap_id,COUNT(*)::int AS n FROM phan_cong_giang_vien pc JOIN dang_ky_thuc_tap dk ON dk.id=pc.dang_ky_thuc_tap_id GROUP BY 1,2`)).rows;
    for (const item of initialLoads) lecturerLoad.set(`${item.giang_vien_id}:${item.dot_thuc_tap_id}`, item.n);
    const assigned = [];
    for (let i = 0; i < 60; i++) {
      const reg = registrations[i];
      const existing = (await client.query('SELECT giang_vien_id FROM phan_cong_giang_vien WHERE dang_ky_thuc_tap_id=$1 ORDER BY ngay_phan_cong,id LIMIT 1', [reg.id])).rows[0];
      if (existing) { assigned.push({ ...reg, lecturerId: String(existing.giang_vien_id) }); continue; }
      const candidates = lecturerIds.map((id, index) => ({ id, index, load: lecturerLoad.get(`${id}:${reg.periodId}`) || 0 })).filter(item => item.load < 10).sort((a, b) => a.load - b.load || ((a.index - i + 15) % 15) - ((b.index - i + 15) % 15));
      if (!candidates.length) throw fail(`Không thể phân công đăng ký ${reg.id} mà vẫn giữ giới hạn 10 sinh viên/giảng viên/đợt.`);
      const lecturerId = candidates[0].id;
      await client.query('INSERT INTO phan_cong_giang_vien(dang_ky_thuc_tap_id,giang_vien_id,ngay_phan_cong,ghi_chu) VALUES($1,$2,NOW(),$3)', [reg.id, lecturerId, 'Phân công mô phỏng phục vụ kiểm thử đồ án']);
      lecturerLoad.set(`${lecturerId}:${reg.periodId}`, candidates[0].load + 1); stats.phanCong++;
      assigned.push({ ...reg, lecturerId });
    }

    for (let i = 0; i < 45; i++) {
      const reg = registrations[i];
      for (let week = 1; week <= 4; week++) {
        const title = week === 1 ? 'Làm quen môi trường và quy trình' : week === 2 ? 'Thực hiện nhiệm vụ chuyên môn' : week === 3 ? 'Phối hợp và cập nhật kết quả' : 'Tổng hợp công việc tuần';
        const content = `Nhật ký mô phỏng tuần ${week}: tìm hiểu nội quy, thực hiện công việc được giao, trao đổi với người hướng dẫn và ghi nhận kết quả học tập.`;
        const date = plusDays(reg.start, 7 * (week - 1));
        const existing = (await client.query('SELECT id FROM tien_do_thuc_tap WHERE dang_ky_thuc_tap_id=$1 AND so_tuan=$2', [reg.id, week])).rows[0];
        if (existing) continue;
        await client.query(`INSERT INTO tien_do_thuc_tap(dang_ky_thuc_tap_id,so_tuan,tieu_de,noi_dung,ngay_bao_cao,nhan_xet_giang_vien,nhan_xet_mentor,nguoi_nhan_xet_mentor_id,ngay_nhan_xet_mentor)
          VALUES($1,$2,$3,$4,$5,$6,$7,$8,$9)`, [reg.id, week, title, content, date, i < 20 && week === 4 ? 'Đã hoàn thành nội dung tuần; tiếp tục lưu minh chứng công việc.' : null, week === 4 ? 'Đã trao đổi tiến độ và thống nhất đầu việc tiếp theo.' : null, week === 4 ? reg.mentor?.userId || null : null, week === 4 ? stamp(date, 16) : null]);
        stats.tienDo++;
      }
    }

    for (let i = 0; i < 40; i++) {
      const reg = registrations[i];
      const exists = (await client.query('SELECT duong_dan_file FROM bao_cao_thuc_tap WHERE dang_ky_thuc_tap_id=$1', [reg.id])).rows[0];
      if (exists) { await reportFiles.resolveFile(exists.duong_dan_file); continue; }
      const upload = await reportFiles.save({ originalname: `Bao_cao_thuc_tap_${reg.student.code}.pdf`, mimetype: 'application/pdf', buffer: makePdf(i + 1) }, reg.id);
      createdFiles.push(upload.stored);
      const status = i < 10 || (i >= 20 && i < 30) ? 'DA_DUYET' : i >= 30 ? 'CAN_CHINH_SUA' : 'DA_NOP';
      const submitted = plusDays(reg.start, Math.min(55, Math.max(35, (Number(reg.end.slice(8, 10)) || 1) - 1)));
      await client.query(`INSERT INTO bao_cao_thuc_tap(dang_ky_thuc_tap_id,ten_bao_cao,ten_file,duong_dan_file,ngay_nop,trang_thai,nhan_xet_giang_vien,kich_thuoc_bytes)
        VALUES($1,$2,$3,$4,$5::timestamp,$6,$7,$8)`, [reg.id, `Báo cáo thực tập - ${reg.student.name}`, upload.name, upload.stored, `${submitted} 15:00:00`, status, status === 'CAN_CHINH_SUA' ? 'Vui lòng bổ sung phần kết quả và minh chứng công việc.' : status === 'DA_DUYET' ? 'Báo cáo đã được kiểm tra và đáp ứng yêu cầu.' : null, upload.size]);
      stats.baoCao++;
    }

    const adminId = (await client.query("SELECT id FROM nguoi_dung WHERE vai_tro='ADMIN' AND dang_hoat_dong=true ORDER BY id LIMIT 1")).rows[0]?.id || null;
    let lecturerEvaluations = 0;
    for (const reg of assigned) {
      if (lecturerEvaluations >= 30) break;
      const existing = (await client.query('SELECT id FROM danh_gia_thuc_tap WHERE dang_ky_thuc_tap_id=$1', [reg.id])).rows[0];
      if (existing) { lecturerEvaluations++; continue; }
      if (!['HOAN_THANH', 'DANG_THUC_TAP'].includes(reg.status)) continue;
      const n = lecturerEvaluations;
      const professional = 7 + (n % 4) * 0.5, attitude = 8 + (n % 3) * 0.5, report = 7.5 + (n % 5) * 0.5;
      const total = Math.round(((professional + attitude + report) / 3) * 100) / 100;
      await client.query(`INSERT INTO danh_gia_thuc_tap(dang_ky_thuc_tap_id,giang_vien_id,diem_chuyen_mon,diem_thai_do,diem_bao_cao,diem_tong,nhan_xet,cong_bo,nguoi_cong_bo_id,ngay_cong_bo)
        VALUES($1,$2,$3,$4,$5,$6,$7,true,$8,NOW())`, [reg.id, reg.lecturerId, professional, attitude, report, total, 'Hoàn thành các mục tiêu học tập và yêu cầu thực tập.', adminId]);
      lecturerEvaluations++; stats.danhGiaGiangVien++;
    }
    if (lecturerEvaluations < 30) throw fail(`Chỉ có thể tạo ${lecturerEvaluations}/30 đánh giá giảng viên mà không ghi đè kết quả hiện có.`);

    let mentorEvaluations = 0;
    for (const reg of assigned) {
      if (mentorEvaluations >= 30) break;
      const existing = (await client.query('SELECT id FROM danh_gia_mentor WHERE dang_ky_thuc_tap_id=$1', [reg.id])).rows[0];
      if (existing) { mentorEvaluations++; continue; }
      if (!['HOAN_THANH', 'DANG_THUC_TAP'].includes(reg.status) || !reg.mentorId) continue;
      const criteria = { chuyenCan: 8 + mentorEvaluations % 3, thaiDoLamViec: 8 + mentorEvaluations % 2, tinhThanTrachNhiem: 8, kyNangChuyenMon: 7 + mentorEvaluations % 4, kyNangGiaoTiep: 8, lamViecNhom: 8 + mentorEvaluations % 2, hoanThanhCongViec: 8 };
      await client.query(`INSERT INTO danh_gia_mentor(dang_ky_thuc_tap_id,can_bo_huong_dan_id,du_thao,trang_thai,cong_bo,nhan_xet_chung,nguoi_gui_id,ngay_gui)
        VALUES($1,$2,$3::jsonb,'SUBMITTED',true,$4,$5,NOW())`, [reg.id, reg.mentorId, JSON.stringify(criteria), 'Sinh viên chủ động, hoàn thành nhiệm vụ và phối hợp tốt trong thời gian thực tập.', reg.mentor?.userId || null]);
      mentorEvaluations++; stats.danhGiaMentor++;
    }
    if (mentorEvaluations < 30) throw fail(`Chỉ có thể tạo ${mentorEvaluations}/30 đánh giá doanh nghiệp mà không ghi đè kết quả hiện có.`);

    const notify = async (userId, key, title, body, path = null) => {
      const result = await client.query(`INSERT INTO thong_bao_nguoi_dung(nguoi_dung_id,loai,khoa_su_kien,tieu_de,noi_dung,duong_dan)
        VALUES($1,'SYSTEM',$2,$3,$4,$5) ON CONFLICT(nguoi_dung_id,loai,khoa_su_kien) DO NOTHING RETURNING id`, [userId, `dataset-v1-${key}`, title, body, path]);
      if (result.rowCount) stats.thongBao++;
    };
    for (let i = 0; i < students.length; i++) {
      const s = students[i]; await notify(s.userId, `student-welcome-${s.code}`, 'Chào mừng đến với hệ thống', 'Tài khoản đã sẵn sàng. Bạn có thể cập nhật hồ sơ và theo dõi thông tin thực tập.', '/student/dashboard');
    }
    for (const reg of registrations) {
      const statusText = { CHO_DUYET: 'chờ duyệt', DA_DUYET: 'đã duyệt', DANG_THUC_TAP: 'đang thực tập', HOAN_THANH: 'hoàn thành', TU_CHOI: 'từ chối' }[reg.status] || 'đang được cập nhật';
      await notify(reg.student.userId, `registration-${reg.id}`, 'Cập nhật hồ sơ thực tập', `Hồ sơ đăng ký của bạn hiện ở trạng thái ${statusText}.`, '/student/internship-registration');
    }
    for (const reg of assigned.slice(0, 60)) {
      const user = (await client.query('SELECT nguoi_dung_id FROM giang_vien WHERE id=$1', [reg.lecturerId])).rows[0];
      if (user) await notify(user.nguoi_dung_id, `assignment-${reg.id}`, 'Phân công hướng dẫn sinh viên', `Bạn được phân công hướng dẫn sinh viên ${reg.student.code} trong năm học ${reg.phase.year}.`, '/lecturer/students');
      if (reg.mentorId) await notify(reg.mentor?.userId, `mentor-assignment-${reg.id}`, 'Sinh viên được phân công hướng dẫn', `Bạn được phân công hướng dẫn sinh viên ${reg.student.code} tại doanh nghiệp.`, null);
    }
    for (let i = 0; i < 40; i++) await notify(registrations[i].student.userId, `report-${registrations[i].id}`, 'Báo cáo thực tập đã được ghi nhận', `Báo cáo của bạn đang ở trạng thái ${i < 10 || (i >= 20 && i < 30) ? 'đã duyệt' : i >= 30 ? 'cần chỉnh sửa' : 'đã nộp'}.`, '/student/reports');
    for (const reg of assigned.slice(0, 30)) {
      await notify(reg.student.userId, `lecturer-evaluation-${reg.id}`, 'Kết quả đánh giá thực tập', 'Kết quả đã được công bố trong hồ sơ thực tập.', '/student/evaluation');
      await notify(reg.student.userId, `mentor-evaluation-${reg.id}`, 'Nhận xét từ doanh nghiệp', 'Cán bộ hướng dẫn doanh nghiệp đã gửi kết quả đánh giá.', '/student/evaluation');
    }
    if (adminId) await notify(adminId, 'dataset-summary', 'Đã cập nhật dữ liệu thực tập', 'Danh sách hồ sơ, báo cáo và đánh giá đã được cập nhật.', null);

    for (const file of createdFiles) await reportFiles.resolveFile(file);
    await client.query('COMMIT'); committed = true;
    const after = {};
    for (const [key, table] of Object.entries({ sinhVien: 'sinh_vien', giangVien: 'giang_vien', doanhNghiep: 'doanh_nghiep', mentor: 'can_bo_huong_dan', dotThucTap: 'dot_thuc_tap', dangKy: 'dang_ky_thuc_tap', phanCong: 'phan_cong_giang_vien', tienDo: 'tien_do_thuc_tap', baoCao: 'bao_cao_thuc_tap', danhGiaGiangVien: 'danh_gia_thuc_tap', danhGiaMentor: 'danh_gia_mentor' })) after[key] = (await pool.query(`SELECT COUNT(*)::int AS n FROM ${table}`)).rows[0].n;
    after.thongBao = (await pool.query('SELECT COUNT(*)::int AS n FROM thong_bao_nguoi_dung')).rows[0].n;
    const statusRows = (await pool.query('SELECT trang_thai,COUNT(*)::int AS n FROM dang_ky_thuc_tap GROUP BY trang_thai ORDER BY trang_thai')).rows;
    console.log(JSON.stringify({ database: identity.name, encoding: identity.encoding, added: stats, totals: after, registrationStatuses: statusRows, passwordsHashed: true, reportFilesResolved: createdFiles.length, credentialsNotLogged: true }, null, 2));
    return { stats, after };
  } catch (error) {
    if (!committed) {
      await client.query('ROLLBACK').catch(() => {});
      for (const file of createdFiles) await reportFiles.cleanup(file);
    }
    throw error;
  } finally { client.release(); }
}

if (require.main === module) seedRealisticDataset().catch(error => { console.error(error.seedSafe ? error.message : `Seed dừng an toàn (${error.code || 'ERROR'}). Không ghi mật khẩu hoặc cấu hình nhạy cảm.`); process.exitCode = 1; }).finally(() => pool.end());
module.exports = seedRealisticDataset;
module.exports.isExplicitHostedDemoTarget = isExplicitHostedDemoTarget;
