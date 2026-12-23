import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { Chart as ChartJS, CategoryScale, LinearScale, BarElement, ArcElement, Tooltip, Legend } from 'chart.js'
import { Bar, Doughnut } from 'react-chartjs-2'
import { getAdminDashboard } from '../../services/adminService'
import { getInternshipPeriods } from '../../services/internshipPeriodAdminService'
import { registrationLabels, statusColors } from '../../utils/statusLabels'
import { formatDate } from '../../utils/dateFormat'
import { Button, DataTable, EmptyState, Icon, Panel, SkeletonCard, SkeletonStats, StatCard, StatGrid } from '../../components/ui'
import StatusBadge from '../../components/StatusBadge'
import WelcomeBanner from '../../components/dashboard/WelcomeBanner'
import QuickLinks from '../../components/dashboard/QuickLinks'
import '../../styles/dashboard.css'

ChartJS.register(CategoryScale, LinearScale, BarElement, ArcElement, Tooltip, Legend)
ChartJS.defaults.font.family = "'Be Vietnam Pro', 'Segoe UI', Arial, sans-serif"
ChartJS.defaults.font.size = 12.5
ChartJS.defaults.color = '#64748B'
const statuses = Object.fromEntries(Object.entries(registrationLabels).map(([key, label]) => [key, [label, statusColors[key]]]))
const number = value => Number(value).toLocaleString('vi-VN')
const quick = [
  { to: '/admin/internship-periods', label: 'Quản lý đợt thực tập', hint: 'Tạo và cập nhật đợt', icon: 'calendar3' },
  { to: '/admin/registrations', label: 'Duyệt đăng ký', hint: 'Xét duyệt hồ sơ sinh viên', icon: 'clipboard-check' },
  { to: '/admin/assignments', label: 'Phân công giảng viên', hint: 'Gán người hướng dẫn', icon: 'person-lines-fill' },
  { to: '/admin/reports', label: 'Báo cáo thống kê', hint: 'Xem và xuất Excel', icon: 'bar-chart-line' },
]

