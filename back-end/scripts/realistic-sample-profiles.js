// Synthetic profiles for demo accounts; public company facts are kept separate.
const sampleSurnames = ['Nguyễn','Trần','Lê','Phạm','Võ','Huỳnh','Phan','Đặng','Bùi','Hồ','Ngô','Dương','Lý','Trương','Đỗ','Lâm','Thạch','Kim','Sơn','Châu'];
const maleMiddles = ['Văn','Đức','Hữu','Minh','Quang','Hoàng','Xuân','Thành','Quốc','Gia','Nhật','Trọng','Công','Anh','Phúc','Tuấn','Đình','Chí'];
const femaleMiddles = ['Thị','Ngọc','Thu','Mỹ','Bích','Thanh','Kim','Diệu','Hoài','Quỳnh','Phương','Mai','Thùy','Trúc','Khánh','Gia','Nhã','Hồng'];
const maleGivenNames = ['Bằng','Khang','Thiện','Lợi','Bảo','Huy','Phúc','Duy','Kiệt','Tùng','Nam','Long','Quân','Đạt','Vũ','Hiếu','Khôi','Trí','Thắng','Tài','Hưng','Sơn','Trung','Nghĩa','Hải','Cường','Phong','An','Thành'];
const femaleGivenNames = ['Hạnh','Hương','Linh','Mai','Vy','Ngân','Trâm','Trang','Yến','Thảo','Chi','Lan','Hà','Quỳnh','Loan','Vân','Uyên','Nhi','Diệp','Dung','Ánh','Hoa','Tâm','Tuyết','My','Huyền','Phương','Thủy','Như'];
function sampleFullName(index, gender = index % 3 === 1 ? 'NU' : 'NAM') {
  const female = gender === 'NU';
  const middleNames = female ? femaleMiddles : maleMiddles;
  const givenNames = female ? femaleGivenNames : maleGivenNames;
  const surname = sampleSurnames[(index * 7 + 3) % sampleSurnames.length];
  const middle = middleNames[Math.floor(index / 10) % middleNames.length];
  const given = givenNames[(index * 11 + 5) % givenNames.length];
  return `${surname} ${middle} ${given}`;
}
const lecturerEmailFromName = name => `${name.split(/\s+/).slice(1).join('').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase()}@tvu.edu.vn`;

