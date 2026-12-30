import { useEffect, useRef, useState } from 'react'
import api from '../../services/api'
import { documentLabels, roleLabels } from '../../utils/statusLabels'
import { Icon } from '../../components/ui'

const categories = ['PHIEU_DANG_KY', 'DON_XIN_THUC_TAP', 'GIAY_GIOI_THIEU', 'GIAY_TIEP_NHAN', 'KE_HOACH', 'NHAT_KY', 'DE_CUONG', 'BAO_CAO_GIUA_KY', 'BAO_CAO_CUOI_KY', 'NHAN_XET_DOANH_NGHIEP', 'PHIEU_DANH_GIA', 'XAC_NHAN_HOAN_THANH', 'KHAC']
const categoryLabels = { PHIEU_DANG_KY: 'Phiếu đăng ký', DON_XIN_THUC_TAP: 'Đơn xin thực tập', GIAY_GIOI_THIEU: 'Giấy giới thiệu', GIAY_TIEP_NHAN: 'Giấy tiếp nhận', KE_HOACH: 'Kế hoạch', NHAT_KY: 'Nhật ký', DE_CUONG: 'Đề cương', BAO_CAO_GIUA_KY: 'Báo cáo giữa kỳ', BAO_CAO_CUOI_KY: 'Báo cáo cuối kỳ', NHAN_XET_DOANH_NGHIEP: 'Nhận xét doanh nghiệp', PHIEU_DANH_GIA: 'Phiếu đánh giá', XAC_NHAN_HOAN_THANH: 'Xác nhận hoàn thành', KHAC: 'Khác' }
const initialForm = { tenTaiLieu: '', moTa: '', loaiTaiLieu: categories[0], doiTuong: 'SINH_VIEN', dotThucTapId: '', congBo: false, file: null }
const formatSize = value => { const bytes = Number(value); return !bytes ? '—' : bytes < 1048576 ? `${Math.ceil(bytes / 1024)} KB` : `${(bytes / 1048576).toFixed(1)} MB` }

async function download(id, name) {
  const { data } = await api.get(`/admin/documents/template/${id}/download`, { responseType: 'blob' })
  const url = URL.createObjectURL(data), anchor = document.createElement('a')
  anchor.href = url; anchor.download = name || 'bieu-mau'; document.body.appendChild(anchor); anchor.click(); anchor.remove()
  window.setTimeout(() => URL.revokeObjectURL(url), 1000)
}

