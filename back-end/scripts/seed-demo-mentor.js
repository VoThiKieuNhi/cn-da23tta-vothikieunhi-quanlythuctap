require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const bcrypt = require('bcryptjs');
const crypto = require('node:crypto');
const pool = require('../src/config/database');
const seed = require('./demo-support');

async function seedDemoMentor() {
  const client = await pool.connect();
  let committed = false;
  let manifestBackup;
  try {
    await client.query('BEGIN');
    await client.query('SELECT pg_advisory_xact_lock(74120301)');
    const manifest = await seed.readManifest();
    const database = await seed.identity(client);
    if (!manifest || manifest.profile !== 'multi-major-20-v2' || JSON.stringify(manifest.database) !== JSON.stringify(database)) {
      throw seed.fail('Cần bộ demo 20 sinh viên/20 giảng viên đúng database trước khi tạo Mentor demo.');
    }
    if (manifest.mentorDemo) {
      const record = manifest.records.find(item => item.table === 'nguoi_dung' && item.id === manifest.mentorDemo.userId);
      if (!record) throw seed.fail('Manifest Mentor demo không đầy đủ; không tự sửa dữ liệu hiện có.');
      const linked = (await client.query(`SELECT 1 FROM nguoi_dung nd JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=nd.id JOIN dang_ky_thuc_tap dk ON dk.can_bo_huong_dan_id=cb.id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE nd.id=$1 AND nd.vai_tro='MENTOR' AND nd.dang_hoat_dong=true AND cb.dang_hoat_dong=true AND dk.trang_thai IN ('DA_DUYET','DANG_THUC_TAP','HOAN_THANH') AND sv.nguoi_dung_id=ANY($2::bigint[]) LIMIT 1`, [record.id, manifest.records.filter(item => item.table === 'nguoi_dung').filter(item => item.keys?.vai_tro === 'SINH_VIEN').map(item => item.id)])).rows[0];
      if (!linked) throw seed.fail('Mentor demo không còn sinh viên demo được phân công hợp lệ.');
      await client.query('COMMIT');
      committed = true;
      console.log('Mentor demo đã tồn tại và có sinh viên demo được phân công; không thay đổi mật khẩu.');
      return;
    }

    const demoStudentRoots = manifest.records.filter(item => item.table === 'sinh_vien');
    const demoStudentIds = demoStudentRoots.map(item => item.id);
    const choice = (await client.query(`SELECT cb.id AS "supervisorId", cb.email, cb.nguoi_dung_id AS "userId", count(dk.id)::int AS "assignedCount", array_agg(dk.id::text) AS "registrationIds" FROM can_bo_huong_dan cb JOIN doanh_nghiep dn ON dn.id=cb.doanh_nghiep_id JOIN dang_ky_thuc_tap dk ON dk.can_bo_huong_dan_id=cb.id JOIN sinh_vien sv ON sv.id=dk.sinh_vien_id WHERE cb.email LIKE 'huongdan.demo%@example.com' AND sv.id=ANY($1::bigint[]) AND dk.trang_thai IN ('DA_DUYET','DANG_THUC_TAP','HOAN_THANH') AND cb.dang_hoat_dong=true AND dn.dang_hoat_dong=true GROUP BY cb.id ORDER BY cb.id LIMIT 1`, [demoStudentIds])).rows[0];
    if (!choice) throw seed.fail('Chưa có cán bộ demo nào được phân công sinh viên ở trạng thái đã duyệt; chạy bộ demo workflow trước.');
    const assignedIds = new Set(choice.registrationIds);
    const userIds = new Set(demoStudentRoots.map(item => item.keys?.nguoi_dung_id).filter(Boolean));
    const relevantRoots = [...demoStudentRoots, ...manifest.records.filter(item => item.table === 'nguoi_dung' && userIds.has(item.id)), ...manifest.records.filter(item => item.table === 'dang_ky_thuc_tap' && assignedIds.has(item.id))];
    await seed.verifyRoots(client, { records: relevantRoots });
    if (choice.userId) throw seed.fail('Cán bộ demo đã liên kết tài khoản ngoài quy trình Mentor demo; không thay đổi tài khoản.');
    if (!choice.email) throw seed.fail('Cán bộ demo chưa có email đăng nhập để liên kết.');
    if ((await client.query('SELECT id FROM nguoi_dung WHERE lower(email)=lower($1)', [choice.email])).rows.length) throw seed.fail('Email cán bộ demo đã thuộc tài khoản khác; không nhận quyền hoặc đổi mật khẩu.');

    const original = JSON.stringify(manifest, null, 2);
    const userId = await seed.insert(client, manifest, 'nguoi_dung', {
      email: choice.email,
      mat_khau_hash: await bcrypt.hash('12345678', 12),
      vai_tro: 'MENTOR',
      dang_hoat_dong: true,
      must_change_password: false,
    });
    await client.query('UPDATE can_bo_huong_dan SET nguoi_dung_id=$1 WHERE id=$2 AND nguoi_dung_id IS NULL', [userId, choice.supervisorId]);
    manifest.mentorDemo = { userId: String(userId), supervisorId: String(choice.supervisorId), email: choice.email, passwordRule: '12345678' };
    manifestBackup = seed.manifestPath + '.mentor-backup-' + crypto.randomUUID();
    await seed.fs.writeFile(manifestBackup, original, { flag: 'wx' });
    await seed.fs.writeFile(seed.manifestPath + '.tmp', JSON.stringify(manifest, null, 2));
    await seed.fs.rename(seed.manifestPath + '.tmp', seed.manifestPath);
    await client.query('COMMIT');
    committed = true;
    if (manifestBackup) {
      await seed.fs.unlink(manifestBackup).catch(() => {});
      manifestBackup = null;
    }
    console.log(JSON.stringify({ role: 'MENTOR', email: choice.email, assignedDemoStudents: choice.assignedCount, passwordNotLogged: true }));
  } catch (error) {
    if (!committed) await client.query('ROLLBACK').catch(() => {});
    if (manifestBackup) {
      const current = await seed.fs.readFile(seed.manifestPath, 'utf8').catch(() => '');
      if (current.includes('"mentorDemo"')) {
        const backup = await seed.fs.readFile(manifestBackup, 'utf8').catch(() => null);
        if (backup) await seed.fs.writeFile(seed.manifestPath, backup);
      }
      await seed.fs.unlink(manifestBackup).catch(() => {});
      await seed.fs.unlink(seed.manifestPath + '.tmp').catch(() => {});
    }
    throw error;
  } finally { client.release(); }
}

if (require.main === module) seedDemoMentor().catch(seed.safeError).finally(() => pool.end());
module.exports = seedDemoMentor;
