require('dotenv').config();
const assert = require('node:assert/strict');
const pool = require('../src/config/database');

async function invoke(handler, req) {
  const result = { status: 200, body: null };
  const res = { status(code) { result.status = code; return this; }, json(body) { result.body = body; return this; } };
  await handler(req, res);
  return result;
}

async function main() {
  const client = await pool.connect();
  const modulePath = require.resolve('../src/config/database');
  const originalPool = require.cache[modulePath].exports;
  try {
    const tempPool = { query: (...args) => client.query(...args), connect: async () => ({ query: (...args) => client.query(...args), release() {} }) };
    require.cache[modulePath].exports = tempPool;
    const reports = require('../src/controllers/reportController');
    const evaluations = require('../src/controllers/evaluationController');
    await client.query(`
      CREATE TEMP TABLE sinh_vien(id bigint PRIMARY KEY,nguoi_dung_id bigint,ma_sinh_vien text,ho_ten text,lop text,nganh text);
      CREATE TEMP TABLE giang_vien(id bigint PRIMARY KEY,nguoi_dung_id bigint,ho_ten text);
      CREATE TEMP TABLE doanh_nghiep(id bigint PRIMARY KEY,ten_doanh_nghiep text);
      CREATE TEMP TABLE dot_thuc_tap(id bigint PRIMARY KEY,hoc_ky text,nam_hoc text);
      CREATE TEMP TABLE dang_ky_thuc_tap(id bigint PRIMARY KEY,sinh_vien_id bigint,dot_thuc_tap_id bigint,doanh_nghiep_id bigint,vi_tri_thuc_tap text,trang_thai text,ngay_bat_dau date,ngay_ket_thuc date,ngay_tao timestamptz,ngay_cap_nhat timestamptz);
      CREATE TEMP TABLE phan_cong_giang_vien(id bigint PRIMARY KEY,dang_ky_thuc_tap_id bigint,giang_vien_id bigint,ngay_phan_cong timestamptz);
      CREATE TEMP TABLE bao_cao_thuc_tap(id bigint PRIMARY KEY,dang_ky_thuc_tap_id bigint,ten_bao_cao text,ten_file text,duong_dan_file text,kich_thuoc_bytes bigint,ngay_nop timestamptz,trang_thai text,ngay_cap_nhat timestamptz,nhan_xet_giang_vien text);
      CREATE TEMP TABLE danh_gia_thuc_tap(id bigserial PRIMARY KEY,dang_ky_thuc_tap_id bigint UNIQUE,giang_vien_id bigint,diem_chuyen_mon numeric,diem_thai_do numeric,diem_bao_cao numeric,diem_tong numeric,nhan_xet text,ngay_danh_gia timestamptz,ngay_cap_nhat timestamptz,cong_bo boolean DEFAULT false,nguoi_cong_bo_id bigint,ngay_cong_bo timestamptz);
      CREATE TEMP TABLE danh_gia_mentor(id bigserial PRIMARY KEY,dang_ky_thuc_tap_id bigint,ngay_gui timestamptz,trang_thai text,cong_bo boolean);
      CREATE TEMP TABLE tien_do_thuc_tap(id bigserial PRIMARY KEY,dang_ky_thuc_tap_id bigint,nhan_xet_giang_vien text);
      INSERT INTO sinh_vien VALUES(1,101,'110123001','Sinh viên kiểm thử','DA23TTA','Công nghệ thông tin');
      INSERT INTO giang_vien VALUES(1,201,'Giảng viên kiểm thử');
      INSERT INTO doanh_nghiep VALUES(1,'Doanh nghiệp kiểm thử');
      INSERT INTO dot_thuc_tap VALUES(1,'HK1','2026-2027');
      INSERT INTO dang_ky_thuc_tap VALUES(1,1,1,1,'Thực tập','DA_DUYET',CURRENT_DATE-10,CURRENT_DATE+20,NOW(),NOW());
      INSERT INTO phan_cong_giang_vien VALUES(1,1,1,NOW());
      INSERT INTO bao_cao_thuc_tap VALUES(1,1,'Báo cáo cuối kỳ','report.pdf','reports/report_1_1_00000000-0000-4000-8000-000000000001.pdf',2048,NOW(),'DA_NOP',NOW(),NULL);
    `);

    const approved = await invoke(reports.lecturerWrite, { user: { id: 201, vaiTro: 'GIANG_VIEN' }, params: { id: '1' }, path: '/1/approve', body: {}, method: 'PUT' });
    assert.equal(approved.status, 200); assert.equal(approved.body.data.trangThai, 'DA_DUYET');
    const reportList = await invoke(reports.lecturerList, { user: { id: 201, vaiTro: 'GIANG_VIEN' }, query: {} });
    assert.equal(reportList.status, 200); assert.equal(reportList.body.data[0].canEvaluate, true); assert.equal(Number(reportList.body.data[0].kichThuocBytes), 2048);

    const score = await invoke(evaluations.write, { user: { id: 201, vaiTro: 'GIANG_VIEN' }, params: { registrationId: '1' }, method: 'POST', body: { diemChuyenMon: 8, diemThaiDo: 9, diemBaoCao: 8.5, nhanXet: 'Đạt yêu cầu.' } });
    assert.equal(score.status, 201); assert.equal(Number(score.body.data.diemTong), 8.5);
    const list = await invoke(evaluations.list, { user: { id: 201, vaiTro: 'GIANG_VIEN' }, query: {} });
    assert.equal(list.status, 200); assert.equal(list.body.data.length, 1); assert.equal(list.body.data[0].evaluation.diemTong, 8.5);
    const published = await invoke(evaluations.publish, { user: { id: 999, vaiTro: 'ADMIN' }, params: { registrationId: '1' }, body: { congBo: true } });
    assert.equal(published.status, 200); assert.equal(published.body.data.congBo, true);
    const studentResult = await invoke(evaluations.student, { user: { id: 101, vaiTro: 'SINH_VIEN' } });
    assert.equal(studentResult.status, 200); assert.equal(studentResult.body.evaluation.diemTong, 8.5); assert.equal(studentResult.body.evaluation.congBo, true);
    console.log('PostgreSQL TEMP-table workflow: approve report → lecturer scores → admin publishes → student reads published result: OK; no persistent fixture rows.');
  } catch (error) {
    console.error('Evaluation workflow database check failed:', error.code || 'CHECK_FAILED', error.message);
    process.exitCode = 1;
  } finally {
    require.cache[modulePath].exports = originalPool;
    client.release();
    await pool.end();
  }
}

main();
