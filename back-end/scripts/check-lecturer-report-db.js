require('dotenv').config();
const pool = require('../src/config/database');
const reports = require('../src/controllers/reportController');
const evaluations = require('../src/controllers/evaluationController');
const mentorEvaluations = require('../src/controllers/mentorController');

async function invoke(handler, req) {
  const result = { status: 200, body: null };
  const res = { status(code) { result.status = code; return this; }, json(body) { result.body = body; return this; } };
  await handler(req, res);
  return result;
}

async function main() {
  try {
    const assigned = await pool.query(`SELECT gv.nguoi_dung_id AS user_id
      FROM phan_cong_giang_vien pc JOIN giang_vien gv ON gv.id=pc.giang_vien_id
      JOIN bao_cao_thuc_tap bc ON bc.dang_ky_thuc_tap_id=pc.dang_ky_thuc_tap_id
      WHERE gv.nguoi_dung_id IS NOT NULL ORDER BY bc.ngay_nop DESC LIMIT 1`);
    const fallback = assigned.rowCount ? assigned : await pool.query("SELECT id AS user_id FROM nguoi_dung WHERE vai_tro='GIANG_VIEN' AND dang_hoat_dong=true ORDER BY id LIMIT 1");
    if (!fallback.rowCount) throw new Error('No active lecturer account exists for the query smoke check.');
    const response = await invoke(reports.lecturerList, { user: { id: fallback.rows[0].user_id, vaiTro: 'GIANG_VIEN' }, query: {} });
    if (response.status !== 200 || !Array.isArray(response.body?.data)) throw new Error('Lecturer report query returned a non-success response.');
    for (const row of response.body.data) {
      for (const key of ['registrationId', 'kichThuocBytes', 'hocKy', 'namHoc', 'evaluationStatus', 'canEvaluate']) {
        if (!(key in row)) throw new Error(`Missing report list field: ${key}`);
      }
      if ('storedPath' in row) throw new Error('Private file path was returned to the report list.');
    }
    const withSize = response.body.data.filter(row => Number.isFinite(Number(row.kichThuocBytes)) && Number(row.kichThuocBytes) > 0).length;
    const withPeriod = response.body.data.filter(row => row.hocKy && row.namHoc).length;
    console.log(`PostgreSQL lecturer report query: OK (${response.body.data.length} reports; measured size ${withSize}/${response.body.data.length}; period ${withPeriod}/${response.body.data.length}; evaluation state present).`);

    const lecturer = { id: fallback.rows[0].user_id, vaiTro: 'GIANG_VIEN' };
    const evaluationList = await invoke(evaluations.list, { user: lecturer, query: {} });
    if (evaluationList.status !== 200 || !Array.isArray(evaluationList.body?.data)) throw new Error('Lecturer evaluation list SQL failed.');
    const registrationIds = evaluationList.body.data.map(row => String(row.registrationId));
    if (new Set(registrationIds).size !== registrationIds.length) throw new Error('Evaluation list contains duplicate registrations.');
    const mentorList = await invoke(mentorEvaluations.lecturerList, { user: lecturer, query: {} });
    if (mentorList.status !== 200 || !Array.isArray(mentorList.body?.data)) throw new Error('Lecturer company evaluation SQL failed.');
    const adminAccount = await pool.query("SELECT id FROM nguoi_dung WHERE vai_tro='ADMIN' AND dang_hoat_dong=true ORDER BY id LIMIT 1");
    if (adminAccount.rowCount) {
      const adminList = await invoke(evaluations.list, { user: { id: adminAccount.rows[0].id, vaiTro: 'ADMIN' }, query: {} });
      if (adminList.status !== 200 || !Array.isArray(adminList.body?.data)) throw new Error('Admin evaluation publication list SQL failed.');
    }
    if (response.body.data.length) {
      const detail = await invoke(evaluations.detail, { user: lecturer, params: { registrationId: String(response.body.data[0].registrationId) } });
      if (detail.status !== 200 || typeof detail.body?.canEvaluate !== 'boolean') throw new Error('Assigned-student evaluation detail SQL failed.');
    }
    console.log(`PostgreSQL evaluation reads: OK (${evaluationList.body.data.length} assigned students; mentor results ${mentorList.body.data.length}; no duplicate registrations).`);
  } catch (error) {
    console.error('Lecturer report database check failed:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'CHECK_FAILED', error.message);
    process.exitCode = 1;
  } finally { await pool.end(); }
}

main();