const companyDefinitions = [
  { name: 'Công ty Cổ phần Mỹ Lan', email: 'info@mylangroup.com', phone: '+84 294 3846 997', address: 'Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam', field: 'Hóa chất chuyên dụng, mực in phun và vật liệu công nghệ', website: 'https://www.mylangroup.com', representative: null },
  { name: 'Mylan Optoelectronics', email: null, phone: null, address: 'Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam', field: 'Màng đa lớp dùng trong bao bì thực phẩm, dược phẩm và điện tử', website: 'https://www.mylanoptoelectronics.com', representative: null },
  { name: 'Công ty Cổ phần RYNAN Holdings', email: null, phone: null, address: 'Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam', field: 'Đầu tư và phát triển công nghệ', website: 'https://www.rynantech.com', representative: null },
  { name: 'Công ty Cổ phần RYNAN Technologies Vietnam', email: null, phone: null, address: 'Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam', field: 'Công nghệ nông nghiệp, thủy sản và in công nghiệp', website: 'https://www.rynantech.com', representative: null },
  { name: 'Công ty Cổ phần RYNAN Smart Fertilizers', email: null, phone: null, address: 'Khu công nghiệp Long Đức, phường Long Đức, tỉnh Vĩnh Long, Việt Nam', field: 'Nông nghiệp công nghệ cao và phân bón thông minh', website: 'https://www.rynantech.com', representative: null },
  { name: 'Công ty Cổ phần RYNAN Agrifoods', email: 'support@rynanagrifoods.com', phone: '+84 294 3746 991', address: 'Khóm Long Trị, phường Long Đức, tỉnh Vĩnh Long, Việt Nam', field: 'Vật liệu bao bì, công nghệ đóng gói và thiết bị đóng gói thực phẩm', website: 'https://www.mylanoptoelectronics.com', representative: null },
  { name: 'Công ty Cổ phần Viễn thông FPT', email: 'hotrokhachhang@fpt.com', phone: '1900 6600', address: 'Lô L29B-31B-33B, đường Tân Thuận, Khu chế xuất Tân Thuận, phường Tân Thuận, Thành phố Hồ Chí Minh, Việt Nam', field: 'Viễn thông, Internet và dịch vụ số', website: 'https://fpt.vn', representative: null },
  { name: 'KMS Technology Việt Nam', email: null, phone: null, address: '2 Tân Viên, phường Tân Sơn Hòa, Thành phố Hồ Chí Minh, Việt Nam', field: 'Phát triển phần mềm và dịch vụ công nghệ', website: 'https://kms-technology.com', representative: null },
  { name: 'Rikkeisoft', email: null, phone: '+84 28 2253 8004', address: 'Tầng 2, Tòa nhà Dali, 24C Phan Đăng Lưu, phường Gia Định, Thành phố Hồ Chí Minh, Việt Nam', field: 'Phát triển phần mềm và dịch vụ công nghệ thông tin', website: 'https://rikkeisoft.com', representative: null },
  { name: 'Tập đoàn Công nghiệp - Viễn thông Quân đội (Viettel)', email: 'vietteladm@viettel.com.vn', phone: '024 6255 6789', address: 'Lô D26, Khu đô thị mới Cầu Giấy, phường Yên Hòa, Hà Nội, Việt Nam', field: 'Viễn thông, công nghệ số và công nghiệp công nghệ cao', website: 'https://viettel.com.vn', representative: null },
  { name: 'Tập đoàn Bưu chính Viễn thông Việt Nam (VNPT)', email: 'cskh@vnpt.vn', phone: '1800 1091', address: '57 Huỳnh Thúc Kháng, phường Láng, Hà Nội, Việt Nam', field: 'Viễn thông, công nghệ thông tin và dịch vụ số', website: 'https://vnpt.com.vn', representative: null },
  { name: 'Công ty Cổ phần Dịch vụ Công nghệ Tin học HPT', email: 'info@hpt.vn', phone: '+84 28 3826 6206', address: 'Lô E2a-3, đường D1, Khu Công nghệ cao, phường Tăng Nhơn Phú, Thành phố Hồ Chí Minh, Việt Nam', field: 'Dịch vụ công nghệ thông tin và tích hợp hệ thống', website: 'https://www.hpt.vn', representative: null },
  { name: 'Công ty Cổ phần BKAV', email: 'DuAn@bkav.com', phone: '024 3763 2552', address: 'Tòa nhà Bkav, Khu đô thị Yên Hòa, phường Yên Hòa, Hà Nội, Việt Nam', field: 'Phần mềm, an ninh mạng và công nghệ số', website: 'https://www.bkav.com.vn', representative: null },
  { name: 'NTT DATA (Vietnam) Ltd', email: null, phone: null, address: 'Tầng 10, Opal Office Tower, 92 Nguyễn Hữu Cảnh, phường Thạnh Mỹ Tây, Thành phố Hồ Chí Minh, Việt Nam', field: 'Dịch vụ công nghệ thông tin và tư vấn chuyển đổi số', website: 'https://www.nttdata.com', representative: null },
  { name: 'Công ty Cổ phần Công nghệ Sao Bắc Đẩu', email: 'info@saobacdau.vn', phone: '028 3770 0968', address: 'Lô U14B-16A, đường số 22, Khu chế xuất Tân Thuận, phường Tân Thuận, Thành phố Hồ Chí Minh, Việt Nam', field: 'Giải pháp, sản phẩm và dịch vụ công nghệ thông tin', website: 'https://saobacdau.vn', representative: null },
];

