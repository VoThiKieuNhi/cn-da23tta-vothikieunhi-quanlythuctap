const { test } = require('node:test');
const assert = require('node:assert/strict');

test('document catalog, submission, review, notification and private download use PostgreSQL and storage', { skip: process.env.TEST_DOCUMENT_DB !== '1' }, async () => {
  require('dotenv').config({ path: require('node:path').join(__dirname, '../.env'), quiet: true });
  const pool = require('../src/config/database');
  const client = await pool.connect();
  const modulePath = require.resolve('../src/config/database');
  const originalPool = require.cache[modulePath].exports;
  const savedPaths = [];
  try {
    await client.query('BEGIN');
    await client.query(`
      CREATE TEMP TABLE sinh_vien(id bigint PRIMARY KEY,nguoi_dung_id bigint,ma_sinh_vien text,ho_ten text);
      CREATE TEMP TABLE dot_thuc_tap(id bigint PRIMARY KEY,hoc_ky text,nam_hoc text);
      CREATE TEMP TABLE dang_ky_thuc_tap(id bigint PRIMARY KEY,sinh_vien_id bigint,dot_thuc_tap_id bigint,trang_thai text);
      CREATE TEMP TABLE tai_lieu_bieu_mau(
        id bigserial PRIMARY KEY,ten_tai_lieu varchar(255),mo_ta text,loai_tai_lieu varchar(40),doi_tuong varchar(30),dot_thuc_tap_id bigint,
        phien_ban integer,ten_file varchar(255),duong_dan_file varchar(500),kich_thuoc_bytes bigint,cong_bo boolean,ngay_cong_bo timestamptz,ngay_cap_nhat timestamp
      );
      CREATE TEMP TABLE ho_so_tai_lieu_sinh_vien(
        id bigserial PRIMARY KEY,sinh_vien_id bigint,dot_thuc_tap_id bigint,dang_ky_thuc_tap_id bigint,tai_lieu_bieu_mau_id bigint,
        loai_tai_lieu varchar(40),ten_file varchar(255),duong_dan_file varchar(500),trang_thai varchar(30),nguoi_kiem_tra_id bigint,
        nhan_xet text,ngay_nop timestamp DEFAULT NOW(),ngay_cap_nhat timestamp DEFAULT NOW()
      );
      CREATE TEMP TABLE thong_bao_nguoi_dung(
        id bigserial PRIMARY KEY,nguoi_dung_id bigint,loai varchar(60),khoa_su_kien varchar(220),tieu_de varchar(255),noi_dung text,
        duong_dan varchar(500),ngay_tao timestamptz DEFAULT NOW(),ngay_doc timestamptz,UNIQUE(nguoi_dung_id,loai,khoa_su_kien)
      );
      INSERT INTO sinh_vien VALUES(1,100,'110123001','Fixture student'),(2,101,'110123002','Other student');
      INSERT INTO dot_thuc_tap VALUES(7,'HK1','2026-2027');
      INSERT INTO dang_ky_thuc_tap VALUES(9,1,7,'DA_DUYET');
    `);
    require.cache[modulePath].exports = { query: (...args) => client.query(...args), connect: async () => ({ query: (...args) => client.query(...args), release() {} }) };
    const files = require('../src/services/privateDocumentFiles');
    const controller = require('../src/controllers/documentController');
    const fs = require('node:fs/promises');
    const path = require('node:path');
    const templateName = '01-don-xin-thuc-tap.docx';
    const templateBuffer = await fs.readFile(path.join(__dirname, '../seeds/document-templates', templateName));
    const template = await files.save({ originalname: templateName, buffer: templateBuffer }, 'template');
    savedPaths.push(template.path);
    const unusedTemplate = await files.save({ originalname: templateName, buffer: templateBuffer }, 'template');
    savedPaths.push(unusedTemplate.path);
    await client.query(`INSERT INTO tai_lieu_bieu_mau(ten_tai_lieu,mo_ta,loai_tai_lieu,doi_tuong,dot_thuc_tap_id,phien_ban,ten_file,duong_dan_file,kich_thuoc_bytes,cong_bo,ngay_cong_bo,ngay_cap_nhat)
      VALUES('Đơn xin thực tập','Mẫu tham khảo','DON_XIN_THUC_TAP','SINH_VIEN',NULL,1,$1,$2,$3,true,NOW(),NOW())`, [template.name, template.path, template.size]);
    await client.query(`INSERT INTO tai_lieu_bieu_mau(ten_tai_lieu,mo_ta,loai_tai_lieu,doi_tuong,dot_thuc_tap_id,phien_ban,ten_file,duong_dan_file,kich_thuoc_bytes,cong_bo,ngay_cong_bo,ngay_cap_nhat)
      VALUES('Unused template','Fixture','PHIEU_DANG_KY','SINH_VIEN',NULL,1,$1,$2,$3,false,NULL,NOW())`, [unusedTemplate.name, unusedTemplate.path, unusedTemplate.size]);

    const invoke = async (handler, req) => {
      const result = { status: 200, body: null, file: null };
      const res = {
        status(code) { result.status = code; return this; },
        json(body) { result.body = body; return this; },
        set() { return this; },
        attachment(name) { result.attachment = name; return this; },
        send(contents) { result.contents = contents; return this; },
        download(file, name) { result.file = { file, name }; return this; },
      };
      await handler(req, res);
      return result;
    };

    const catalog = await invoke(controller.catalog, { user: { id: 100, vaiTro: 'SINH_VIEN' }, query: {} });
    assert.equal(catalog.status, 200);
    assert.equal(catalog.body.data.length, 1);
    assert.equal(Number(catalog.body.data[0].kichThuocBytes), template.size);

    const removedUnused = await invoke(controller.removeCatalog, { user: { id: 10, vaiTro: 'ADMIN' }, params: { id: '2' } });
    assert.equal(removedUnused.status, 200);
    assert.equal(removedUnused.body.archived, false);
    assert.equal((await client.query('SELECT id FROM tai_lieu_bieu_mau WHERE id=2')).rowCount, 0);

    const submissionBuffer = templateBuffer;
    const submitted = await invoke(controller.submit, {
      user: { id: 100, vaiTro: 'SINH_VIEN' },
      body: { dotThucTapId: '7', loaiTaiLieu: 'DON_XIN_THUC_TAP', taiLieuBieuMauId: '1' },
      file: { originalname: 'don-xin.docx', buffer: submissionBuffer, size: submissionBuffer.length },
    });
    assert.equal(submitted.status, 201);
    assert.equal(submitted.body.data.trangThai, 'DA_NOP');
    const submissionId = submitted.body.data.id;
    const stored = (await client.query('SELECT duong_dan_file FROM ho_so_tai_lieu_sinh_vien WHERE id=$1', [submissionId])).rows[0].duong_dan_file;
    savedPaths.push(stored);

    const ownDownload = await invoke(controller.sharedDownload, { user: { id: 100, vaiTro: 'SINH_VIEN' }, params: { kind: 'submission', id: String(submissionId) } });
    assert.equal(ownDownload.status, 200);
    assert.equal(ownDownload.attachment, 'don-xin.docx');
    assert.deepEqual(ownDownload.contents, submissionBuffer);
    assert.ok(await files.resolve(stored));
    const otherDownload = await invoke(controller.sharedDownload, { user: { id: 101, vaiTro: 'SINH_VIEN' }, params: { kind: 'submission', id: String(submissionId) } });
    assert.equal(otherDownload.status, 404);

    const reviewed = await invoke(controller.review, { user: { id: 10, vaiTro: 'ADMIN' }, params: { id: String(submissionId) }, body: { trangThai: 'DA_DUYET', nhanXet: 'Hồ sơ đầy đủ.' } });
    assert.equal(reviewed.status, 200);
    assert.equal(reviewed.body.data.trangThai, 'DA_DUYET');
    await new Promise(resolve => setImmediate(resolve));
    const notice = await client.query('SELECT nguoi_dung_id,ngay_doc FROM thong_bao_nguoi_dung WHERE loai=$1', ['DOCUMENT_REVIEW']);
    assert.equal(Number(notice.rows[0].nguoi_dung_id), 100);
    assert.equal(notice.rows[0].ngay_doc, null);
    const retainedUsed = await invoke(controller.removeCatalog, { user: { id: 10, vaiTro: 'ADMIN' }, params: { id: '1' } });
    assert.equal(retainedUsed.status, 200);
    assert.equal(retainedUsed.body.archived, true);
    assert.equal((await client.query('SELECT cong_bo FROM tai_lieu_bieu_mau WHERE id=1')).rows[0].cong_bo, false);
    assert.equal((await client.query('SELECT tai_lieu_bieu_mau_id FROM ho_so_tai_lieu_sinh_vien WHERE id=$1', [submissionId])).rows[0].tai_lieu_bieu_mau_id, '1');
  } finally {
    await client.query('ROLLBACK').catch(() => {});
    const files = require('../src/services/privateDocumentFiles');
    await Promise.all(savedPaths.map(filePath => files.cleanup(filePath)));
    require.cache[modulePath].exports = originalPool;
    client.release();
    await pool.end();
  }
});
