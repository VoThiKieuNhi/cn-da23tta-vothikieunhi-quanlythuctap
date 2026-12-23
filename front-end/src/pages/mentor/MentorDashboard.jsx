import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { getMentorStudents } from '../../services/mentorService'
import { Button, DataTable, EmptyState, Panel, SkeletonCard, SkeletonStats, StatCard, StatGrid } from '../../components/ui'
import StatusBadge from '../../components/StatusBadge'
import WelcomeBanner from '../../components/dashboard/WelcomeBanner'
import '../../styles/dashboard.css'

const initial = name => (name || '?').trim().split(/\s+/).at(-1)?.[0]?.toUpperCase() || '?'

export default function MentorDashboard() {
  const [state, setState] = useState({ loading: true }), [revision, setRevision] = useState(0)
  const user = (() => { try { return JSON.parse(localStorage.getItem('currentUser') || '{}') || {} } catch { return {} } })()
  useEffect(() => {
    const c = new AbortController()
    getMentorStudents(c.signal).then(data => { if (!c.signal.aborted) setState({ data }) }).catch(() => { if (!c.signal.aborted) setState({ error: true }) })
    return () => c.abort()
  }, [revision])
  const retry = () => { setState({ loading: true }); setRevision(v => v + 1) }
  const rows = state.data || []
  return <div className="dash">
    <WelcomeBanner title={`Xin chào, ${user.hoTen || 'Cán bộ hướng dẫn'}`} subtitle="Theo dõi sinh viên được phân công, nhận xét tiến độ và gửi đánh giá thực tập." />
    {state.loading ? <><SkeletonStats /><SkeletonCard lines={4} /></>
      : state.error ? <Panel><EmptyState tone="error" icon="exclamation-circle" title="Không thể tải dữ liệu" description="Vui lòng thử lại." action={<Button icon="arrow-clockwise" onClick={retry}>Thử lại</Button>} /></Panel>
        : <>
          <StatGrid>
            <StatCard to="/mentor/students" label="Sinh viên được giao" icon="people" tone="blue" value={rows.length} />
            <StatCard to="/mentor/students" label="Đang thực tập" icon="briefcase" tone="green" value={rows.filter(r => r.trangThai === 'DANG_THUC_TAP').length} />
            <StatCard to="/mentor/students" label="Chờ đánh giá" icon="clipboard-check" tone="orange" value={rows.filter(r => r.trangThaiDanhGiaMentor !== 'SUBMITTED').length} />
            <StatCard to="/mentor/students" label="Đã gửi đánh giá" icon="award" tone="purple" value={rows.filter(r => r.trangThaiDanhGiaMentor === 'SUBMITTED').length} />
          </StatGrid>
          <Panel title="Sinh viên thực tập" subtitle="Phân công hướng dẫn, tiến độ và đánh giá" icon="people" to="/mentor/students" flush>
            <DataTable rows={rows.slice(0, 8)} rowKey="registrationId" caption="Sinh viên được giao" empty={<EmptyState compact icon="people" title="Chưa có sinh viên được phân công" />}
              columns={[
                { key: 'sv', header: 'Sinh viên', render: r => <div className="person"><span className="person-avatar">{initial(r.hoTen)}</span><div><strong>{r.hoTen}</strong><small>{r.maSinhVien}{r.lop ? ` · ${r.lop}` : ''}</small></div></div> },
                { key: 'dn', header: 'Doanh nghiệp', render: r => r.tenDoanhNghiep || 'Doanh nghiệp tự tìm' },
                { key: 'dot', header: 'Đợt', render: r => `${r.hocKy} · ${r.namHoc}` },
                { key: 'st', header: 'Trạng thái', render: r => <StatusBadge status={r.trangThai} /> },
                { key: 'act', header: '', align: 'right', render: r => <div className="d-flex gap-2 justify-content-end"><Link className="ui-btn ui-btn-secondary ui-btn-sm" to={`/mentor/students/${r.registrationId}/progress`}>Tiến độ</Link><Link className="ui-btn ui-btn-soft ui-btn-sm" to={`/mentor/students/${r.registrationId}/evaluation`}>{r.trangThaiDanhGiaMentor === 'SUBMITTED' ? 'Đã gửi' : 'Đánh giá'}</Link></div> },
              ]} />
          </Panel>
        </>}
  </div>
}
