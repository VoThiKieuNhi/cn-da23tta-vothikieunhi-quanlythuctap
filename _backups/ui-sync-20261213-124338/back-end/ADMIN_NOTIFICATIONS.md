# Thông báo Admin

Thông báo là danh sách công việc còn cần xử lý, tổng hợp từ dữ liệu thật mỗi lần GET. Không lưu bản sao nội dung và không tạo thông báo tiến độ/báo cáo/điểm số. Khi trạng thái công việc thay đổi, thông báo không còn xuất hiện.

- `PENDING_REGISTRATION`: gộp số đăng ký `CHO_DUYET` → `/admin/registrations`.
- `UNASSIGNED_STUDENT`: gộp số đăng ký `DA_DUYET`, không có phân công → `/admin/assignments`.
- `INTERNSHIP_PERIOD_CLOSING`: đã mở cổng, chưa đóng, còn tối đa 72 giờ → `/admin/internship-periods`. Giờ hiển thị Việt Nam.

Migration `migrations/008_admin_notification_reads.sql` tạo bảng `thong_bao_admin_da_doc`. Chạy SQL này trên database cấu hình trước khi khởi động backend mới. Đã áp dụng trên database local. Migration không sửa bảng nghiệp vụ.

Khóa chính `(nguoi_dung_id, loai, tham_chieu_id)` lưu trạng thái đọc riêng từng Admin và chống trùng. Trạng thái đọc tồn tại sau reload/login. Nếu cùng công việc được mở lại, khóa cũ vẫn được coi là đã đọc; đây không phải lịch sử sự kiện/audit log.

API yêu cầu JWT và role ADMIN:

Response GET/PATCH: `{ "unreadCount": 0, "items": [] }` khi không có công việc. Danh sách rỗng vẫn trả 200. Sau khi thêm route phải restart backend; tiến trình cũ chưa nạp route trả `404 Cannot GET /api/admin/notifications`.

```
GET   /api/admin/notifications
PATCH /api/admin/notifications/:id/read
PATCH /api/admin/notifications/read-all
```

ID có dạng `REGISTRATION_PENDING:123`. PATCH chỉ áp dụng công việc đang tồn tại; ID đã hết hiệu lực trả 404. Mark-all sử dụng một câu SQL để ghi nhận tập công việc tại thời điểm gọi. Công việc mới phát sinh sau đó vẫn chưa đọc.

Frontend tải khi mount, focus và mỗi 60 giây, hiển thị badge tối đa `99+`. Không dùng WebSocket. Dropdown rộng 400px, có giới hạn chiều cao/scroll và bố trí riêng cho mobile.

Kiểm thử PowerShell trong `back-end`:

```powershell
$env:TEST_NOTIFICATION_DB='1'
npm.cmd test
Remove-Item Env:TEST_NOTIFICATION_DB
```

Test tích hợp dùng PostgreSQL cấu hình trong `.env`, bảng TEMP trong transaction và luôn rollback. Không ghi fixture vào bảng nghiệp vụ thật. Nếu không bật biến trên, test tích hợp được skip để bộ test thông thường không bắt buộc PostgreSQL.

Đã kiểm tra component trên trình duyệt với adapter API giả lập chỉ trong phiên test: badge, mở/đóng dropdown, ba đường điều hướng, mark-one và mark-all. Backend kiểm tra riêng bằng HTTP/PostgreSQL thật. Không lưu dữ liệu giả vào frontend sản phẩm.

## Cập nhật 14/11/2026

- Bổ sung LECTURER_CAPACITY: đếm phân công riêng từng giảng viên + đợt, từ 10 trở lên. Đây là thông tin, không cộng badge và không ghi read-state.
- Badge chỉ đếm đăng ký chờ duyệt/chưa phân công chưa đọc. Read-state cũ vẫn được dùng cho từng đăng ký; ID nhóm kết thúc bằng :all. Mark nhóm chỉ ghi nhận công việc hiện có.
- Mốc đóng phải lớn hơn NOW(), còn tối đa 72 giờ, dùng statusSql hiện có.
- Không tạo thêm bảng hay migration trong lần cập nhật này.
- Chẩn đoán thực tế: port 5000 trả health Personal Finance Management API is running. Cần dừng backend PFM trước khi chạy backend HTQL trên port 5000. Không thay VITE_API_URL để che việc chạy nhầm project.
- Backend HTQL khởi tạo riêng để kiểm tra: login Admin 200, notifications 200, unreadCount 0 và một item Điểm Hạnh đủ 10/10 ở đợt 2. Không có việc chờ duyệt/chưa phân công tại lúc kiểm tra.
