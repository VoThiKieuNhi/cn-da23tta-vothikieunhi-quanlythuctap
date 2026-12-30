# Tài khoản dùng khi trình diễn

Tệp này cố ý không chứa họ tên, MSSV, mã giảng viên, email đăng nhập hoặc mật khẩu. Danh sách đó phải được tạo từ database được phép dùng cho buổi demo và lưu riêng ngoài repository.

## Chuẩn bị

1. Chỉ dùng database demo tách biệt; không seed hoặc đổi mật khẩu trên database đang sử dụng.
2. Kiểm tra tài khoản còn tồn tại, đang hoạt động và vai trò trong `nguoi_dung` khớp hồ sơ tương ứng.
3. Xác minh mật khẩu bằng đăng nhập thử trên môi trường demo sau khi đã xác định chắc chắn mật khẩu; không thử mật khẩu đoán vì có thể kích hoạt khóa tài khoản.
4. Ghi thông tin đăng nhập đã xác minh vào password manager hoặc tài liệu lưu ngoài repository.
5. Không chụp, gửi hoặc đưa tài liệu chứa credentials lên GitHub.

## Bốn vai trò cần chuẩn bị

| Vai trò | Khu vực cần trình diễn |
|---|---|
| Quản trị viên | Đợt thực tập, danh mục, duyệt đăng ký, phân công, tài liệu, đánh giá/công bố, thông báo và báo cáo Excel |
| Sinh viên | Đăng ký, tiến độ, hồ sơ, báo cáo và kết quả đã công bố |
| Giảng viên hướng dẫn | Danh sách được phân công, nhận xét tiến độ, xử lý báo cáo và đánh giá |
| Cán bộ doanh nghiệp | Sinh viên thuộc doanh nghiệp, nhận xét tiến độ và gửi đánh giá |

Trước khi demo, kiểm tra dữ liệu và trạng thái trong PostgreSQL/API. Không dùng thông tin hiển thị tĩnh để khẳng định một tài khoản hoặc hồ sơ đã được xác minh.
