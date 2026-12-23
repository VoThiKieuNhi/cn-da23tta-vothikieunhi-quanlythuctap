import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { getMentorStudents } from '../../services/mentorService'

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

  return <section className="admin-panel">
    <div className="admin-panel-heading"><div><h1>Sinh viên được giao</h1><p>Chỉ hiển thị sinh viên được phân công cho bạn.</p></div><button className="btn btn-light border" onClick={() => { setState({ loading: true }); setRevision(value => value + 1) }}>Làm mới</button></div>
    {state.loading ? <p role="status">Đang tải danh sách...</p> : state.error ? <div role="alert">Không thể tải danh sách Mentor.</div> : <div className="table-responsive"><table className="table align-middle"><thead><tr>{['MSSV', 'Họ tên', 'Lớp', 'Ngành', 'Doanh nghiệp', 'Đợt thực tập', 'Trạng thái', 'Tiến độ', 'Đánh giá Mentor'].map(label => <th key={label}>{label}</th>)}</tr></thead><tbody>
      {state.data.length ? state.data.map(row => <tr key={row.registrationId}><td>{row.maSinhVien}</td><td>{row.hoTen}</td><td>{row.lop || '—'}</td><td>{row.nganh || '—'}</td><td>{row.tenDoanhNghiep || 'Doanh nghiệp tự tìm'}</td><td>{row.hocKy} · {row.namHoc}</td><td>{row.trangThai}</td><td><Link className="btn btn-sm btn-outline-secondary" to={`/mentor/students/${row.registrationId}/progress`}>Xem tiến độ</Link></td><td><Link className="btn btn-sm btn-outline-primary" to={`/mentor/students/${row.registrationId}/evaluation`}>{row.trangThaiDanhGiaMentor === 'SUBMITTED' ? 'Đã gửi' : 'Đánh giá'}</Link></td></tr>) : <tr><td colSpan="9" className="text-center py-4">Chưa có sinh viên được phân công.</td></tr>}
    </tbody></table></div>}
  </section>
}
