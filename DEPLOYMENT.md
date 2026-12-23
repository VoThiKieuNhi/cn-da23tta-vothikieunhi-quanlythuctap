# Triển khai demo công khai

Tệp này hướng dẫn tạo môi trường cloud mới. Không kết nối hay ghi dữ liệu vào PostgreSQL local. `back-end/schema.cloud.sql` là schema-only dump; nó không chứa hàng dữ liệu, mật khẩu tài khoản hay file upload. Không import backup database local lên cloud.

## Giới hạn gói miễn phí

Render Free sẽ ngủ sau 15 phút không hoạt động và file trên filesystem bị mất khi restart/redeploy. PostgreSQL Free của Render hết hạn sau 30 ngày. Vì vậy cấu hình này dùng Render cho API, Vercel cho frontend, và một project Supabase riêng cho PostgreSQL cùng bucket Storage riêng tư. Supabase Free có hạn mức dung lượng và có thể tạm dừng project không hoạt động; hãy kiểm tra bảng giá/usage trước khi dùng cho demo dài ngày. Không dùng cấu hình miễn phí cho hồ sơ thực tế hoặc dữ liệu cần SLA/backup.

## 1. Tạo database và kho file cloud

1. Tạo project Supabase mới, đặt mật khẩu database riêng, lưu nó trong password manager. Không dùng hoặc import database local.
2. Mở SQL Editor, chạy nội dung `back-end/schema.cloud.sql`. Đây là schema hiện tại không có dữ liệu.
3. Từ terminal trong `back-end`, đặt tạm `HOSTED_DEMO_SEED=true` và `DATABASE_URL` cloud, rồi chạy `npm run seed:public-reference`. Script chỉ lấy danh mục ngành/lớp/quy tắc MSSV; nó cố ý bỏ qua danh mục tên giảng viên và không nhập tài khoản.
4. Trong Storage, tạo bucket `internship-files`, đặt **Private**, giới hạn file 10 MB. Cho phép PDF, DOC, DOCX, JPG, JPEG và PNG. Không cấp service-role key cho frontend.
5. Sao chép connection string PostgreSQL dạng **Session pooler / IPv4** từ Supabase Connect. Chọn connection string có `sslmode=require`; không dán chuỗi này vào chat hoặc Git.

## 2. Deploy backend trên Render

1. Đưa thay đổi đã rà soát lên repository GitHub riêng tư hoặc công khai theo lựa chọn của bạn; `.env`, backup, uploads và local demo manifest không được đưa vào commit.
2. Render Dashboard → **New → Blueprint** → chọn repository có `render.yaml`. Nếu tạo Web Service thủ công, Root Directory `back-end`, Build `npm ci`, Start `npm start`, Health Check `/api/health/database`.
3. Trong Environment của service, đặt `DATABASE_URL` bằng session-pooler URL, `DATABASE_SSL=true`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_STORAGE_BUCKET=internship-files`, `NODE_ENV=production`, `JWT_SECRET` (Render generate secret ngẫu nhiên) và `JWT_EXPIRES_IN=8h`.
4. Đặt `FRONTEND_URL` đúng origin Vercel, ví dụ `https://ten-du-an.vercel.app` (không có dấu `/` cuối). Các origin bổ sung, nếu thực sự cần, nhập dạng danh sách chính xác phân cách dấu phẩy ở `FRONTEND_URLS`; không dùng wildcard.
5. Deploy và xác nhận `https://<service>.onrender.com/api/health/database` trả `{"success":true,"status":"ok"}`. Không đăng API key hoặc connection string vào log/chat.

## 3. Deploy frontend trên Vercel

1. Vercel → **Add New → Project** → import cùng repository.
2. Project Settings → Root Directory `front-end`; Framework Vite; Install `npm install` (hoặc `npm ci` nếu lockfile được nhận diện), Build `npm run build`, Output `dist`.
3. Environment Variables → thêm `VITE_API_URL=https://<service>.onrender.com/api` cho Production (và Preview nếu dùng). Đây là URL công khai, không phải bí mật.
4. Deploy. `front-end/vercel.json` bật SPA fallback cho các đường dẫn React như `/login` và dashboard.
5. Sau khi có URL Vercel, cập nhật `FRONTEND_URL` ở Render rồi redeploy backend. Kiểm tra preflight/CORS và thử đăng nhập.

## 4. Chỉ tạo dữ liệu thử nghiệm

Cloud database mới không có tài khoản sẵn. Trong PowerShell, chạy `.scripts\create-hosted-admin.ps1` từ thư mục `back-end`; script hỏi connection string và mật khẩu ở chế độ không hiển thị, chặn localhost và yêu cầu xác nhận host. Dùng email Admin cloud riêng và không dùng mật khẩu Admin local. Script không ghi credentials ra file hoặc log.

Chỉ sau khi tài khoản Admin cloud và schema đã sẵn sàng, chạy `.scripts\seed-hosted-demo.ps1` từ thư mục `back-end`. Script yêu cầu nhập connection string/service key không hiển thị, kiểm tra host không phải localhost và yêu cầu xác nhận. Nó chỉ seed catalog ngành/lớp, bộ dữ liệu mô phỏng và 11 biểu mẫu tham khảo; không dùng backup local hoặc export bảng người dùng. Mọi tài khoản cloud được tạo mới, không tái sử dụng tài khoản cá nhân/thủ công. File upload đi qua bucket private và API kiểm tra quyền trước khi trả file.

## 5. Kiểm tra sau deploy

- Mở landing page và `/login` trên điện thoại lẫn laptop; đảm bảo không có password gate bổ sung.
- Đăng nhập bằng từng vai trò demo, xác minh role routing và giới hạn sai mật khẩu.
- Thử upload/download một PDF/DOCX thử nghiệm và kiểm tra tên tiếng Việt; xác minh file vẫn còn sau một lần redeploy.
- Xác minh không có thông tin cá nhân thật, `.env`, JWT secret, DB URL hoặc service-role key trong repository và bundle frontend.
- Theo dõi hạn mức storage/database và lưu ý dịch vụ miễn phí có thể ngủ/tạm dừng.
