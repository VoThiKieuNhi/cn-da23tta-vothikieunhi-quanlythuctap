import { useEffect, useMemo, useState } from 'react'
import api from '../services/api'

const academicYearText = value => String(value || '').replace(/^(\d{4})-(\d{4})$/, '$1–$2')

export default function AdminEvaluationPublication() {
  const [state, setState] = useState({ loading: true })
  const [revision, setRevision] = useState(0)
  const [busy, setBusy] = useState('')
  const [notice, setNotice] = useState('')
  const [search, setSearch] = useState('')
  const [filters, setFilters] = useState({ lop: '', hocKy: '', namHoc: '', period: '' })
  const [page, setPage] = useState(1)

  useEffect(() => {
    const controller = new AbortController()
    api.get('/admin/evaluations', { signal: controller.signal })
      .then(({ data }) => { if (!controller.signal.aborted) setState({ rows: data.data || [] }) })
      .catch(error => { if (!controller.signal.aborted) setState({ error: error.response?.data?.message || 'Không tải được kết quả đánh giá.' }) })
    return () => controller.abort()
  }, [revision])

  async function publish(row, congBo) {
    setBusy(String(row.registrationId)); setNotice('')
    try {
      const { data } = await api.patch(`/admin/evaluations/${row.registrationId}/publish`, { congBo })
      setNotice(data.message)
      setRevision(value => value + 1)
    } catch (error) { setNotice(error.response?.data?.message || 'Không thể cập nhật công bố.') }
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
  const filteredRows = useMemo(() => (state.rows || []).filter(row => {
    const matchesSearch = `${row.maSinhVien} ${row.hoTen} ${row.tenDoanhNghiep} ${row.hocKy} ${row.namHoc}`.toLocaleLowerCase('vi').includes(search.trim().toLocaleLowerCase('vi'))
    return row.evaluation && matchesSearch && (!filters.lop || row.lop === filters.lop) && (!filters.hocKy || row.hocKy === filters.hocKy) && (!filters.namHoc || row.namHoc === filters.namHoc) && (!filters.period || `${row.hocKy}|${row.namHoc}` === filters.period)
  }), [state.rows, search, filters])
  const pageSize = 10, pageCount = Math.max(1, Math.ceil(filteredRows.length / pageSize)), currentPage = Math.min(page, pageCount)
  const rows = filteredRows.slice((currentPage - 1) * pageSize, currentPage * pageSize)
  return <section className="admin-panel student-list-panel">
    <h2 className="admin-secondary-title">Kết quả đánh giá của giảng viên</h2>
    {notice && <div className="alert alert-info" role="status">{notice}</div>}
    {state.loading ? <p role="status">Đang tải kết quả...</p> : state.error ? <div className="alert alert-danger" role="alert">{state.error}<button className="btn btn-link" onClick={() => { setState({ loading: true }); setRevision(value => value + 1) }}>Thử lại</button></div> : <>
    <div className="admin-evaluation-filters">
      <input type="search" className="form-control" value={search} placeholder="Tìm MSSV, sinh viên, doanh nghiệp..." aria-label="Tìm kết quả đánh giá" onChange={event => { setSearch(event.target.value); setPage(1) }} />
      <select className="form-select" aria-label="Lọc theo lớp" value={filters.lop} onChange={event => { setFilters(value => ({ ...value, lop: event.target.value })); setPage(1) }}><option value="">Tất cả lớp</option>{options.lop.map(value => <option key={value}>{value}</option>)}</select>
      <select className="form-select" aria-label="Lọc theo học kỳ" value={filters.hocKy} onChange={event => { setFilters(value => ({ ...value, hocKy: event.target.value })); setPage(1) }}><option value="">Tất cả học kỳ</option>{options.hocKy.map(value => <option key={value}>{value}</option>)}</select>
      <select className="form-select" aria-label="Lọc theo năm học" value={filters.namHoc} onChange={event => { setFilters(value => ({ ...value, namHoc: event.target.value })); setPage(1) }}><option value="">Tất cả năm học</option>{options.namHoc.map(value => <option key={value} value={value}>{academicYearText(value)}</option>)}</select>
      <select className="form-select" aria-label="Lọc theo đợt thực tập" value={filters.period} onChange={event => { setFilters(value => ({ ...value, period: event.target.value })); setPage(1) }}><option value="">Tất cả đợt</option>{options.period.map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select>
      <span className="admin-evaluation-count">{filteredRows.length} kết quả</span>
    </div>
    <div className="table-responsive"><table className="table align-middle student-table admin-evaluation-table">
      <thead><tr><th>STT</th><th>Sinh viên</th><th>Doanh nghiệp</th><th>Đợt</th><th>Giảng viên</th><th>Tổng điểm</th><th>Trạng thái</th><th /></tr></thead>
      <tbody>{rows.map((row, index) => <tr key={row.registrationId}>
        <td>{(currentPage - 1) * pageSize + index + 1}</td><td>{row.hoTen}<small className="d-block">{row.maSinhVien}</small></td><td>{row.tenDoanhNghiep}</td><td className="text-nowrap">{row.hocKy} · {academicYearText(row.namHoc)}</td><td>{row.giangVienHuongDan}</td><td>{row.evaluation.diemTong}</td><td><span className={`student-badge ${row.evaluation.congBo ? 'active' : 'locked'}`}>{row.evaluation.congBo ? 'Đã công bố' : 'Chờ công bố'}</span></td>
        <td className="text-nowrap"><button className="btn btn-sm btn-outline-primary text-nowrap" disabled={!!busy} onClick={() => publish(row, !row.evaluation.congBo)}>{busy === String(row.registrationId) ? 'Đang lưu...' : row.evaluation.congBo ? 'Ẩn kết quả' : 'Công bố'}</button></td>
      </tr>)}{!filteredRows.length && <tr><td colSpan="8" className="text-center">{state.rows?.some(row => row.evaluation) ? 'Không có kết quả phù hợp bộ lọc.' : 'Chưa có kết quả đánh giá của giảng viên.'}</td></tr>}</tbody>
    </table></div>
    <div className="student-pagination"><span>Hiển thị {filteredRows.length ? (currentPage - 1) * pageSize + 1 : 0}–{Math.min(currentPage * pageSize, filteredRows.length)} / {filteredRows.length}</span><div className="d-flex gap-2"><button className="btn btn-sm btn-light border" disabled={currentPage <= 1} onClick={() => setPage(value => Math.max(1, value - 1))}>Trước</button><span className="align-self-center">{currentPage} / {pageCount}</span><button className="btn btn-sm btn-light border" disabled={currentPage >= pageCount} onClick={() => setPage(value => Math.min(pageCount, value + 1))}>Sau</button></div></div>
    </>}
  </section>
}
