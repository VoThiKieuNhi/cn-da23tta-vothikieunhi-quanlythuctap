import { Link } from 'react-router-dom'
import StatusBadge from './StatusBadge'
import Icon, { DashboardEmpty } from './StudentDashboardIcon'
import DashboardFeaturedPeriods from './DashboardFeaturedPeriods'
import DashboardNotices from './DashboardNotices'
import { formatDate, internshipSteps } from '../utils/studentWorkspace'
import { dashboardPeriods } from '../utils/dashboardPeriods'
import { registrationText } from '../utils/periodTime'
import '../assets/css/student-dashboard-content.css'

function Panel({ title, icon, children, to, link = 'Xem chi tiết' }) {
  return <section className="sdh-panel"><header><h2><Icon name={icon} tone="blue" small />{title}</h2>{to && <Link to={to}>{link}<Icon name="arrow" /></Link>}</header>{children}</section>
}

const features = [
  { icon: 'calendar', tone: 'blue', title: 'Lịch thực tập & nhắc hạn', description: 'Theo dõi lịch thực tập và các thời hạn quan trọng.' },
  { icon: 'messages', tone: 'cyan', title: 'Trao đổi với giảng viên', description: 'Kết nối và trao đổi trực tiếp với giảng viên hướng dẫn.' },
  { icon: 'notebook', tone: 'purple', title: 'Nhật ký thực tập hằng tuần', description: 'Cập nhật công việc và xem nhận xét theo từng tuần.', to: '/student/progress' },
  { icon: 'star', tone: 'amber', title: 'Đánh giá doanh nghiệp', description: 'Chia sẻ trải nghiệm tại doanh nghiệp sau kỳ thực tập.' },
  { icon: 'folder', tone: 'cyan', title: 'Kho biểu mẫu & tài liệu', description: 'Tra cứu hướng dẫn và các biểu mẫu thực tập.' },
  { icon: 'headset', tone: 'blue', title: 'Trung tâm hỗ trợ', description: 'Giải đáp thắc mắc trong quá trình thực tập.' },
]

