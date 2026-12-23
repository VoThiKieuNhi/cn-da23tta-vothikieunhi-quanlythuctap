import { useEffect, useMemo, useState } from 'react'
import { StudentHeader } from '../../components/StudentWorkspace'
import { downloadPrivateDocument, getDocumentSubmissions, getDocuments, submitDocument } from '../../services/documentService'
import { getMyRegistration } from '../../services/studentInternshipService'
import '../../assets/css/student-admin.css'

const types = [
  ['PHIEU_DANG_KY', 'Phiếu đăng ký thực tập'], ['DON_XIN_THUC_TAP', 'Đơn xin thực tập'],
  ['GIAY_GIOI_THIEU', 'Giấy giới thiệu thực tập'], ['GIAY_TIEP_NHAN', 'Giấy tiếp nhận/xác nhận doanh nghiệp'],
  ['KE_HOACH', 'Kế hoạch thực tập'], ['NHAT_KY', 'Nhật ký thực tập'], ['DE_CUONG', 'Mẫu đề cương thực tập'],
  ['BAO_CAO_GIUA_KY', 'Mẫu báo cáo giữa kỳ'], ['BAO_CAO_CUOI_KY', 'Mẫu báo cáo cuối kỳ'],
  ['NHAN_XET_DOANH_NGHIEP', 'Phiếu nhận xét doanh nghiệp'], ['PHIEU_DANH_GIA', 'Phiếu đánh giá giảng viên'],
  ['XAC_NHAN_HOAN_THANH', 'Phiếu xác nhận hoàn thành'],
]