const lecturerDefinitions = [
  { name: 'Ngô Thanh Huy', email: 'thanhhuy@tvu.edu.vn', code: '734819206', phone: '0327459182', department: 'Khoa Công nghệ thông tin', degree: 'ThS.', title: 'Giảng viên', field: 'Công nghệ phần mềm' },
  { name: 'Nguyễn Hoàng Duy Thiện', email: 'duythien@tvu.edu.vn', code: '862407315', phone: '0336184207', department: 'Khoa Cơ khí - Động lực', degree: 'TS.', title: 'Giảng viên chính', field: 'Cơ khí chế tạo' },
  { name: 'Trần Minh Khang', email: 'minhkhang@tvu.edu.vn', code: '591638274', phone: '0349073165', department: 'Khoa Điện - Điện tử', degree: 'ThS.', title: 'Giảng viên', field: 'Kỹ thuật điện' },
  { name: 'Lê Ngọc Phương', email: 'ngocphuong@tvu.edu.vn', code: '408275961', phone: '0355821740', department: 'Khoa Kỹ thuật hóa học', degree: 'TS.', title: 'Giảng viên chính', field: 'Công nghệ hóa học' },
  { name: 'Phạm Quốc Bảo', email: 'quocbao@tvu.edu.vn', code: '916342587', phone: '0364308721', department: 'Khoa Môi trường', degree: 'ThS.', title: 'Giảng viên', field: 'Kỹ thuật môi trường' },
  { name: 'Trần Ngọc Minh', email: 'ngocminh@tvu.edu.vn', code: '627509418', phone: '0378142096', department: 'Khoa Xây dựng', degree: 'ThS.', title: 'Giảng viên', field: 'Kỹ thuật xây dựng' },
  { name: 'Lê Hoàng Khánh', email: 'hoangkhanh@tvu.edu.vn', code: '385174629', phone: '0382659134', department: 'Khoa Kinh tế', degree: 'TS.', title: 'Giảng viên chính', field: 'Kinh tế phát triển' },
  { name: 'Nguyễn Bảo Trâm', email: 'baotram@tvu.edu.vn', code: '249863571', phone: '0397415082', department: 'Khoa Kế toán', degree: 'ThS.', title: 'Giảng viên', field: 'Kế toán doanh nghiệp' },
  { name: 'Võ Thanh Tùng', email: 'thanhtung@tvu.edu.vn', code: '573021946', phone: '0705261843', department: 'Khoa Quản trị kinh doanh', degree: 'ThS.', title: 'Giảng viên', field: 'Quản trị doanh nghiệp' },
  { name: 'Đặng Minh Lan Anh', email: 'minhlananh@tvu.edu.vn', code: '801496237', phone: '0769382501', department: 'Khoa Ngoại ngữ', degree: 'TS.', title: 'Giảng viên chính', field: 'Ngôn ngữ Anh' },
  { name: 'Bùi Đức Thành', email: 'ducthanh@tvu.edu.vn', code: '694257183', phone: '0773146928', department: 'Khoa Luật', degree: 'ThS.', title: 'Giảng viên', field: 'Luật kinh tế' },
  { name: 'Huỳnh Ngọc Mai', email: 'ngocmai@tvu.edu.vn', code: '137582604', phone: '0786024719', department: 'Khoa Điều dưỡng', degree: 'ThS.', title: 'Giảng viên', field: 'Điều dưỡng' },
  { name: 'Phan Minh Tuấn', email: 'minhtuan@tvu.edu.vn', code: '958314720', phone: '0798351064', department: 'Khoa Dược', degree: 'TS.', title: 'Giảng viên chính', field: 'Dược học' },
  { name: 'Lâm Ngọc Hồng Vân', email: 'ngochongvan@tvu.edu.vn', code: '312760895', phone: '0814729580', department: 'Khoa Nông nghiệp', degree: 'ThS.', title: 'Giảng viên', field: 'Nông học' },
  { name: 'Đỗ Anh Duy', email: 'anhduy@tvu.edu.vn', code: '476938152', phone: '0821937465', department: 'Khoa Thủy sản', degree: 'ThS.', title: 'Giảng viên', field: 'Nuôi trồng thủy sản' },
].map((lecturer, index) => {
  const gioiTinh = index % 3 === 1 ? 'NU' : 'NAM';
  const name = sampleFullName(140 + index, gioiTinh);
  return {
    ...lecturer,
    name,
    email: lecturerEmailFromName(name),
    ngaySinh: `${1971 + ((index * 3) % 23)}-${String(((index * 7) % 12) + 1).padStart(2, '0')}-${String(((index * 11) % 27) + 1).padStart(2, '0')}`,
    gioiTinh,
  };
});