export default function StudentDashboardContent({ data, summary, onRetry }) {
  const registration = data.registration
  const current = summary.registrations?.find(item => String(item.id) === String(registration?.id))
  const steps = internshipSteps(data)
  const completed = steps.filter(step => step.done).length
  const openPeriods = summary.periods?.filter(period => period.trangThai === 'DANG_MO_DANG_KY') || []
  const period = openPeriods[0]
  const unknown = summary.loading || summary.error
  const periodDetail = period ? `${period.hocKy} · ${period.namHoc}` : 'Xem các đợt thực tập hiện có'
  const approvedReports = data.reports.filter(report => report.trangThai === 'DA_DUYET').length
  const cards = [
    { title: 'Cổng đăng ký', icon: 'calendar', tone: 'blue', to: 'internship-registration', value: unknown ? (summary.loading ? 'Đang tải…' : 'Chưa tải được') : openPeriods.length ? `${openPeriods.length} đợt đang mở` : 'Chưa có đợt mở', detail: periodDetail },
    { title: 'Hồ sơ của bạn', icon: 'document', tone: 'purple', to: 'profile', value: data.student.maSinhVien || 'Hồ sơ sinh viên', detail: [data.student.lop, data.student.nganh].filter(Boolean).join(' · ') || 'Xem và cập nhật thông tin cá nhân' },
    { title: 'Tiến độ thực tập', icon: 'chart', tone: 'green', to: 'progress', value: `${completed}/${steps.length} mốc`, detail: `${data.progress.length} cập nhật tiến độ`, progress: completed / steps.length * 100 },
    { title: 'Báo cáo thực tập', icon: 'report', tone: 'coral', to: 'reports', value: `${data.reports.length} báo cáo đã nộp`, detail: data.reports.length ? `${approvedReports} đã duyệt · ${data.reports.length - approvedReports} chưa duyệt` : 'Chưa có báo cáo', progress: data.reports.length ? approvedReports / data.reports.length * 100 : null },
  ]
  return <div className="sdh-content">
    {summary.error && <div className="dp2-warning" role="alert">Chưa tải được thống kê. <button onClick={onRetry}>Thử lại</button></div>}
    <div className="sdh-overview">{cards.map(card => <Link className="sdh-summary" to={`/student/${card.to}`} key={card.title}>
      <Icon name={card.icon} tone={card.tone} /><div className="sdh-summary-copy"><h2>{card.title}</h2><strong>{card.value}</strong><p>{card.detail}</p>{card.progress != null && <progress max="100" value={card.progress} aria-label={`${card.title}: ${card.detail}`} />}
        {card.to === 'internship-registration' && period && <small>{period.thoiGianMoDangKy && registrationText(period.thoiGianMoDangKy)}{period.thoiGianDongDangKy && ` – ${registrationText(period.thoiGianDongDangKy)}`}</small>}
      </div><Icon name="arrow" />
    </Link>)}</div>
    <div className="sdh-main-grid">
      <Panel title="Đăng ký thực tập" icon="building" to="/student/internship-registration">
        {registration ? <><div className="sdh-registration-status"><span>Trạng thái đăng ký</span><StatusBadge status={registration.trangThai} /></div><dl className="sdh-facts">{[
          ['Doanh nghiệp', registration.tenDoanhNghiep, 'office'],
          ['Vị trí thực tập', registration.viTriThucTap, 'document'],
          ['Cán bộ hướng dẫn', current?.canBoHuongDan || (summary.loading ? 'Đang tải…' : summary.error ? 'Chưa tải được' : 'Chưa có dữ liệu'), 'person'],
          ['Giảng viên hướng dẫn', data.lecturers.map(item => item.hoTen).join(', ') || 'Chưa phân công', 'graduate'],
          ['Thời gian thực tập', `${formatDate(registration.ngayBatDau)} – ${formatDate(registration.ngayKetThuc)}`, 'calendar'],
          ['Địa điểm', registration.diaChi, 'location'],
        ].map(([label, value, icon]) => <div key={label}><dt><Icon name={icon} />{label}</dt><dd>{value || 'Chưa có dữ liệu'}</dd></div>)}</dl></> : <DashboardEmpty title="Bạn chưa đăng ký thực tập">Chọn đợt đang mở để bắt đầu hành trình thực tập.</DashboardEmpty>}
        <Link className="sdh-button" to="/student/internship-registration"><Icon name="document" />{registration ? 'Xem hồ sơ đăng ký' : 'Đăng ký thực tập'}<Icon name="arrow" /></Link>
      </Panel>
      <Panel title="Tiến độ thực tập" icon="chart" to="/student/progress">
        {registration ? <ol className="sdh-timeline">{steps.map(step => <li key={step.label} className={step.done ? 'is-complete' : ''}><span className="sdh-step-icon"><Icon name={step.done ? 'check' : 'circle'} /></span><div><strong>{step.label}</strong><small>{step.note}</small><span className="sdh-step-state">{step.done ? 'Đã ghi nhận' : 'Chưa ghi nhận'}</span></div></li>)}</ol> : <DashboardEmpty kind="progress" title="Chưa có tiến độ thực tập">Lộ trình sẽ xuất hiện khi bạn có đăng ký thực tập.</DashboardEmpty>}
      </Panel>
      <div className="sdh-stack"><Panel title="Báo cáo gần đây" icon="pdf" to="/student/reports" link="Xem tất cả">
        {data.reports.length ? <ul className="sdh-reports">{data.reports.slice(0, 3).map(report => <li key={report.id}><Icon name={/\.pdf$/i.test(report.tenFile || '') ? 'pdf' : 'document'} tone="coral" small /><div><Link to="/student/reports">{report.tenBaoCao}</Link><small>Nộp ngày {formatDate(report.ngayNop)}</small><StatusBadge status={report.trangThai} /></div></li>)}</ul> : <DashboardEmpty title="Chưa có báo cáo">Báo cáo đã nộp và kết quả xét duyệt sẽ hiển thị tại đây.</DashboardEmpty>}
      </Panel><Panel title="Tài liệu & biểu mẫu" icon="book"><p className="sdh-muted">Hướng dẫn và biểu mẫu dành cho kỳ thực tập.</p><span className="sdh-proposed">Đề xuất · Chưa khả dụng</span></Panel>
      <Panel title="Thao tác nhanh" icon="folder"><div className="sdh-quick-links">{[['progress', 'Cập nhật tiến độ', 'chart'], ['reports', 'Nộp báo cáo', 'report'], ['evaluation', 'Xem kết quả', 'graduate']].map(([route, label, icon]) => <Link key={route} to={`/student/${route}`}><Icon name={icon} />{label}<Icon name="arrow" /></Link>)}</div></Panel></div>
    </div>
    <Panel title="Chức năng bổ sung & đề xuất" icon="folder"><div className="sdh-features">{features.map(feature => <article className="sdh-feature" key={feature.title}><div className="sdh-feature-top"><Icon name={feature.icon} tone={feature.tone} /><span className={feature.to ? 'sdh-available' : 'sdh-proposed'}>{feature.to ? 'Khả dụng' : 'Đề xuất'}</span></div><h3>{feature.title}</h3><p>{feature.description}</p>{feature.to ? <Link className="sdh-button" to={feature.to}>Truy cập<Icon name="arrow" /></Link> : <span className="sdh-unavailable">Chưa khả dụng</span>}</article>)}</div></Panel>
    <div className="sdh-bottom-grid"><Panel title="Đợt thực tập nổi bật" icon="calendar"><DashboardFeaturedPeriods periods={dashboardPeriods(summary.periods, summary.registrations)} loading={summary.loading} error={summary.error} /></Panel><Panel title="Thông báo mới" icon="bell"><DashboardNotices data={data} /></Panel></div>
  </div>
}