export default function StudentDocuments() {
  const [state, setState] = useState({ loading: true })
  const [form, setForm] = useState({ loaiTaiLieu: 'GIAY_TIEP_NHAN', dotThucTapId: '', file: null })
  const [search, setSearch] = useState('')
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState('')
  const [revision, setRevision] = useState(0)

  useEffect(() => {
    const controller = new AbortController()
    Promise.all([getDocuments({}, controller.signal), getDocumentSubmissions(controller.signal), getMyRegistration(controller.signal)])
      .then(([documents, submissions, mine]) => {
        if (controller.signal.aborted) return
        const registrations = mine.data.filter(item => ['DA_DUYET', 'DANG_THUC_TAP', 'HOAN_THANH'].includes(item.trangThai))
        setState({ documents, submissions, registrations })
      })
      .catch(() => { if (!controller.signal.aborted) setState({ error: true }) })
    return () => controller.abort()
  }, [revision])

  const visibleDocuments = useMemo(() => {
    const term = search.trim().toLocaleLowerCase('vi')
    return (state.documents || []).filter(document => !term || `${document.tenTaiLieu} ${document.loaiTaiLieu} ${document.moTa || ''}`.toLocaleLowerCase('vi').includes(term))
  }, [state.documents, search])

  async function send(event) {
    event.preventDefault()
    setBusy(true); setMessage('')
    try {
      if (!form.file) throw new Error('Vui lòng chọn tệp.')
      const body = new FormData()
      body.append('dotThucTapId', form.dotThucTapId)
      body.append('loaiTaiLieu', form.loaiTaiLieu)
      body.append('file', form.file)
      await submitDocument(body)
      setMessage('Đã nộp tài liệu. Trạng thái hiện tại: Đã nộp.')
      setForm(current => ({ ...current, file: null }))
      event.currentTarget.reset()
      setRevision(value => value + 1)
    } catch (error) {
      setMessage(error.response?.data?.message || error.message || 'Không thể nộp tài liệu.')
    } finally { setBusy(false) }
  }

  return <>
    <StudentHeader title="Thủ tục & biểu mẫu" subtitle="Tải tài liệu chính thức và theo dõi hồ sơ bạn đã nộp." />
    {state.error ? <div className="alert alert-danger">Không thể tải danh mục tài liệu.</div> : state.loading ? <p role="status">Đang tải tài liệu...</p> : <>
      <section className="admin-panel">
        <h2>Biểu mẫu đã công bố</h2>
        <label className="visually-hidden" htmlFor="document-search">Tìm biểu mẫu</label>
        <input id="document-search" className="form-control mb-3" placeholder="Tìm theo tên, loại hoặc mô tả..." value={search} onChange={event => setSearch(event.target.value)} />
        {types.map(([key, label]) => {
          const matches = visibleDocuments.filter(document => document.loaiTaiLieu === key)
          if (!matches.length) return null
          return <div key={key} className="d-flex justify-content-between align-items-center border-bottom py-2 gap-3 flex-wrap">
            <div><strong><i className="bi bi-file-earmark-text me-2 text-primary" />{label}</strong>{matches.map(document => <small key={document.id} className="d-block text-secondary ms-4">{document.tenTaiLieu} — {document.moTa || 'Chưa có mô tả'}</small>)}</div>
            <div className="d-flex gap-2 flex-wrap">{matches.map(document => <button key={document.id} className="btn btn-sm btn-outline-primary" onClick={() => downloadPrivateDocument('template', document.id, document.tenFile)}>{document.tenTaiLieu} · v{document.phienBan} · Tải</button>)}</div>
          </div>
        })}
        {!visibleDocuments.length && <p className="text-secondary mt-3">{state.documents.length ? 'Không tìm thấy biểu mẫu phù hợp.' : 'Chưa có biểu mẫu được công bố.'}</p>}
      </section>

      <section className="admin-panel mt-3">
        <h2>Nộp tài liệu đã điền</h2>
        {message && <div className="alert alert-info" role="status">{message}</div>}
        <form className="row g-3" onSubmit={send}>
          <div className="col-md-4"><label className="form-label" htmlFor="document-period">Đợt thực tập</label><select id="document-period" className="form-select" required value={form.dotThucTapId} onChange={event => setForm({ ...form, dotThucTapId: event.target.value })}><option value="">Chọn đợt đã duyệt</option>{state.registrations.map(item => <option key={item.id} value={item.dotThucTapId}>{item.hocKy} · {item.namHoc}</option>)}</select></div>
          <div className="col-md-4"><label className="form-label" htmlFor="document-type">Loại tài liệu</label><select id="document-type" className="form-select" value={form.loaiTaiLieu} onChange={event => setForm({ ...form, loaiTaiLieu: event.target.value })}>{types.map(([key, label]) => <option key={key} value={key}>{label}</option>)}</select></div>
          <div className="col-md-4"><label className="form-label" htmlFor="document-file">Tệp PDF/DOC/DOCX/JPG/PNG</label><input id="document-file" className="form-control" type="file" accept=".pdf,.doc,.docx,.jpg,.jpeg,.png" required onChange={event => setForm({ ...form, file: event.target.files?.[0] || null })} /></div>
          <div className="col-12"><button className="btn btn-primary" disabled={busy || !state.registrations.length}>{busy ? 'Đang gửi...' : 'Nộp tài liệu'}</button></div>
        </form>
        {!state.registrations.length && <p className="text-secondary mt-2">Cần có đăng ký thực tập đã được duyệt để nộp tài liệu.</p>}
      </section>

      <section className="admin-panel mt-3"><h2>Hồ sơ đã nộp</h2><div className="table-responsive"><table className="table align-middle"><thead><tr><th>Loại tài liệu</th><th>Đợt</th><th>Tệp</th><th>Ngày nộp</th><th>Trạng thái</th><th>Nhận xét</th><th /></tr></thead><tbody>
        {state.submissions.length ? state.submissions.map(item => <tr key={item.id}><td>{types.find(([key]) => key === item.loaiTaiLieu)?.[1] || item.loaiTaiLieu}</td><td>{item.hocKy} · {item.namHoc}</td><td>{item.tenFile}</td><td>{item.ngayNop?.slice(0, 10) || '—'}</td><td>{item.trangThai}</td><td>{item.nhanXet || '—'}</td><td><button className="btn btn-sm btn-outline-primary" onClick={() => downloadPrivateDocument('submission', item.id, item.tenFile)}>Tải</button></td></tr>) : <tr><td colSpan="7" className="text-center">Chưa có tài liệu đã nộp.</td></tr>}
      </tbody></table></div></section>
    </>}
  </>
}
