export function workspaceNotices(data) {
  if (!data) return []
  return [
    ...(data.registration?.trangThaiKiemDuyet === 'CAN_BO_SUNG' ? [{ key: `registration-review-${data.registration.id}`, title: 'Hồ sơ đăng ký cần bổ sung', text: data.registration.lyDoKiemDuyet || 'Vui lòng mở trang đăng ký thực tập để xem hướng dẫn.', path: 'internship-registration', icon: 'clipboard-check' }] : []),
    ...(data.registration?.trangThaiKiemDuyet === 'TU_CHOI' || data.registration?.trangThai === 'TU_CHOI' ? [{ key: `registration-rejected-${data.registration.id}`, title: 'Hồ sơ đăng ký đã bị từ chối', text: data.registration.lyDoKiemDuyet || data.registration.lyDoTuChoi || 'Mở trang đăng ký để xem chi tiết.', path: 'internship-registration', icon: 'x-circle' }] : []),
    ...data.evaluations.map(item => ({ key: `evaluation-${item.id}`, title: 'Đã có kết quả đánh giá', text: item.nhanXet, path: 'evaluation', icon: 'award' })),
    ...data.reports.filter(item => ['CAN_CHINH_SUA', 'DA_DUYET'].includes(item.trangThai)).map(item => ({ key: `report-${item.id}`, title: item.trangThai === 'DA_DUYET' ? 'Báo cáo đã được duyệt' : 'Báo cáo cần chỉnh sửa', text: item.tenBaoCao, path: 'reports', icon: 'file-earmark-text' })),
    ...data.progress.filter(item => item.nhanXetGiangVien?.trim()).map(item => ({ key: `progress-${item.id}`, title: `Nhận xét tiến độ tuần ${item.soTuan}`, text: item.nhanXetGiangVien, path: 'progress', icon: 'chat-left-text' })),
  ]
}
