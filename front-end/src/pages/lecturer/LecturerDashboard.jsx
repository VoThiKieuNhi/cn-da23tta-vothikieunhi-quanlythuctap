import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { getStudents } from '../../services/lecturerProgressService'
import { getReports } from '../../services/lecturerReportService'
import { getEvaluations } from '../../services/lecturerEvaluationService'
import { formatTime } from '../../utils/studentWorkspace'
import { Button, DataTable, EmptyState, Icon, Panel, SkeletonCard, SkeletonStats, StatCard, StatGrid } from '../../components/ui'
import StatusBadge from '../../components/StatusBadge'
import WelcomeBanner from '../../components/dashboard/WelcomeBanner'
import QuickLinks from '../../components/dashboard/QuickLinks'
import { periodLabel } from '../../utils/lecturerDisplay'
import '../../styles/dashboard.css'

const initial = name => (name || '?').trim().split(/\s+/).at(-1)?.[0]?.toUpperCase() || '?'

export default function LecturerDashboard() {
  const [state, setState] = useState({ loading: true }), [revision, setRevision] = useState(0)
  const user = (() => { try { return JSON.parse(localStorage.getItem('currentUser') || '{}') || {} } catch { return {} } })()
  useEffect(() => {
    const c = new AbortController()
    Promise.all([getStudents(c.signal), getReports({}, c.signal), getEvaluations({}, c.signal)])
      .then(([students, reports, evaluations]) => { if (!c.signal.aborted) setState({ students, reports, evaluations: evaluations.data || [] }) })
      .catch(err => { if (!c.signal.aborted) setState({ error: err.response?.data?.message || 'Không thể tải dữ liệu tổng quan.' }) })
    return () => c.abort()
  }, [revision])
  const retry = () => { setState({ loading: true }); setRevision(v => v + 1) }
  const { students = [], reports = [], evaluations = [] } = state
  const unique = rows => new Set(rows.map(r => r.maSinhVien)).size
  const toReview = reports.filter(r => r.trangThai === 'DA_NOP')
  const toEvaluate = evaluations.filter(r => !r.evaluation && r.eligibleForEvaluation && r.canEvaluate)

  return <div className="dash">
    <WelcomeBanner title={`Xin chào, ${user.hoTen || 'Giảng viên'}`} subtitle="Theo dõi tiến độ, báo cáo và đánh giá của sinh viên bạn hướng dẫn." />
    {state.loading ? <><SkeletonStats /><SkeletonCard lines={5} /></>
      : state.error ? <Panel><EmptyState tone="error" icon="exclamation-circle" title="Không thể tải dữ liệu" description={state.error} action={<Button icon="arrow-clockwise" onClick={retry}>Thử lại</Button>} /></Panel>
        : <>
          <StatGrid>
            <StatCard to="/lecturer/students" label="Sinh viên hướng dẫn" icon="people" tone="blue" value={unique(students)} />
            <StatCard to="/lecturer/students" label="Đang thực tập" icon="briefcase" tone="green" value={unique(students.filter(r => r.trangThai === 'DANG_THUC_TAP'))} />
            <StatCard to="/lecturer/reports" label="Báo cáo cần kiểm tra" icon="file-earmark-text" tone="orange" value={toReview.length} />
            <StatCard to="/lecturer/evaluations" label="Chờ đánh giá" icon="award" tone="purple" value={toEvaluate.length} />
          </StatGrid>
          <Panel title="Tiến độ thực tập của sinh viên" icon="graph-up" to="/lecturer/students" flush>
            <DataTable rows={students.slice(0, 6)} rowKey="registrationId" caption="Tiến độ sinh viên" empty={<EmptyState compact icon="people" title="Chưa được phân công sinh viên" description="Danh sách sẽ hiển thị khi Admin phân công bạn hướng dẫn." />}
              columns={[
                { key: 'sv', header: 'Sinh viên', render: r => <div className="person"><span className="person-avatar">{initial(r.hoTen)}</span><div><strong>{r.hoTen}</strong><small>{r.maSinhVien}{r.lop ? ` · ${r.lop}` : ''}</small></div></div> },
                { key: 'dn', header: 'Doanh nghiệp', render: r => r.tenDoanhNghiep || '—' },
                { key: 'dot', header: 'Đợt', render: r => periodLabel(r) || '—' },
                { key: 'st', header: 'Trạng thái', render: r => <StatusBadge status={r.trangThai} /> },
                { key: 'pc', header: 'Tiến độ', render: r => typeof r.percent === 'number' && r.percent >= 0 && r.percent <= 100 ? <div className="row-progress"><span className="meter-track"><span className={`meter-fill ${r.percent === 100 ? 'is-done' : ''}`} style={{ width: `${r.percent}%`, display: 'block' }} /></span><span>{r.percent}%</span><small>{r.soMocHoanThanh}/{r.tongSoMoc} mốc</small></div> : <span className="muted-text">Chưa cập nhật</span> },
                { key: 'act', header: '', align: 'right', render: r => <Link className="ui-btn ui-btn-soft ui-btn-sm" to={`/lecturer/students/${r.registrationId}/progress`}>Xem</Link> },
              ]} />
          </Panel>
          <div className="dash-grid dash-grid-even">
            <Panel title="Công việc cần xử lý" icon="checklist">
              {toReview.length + toEvaluate.length === 0 ? <EmptyState compact icon="check-circle" title="Đã xử lý hết" description="Không có báo cáo hay đánh giá nào đang chờ bạn." />
                : <ul className="task-list">
                  {toReview.slice(0, 4).map(r => <li key={`r${r.id}`}><span className="feed-icon tone-orange"><Icon name="file-earmark-text" size={18} /></span><div><strong>Duyệt báo cáo · {r.hoTen}</strong><small>{r.tenBaoCao}{r.ngayNop ? ` · ${formatTime(r.ngayNop)}` : ''}</small></div><Link className="ui-link" to="/lecturer/reports">Xử lý</Link></li>)}
                  {toEvaluate.slice(0, 4).map(r => <li key={`e${r.registrationId}`}><span className="feed-icon tone-purple"><Icon name="award" size={18} /></span><div><strong>Đánh giá · {r.hoTen}</strong><small>{r.maSinhVien} · {r.tenDoanhNghiep}</small></div><Link className="ui-link" to="/lecturer/evaluations">Đánh giá</Link></li>)}
                </ul>}
            </Panel>
            <Panel title="Truy cập nhanh" icon="sparkles"><QuickLinks items={[
            { to: '/lecturer/students', label: 'Sinh viên hướng dẫn', hint: 'Danh sách và tiến độ', icon: 'people' },
            { to: '/lecturer/reports', label: 'Báo cáo thực tập', hint: 'Duyệt hoặc yêu cầu chỉnh sửa', icon: 'file-earmark-text' },
            { to: '/lecturer/evaluations', label: 'Đánh giá thực tập', hint: 'Chấm điểm sinh viên', icon: 'award' },
          ]} /></Panel>
          </div>
        </>}
  </div>
}