const mentorDefinitions = [
  ['Nguyễn Minh Khôi', '0327158064', 'Trưởng nhóm hướng dẫn'], ['Trần Ngọc Ánh', '0334916275', 'Chuyên viên hướng dẫn thực tập'],
  ['Lê Quốc Hưng', '0346281937', 'Kỹ sư hướng dẫn'], ['Phạm Thu Hà', '0359074216', 'Chuyên viên hướng dẫn thực tập'],
  ['Võ Thành Đạt', '0363581742', 'Trưởng nhóm hướng dẫn'], ['Đặng Bảo Ngọc', '0376205938', 'Chuyên viên hướng dẫn thực tập'],
  ['Bùi Minh Quân', '0381746205', 'Kỹ sư hướng dẫn'], ['Đỗ Thanh Thảo', '0395028174', 'Chuyên viên hướng dẫn thực tập'],
  ['Hồ Gia Bảo', '0708193642', 'Trưởng nhóm hướng dẫn'], ['Dương Khánh Linh', '0762498135', 'Chuyên viên hướng dẫn thực tập'],
  ['Nguyễn Tuấn Kiệt', '0775016284', 'Kỹ sư hướng dẫn'], ['Trần Hải Yến', '0783169402', 'Chuyên viên hướng dẫn thực tập'],
  ['Lê Minh Phúc', '0796241853', 'Trưởng nhóm hướng dẫn'], ['Phạm Ngọc Diệp', '0819375026', 'Chuyên viên hướng dẫn thực tập'],
  ['Võ Nhật Nam', '0824706319', 'Kỹ sư hướng dẫn'], ['Đặng Hoài An', '0831857294', 'Chuyên viên hướng dẫn thực tập'],
  ['Bùi Thanh Tâm', '0847263501', 'Trưởng nhóm hướng dẫn'], ['Huỳnh Quốc Việt', '0853109746', 'Chuyên viên hướng dẫn thực tập'],
  ['Phan Ngọc Hân', '0865942173', 'Kỹ sư hướng dẫn'], ['Lâm Đức Hòa', '0882037615', 'Chuyên viên hướng dẫn thực tập'],
].map(([originalName, phone, position], i) => ({
  name: sampleFullName(155 + i, i % 3 === 1 ? 'NU' : 'NAM'), phone, position,
  sourceEmail: `mentor.seed.${String(i + 1).padStart(2, '0')}@example.com`,
  email: `${originalName.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase().replace(/[^a-z0-9]+/g, '.').replace(/^\.|\.$/g, '')}@mentor.example.test`,
  companyIndex: i < 15 ? i : i - 15,
}));

const sampleStudentName = (index, gender = index % 3 === 1 ? 'NU' : 'NAM') => sampleFullName(index, gender);
const sampleStudentPhone = index => {
  const value = (Math.imul(index + 1, 2654435761) >>> 0) % 900000000 + 100000000;
  return `0${value}`;
};

const sampleStudentBirthDate = (index, cohort) => {
  const year = Number(cohort) - 18 - (index % 4);
  const month = ((index * 7) % 12) + 1;
  const day = ((index * 11) % 27) + 1;
  return `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
};

module.exports = { companyDefinitions, lecturerDefinitions, mentorDefinitions, sampleStudentName, sampleStudentPhone, sampleStudentBirthDate, sampleFullName, lecturerEmailFromName };
