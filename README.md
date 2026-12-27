# Hệ thống quản lý thực tập – Đại học Trà Vinh

React/Vite, Bootstrap 5, Inter/Poppins; Express, PostgreSQL 17, JWT, bcryptjs, Multer. Bốn vai trò: ADMIN, SINH_VIEN, GIANG_VIEN và MENTOR. Hệ thống có danh mục, đăng ký, duyệt, phân công, tiến độ, báo cáo, đánh giá và thống kê Excel.

## Môi trường và database

- Node.js 22.12+; đã kiểm tra bằng Node 24. PostgreSQL 17.
- Database hiện tại: `quan_ly_thuc_tap`. Không tạo lại database đang có.
- Repository có `back-end/database_backup.sql`: snapshot PostgreSQL đầy đủ, đã khử danh tính và thông tin liên hệ cá nhân, dành cho môi trường demo. Các tài khoản trong snapshot dùng mật khẩu demo chung được ghi bên dưới; không dùng snapshot này làm dữ liệu production.
- Cài PostgreSQL 17, tạo database trống `quan_ly_thuc_tap` (chỉ tạo khi chưa tồn tại), rồi khôi phục snapshot từ thư mục gốc:
  ```powershell
  createdb -U postgres quan_ly_thuc_tap
  psql -U postgres -d quan_ly_thuc_tap -v ON_ERROR_STOP=1 -f back-end/database_backup.sql
  ```
  Có thể dùng pgAdmin: chọn database trống, mở Query Tool, nạp `back-end/database_backup.sql` và chạy. Snapshot đã có schema cùng dữ liệu mẫu; không chạy lại seed hoặc migration trên database vừa restore.
  Snapshot chỉ chứa metadata file minh họa, không đóng gói tệp tải lên riêng. Dùng `npm.cmd run seed:reference-forms` sau khi cấu hình backend nếu cần tạo lại 11 file biểu mẫu demo; báo cáo/đính kèm minh họa cần được tải lên lại để thử tải xuống.
- `back-end/schema.cloud.sql` là schema-only snapshot, không chứa dữ liệu và không thay cho snapshot demo đầy đủ. Có 22 migration tăng dần trong `back-end/migrations`; hãy sao lưu database trước khi áp dụng migration lên database đang sử dụng và kiểm tra trạng thái hiện tại trước khi chạy. Migration 006 kiểm tra ràng buộc theo dữ liệu lịch sử, cần rà soát trước khi chạy.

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

Tài khoản trong `database_backup.sql` là dữ liệu tổng hợp phục vụ demo. Một tài khoản mẫu cho mỗi vai trò:

| Vai trò | Email đăng nhập |
|---|---|
| Quản trị viên | `demo.admin.0001@tvu.edu.vn` |
| Sinh viên | `demo.student.0002@st.tvu.edu.vn` |
| Giảng viên | `demo.lecturer.0003@tvu.edu.vn` |
| Cán bộ doanh nghiệp | `demo.mentor.0047@example.invalid` |

Mật khẩu demo chung: `Demo@2026`. Không có seed demo tự động; chỉ snapshot SQL này chứa các tài khoản trên. Thông báo email đến các địa chỉ demo không được gửi đi.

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
