import { useEffect, useState } from 'react'
import api from '../services/api'

export default function AdminEvaluationPublication() {
  const [state, setState] = useState({ loading: true })
  const [revision, setRevision] = useState(0)
  const [busy, setBusy] = useState('')
  const [notice, setNotice] = useState('')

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

  return <section className="admin-panel mt-3 student-list-panel">
    <h2>Kết quả đánh giá của giảng viên</h2>
    <p className="text-secondary">Kiểm tra kết quả trước khi công bố cho sinh viên.</p>
    {notice && <div className="alert alert-info" role="status">{notice}</div>}
    {state.loading ? <p role="status">Đang tải kết quả...</p> : state.error ? <div className="alert alert-danger" role="alert">{state.error}<button className="btn btn-link" onClick={() => { setState({ loading: true }); setRevision(value => value + 1) }}>Thử lại</button></div> : <div className="table-responsive"><table className="table align-middle student-table">
      <thead><tr><th>Sinh viên</th><th>Doanh nghiệp</th><th>Đợt</th><th>Giảng viên</th><th>Tổng điểm</th><th>Trạng thái</th><th /></tr></thead>
      <tbody>{state.rows.filter(row => row.evaluation).map(row => <tr key={row.registrationId}>
        <td>{row.hoTen}<small className="d-block">{row.maSinhVien}</small></td><td>{row.tenDoanhNghiep}</td><td>{row.hocKy} · {row.namHoc}</td><td>{row.giangVienHuongDan}</td><td>{row.evaluation.diemTong}</td><td>{row.evaluation.congBo ? 'Đã công bố' : 'Chờ công bố'}</td>
        <td><button className="btn btn-sm btn-outline-primary" disabled={!!busy} onClick={() => publish(row, !row.evaluation.congBo)}>{busy === String(row.registrationId) ? 'Đang lưu...' : row.evaluation.congBo ? 'Ẩn kết quả' : 'Công bố'}</button></td>
      </tr>)}{!state.rows.some(row => row.evaluation) && <tr><td colSpan="7" className="text-center">Chưa có kết quả đánh giá của giảng viên.</td></tr>}</tbody>
    </table></div>}
  </section>
}
