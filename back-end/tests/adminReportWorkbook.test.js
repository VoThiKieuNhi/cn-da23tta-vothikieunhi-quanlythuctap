const {test}=require('node:test'),assert=require('node:assert/strict');
const {build}=require('../src/services/adminReportWorkbook');
test('workbook keeps unevaluated students, separate report labels and all seven styled sheets',async()=>{
 const data={overview:{tongSinhVien:1,daPhanCong:1},options:{periods:[{id:'2',hocKy:'HK1',namHoc:'2026'}],majors:[]},students:[{maSinhVien:'110123033',email:'student@test',soDienThoai:'0900000001',trangThai:'DA_DUYET',trangThaiBaoCao:'DA_DUYET',evaluationId:null}],companies:[],lecturers:[{soPhanCong:3,capacityThucTe:10}],progress:[],reports:[{tenFile:'report.pdf',trangThaiBaoCao:'DA_DUYET'}]};
 const book=build(data,{dotThucTapId:'2'}),bytes=await book.xlsx.writeBuffer(),loaded=new(require('exceljs').Workbook)();await loaded.xlsx.load(bytes);
 assert.equal(loaded.worksheets.length,7);
 const s=loaded.getWorksheet('Sinh viên thực tập'),headers=s.getRow(4).values;
 const value=label=>s.getCell(5,headers.indexOf(label)).value;
 assert.equal(value('Trạng thái báo cáo'),'Đã duyệt');assert.equal(value('Trạng thái đánh giá'),'Chưa đánh giá');assert.equal(value('Điểm tổng'),null);assert.equal(value('Số điện thoại'),'0900000001');
 assert.match(s.getCell(2,1).value,/HK1/);
 for(const sheet of loaded.worksheets){assert.equal(sheet.getCell(4,1).font.name,'Times New Roman');assert.ok(sheet.getCell(4,1).alignment.wrapText);assert.equal(sheet.views[0].ySplit,sheet.name==='Tổng quan'?23:4);assert.ok(sheet.autoFilter);}
 assert.equal(loaded.getWorksheet('Kết quả đánh giá').rowCount,5);
 assert.ok(!JSON.stringify(loaded.model).includes('duong_dan_file'));
});

test('sizes all rows, wraps long content and keeps identifiers and scores intact',async()=>{
 const students=Array.from({length:301},(_,i)=>({maSinhVien:String(110123000+i),hoTen:'An',evaluationId:null}));
 students[300]={...students[300],hoTen:'Nguyễn Trần Hoàng Minh Anh',nhanXet:'Nhận xét đầy đủ. '.repeat(40),evaluationId:1,diemTong:0};
 const book=build({overview:{},options:{periods:[],majors:[]},students,companies:[],lecturers:[],progress:[],reports:[]});
 const s=book.getWorksheet('Kết quả đánh giá');
 assert.ok(s.getColumn(3).width>22);assert.equal(s.getCell(305,2).alignment.wrapText,false);
 assert.equal(s.getCell(305,11).value,0);assert.equal(s.getCell(305,11).numFmt,'0.00');
 assert.ok(s.getRow(305).height>22);assert.equal(s.getCell(305,12).value,students[300].nhanXet);
 assert.equal(s.getCell(1,1).font.size,16);assert.equal(s.getRow(3).height,8);
 const o=book.getWorksheet('Tổng quan');assert.equal(o.columnCount,8);assert.equal(o.getCell(24,2).value,students[300].maSinhVien);assert.equal(o.getCell(24,7).value,0);
});
