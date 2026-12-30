import { Link } from 'react-router-dom'
import StatusBadge from './StatusBadge'
import DashboardFeaturedPeriods from './DashboardFeaturedPeriods'
import DashboardNotices from './DashboardNotices'
import QuickLinks from './dashboard/QuickLinks'
import { Button, EmptyState, Icon, Panel, ProgressRing, StatCard, StatGrid, Timeline } from './ui'
import { formatDate, internshipSteps } from '../utils/studentWorkspace'
import { dashboardPeriods } from '../utils/dashboardPeriods'
import { registrationText } from '../utils/periodTime'

function Meter({ value, label, done }) {
  const pct = Math.max(0, Math.min(100, Math.round(value)))
  return <div className="meter"><div className="meter-label"><span>{label}</span><strong>{pct}%</strong></div><div className="meter-track" role="progressbar" aria-valuenow={pct} aria-valuemin="0" aria-valuemax="100" aria-label={label}><span className={`meter-fill ${done ? 'is-done' : ''}`} style={{ width: `${pct}%` }} /></div></div>
}

export default function StudentDashboardContent({ data, summary, onRetry }) {
  const registration = data.registration
  const current = summary.registrations?.find(item => String(item.id) === String(registration?.id))
  const steps = internshipSteps(data)
  const completed = steps.filter(step => step.done).length
  const firstOpen = steps.findIndex(step => !step.done)
  const openPeriods = summary.periods?.filter(period => period.trangThai === 'DANG_MO_DANG_KY') || []
  const period = openPeriods[0]
  const unknown = summary.loading || summary.error
  const approvedReports = data.reports.filter(report => report.trangThai === 'DA_DUYET').length
  const reportPct = data.reports.length ? approvedReports / data.reports.length * 100 : 0
  const milestones = [
    period?.thoiGianMoDangKy && { label: 'Mở đăng ký', value: registrationText(period.thoiGianMoDangKy), icon: 'calendar-check' },
    period?.thoiGianDongDangKy && { label: 'Đóng đăng ký', value: registrationText(period.thoiGianDongDangKy), icon: 'calendar-x' },
    registration?.ngayBatDau && { label: 'Bắt đầu thực tập', value: formatDate(registration.ngayBatDau), icon: 'briefcase' },
    registration?.ngayKetThuc && { label: 'Kết thúc thực tập', value: formatDate(registration.ngayKetThuc), icon: 'flag' },
  ].filter(Boolean)

  return <>
    {summary.error && <div className="alert alert-warning d-flex justify-content-between align-items-center" role="alert">Chưa tải được thống kê đợt thực tập.<Button size="sm" variant="secondary" onClick={onRetry}>Thử lại</Button></div>}
    <StatGrid>
      <StatCard to="/student/internship-registration" label="Cổng đăng ký" icon="calendar3" tone="blue" value={unknown ? (summary.loading ? 'Đang tải…' : 'Chưa tải được') : openPeriods.length ? `${openPeriods.length} đợt đang mở` : 'Chưa có đợt mở'} hint={period ? `${period.hocKy} · ${period.namHoc}` : 'Xem các đợt thực tập hiện có'} />
      <StatCard to="/student/profile" label="Hồ sơ của bạn" icon="id-card" tone="purple" value={data.student.maSinhVien || 'Hồ sơ sinh viên'} hint={[data.student.lop, data.student.nganh].filter(Boolean).join(' · ') || 'Xem và cập nhật thông tin'} />
      <StatCard to="/student/progress" label="Tiến độ thực tập" icon="graph-up" tone="green" value={`${completed}/${steps.length} mốc`} hint={`${data.progress.length} cập nhật tiến độ`} />
      <StatCard to="/student/reports" label="Báo cáo thực tập" icon="file-earmark-text" tone="orange" value={`${data.reports.length} báo cáo`} hint={data.reports.length ? `${approvedReports} đã duyệt` : 'Chưa nộp báo cáo'} />
    </StatGrid>

    <div className="dash-grid dash-grid-even">
      <Panel title="Thông tin thực tập" icon="buildings" to="/student/internship-registration" linkLabel="Chi tiết">
        {registration ? <>
          <div className="reg-status"><span>Trạng thái đăng ký</span><StatusBadge status={registration.trangThai} /></div>
          <dl className="info-list">{[
            ['Doanh nghiệp', registration.tenDoanhNghiep], ['Vị trí thực tập', registration.viTriThucTap],
            ['Cán bộ hướng dẫn', current?.canBoHuongDan || (summary.loading ? 'Đang tải…' : summary.error ? 'Chưa tải được' : current?.trangThai === 'DA_DUYET' ? 'Chưa liên kết cán bộ hướng dẫn' : 'Chưa có dữ liệu')],
            ['Giảng viên hướng dẫn', data.lecturers.map(item => item.hoTen).join(', ') || 'Chưa phân công'],
            ['Thời gian', `${formatDate(registration.ngayBatDau)} – ${formatDate(registration.ngayKetThuc)}`], ['Địa điểm', registration.diaChi],
          ].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value || 'Chưa có dữ liệu'}</dd></div>)}</dl>
        </> : <EmptyState compact icon="clipboard" title="Bạn chưa đăng ký thực tập" description="Chọn đợt đang mở để bắt đầu hành trình thực tập." action={<Button to="/student/internship-registration" iconRight="arrow-right">Đăng ký thực tập</Button>} />}
      </Panel>
      <Panel title="Tiến trình thực tập" subtitle={`${completed}/${steps.length} mốc đã ghi nhận`} icon="graph-up" to="/student/progress" linkLabel="Cập nhật">
        {registration ? <><div className="progress-summary"><ProgressRing value={steps.length ? completed / steps.length * 100 : 0} label="Tiến độ thực tập" /><div><strong>{completed}/{steps.length} mốc hoàn thành</strong><small>{completed === steps.length ? 'Bạn đã hoàn tất hành trình thực tập.' : 'Tiếp tục cập nhật để hoàn thành các mốc còn lại.'}</small></div></div><Timeline steps={steps.map((step, i) => ({ title: step.label, note: step.note, state: step.done ? 'done' : i === firstOpen ? 'current' : 'todo' }))} /></>
          : <EmptyState compact icon="graph-up" title="Chưa có tiến trình" description="Lộ trình sẽ xuất hiện khi bạn có đăng ký thực tập." />}
      </Panel>
    </div>

    <div className="dash-grid dash-grid-three">
      <Panel title="Mốc thời gian quan trọng" icon="calendar-event">
        {milestones.length ? <ul className="milestones">{milestones.map(m => <li key={m.label}><span className="feed-icon tone-navy"><Icon name={m.icon} size={17} /></span><div><small>{m.label}</small><strong>{m.value}</strong></div></li>)}</ul>
          : <EmptyState compact icon="calendar-event" title="Chưa có mốc thời gian" description="Mốc đăng ký và thực tập sẽ hiển thị khi có đợt phù hợp." />}
      </Panel>
      <Panel title="Tiến độ nộp báo cáo" icon="file-earmark-check" to="/student/reports" linkLabel="Nộp báo cáo">
        {data.reports.length ? <><Meter value={reportPct} label={`${approvedReports}/${data.reports.length} báo cáo đã duyệt`} done={reportPct === 100} />
          <ul className="report-list">{data.reports.slice(0, 3).map(report => <li key={report.id}><Icon name="file-earmark-text" size={17} /><div><Link to="/student/reports">{report.tenBaoCao}</Link><small>Nộp ngày {formatDate(report.ngayNop)}</small></div><StatusBadge status={report.trangThai} /></li>)}</ul></>
          : <EmptyState compact icon="file-earmark-text" title="Chưa có báo cáo" description="Báo cáo đã nộp và kết quả xét duyệt sẽ hiển thị tại đây." />}
      </Panel>
      <Panel title="Truy cập nhanh" icon="sparkles">
        <QuickLinks items={[
          { to: '/student/progress', label: 'Cập nhật tiến độ', hint: 'Ghi nhật ký hằng tuần', icon: 'graph-up' },
          { to: '/student/reports', label: 'Nộp báo cáo', hint: 'Tải báo cáo thực tập', icon: 'file-up' },
          { to: '/student/documents', label: 'Thủ tục & biểu mẫu', hint: 'Tài liệu chính thức', icon: 'folder2-open' },
          { to: '/student/evaluation', label: 'Xem kết quả', hint: 'Đánh giá của giảng viên', icon: 'award' },
        ]} />
      </Panel>
    </div>

    <div className="dash-grid dash-grid-side">
      <Panel title="Đợt thực tập nổi bật" icon="calendar3"><DashboardFeaturedPeriods periods={dashboardPeriods(summary.periods, summary.registrations)} loading={summary.loading} error={summary.error} /></Panel>
      <Panel title="Thông báo & hướng dẫn" icon="bell"><DashboardNotices data={data} /></Panel>
    </div>
  </>
}