export default function AdminDocuments() {
  const [documents, setDocuments] = useState([]), [submissions, setSubmissions] = useState([]), [periods, setPeriods] = useState([])
  const [form, setForm] = useState(initialForm), [editId, setEditId] = useState(''), [busy, setBusy] = useState(false)
  const [notice, setNotice] = useState(''), [error, setError] = useState(''), [revision, setRevision] = useState(0)
  const [selectedSubmission, setSelectedSubmission] = useState(null), detailDialog = useRef(null)
  const [deleteTarget, setDeleteTarget] = useState(null), [deleting, setDeleting] = useState(false), deleteDialog = useRef(null)

  useEffect(() => {
    const controller = new AbortController()
    Promise.all([
      api.get('/admin/documents', { signal: controller.signal }),
      api.get('/admin/documents/submissions', { signal: controller.signal }),
      api.get('/admin/internship-periods', { signal: controller.signal }),
    ]).then(([docs, submitted, periodRows]) => {
      if (controller.signal.aborted) return
      setDocuments(docs.data.data || []); setSubmissions(submitted.data.data || []); setPeriods(periodRows.data.data || periodRows.data || [])
    }).catch(err => { if (!controller.signal.aborted) setError(err.response?.data?.message || 'Không tải được dữ liệu biểu mẫu và hồ sơ.') })
    return () => controller.abort()
  }, [revision])

  useEffect(() => {
    if (selectedSubmission && detailDialog.current && !detailDialog.current.open) detailDialog.current.showModal()
    if (!selectedSubmission && detailDialog.current?.open) detailDialog.current.close()
  }, [selectedSubmission])

  useEffect(() => {
    if (deleteTarget && deleteDialog.current && !deleteDialog.current.open) deleteDialog.current.showModal()
    if (!deleteTarget && deleteDialog.current?.open) deleteDialog.current.close()
  }, [deleteTarget])

  async function save(event) {
    event.preventDefault(); setBusy(true); setError(''); setNotice('')
    try {
      const body = new FormData()
      Object.entries(form).forEach(([key, value]) => { if (key !== 'file' && value !== '' && value !== null) body.append(key, String(value)) })
      if (form.file) body.append('file', form.file)
      await api.request({ url: editId ? `/admin/documents/${editId}` : '/admin/documents', method: editId ? 'put' : 'post', data: body })
      setForm(initialForm); setEditId(''); setNotice('Đã lưu biểu mẫu.'); setRevision(value => value + 1)
    } catch (err) { setError(err.response?.data?.message || 'Không thể lưu biểu mẫu.') }
    finally { setBusy(false) }
  }

  function edit(row) {
    setEditId(String(row.id)); setForm({ ...initialForm, ...row, file: null, congBo: row.congBo })
    document.getElementById('document-editor')?.scrollIntoView({ behavior: 'smooth' })
  }

  async function removeTemplate() {
    if (!deleteTarget) return
    setDeleting(true); setError(''); setNotice('')
    try {
      const { data } = await api.delete(`/admin/documents/${deleteTarget.id}`)
      setNotice(data.message || 'Đã xử lý biểu mẫu.')
      setDeleteTarget(null); setRevision(value => value + 1)
    } catch (err) { setError(err.response?.data?.message || 'Không thể xóa biểu mẫu.') }
    finally { setDeleting(false) }
  }

  async function review(row, status) {
    const message = status === 'DA_DUYET' ? 'Nhận xét (có thể để trống):' : 'Lý do yêu cầu bổ sung/từ chối:'
    const note = window.prompt(message)
    if (note === null) return
    setError(''); setNotice('')
    try {
      await api.patch(`/admin/documents/submissions/${row.id}/review`, { trangThai: status, nhanXet: note })
      setNotice('Đã cập nhật trạng thái hồ sơ và gửi thông báo cho sinh viên.'); setRevision(value => value + 1)
    } catch (err) { setError(err.response?.data?.message || 'Không thể cập nhật hồ sơ.') }
  }

  async function viewSubmission(row) {
    setSelectedSubmission({ loading: true })
    try { const { data } = await api.get(`/admin/documents/submissions/${row.id}`); setSelectedSubmission(data.data) }
    catch (err) { setSelectedSubmission({ error: err.response?.data?.message || 'Không tải được chi tiết hồ sơ.' }) }
  }

  return <div className="student-admin admin-documents">
    <div className="student-page-heading"><div><h1>Quản lý văn bản & biểu mẫu</h1><p>Quản lý tài liệu được công bố và hồ sơ sinh viên đã nộp.</p></div></div>
    {error && <div className="alert alert-danger" role="alert">{error}</div>}{notice && <div className="alert alert-success" role="status">{notice}</div>}

    <section className="admin-panel student-list-panel">
      <h2 className="admin-secondary-title">Danh mục biểu mẫu</h2>
      <div className="table-responsive"><table className="table align-middle student-table admin-document-catalog-table"><colgroup><col className="document-name-column" /><col className="document-type-column" /><col className="document-audience-column" /><col className="document-period-column" /><col className="document-version-column" /><col className="document-status-column" /><col className="document-date-column" /><col className="document-size-column" /><col className="document-actions-column" /></colgroup><thead><tr><th>Tài liệu</th><th>Loại</th><th>Đối tượng</th><th>Đợt</th><th>Phiên bản</th><th>Trạng thái</th><th>Ngày công bố</th><th>Dung lượng</th><th>Thao tác</th></tr></thead><tbody>
        {documents.map(row => <tr key={row.id}><td><strong>{row.tenTaiLieu}</strong><small className="document-description d-block text-secondary">{row.moTa}</small></td><td>{categoryLabels[row.loaiTaiLieu] || row.loaiTaiLieu}</td><td>{roleLabels[row.doiTuong] || 'Không xác định'}</td><td>{row.dotThucTapId || 'Tất cả'}</td><td>v{row.phienBan}</td><td>{row.congBo ? 'Đã công bố' : 'Bản nháp'}</td><td>{row.ngayCongBo ? new Date(row.ngayCongBo).toLocaleDateString('vi-VN') : '—'}</td><td>{formatSize(row.kichThuocBytes)}</td><td><div className="student-actions admin-document-actions"><button type="button" className="btn btn-sm" title="Sửa biểu mẫu" aria-label={`Sửa biểu mẫu ${row.tenTaiLieu}`} onClick={() => edit(row)}><Icon name="pencil-square" /><span>Sửa</span></button><button type="button" className="btn btn-sm" title="Tải biểu mẫu" aria-label={`Tải biểu mẫu ${row.tenTaiLieu}`} onClick={() => download(row.id, row.tenFile)}><Icon name="download" /><span>Tải</span></button><button type="button" className="btn btn-sm delete-template-button" title="Xóa biểu mẫu" aria-label={`Xóa biểu mẫu ${row.tenTaiLieu}`} onClick={() => setDeleteTarget(row)}><Icon name="trash3" /><span>Xóa</span></button></div></td></tr>)}
        {!documents.length && <tr><td colSpan="9" className="text-center">Chưa có biểu mẫu. Không có tài liệu mẫu nào được tự tạo.</td></tr>}
      </tbody></table></div>
    </section>

    <section className="admin-panel mt-3 admin-document-editor" id="document-editor">
      <h2 className="admin-secondary-title">{editId ? 'Cập nhật biểu mẫu' : 'Thêm biểu mẫu'}</h2>
      <form className="row g-3" onSubmit={save}>
        <div className="col-md-6"><label className="form-label">Tên tài liệu *</label><input className="form-control" required maxLength="255" value={form.tenTaiLieu} onChange={event => setForm({ ...form, tenTaiLieu: event.target.value })} /></div>
        <div className="col-md-6"><label className="form-label">Loại *</label><select className="form-select" value={form.loaiTaiLieu} onChange={event => setForm({ ...form, loaiTaiLieu: event.target.value })}>{categories.map(item => <option key={item} value={item}>{categoryLabels[item]}</option>)}</select></div>
        <div className="col-md-6"><label className="form-label">Đối tượng áp dụng</label><select className="form-select" value={form.doiTuong} onChange={event => setForm({ ...form, doiTuong: event.target.value })}>{['SINH_VIEN', 'GIANG_VIEN', 'MENTOR', 'TAT_CA'].map(item => <option key={item} value={item}>{roleLabels[item]}</option>)}</select></div>
        <div className="col-md-6"><label className="form-label">Đợt thực tập (để trống nếu dùng chung)</label><select className="form-select" value={form.dotThucTapId || ''} onChange={event => setForm({ ...form, dotThucTapId: event.target.value })}><option value="">Dùng chung</option>{periods.map(period => <option key={period.id} value={period.id}>{period.hocKy} · {period.namHoc}</option>)}</select></div>
        <div className="col-md-8"><label className="form-label">Mô tả</label><textarea className="form-control" rows="2" maxLength="20000" value={form.moTa || ''} onChange={event => setForm({ ...form, moTa: event.target.value })} /></div>
        <div className="col-md-4"><label className="form-label">Tệp PDF/DOC/DOCX/ảnh {editId ? '(không bắt buộc nếu giữ tệp cũ)' : '*'}</label><input className="form-control" type="file" accept=".pdf,.doc,.docx,.jpg,.jpeg,.png" required={!editId} onChange={event => setForm({ ...form, file: event.target.files?.[0] || null })} /></div>
        <div className="col-12 form-check ms-2"><input className="form-check-input" type="checkbox" id="publish-document" checked={!!form.congBo} onChange={event => setForm({ ...form, congBo: event.target.checked })} /><label className="form-check-label" htmlFor="publish-document">Công bố cho đối tượng đã chọn</label></div>
        <div className="col-12 d-flex gap-2"><button className="btn btn-primary" disabled={busy}>{busy ? 'Đang lưu...' : 'Lưu biểu mẫu'}</button>{editId && <button type="button" className="btn btn-light border" onClick={() => { setEditId(''); setForm(initialForm) }}>Hủy sửa</button>}</div>
      </form>
    </section>

    <section className="admin-panel mt-3 student-list-panel">
      <h2 className="admin-secondary-title">Hồ sơ sinh viên đã nộp</h2>
      <div className="table-responsive"><table className="table align-middle student-table"><thead><tr><th>Sinh viên</th><th>Đợt</th><th>Loại tài liệu</th><th>Tệp</th><th>Ngày nộp</th><th>Trạng thái</th><th>Thao tác</th></tr></thead><tbody>
        {submissions.map(row => <tr key={row.id}><td>{row.hoTen}<small className="d-block">{row.maSinhVien}</small></td><td>{row.hocKy} · {row.namHoc}</td><td>{categoryLabels[row.loaiTaiLieu] || row.loaiTaiLieu}</td><td>{row.tenFile}</td><td className="date-cell">{row.ngayNop?.slice(0, 10) || '—'}</td><td className="status-cell"><span>{documentLabels[row.trangThai] || 'Chưa xác định'}</span>{row.nhanXet && <small className="d-block">{row.nhanXet}</small>}</td><td className="actions-cell"><div className="student-actions submission-actions"><button type="button" className="btn btn-sm action-view" title="Xem hồ sơ" aria-label={`Xem hồ sơ của ${row.hoTen}`} onClick={() => viewSubmission(row)}><Icon name="eye" /><span>Xem</span></button><button type="button" className="btn btn-sm action-download" title="Tải hồ sơ" aria-label={`Tải hồ sơ của ${row.hoTen}`} onClick={() => downloadSubmission(row)}><Icon name="download" /><span>Tải</span></button><button type="button" className="btn btn-sm action-approve" title="Duyệt hồ sơ" aria-label={`Duyệt hồ sơ của ${row.hoTen}`} onClick={() => review(row, 'DA_DUYET')}><Icon name="check-circle" /><span>Duyệt</span></button><button type="button" className="btn btn-sm action-supplement" title="Yêu cầu bổ sung" aria-label={`Yêu cầu bổ sung hồ sơ của ${row.hoTen}`} onClick={() => review(row, 'CAN_BO_SUNG')}><Icon name="arrow-return-left" /><span>Yêu cầu bổ sung</span></button><button type="button" className="btn btn-sm action-reject" title="Từ chối hồ sơ" aria-label={`Từ chối hồ sơ của ${row.hoTen}`} onClick={() => review(row, 'TU_CHOI')}><Icon name="x-circle" /><span>Từ chối</span></button></div></td></tr>)}
        {!submissions.length && <tr><td colSpan="7" className="text-center">Chưa có hồ sơ sinh viên nộp.</td></tr>}
      </tbody></table></div>
    </section>

    <dialog ref={detailDialog} className="student-modal" aria-labelledby="submission-detail-title" onCancel={event => { event.preventDefault(); setSelectedSubmission(null) }} onClose={() => setSelectedSubmission(null)}>
      <header><h2 id="submission-detail-title">Chi tiết hồ sơ sinh viên</h2><button className="btn" type="button" aria-label="Đóng" onClick={() => setSelectedSubmission(null)}>Đóng</button></header>
      <div className="student-modal-body">{selectedSubmission?.loading ? <p role="status">Đang tải hồ sơ...</p> : selectedSubmission?.error ? <p className="alert alert-danger" role="alert">{selectedSubmission.error}</p> : selectedSubmission && <><dl className="student-details">{[['MSSV', selectedSubmission.maSinhVien], ['Họ tên', selectedSubmission.hoTen], ['Đợt thực tập', `${selectedSubmission.hocKy} · ${selectedSubmission.namHoc}`], ['Loại tài liệu', categoryLabels[selectedSubmission.loaiTaiLieu] || selectedSubmission.loaiTaiLieu], ['Tệp đính kèm', selectedSubmission.tenFile], ['Ngày nộp', selectedSubmission.ngayNop?.slice(0, 10)], ['Trạng thái', documentLabels[selectedSubmission.trangThai] || 'Chưa xác định'], ['Nhận xét xử lý', selectedSubmission.nhanXet || 'Chưa có nhận xét']].map(([label, value]) => <div key={label}><dt>{label}</dt><dd>{value || '—'}</dd></div>)}</dl><button type="button" className="btn btn-outline-primary mt-4" onClick={() => downloadSubmission(selectedSubmission)}>Tải tệp hồ sơ</button></>}</div>
      <footer><button className="btn btn-light border" type="button" onClick={() => setSelectedSubmission(null)}>Đóng</button></footer>
    </dialog>
    <dialog ref={deleteDialog} className="student-modal admin-document-confirm" aria-labelledby="delete-document-title" onCancel={event => { event.preventDefault(); if (!deleting) setDeleteTarget(null) }} onClose={() => { if (!deleting) setDeleteTarget(null) }}>
      <header><h2 id="delete-document-title">Xác nhận xóa biểu mẫu</h2><button className="btn" type="button" aria-label="Đóng" disabled={deleting} onClick={() => setDeleteTarget(null)}>Đóng</button></header>
      <div className="student-modal-body"><p>Bạn có chắc muốn xóa biểu mẫu <strong>{deleteTarget?.tenTaiLieu}</strong>?</p><p className="text-secondary mb-0">Nếu hồ sơ sinh viên đã tham chiếu biểu mẫu này, hệ thống sẽ ngừng công bố và giữ nguyên hồ sơ cùng tệp liên quan.</p></div>
      <footer><button className="btn btn-light border" type="button" disabled={deleting} onClick={() => setDeleteTarget(null)}>Hủy</button><button className="btn btn-danger" type="button" disabled={deleting} onClick={removeTemplate}>{deleting ? 'Đang xử lý...' : 'Xóa biểu mẫu'}</button></footer>
    </dialog>
  </div>
}

async function downloadSubmission(row) {
  const { data } = await api.get(`/admin/documents/submission/${row.id}/download`, { responseType: 'blob' })
  const url = URL.createObjectURL(data), anchor = document.createElement('a')
  anchor.href = url; anchor.download = row.tenFile || 'ho-so'; document.body.appendChild(anchor); anchor.click(); anchor.remove()
  window.setTimeout(() => URL.revokeObjectURL(url), 1000)
}
