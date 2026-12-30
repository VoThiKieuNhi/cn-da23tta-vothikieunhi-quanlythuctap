# Dữ liệu kiểm thử hệ thống

Các hồ sơ sinh viên, giảng viên, cán bộ hướng dẫn, đăng ký, tiến độ, báo cáo, đánh giá và thông báo được tạo để phát triển và kiểm thử đồ án. Chúng không phải hồ sơ thực tế, không xác nhận quan hệ hợp tác với doanh nghiệp và không chứng minh sinh viên đã tham gia thực tập.

Thông tin doanh nghiệp trong danh mục được tách riêng khỏi tài khoản đăng nhập của cán bộ hướng dẫn. Email cán bộ dùng miền dành riêng cho thử nghiệm `mentor.example.test`; đây không phải địa chỉ liên hệ của nhân viên hay doanh nghiệp.

## Quản lý thông tin đăng nhập

Các tài khoản thử nghiệm tuân theo chính sách khởi tạo của hệ thống và mật khẩu chỉ được lưu dạng bcrypt hash. Tài liệu công khai này không liệt kê email, mã định danh hoặc mật khẩu đăng nhập. Ghi thông tin tài khoản đã xác minh vào tài liệu riêng ngoài repository; không dùng các chính sách khởi tạo làm mật khẩu cho website công khai.

Seed dữ liệu không in mật khẩu hoặc hash ra terminal và không cập nhật tài khoản Admin hiện có.

## Seed và xác minh

Chỉ chạy các lệnh sau trên database kiểm thử đã được sao lưu. Seed không được gọi khi backend khởi động.

```powershell
cd D:\HTQL_ThucTap\back-end
npm.cmd run seed:realistic-data -- --dry-run
npm.cmd run seed:realistic-data
npm.cmd run refresh:realistic-data -- --dry-run
npm.cmd run verify:realistic-data
```

`refresh:realistic-data` chỉ cập nhật các bản ghi mẫu đã nhận diện được bằng mã hồ sơ và email; lệnh giữ nguyên ID, liên kết nghiệp vụ và hash mật khẩu. Nếu không nhận diện đủ dữ liệu hoặc phát hiện xung đột, transaction sẽ rollback. Không dùng seed/refresh trên dữ liệu nghiệp vụ đang sử dụng.

## Trước khi trình diễn

Chạy backend test và frontend lint/build. Dùng tài khoản được cấp trong môi trường thử nghiệm; không đưa mật khẩu vào tài liệu công khai hoặc ảnh chụp giao diện. Các liên kết, trạng thái và kết quả phải được kiểm chứng từ PostgreSQL/API, không suy ra từ dữ liệu hiển thị tĩnh.
