require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
const pool = require('../src/config/database');
const support = require('./demo-support');
const { lecturerDefinitions, mentorDefinitions, sampleStudentPhone } = require('./realistic-sample-profiles');

async function main() {
  const manifest = await support.readManifest();
  const manifestIds = new Map((manifest?.records || []).map(row => [`${row.table}:${row.id}`, row]));
  const anchors = { nguoi_dung: ['email','vai_tro'], sinh_vien: ['nguoi_dung_id','ma_sinh_vien'], giang_vien: ['nguoi_dung_id','ma_giang_vien'], doanh_nghiep: ['email','ten_doanh_nghiep'], can_bo_huong_dan: ['doanh_nghiep_id','email'], dot_thuc_tap: ['hoc_ky','nam_hoc'], dang_ky_thuc_tap: ['sinh_vien_id','dot_thuc_tap_id','doanh_nghiep_id','can_bo_huong_dan_id'] };
  const manifestMismatches = [];
  for (const record of manifest?.records || []) {
    const fields = anchors[record.table];
    if (!fields) continue;
    const selected = fields.map((field, index) => `t.${field}::text AS f${index}`).join(',');
    const row = (await pool.query(`SELECT to_jsonb(t)->>'ngay_tao' AS created,${selected} FROM ${record.table} t WHERE t.id=$1`, [record.id])).rows[0];
    if (!row) { manifestMismatches.push({ table: record.table, id: record.id, fields: ['missing'] }); continue; }
    const changed = [];
    if (row.created !== record.created) changed.push('created');
    fields.forEach((field, index) => { if (row[`f${index}`] !== record.keys?.[field]) changed.push(field); });
    if (changed.length) {
      let context = {};
      if (record.table === 'nguoi_dung') context = (await pool.query(`SELECT u.vai_tro,u.email,sv.ho_ten AS student_name,g.ho_ten AS lecturer_name,cb.ho_ten AS mentor_name FROM nguoi_dung u LEFT JOIN sinh_vien sv ON sv.nguoi_dung_id=u.id LEFT JOIN giang_vien g ON g.nguoi_dung_id=u.id LEFT JOIN can_bo_huong_dan cb ON cb.nguoi_dung_id=u.id WHERE u.id=$1`, [record.id])).rows[0] || {};
      else if (record.table === 'giang_vien') context = (await pool.query(`SELECT g.ho_ten,u.email FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id WHERE g.id=$1`, [record.id])).rows[0] || {};
      manifestMismatches.push({ table: record.table, id: record.id, fields: changed, context });
    }
  }
  const phones = Array.from({ length: 100 }, (_, i) => sampleStudentPhone(i));
  const students = (await pool.query(`SELECT sv.id,sv.ho_ten,u.email,sv.so_dien_thoai FROM sinh_vien sv JOIN nguoi_dung u ON u.id=sv.nguoi_dung_id ORDER BY sv.id`)).rows;
  const lecturers = (await pool.query(`SELECT g.id,g.ma_giang_vien,g.ho_ten,u.email FROM giang_vien g JOIN nguoi_dung u ON u.id=g.nguoi_dung_id ORDER BY g.id`)).rows;
  const mentors = (await pool.query(`SELECT cb.id,cb.ho_ten,cb.email,u.email AS login_email FROM can_bo_huong_dan cb JOIN nguoi_dung u ON u.id=cb.nguoi_dung_id ORDER BY cb.id`)).rows;
  const lecturerCodes = new Set(lecturerDefinitions.map(row => row.code));
  const lecturerEmails = new Set(lecturerDefinitions.map(row => row.email.toLowerCase()));
  const mentorEmails = new Set(mentorDefinitions.flatMap(row => [row.email.toLowerCase(),row.sourceEmail.toLowerCase()]));
  const targets = [
    ...students.map(row => ({ table: 'sinh_vien', id: String(row.id), name: row.ho_ten, sample: Boolean(manifestIds.has(`sinh_vien:${row.id}`) || phones.includes(row.so_dien_thoai)) })),
    ...lecturers.map(row => ({ table: 'giang_vien', id: String(row.id), name: row.ho_ten, sample: Boolean(manifestIds.has(`giang_vien:${row.id}`) || lecturerCodes.has(row.ma_giang_vien) || lecturerEmails.has(row.email.toLowerCase())) })),
    ...mentors.map(row => ({ table: 'can_bo_huong_dan', id: String(row.id), name: row.ho_ten, sample: Boolean(manifestIds.has(`can_bo_huong_dan:${row.id}`) || mentorEmails.has(row.login_email.toLowerCase()) || /^mentor\.seed\./i.test(row.login_email)) })),
  ];
  const names = new Map();
  for (const row of targets.filter(row => row.sample)) names.set(row.name, [...(names.get(row.name) || []), `${row.table}:${row.id}`]);
  const duplicates = [...names].filter(([, ids]) => ids.length > 1).map(([name, ids]) => ({ name, count: ids.length, ids }));
  const summary = Object.fromEntries(['sinh_vien','giang_vien','can_bo_huong_dan'].map(table => {
    const rows = targets.filter(row => row.table === table);
    return [table, { total: rows.length, sampleIdentified: rows.filter(row => row.sample).length, unclassifiedIds: rows.filter(row => !row.sample).map(row => row.id) }];
  }));
  const output = { database: await support.identity(pool), manifestMismatches, summary, duplicateSampleNames: duplicates };
  if (!process.argv.includes('--summary-only')) output.targets = targets.filter(row => row.sample);
  console.log(JSON.stringify(output, null, 2));
}

main().catch(error => { console.error('SAMPLE_NAME_AUDIT_FAILED:', error.message); process.exitCode = 1; }).finally(() => pool.end());