export default function AdminDashboard() {
  const [state, setState] = useState({ loading: true }), [periods, setPeriods] = useState({ loading: true }), [attempt, setAttempt] = useState(0)
  useEffect(() => {
    const controller = new AbortController()
    getAdminDashboard(controller.signal).then(data => { if (!controller.signal.aborted) setState({ data }) }).catch(() => { if (!controller.signal.aborted) setState({ error: true }) })
    getInternshipPeriods({ page: 1, limit: 5 }, controller.signal).then(res => { if (!controller.signal.aborted) setPeriods({ rows: res.data || [] }) }).catch(() => { if (!controller.signal.aborted) setPeriods({ error: true }) })
    return () => controller.abort()
  }, [attempt])
  const retry = () => { setState({ loading: true }); setPeriods({ loading: true }); setAttempt(v => v + 1) }
  const data = state.data
  const user = (() => { try { return JSON.parse(localStorage.getItem('currentUser') || '{}') || {} } catch { return {} } })()

  return <div className="dash">
    <WelcomeBanner title={`Xin chào, ${user.hoTen || 'Quản trị viên'}`} subtitle="Theo dõi tổng quan hoạt động thực tập của toàn trường." />
    {state.loading ? <><SkeletonStats /><SkeletonCard lines={5} /></>
      : state.error ? <Panel><EmptyState tone="error" icon="exclamation-circle" title="Không thể tải dữ liệu Dashboard" description="Vui lòng kiểm tra kết nối và thử lại." action={<Button icon="arrow-clockwise" onClick={retry}>Thử lại</Button>} /></Panel>
        : data && <>
          <StatGrid>
            <StatCard label="Tổng sinh viên" value={Number(data.tongQuan.tongSinhVien)} icon="people" tone="blue" to="/admin/students" />
            <StatCard label="Tổng giảng viên" value={Number(data.tongQuan.tongGiangVien)} icon="person-video3" tone="green" to="/admin/lecturers" />
            <StatCard label="Doanh nghiệp" value={Number(data.tongQuan.tongDoanhNghiep)} icon="buildings" tone="orange" to="/admin/companies" />
            <StatCard label="Đợt thực tập" value={Number(data.tongQuan.tongDotThucTap)} icon="calendar3" tone="purple" to="/admin/internship-periods" />
          </StatGrid>

          <div className="dash-grid dash-grid-main">
            <Panel title="Tình hình đăng ký" subtitle="Số lượng theo từng trạng thái" icon="clipboard-check" to="/admin/registrations">
              <div className="status-trio">
                {[['dangKyChoDuyet', 'Chờ duyệt', 'clock', 'orange'], ['dangThucTap', 'Đang thực tập', 'briefcase', 'blue'], ['hoanThanh', 'Hoàn thành', 'check-circle', 'green']].map(([key, label, icon, tone]) => <div key={key} className="status-tile"><span className={`ui-stat-icon tone-${tone}`}><Icon name={icon} size={20} /></span><strong>{number(data.tongQuan[key])}</strong><span>{label}</span></div>)}
              </div>
              {data.trangThaiDangKy.some(x => x.soLuong > 0) ? <div className="donut-row">
                <div className="chart-box chart-donut is-centered"><Doughnut aria-label="Trạng thái đăng ký thực tập" role="img" data={{ labels: data.trangThaiDangKy.map(x => statuses[x.trangThai]?.[0] || x.trangThai || 'Chưa cập nhật'), datasets: [{ data: data.trangThaiDangKy.map(x => x.soLuong), backgroundColor: data.trangThaiDangKy.map(x => statuses[x.trangThai]?.[1] || '#9ba7ba'), borderWidth: 3, borderColor: '#fff', hoverOffset: 6, borderRadius: 5 }] }} options={{ responsive: true, maintainAspectRatio: false, cutout: '70%', animation: { duration: 1100, easing: 'easeOutQuart' }, plugins: { legend: { display: false } } }} /><div className="donut-center"><strong>{number(data.trangThaiDangKy.reduce((sum, x) => sum + Number(x.soLuong || 0), 0))}</strong><span>đăng ký</span></div></div>
                <ul className="legend">{data.trangThaiDangKy.map(x => <li key={x.trangThai ?? 'unknown'}><i style={{ backgroundColor: statuses[x.trangThai]?.[1] || '#9ba7ba' }} /><span>{statuses[x.trangThai]?.[0] || x.trangThai || 'Chưa cập nhật'}</span><strong>{number(x.soLuong)}</strong></li>)}</ul>
              </div> : <EmptyState compact icon="chart-pie" title="Chưa có đăng ký thực tập" description="Biểu đồ sẽ hiển thị khi sinh viên bắt đầu đăng ký." />}
            </Panel>
            <Panel title="Sinh viên theo ngành" subtitle="Phân bố theo ngành học" icon="bar-chart">
              {data.sinhVienTheoNganh.length ? <div className="chart-scroll"><div className="chart-box" style={{ height: Math.max(260, data.sinhVienTheoNganh.length * 36) }}>
                <Bar aria-label="Số lượng sinh viên theo ngành" role="img" data={{ labels: data.sinhVienTheoNganh.map(x => x.nganh), datasets: [{ label: 'Sinh viên', data: data.sinhVienTheoNganh.map(x => x.soLuong), backgroundColor: ctx => { const { ctx: c, chartArea } = ctx.chart; if (!chartArea) return '#2563EB'; const g = c.createLinearGradient(chartArea.left, 0, chartArea.right, 0); g.addColorStop(0, '#7FB0FF'); g.addColorStop(1, '#1D4ED8'); return g }, borderRadius: 6, maxBarThickness: 22 }] }}
                  options={{ responsive: true, maintainAspectRatio: false, indexAxis: 'y', plugins: { legend: { display: false } }, scales: { x: { beginAtZero: true, ticks: { precision: 0 }, grid: { color: '#EEF2F8' }, border: { display: false } }, y: { grid: { display: false }, border: { display: false } } } }} />
              </div></div> : <EmptyState compact icon="bar-chart" title="Chưa có dữ liệu thống kê" />}
            </Panel>
          </div>

          <div className="dash-grid dash-grid-side">
            <Panel title="Đợt thực tập gần đây" icon="calendar3" to="/admin/internship-periods" flush>
              {periods.error ? <EmptyState compact tone="error" icon="exclamation-circle" title="Không thể tải danh sách đợt thực tập" action={<Button size="sm" variant="secondary" onClick={retry}>Thử lại</Button>} />
                : <DataTable loading={periods.loading} rows={periods.rows} caption="Danh sách đợt thực tập gần đây" empty={<EmptyState compact icon="calendar3" title="Chưa có đợt thực tập" description="Tạo đợt thực tập đầu tiên để sinh viên bắt đầu đăng ký." action={<Button size="sm" to="/admin/internship-periods">Tạo đợt thực tập</Button>} />}
                  columns={[
                    { key: 'dot', header: 'Đợt thực tập', render: r => <strong className="cell-strong">{r.hocKy} · {r.namHoc}</strong> },
                    { key: 'time', header: 'Thời gian thực tập', render: r => `${formatDate(r.ngayBatDauThucTap)} – ${formatDate(r.ngayKetThucThucTap)}` },
                    { key: 'sv', header: 'Sinh viên đăng ký', align: 'right', render: r => number(r.soSinhVienDangKy ?? 0) },
                    { key: 'st', header: 'Trạng thái', render: r => <StatusBadge status={r.trangThai} /> },
                  ]} />}
            </Panel>
            <Panel title="Tác vụ nhanh" icon="sparkles"><QuickLinks items={quick} /></Panel>
          </div>

          <Panel title="Đăng ký chờ duyệt" subtitle="Tối đa 5 đăng ký mới nhất" icon="clock" to="/admin/registrations" flush>
            <DataTable rows={data.dangKyChoDuyet} caption="Đăng ký thực tập chờ duyệt"
              empty={<EmptyState compact icon="check-circle" title="Không có đăng ký chờ duyệt" description="Mọi đăng ký hiện đã được xử lý." />}
              columns={[
                { key: 'mssv', header: 'MSSV', render: r => r.maSinhVien || '—' },
                { key: 'ten', header: 'Họ tên', render: r => <strong className="cell-strong">{r.hoTen || '—'}</strong> },
                { key: 'lop', header: 'Lớp', render: r => r.lop || '—' },
                { key: 'dn', header: 'Doanh nghiệp', render: r => r.doanhNghiep || '—' },
                { key: 'vt', header: 'Vị trí', render: r => r.viTriThucTap || '—' },
                { key: 'dot', header: 'Đợt', render: r => [r.hocKy, r.namHoc].filter(Boolean).join(' · ') || '—' },
                { key: 'act', header: '', align: 'right', render: r => <Link className="ui-btn ui-btn-soft ui-btn-sm" to="/admin/registrations" aria-label={`Xem đăng ký của ${r.hoTen || r.maSinhVien || 'sinh viên'}`}>Xem</Link> },
              ]} />
          </Panel>
        </>}
  </div>
}
