import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { getMentorStudents } from '../../services/mentorService'
import { Button, DataTable, EmptyState, PageHeader, Panel } from '../../components/ui'
import StatusBadge from '../../components/StatusBadge'

export default function MentorStudents() {
  const [state, setState] = useState({ loading: true })
  const [revision, setRevision] = useState(0)
  useEffect(() => {
    const controller = new AbortController()
    getMentorStudents(controller.signal)
      .then(data => { if (!controller.signal.aborted) setState({ data }) })
      .catch(() => { if (!controller.signal.aborted) setState({ error: true }) })
    return () => controller.abort()
  }, [revision])
  const reload = () => { setState({ loading: true }); setRevision(value => value + 1) }
  return <>
    <PageHeader title="Sinh viên được giao" subtitle="Chỉ hiển thị sinh viên được phân công cho bạn." actions={<Button variant="secondary" icon="refresh" onClick={reload}>Làm mới</Button>} />
    <Panel flush>
      {state.error ? <EmptyState tone="error" icon="exclamation-circle" title="Không thể tải danh sách Mentor" action={<Button icon="refresh" onClick={reload}>Thử lại</Button>} />
        : <DataTable loading={state.loading} rows={state.data} rowKey="registrationId" caption="Sinh viên được giao"
          empty={<EmptyState icon="people" title="Chưa có sinh viên được phân công" description="Sinh viên sẽ xuất hiện sau khi nhà trường phân công cho bạn." />}
          columns={[
            { key: 'mssv', header: 'MSSV' }, { key: 'hoTen', header: 'Họ tên', render: r => <strong className="cell-strong">{r.hoTen}</strong> },
            { key: 'lop', header: 'Lớp', render: r => r.lop || '—' }, { key: 'nganh', header: 'Ngành', render: r => r.nganh || '—' },
            { key: 'dn', header: 'Doanh nghiệp', render: r => r.tenDoanhNghiep || 'Doanh nghiệp tự tìm' },
            { key: 'dot', header: 'Đợt thực tập', render: r => `${r.hocKy} · ${r.namHoc}` },
            { key: 'st', header: 'Trạng thái', render: r => <StatusBadge status={r.trangThai} /> },
            { key: 'td', header: 'Tiến độ', render: r => <Link className="ui-btn ui-btn-secondary ui-btn-sm" to={`/mentor/students/${r.registrationId}/progress`}>Xem tiến độ</Link> },
            { key: 'dg', header: 'Đánh giá Mentor', render: r => <Link className="ui-btn ui-btn-soft ui-btn-sm" to={`/mentor/students/${r.registrationId}/evaluation`}>{r.trangThaiDanhGiaMentor === 'SUBMITTED' ? 'Đã gửi' : 'Đánh giá'}</Link> },
          ].map(c => c.key === 'mssv' ? { ...c, render: r => r.maSinhVien } : c)} />}
    </Panel>
  </>
}
