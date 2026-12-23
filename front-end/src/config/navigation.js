// Cấu hình điều hướng theo vai trò. Quyền truy cập vẫn do ProtectedRoute và API backend quyết định.
export const adminNav = {
  key: 'admin', home: '/admin/dashboard', space: 'Không gian quản trị', spaceIcon: 'shield-check',
  menu: [
    { title: 'Tổng quan', items: [{ to: '/admin/dashboard', label: 'Tổng quan', icon: 'grid-1x2' }] },
    { title: 'Tổ chức thực tập', items: [
      { to: '/admin/internship-periods', label: 'Đợt thực tập', icon: 'calendar3' },
      { to: '/admin/registrations', label: 'Duyệt đăng ký', icon: 'clipboard-check' },
      { to: '/admin/assignments', label: 'Phân công giảng viên', icon: 'person-lines-fill' },
    ] },
    { title: 'Danh mục', items: [
      { to: '/admin/students', label: 'Sinh viên', icon: 'people' },
      { to: '/admin/lecturers', label: 'Giảng viên', icon: 'person-video3' },
      { to: '/admin/companies', label: 'Doanh nghiệp', icon: 'buildings' },
    ] },
    { title: 'Quản lý kết quả đánh giá', items: [{ to: '/admin/evaluations', label: 'Kết quả & công bố', icon: 'award' }] },
    { title: 'Quản lý văn bản & biểu mẫu', items: [{ to: '/admin/documents', label: 'Biểu mẫu & hồ sơ', icon: 'folder2-open' }] },
    { title: 'Báo cáo thống kê', items: [{ to: '/admin/reports', label: 'Báo cáo thống kê', icon: 'bar-chart-line' }] },
    { title: 'Hỗ trợ tài khoản', items: [{ to: '/admin/password-reset-requests', label: 'Yêu cầu quên mật khẩu', icon: 'key' }] },
  ],
}

export const studentNav = {
  key: 'student', home: '/student/dashboard', space: 'Không gian sinh viên', spaceIcon: 'mortarboard',
  menu: [
    { title: 'Tổng quan', items: [{ to: '/student/dashboard', label: 'Trang chủ', icon: 'grid-1x2' }] },
    { title: 'Hành trình thực tập', items: [
      { to: '/student/internship-registration', label: 'Đăng ký thực tập', icon: 'clipboard-check' },
      { to: '/student/progress', label: 'Tiến độ thực tập', icon: 'graph-up' },
      { to: '/student/reports', label: 'Báo cáo thực tập', icon: 'file-earmark-text' },
      { to: '/student/evaluation', label: 'Kết quả đánh giá', icon: 'award' },
    ] },
    { title: 'Hỗ trợ', items: [
      { to: '/student/documents', label: 'Thủ tục & biểu mẫu', icon: 'folder2-open' },
      { to: '/student/profile', label: 'Hồ sơ cá nhân', icon: 'person-circle' },
    ] },
  ],
}

export const lecturerNav = {
  key: 'lecturer', home: '/lecturer/dashboard', space: 'Không gian giảng viên', spaceIcon: 'mortarboard',
  detailCrumbs: [['/lecturer/students/:registrationId/progress', 'Chi tiết tiến độ']],
  menu: [
    { title: 'Tổng quan', items: [{ to: '/lecturer/dashboard', label: 'Tổng quan', icon: 'grid-1x2' }] },
    { title: 'Hướng dẫn thực tập', items: [
      { to: '/lecturer/students', label: 'Sinh viên hướng dẫn', icon: 'people' },
      { to: '/lecturer/reports', label: 'Báo cáo thực tập', icon: 'file-earmark-text' },
      { to: '/lecturer/evaluations', label: 'Đánh giá thực tập', icon: 'award' },
    ] },
  ],
}

export const mentorNav = {
  key: 'mentor', home: '/mentor/dashboard', space: 'Không gian doanh nghiệp', spaceIcon: 'buildings',
  detailCrumbs: [['/mentor/students/:registrationId/progress', 'Tiến độ thực tập'], ['/mentor/students/:registrationId/evaluation', 'Đánh giá thực tập']],
  menu: [
    { title: 'Tổng quan', items: [{ to: '/mentor/dashboard', label: 'Tổng quan', icon: 'grid-1x2' }] },
    { title: 'Hướng dẫn sinh viên', items: [{ to: '/mentor/students', label: 'Sinh viên được giao', icon: 'people' }] },
  ],
}
