const ExcelJS=require('exceljs');
const registrationLabels={CHO_DUYET:'Chờ duyệt',DA_DUYET:'Đã duyệt',TU_CHOI:'Từ chối',DANG_THUC_TAP:'Đang thực tập',HOAN_THANH:'Hoàn thành'};
const reportLabels={CHUA_NOP:'Chưa nộp',DA_NOP:'Đã nộp',CAN_CHINH_SUA:'Cần chỉnh sửa',DA_DUYET:'Đã duyệt'};
const studentColumns=[['maSinhVien','MSSV'],['hoTen','Họ và tên'],['email','Email'],['soDienThoai','Số điện thoại'],['lop','Lớp'],['nganh','Ngành'],['khoaHoc','Khóa học'],['dotThucTap','Đợt thực tập'],['hocKy','Học kỳ'],['namHoc','Năm học'],['tenDoanhNghiep','Doanh nghiệp'],['diaChiDoanhNghiep','Địa chỉ doanh nghiệp'],['viTriThucTap','Vị trí thực tập'],['canBoHuongDan','Cán bộ hướng dẫn tại doanh nghiệp'],['sdtCanBo','SĐT cán bộ hướng dẫn'],['giangVienHuongDan','Giảng viên hướng dẫn'],['emailGiangVien','Email GVHD'],['ngayDangKy','Ngày đăng ký'],['trangThai','Trạng thái đăng ký'],['ngayBatDau','Ngày bắt đầu thực tập'],['ngayKetThuc','Ngày kết thúc thực tập'],['trangThai','Trạng thái thực tập'],['soTienDo','Số tiến độ đã cập nhật'],['trangThaiBaoCao','Trạng thái báo cáo'],['ngayNop','Ngày nộp báo cáo'],['diemChuyenMon','Điểm chuyên môn'],['diemThaiDo','Điểm thái độ'],['diemBaoCao','Điểm báo cáo'],['diemTong','Điểm tổng'],['nhanXet','Nhận xét'],['trangThaiDanhGia','Trạng thái đánh giá']];
const names={tongSinhVien:'Tổng sinh viên',choDuyet:'Chờ duyệt',daDuyet:'Đã duyệt',dangThucTap:'Đang thực tập',hoanThanh:'Hoàn thành',chuaPhanCong:'Chưa phân công',daPhanCong:'Đã phân công',baoCaoDaNop:'Báo cáo đã nộp',baoCaoCanChinhSua:'Báo cáo cần chỉnh sửa',baoCaoDaDuyet:'Báo cáo đã duyệt',chuaDanhGia:'Chưa đánh giá',daDanhGia:'Đã đánh giá',diemTrungBinh:'Điểm trung bình'};
function build(data,q={}) {
 const book=new ExcelJS.Workbook();book.creator='Hệ thống quản lý thực tập';
 const conditions=Object.entries({dotThucTapId:'Đợt thực tập',hocKy:'Học kỳ',namHoc:'Năm học',nganhId:'Ngành',trangThai:'Trạng thái',search:'Tìm kiếm'}).filter(([key])=>q[key]).map(([key,label])=>{
   let value=q[key];
   if(key==='dotThucTapId'){const p=data.options.periods.find(p=>String(p.id)===value);value=p?`${p.hocKy} · ${p.namHoc} (ID ${value})`:value;}
   if(key==='nganhId')value=data.options.majors.find(p=>String(p.id)===value)?.tenNganh||value;
   if(key==='trangThai')value=registrationLabels[value]||value;
   return `${label}: ${value}`;
 }).join(' | ')||'Tất cả dữ liệu';
 function sheet(name,columns,rows,numbered=true) {
   if(numbered)columns=[['stt','STT'],...columns];
   const s=book.addWorksheet(name);
   s.addRow(['BÁO CÁO THỐNG KÊ THỰC TẬP']);s.mergeCells(1,1,1,columns.length);
   s.addRow(['Điều kiện lọc báo cáo: '+conditions]);s.mergeCells(2,1,2,columns.length);
   s.addRow([]);s.getRow(3).height=8;
   s.addRow(columns.map(([,title])=>title));
   rows.forEach((r,i)=>s.addRow(columns.map(([key])=>key==='stt'?i+1:r[key]??null)));
   const border={style:'thin',color:{argb:'FFD9E1EA'}};
   const centered=key=>/^(stt|maSinhVien|lop|ngay|trangThai|diem|soTuan|hocKy|namHoc|khoaHoc|capacity|gioiHan)/.test(key);
   const nowrap=key=>/^(stt|maSinhVien|diem|trangThai)/.test(key);
   const limits=key=>key==='stt'?[7,7]:key==='maSinhVien'?[12,14]:key==='lop'?[12,12]:/email/i.test(key)?[28,35]:key==='hoTen'?[22,28]:key==='giangVienHuongDan'?[24,30]:key==='nganh'?[22,28]:key==='tenDoanhNghiep'?[30,40]:/^(nhanXet|noiDung|diaChi|tenBaoCao|tenFile|ketQua|khoKhan)/.test(key)?[35,45]:/^ngay/.test(key)?[14,18]:/^trangThai/.test(key)?[18,20]:[14,28];
   columns.forEach(([key,title],i)=>{
     const [min,max]=limits(key);let width=title.length+2;
     for(const row of rows)for(const line of String(row[key]??'').split('\n'))width=Math.max(width,line.length+2);
     s.getColumn(i+1).width=Math.min(max,Math.max(min,width));
     if(key.startsWith('diem'))s.getColumn(i+1).numFmt='0.00';
   });
   s.eachRow((row,index)=>{
     let lines=1;
     row.eachCell({includeEmpty:true},(cell,col)=>{
       const key=columns[col-1][0];const wrap=index<5||!nowrap(key);
       cell.font={name:'Times New Roman',size:index===1?16:12,bold:index===1||index===4};
       cell.alignment={vertical:'middle',wrapText:wrap,horizontal:index===1||index===4||centered(key)?'center':'left'};
       if(index>=4)cell.border={top:border,left:border,right:border,bottom:border};
       if(index===4)cell.fill={type:'pattern',pattern:'solid',fgColor:{argb:'FFEAF0F6'}};
       if(index>=4&&wrap)lines=Math.max(lines,String(cell.value??'').split('\n').reduce((n,line)=>n+Math.max(1,Math.ceil(line.length/Math.max(1,(s.getColumn(col).width-2)*0.85))),0));
     });
     if(index>=4)row.height=Math.min(409,Math.max(index===4?30:22,lines*15+8));
   });
   s.getRow(1).height=28;
   const totalWidth=s.columns.reduce((n,c)=>n+c.width,0);
   s.getRow(2).height=Math.max(24,Math.ceil((conditions.length+25)/(totalWidth*0.8))*15+8);
   s.views=[{state:'frozen',ySplit:4}];s.autoFilter={from:{row:4,column:1},to:{row:Math.max(4,s.rowCount),column:columns.length}};
   return s;
 }
 const students=data.students.map(r=>({...r,trangThai:registrationLabels[r.trangThai]||r.trangThai,trangThaiBaoCao:reportLabels[r.trangThaiBaoCao]||r.trangThaiBaoCao,trangThaiDanhGia:r.evaluationId?'Đã đánh giá':'Chưa đánh giá'}));
 const assessed=students.filter(r=>r.evaluationId);
 const overview=sheet('Tổng quan',[['maSinhVien','MSSV'],['hoTen','Họ và tên'],['lop','Lớp'],['tenDoanhNghiep','Doanh nghiệp'],['giangVienHuongDan','GVHD'],['diemTong','Điểm tổng'],['trangThaiDanhGia','Trạng thái']],assessed);
 // Insert summary above the compact assessment table; retain the detail sheet structure.
 overview.spliceRows(4,0,...Array.from({length:19},()=>[]));
 const border={style:'thin',color:{argb:'FFD9E1EA'}};
 const block=(row,first,last,text,bold=false)=>{
   overview.mergeCells(row,first,row,last);
   for(let col=first;col<=last;col++){
     const cell=overview.getCell(row,col);cell.font={name:'Times New Roman',size:12,bold};
     cell.alignment={vertical:'middle',wrapText:true};cell.border={top:border,left:border,right:border,bottom:border};
     if(bold)cell.fill={type:'pattern',pattern:'solid',fgColor:{argb:'FFEAF0F6'}};
   }
   overview.getCell(row,first).value=text;overview.getRow(row).height=24;
 };
 const groups=[['ĐĂNG KÝ',Object.keys(names).slice(0,5)],['PHÂN CÔNG / BÁO CÁO',Object.keys(names).slice(5,10)],['ĐÁNH GIÁ',Object.keys(names).slice(10)]];
 let row=4;
 for(const [title,keys] of groups){block(row++,1,8,title,true);for(const key of keys){block(row,1,5,names[key]);block(row,6,8,data.overview[key]??null);if(key==='diemTrungBinh')overview.getCell(row,6).numFmt='0.00';row++;}}
 block(21,1,8,'DANH SÁCH KẾT QUẢ ĐÁNH GIÁ',true);
 overview.getRow(22).height=8;
 overview.views=[{state:'frozen',ySplit:23}];overview.autoFilter={from:{row:23,column:1},to:{row:Math.max(23,overview.rowCount),column:8}};
 const note=overview.rowCount+2;
 block(note,1,8,'Ghi chú: Sinh viên đếm duy nhất; một sinh viên có thể có nhiều hồ sơ thực tập. Báo cáo và đánh giá đếm theo hồ sơ.');
 overview.getCell(note,1).font={name:"Times New Roman",size:10,italic:true};

 sheet('Sinh viên thực tập',studentColumns,students);
 sheet('Theo doanh nghiệp',[['tenDoanhNghiep','Tên doanh nghiệp'],['diaChiDoanhNghiep','Địa chỉ'],['linhVuc','Lĩnh vực'],['emailDoanhNghiep','Email'],['sdtDoanhNghiep','Số điện thoại'],['soCanBo','Số cán bộ hướng dẫn'],['tongSinhVien','Số sinh viên thực tập'],['dangThucTap','Đang thực tập'],['hoanThanh','Hoàn thành'],['baoCaoDaDuyet','Số báo cáo đã duyệt'],['daDanhGia','Số sinh viên đã đánh giá']],data.companies);
 sheet('Theo giảng viên',[['maGiangVien','Mã giảng viên'],['giangVienHuongDan','Họ tên giảng viên'],['emailGiangVien','Email'],['hocVi','Học vị'],['khoaDonVi','Bộ môn'],['dotThucTap','Đợt thực tập'],['hocKy','Học kỳ'],['namHoc','Năm học'],['soPhanCong','Số sinh viên được phân công'],['gioiHan','Giới hạn'],['capacity','Capacity'],['capacityThucTe','Phân công thực tế trong đợt (mọi ngành/trạng thái)'],['dangThucTap','Số sinh viên đang thực tập'],['hoanThanh','Số sinh viên hoàn thành'],['baoCaoChoXuLy','Số báo cáo chờ xử lý'],['baoCaoDaDuyet','Số báo cáo đã duyệt'],['daDanhGia','Số sinh viên đã đánh giá']],data.lecturers.map(r=>({...r,capacity:`${r.soPhanCong}/10`})));
 sheet('Kết quả đánh giá',[['maSinhVien','MSSV'],['hoTen','Họ tên sinh viên'],['lop','Lớp'],['nganh','Ngành'],['tenDoanhNghiep','Doanh nghiệp'],['giangVienHuongDan','GVHD'],['diemChuyenMon','Điểm chuyên môn'],['diemThaiDo','Điểm thái độ'],['diemBaoCao','Điểm báo cáo'],['diemTong','Điểm tổng'],['nhanXet','Nhận xét của giảng viên'],['ngayDanhGia','Ngày đánh giá'],['trangThaiDanhGia','Trạng thái đánh giá']],students);
 sheet('Tiến độ thực tập',[['maSinhVien','MSSV'],['hoTen','Họ tên'],['giangVienHuongDan','GVHD'],['tenDoanhNghiep','Doanh nghiệp'],['dotThucTap','Đợt thực tập'],['soTuan','Tuần/Giai đoạn'],['tieuDe','Tiêu đề'],['noiDung','Nội dung công việc'],['ketQua','Kết quả thực hiện'],['khoKhan','Khó khăn'],['ngayCapNhat','Ngày cập nhật'],['nhanXet','Nhận xét giảng viên']],data.progress);
 sheet('Báo cáo thực tập',[['maSinhVien','MSSV'],['hoTen','Họ tên'],['tenDoanhNghiep','Doanh nghiệp'],['giangVienHuongDan','GVHD'],['dotThucTap','Đợt thực tập'],['tenBaoCao','Tên báo cáo'],['tenFile','Tên file'],['ngayNop','Ngày nộp'],['trangThaiBaoCao','Trạng thái'],['nhanXet','Nhận xét/Yêu cầu chỉnh sửa'],['ngayXuLy','Ngày xử lý']],data.reports.map(r=>({...r,trangThaiBaoCao:reportLabels[r.trangThaiBaoCao]||r.trangThaiBaoCao})));
 return book;
}
module.exports={build};