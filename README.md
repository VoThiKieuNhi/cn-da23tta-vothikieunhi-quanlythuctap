# Hệ thống quản lý thực tập – Đại học Trà Vinh

React/Vite, Bootstrap 5, Inter/Poppins; Express, PostgreSQL 17, JWT, bcryptjs, Multer. Bốn vai trò: ADMIN, SINH_VIEN, GIANG_VIEN và MENTOR. Hệ thống có danh mục, đăng ký, duyệt, phân công, tiến độ, báo cáo, đánh giá và thống kê Excel.

## Môi trường và database

- Node.js 22.12+; đã kiểm tra bằng Node 24. PostgreSQL 17.
- Database hiện tại: `quan_ly_thuc_tap`. Không tạo lại database đang có.
- `back-end/database_backup.sql` là snapshot dữ liệu cục bộ và không được phân phối trong repository. Không dùng snapshot này trên production hoặc đưa dữ liệu/tài khoản bên trong lên GitHub nếu chưa rà soát và khử danh tính.
- Cài PostgreSQL 17, tạo database trống `quan_ly_thuc_tap` (chỉ tạo khi chưa tồn tại), rồi khôi phục schema-only snapshot từ thư mục gốc:
  ```powershell
  createdb -U postgres quan_ly_thuc_tap
  psql -U postgres -d quan_ly_thuc_tap -v ON_ERROR_STOP=1 -f back-end/schema.cloud.sql
  ```
  Có thể dùng pgAdmin: chọn database trống, mở Query Tool, nạp `back-end/schema.cloud.sql` và chạy. File này chỉ khôi phục cấu trúc, không chứa tài khoản, dữ liệu nghiệp vụ hoặc file tải lên. Với database trống cần dữ liệu minh họa, chỉ chạy quy trình seed trên database thử nghiệm riêng theo `README_DEMO.md` và `back-end/seeds/INTEGRATION.md`.
- Thư mục `back-end/migrations` có 25 file được đánh số đến `025`. Migration `006_proposed_audit_constraints.sql` là đề xuất cần rà soát riêng, không tự chạy cùng các migration đã áp dụng. Hãy sao lưu và kiểm tra trạng thái database trước khi áp dụng migration lên database đang dùng. Migration `024_default_company_mentor.sql` hỗ trợ tự liên kết cán bộ mặc định của doanh nghiệp khi Admin duyệt đăng ký; doanh nghiệp có nhiều tài khoản hoạt động cần Admin chọn cán bộ mặc định trong trang quản lý doanh nghiệp. Migration `025_mentor_company_integrity.sql` thêm khóa ngoại ghép và trigger để bảo đảm cán bộ được liên kết thuộc đúng doanh nghiệp và là tài khoản Mentor đang hoạt động. `schema.cloud.sql` là schema hiện tại để dựng database mới.

## Cấu hình

Chỉ sao chép `back-end/.env.example` thành `back-end/.env` khi chưa tồn tại, không ghi đè cấu hình đang dùng. Điền thông tin kết nối PostgreSQL và tự tạo `JWT_SECRET` ngẫu nhiên ít nhất 32 ký tự; không dùng giá trị ví dụ cho website công khai.

Backend: `PORT=5000`, `DB_HOST`, `DB_PORT=5432`, `DB_NAME=quan_ly_thuc_tap`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET` ngẫu nhiên ít nhất 32 ký tự. `JWT_EXPIRES_IN` mặc định 8h. `CLIENT_ORIGIN` là origin frontend. Không đưa secret thật vào Git.

Frontend: sao chép `front-end/.env.example` thành `front-end/.env` nếu cần, đặt `VITE_API_URL=http://localhost:5000/api`, rồi khởi động lại Vite. Development cho phép localhost/127.0.0.1 tại 5173 và 5174.

## Chạy

Terminal backend:
```powershell
cd D:\HTQL_ThucTap\back-end
npm.cmd ci
npm.cmd run dev
```

Terminal frontend:
```powershell
cd D:\HTQL_ThucTap\front-end
npm.cmd ci
npm.cmd run dev
```

Mở URL Vite in ra. API health: `http://localhost:5000/api/health` và `/api/health/database`.

## Danh mục và tài khoản

Trong `back-end`, `npm.cmd run import-tvu-reference` import danh mục xác minh, có thể chạy lại, không tạo tài khoản giảng viên hàng loạt. Xem `seeds/INTEGRATION.md`.

Đặt `ADMIN_EMAIL` miền `@tvu.edu.vn`, `ADMIN_PASSWORD` ít nhất 8 ký tự trong `.env` riêng; chạy `npm.cmd run tao-admin`. Không sửa tài khoản đã tồn tại. Chỉ khi chủ động cần reset mật khẩu mới chạy `npm.cmd run dat-lai-mat-khau-admin`.

Không lưu email đăng nhập, mật khẩu hoặc danh sách tài khoản cụ thể trong tài liệu công khai của repository. Tài khoản demo phụ thuộc database được cấp/seed tại máy; quản lý thông tin đăng nhập trong tài liệu riêng ngoài repository. Các địa chỉ email dùng cho dữ liệu mô phỏng không được gửi thư thật.

## Kiểm tra

```powershell
cd D:\HTQL_ThucTap\back-end
node --test
node scripts/checkAdminReports.js
cd ..\front-end
npm.cmd run lint
npm.cmd run build
```

Unit/API tests dùng DB mô phỏng; không ghi dữ liệu nghiệp vụ thật. Script checkAdminReports đọc DB thật để kiểm tra quyền, bộ lọc và Excel; cần Admin hoạt động. Không in secret/token.

## Demo và triển khai

- Admin: `/admin/dashboard`, `/admin/students`, `/admin/lecturers`, `/admin/companies`, `/admin/internship-periods`, `/admin/registrations`, `/admin/assignments`, `/admin/reports`.
- Sinh viên: `/student/dashboard`, `/student/internship-registration`, `/student/progress`, `/student/reports`, `/student/evaluation`.
- Giảng viên: `/lecturer/students`, `/lecturer/students/:registrationId/progress`, `/lecturer/reports`, `/lecturer/evaluations`; dashboard redirect về students.
- Vite dev/preview hỗ trợ SPA fallback. Khi đưa dist lên server khác, rewrite URL frontend về index.html, không rewrite `/api` hoặc asset thiếu. Nếu không cấu hình, refresh đường dẫn sâu có thể 404.
- Backup `uploads/reports` cùng database. Không public thư mục uploads; tải báo cáo qua API có xác thực.
- Giờ nghiệp vụ Asia/Ho_Chi_Minh. Không sửa đồng hồ hoặc dữ liệu để ép luồng demo.

Checklist: [docs/DEMO_CHECKLIST.md](docs/DEMO_CHECKLIST.md). Báo cáo rà soát: [docs/AUDIT_2026-10-05.md](docs/AUDIT_2026-10-05.md).
