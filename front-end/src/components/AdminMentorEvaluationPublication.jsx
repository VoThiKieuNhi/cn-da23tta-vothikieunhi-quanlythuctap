import { useEffect, useMemo, useState } from 'react'
import api from '../services/api'

const academicYearText = value => String(value || '').replace(/^(\d{4})-(\d{4})$/, '$1–$2')
const formatDate = value => {
  if (!value) return '—'
  const date = new Date(value)
  return Number.isNaN(date.getTime()) ? '—' : new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric', timeZone: 'Asia/Ho_Chi_Minh' }).format(date)
}

export default function AdminMentorEvaluationPublication() {
  const [state, setState] = useState({ loading: true }), [revision, setRevision] = useState(0), [busy, setBusy] = useState(''), [message, setMessage] = useState('')
  const [filters, setFilters] = useState({ lop: '', hocKy: '', namHoc: '', period: '' })
  useEffect(() => {
    const controller = new AbortController()
    api.get('/admin/mentor-evaluations', { signal: controller.signal })
      .then(({ data }) => { if (!controller.signal.aborted) setState({ rows: data.data || [] }) })
      .catch(error => { if (!controller.signal.aborted) setState({ error: error.response?.data?.message || 'Không tải được đánh giá của doanh nghiệp.' }) })
    return () => controller.abort()
  }, [revision])

  async function publish(row, congBo) {
    setBusy(String(row.assessmentId)); setMessage('')
    try {
      const { data } = await api.patch(`/admin/mentor-evaluations/${row.assessmentId}/publish`, { congBo })
      setMessage(data.message || (congBo ? 'Đã công bố đánh giá.' : 'Đã ẩn đánh giá.')); setRevision(value => value + 1)
    } catch (error) { setMessage(error.response?.data?.message || 'Không thể cập nhật trạng thái công bố.') }
    finally { setBusy('') }
  }

  const options = useMemo(() => {
    const rows = state.rows || []
    return {
      lop: [...new Set(rows.map(row => row.lop).filter(Boolean))].sort((a, b) => a.localeCompare(b, 'vi')),
      hocKy: [...new Set(rows.map(row => row.hocKy).filter(Boolean))].sort((a, b) => a.localeCompare(b, 'vi')),
      namHoc: [...new Set(rows.map(row => row.namHoc).filter(Boolean))].sort(),
      period: [...new Map(rows.map(row => [`${row.hocKy}|${row.namHoc}`, `${row.hocKy} · ${academicYearText(row.namHoc)}`])).entries()],
    }
  }, [state.rows])
  const filteredRows = useMemo(() => (state.rows || []).filter(row =>
    (!filters.lop || row.lop === filters.lop) && (!filters.hocKy || row.hocKy === filters.hocKy) &&
    (!filters.namHoc || row.namHoc === filters.namHoc) && (!filters.period || `${row.hocKy}|${row.namHoc}` === filters.period)
  ), [state.rows, filters])

  return <section className="admin-panel student-list-panel admin-mentor-evaluation-panel">
    <h2 className="admin-secondary-title">Đánh giá của cán bộ hướng dẫn doanh nghiệp</h2>
    {message && <p className="alert alert-info" role="status">{message}</p>}
    {state.loading ? <p role="status">Đang tải đánh giá...</p> : state.error ? <p className="alert alert-danger" role="alert">{state.error}</p> : <><div className="admin-evaluation-filters admin-mentor-evaluation-filters">
      <select className="form-select" aria-label="Lọc theo lớp" value={filters.lop} onChange={event => setFilters(value => ({ ...value, lop: event.target.value }))}><option value="">Tất cả lớp</option>{options.lop.map(value => <option key={value}>{value}</option>)}</select>
      <select className="form-select" aria-label="Lọc theo học kỳ" value={filters.hocKy} onChange={event => setFilters(value => ({ ...value, hocKy: event.target.value }))}><option value="">Tất cả học kỳ</option>{options.hocKy.map(value => <option key={value}>{value}</option>)}</select>
      <select className="form-select" aria-label="Lọc theo năm học" value={filters.namHoc} onChange={event => setFilters(value => ({ ...value, namHoc: event.target.value }))}><option value="">Tất cả năm học</option>{options.namHoc.map(value => <option key={value} value={value}>{academicYearText(value)}</option>)}</select>
      <select className="form-select" aria-label="Lọc theo đợt thực tập" value={filters.period} onChange={event => setFilters(value => ({ ...value, period: event.target.value }))}><option value="">Tất cả đợt</option>{options.period.map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select>
      <span className="admin-evaluation-count">{filteredRows.length} kết quả</span>
    </div><div className="table-responsive"><table className="table align-middle student-table admin-evaluation-table"><thead><tr><th>STT</th><th>Sinh viên</th><th>Doanh nghiệp</th><th>Đợt</th><th>Cán bộ hướng dẫn</th><th>Ngày gửi</th><th>Trạng thái</th><th>Thao tác</th></tr></thead><tbody>
      {filteredRows.map((row, index) => <tr key={row.assessmentId}><td>{index + 1}</td><td>{row.hoTen}<small className="d-block">{row.maSinhVien}</small></td><td>{row.tenDoanhNghiep}</td><td className="text-nowrap">{row.hocKy} · {academicYearText(row.namHoc)}</td><td>{row.mentor}</td><td className="text-nowrap">{formatDate(row.ngayGui)}</td><td><span className={`student-badge ${row.congBo ? 'active' : 'locked'}`}>{row.congBo ? 'Đã công bố' : 'Chờ công bố'}</span></td><td className="text-nowrap"><button className="btn btn-sm btn-outline-primary text-nowrap" disabled={!!busy} onClick={() => publish(row, !row.congBo)}>{busy === String(row.assessmentId) ? 'Đang lưu...' : row.congBo ? 'Ẩn với sinh viên' : 'Công bố'}</button></td></tr>)}
      {!filteredRows.length && <tr><td colSpan="8" className="text-center">{state.rows.length ? 'Không có kết quả phù hợp với bộ lọc.' : 'Chưa có đánh giá doanh nghiệp được gửi.'}</td></tr>}
    </tbody></table></div></>}
  </section>
}
