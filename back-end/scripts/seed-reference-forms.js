require('dotenv').config();
const fs = require('node:fs/promises');
const path = require('node:path');
const pool = require('../src/config/database');
const files = require('../src/services/privateDocumentFiles');

const source = path.resolve(__dirname, '../seeds/document-templates');
const templates = [
  ['DON_XIN_THUC_TAP', 'Đơn xin thực tập', 'Đơn tham khảo để sinh viên trình bày nguyện vọng, thông tin đơn vị và cam kết thực tập.', '01-don-xin-thuc-tap.docx'],
  ['PHIEU_DANG_KY', 'Phiếu đăng ký thực tập', 'Phiếu tổng hợp thông tin sinh viên, đợt thực tập và đơn vị tiếp nhận.', '02-phieu-dang-ky-thuc-tap.docx'],
  ['GIAY_GIOI_THIEU', 'Mẫu giấy giới thiệu thực tập', 'Mẫu tham khảo giới thiệu sinh viên liên hệ đơn vị thực tập.', '03-mau-giay-gioi-thieu.docx'],
  ['GIAY_TIEP_NHAN', 'Giấy xác nhận tiếp nhận của doanh nghiệp', 'Mẫu để doanh nghiệp ghi nhận thông tin tiếp nhận sinh viên.', '04-giay-xac-nhan-tiep-nhan.docx'],
  ['KE_HOACH', 'Mẫu kế hoạch thực tập', 'Mẫu lập mục tiêu, tiến độ và kết quả dự kiến của kỳ thực tập.', '05-mau-ke-hoach-thuc-tap.docx'],
  ['NHAT_KY', 'Mẫu nhật ký thực tập', 'Mẫu ghi công việc, kiến thức, khó khăn và kế hoạch theo tuần.', '06-mau-nhat-ky-thuc-tap.docx'],
  ['DE_CUONG', 'Mẫu đề cương thực tập', 'Mẫu xây dựng bối cảnh, mục tiêu, phạm vi và phương pháp thực hiện.', '07-mau-de-cuong-thuc-tap.docx'],
  ['BAO_CAO_CUOI_KY', 'Mẫu báo cáo thực tập', 'Khung nội dung tham khảo để chuẩn bị báo cáo thực tập.', '08-mau-bao-cao-thuc-tap.docx'],
  ['NHAN_XET_DOANH_NGHIEP', 'Phiếu nhận xét cán bộ hướng dẫn doanh nghiệp', 'Mẫu nhận xét về chuyên môn, tiến độ, trách nhiệm và kỹ năng.', '09-phieu-nhan-xet-doanh-nghiep.docx'],
  ['PHIEU_DANH_GIA', 'Phiếu đánh giá của giảng viên hướng dẫn', 'Mẫu tham khảo ghi nhận tiêu chí và nhận xét của giảng viên.', '10-phieu-danh-gia-giang-vien.docx'],
  ['XAC_NHAN_HOAN_THANH', 'Giấy xác nhận hoàn thành thực tập', 'Mẫu để đơn vị ghi nhận quá trình tham gia thực tập của sinh viên.', '11-giay-xac-nhan-hoan-thanh.docx'],
];

async function main() {
  const stored = [];
  const connection = await pool.connect();
  try {
    await connection.query('BEGIN');
    let inserted = 0;
    let skipped = 0;
    for (const [type, title, description, filename] of templates) {
      const seedKey = `DEMO_FORM_${type}`;
      const exists = (await connection.query('SELECT 1 FROM tai_lieu_bieu_mau WHERE ma_seed=$1', [seedKey])).rowCount;
      if (exists) { skipped += 1; continue; }
      const buffer = await fs.readFile(path.join(source, filename));
      files.validate({ originalname: filename, buffer });
      const saved = await files.save({ originalname: filename, buffer }, 'template');
      stored.push(saved.path);
      const result = await connection.query(`INSERT INTO tai_lieu_bieu_mau(
        ten_tai_lieu,mo_ta,loai_tai_lieu,doi_tuong,dot_thuc_tap_id,phien_ban,ten_file,duong_dan_file,
        kich_thuoc_bytes,cong_bo,ngay_cong_bo,ma_seed,nguoi_tao_id
      ) VALUES($1,$2,$3,'SINH_VIEN',NULL,1,$4,$5,$6,true,CURRENT_TIMESTAMP,$7,NULL)
      ON CONFLICT (ma_seed) DO NOTHING RETURNING id`, [title, description, type, saved.name, saved.path, saved.size, seedKey]);
      if (result.rowCount) inserted += 1;
      else { skipped += 1; await files.cleanup(saved.path); stored.pop(); }
    }
    await connection.query('COMMIT');
    console.log(`Reference forms: ${inserted} added, ${skipped} already present.`);
  } catch (error) {
    await connection.query('ROLLBACK').catch(() => {});
    await Promise.all(stored.map(filePath => files.cleanup(filePath)));
    console.error('Reference form seed failed:', /^[0-9A-Z]{5}$/.test(error.code || '') ? error.code : 'SEED_ERROR');
    process.exitCode = 1;
  } finally {
    connection.release();
    await pool.end();
  }
}

main();
