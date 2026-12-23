import { useEffect, useMemo, useState } from 'react'
import { StudentHeader } from '../../components/StudentWorkspace'
import { downloadPrivateDocument, getDocumentSubmissions, getDocuments, submitDocument } from '../../services/documentService'
import { getMyRegistration } from '../../services/studentInternshipService'
import Icon from '../../components/ui/Icon'

const typeLabels = {
  PHIEU_DANG_KY: 'Phiếu đăng ký thực tập',
  DON_XIN_THUC_TAP: 'Đơn xin thực tập',
  GIAY_GIOI_THIEU: 'Giấy giới thiệu thực tập',
  GIAY_TIEP_NHAN: 'Giấy xác nhận tiếp nhận',
  KE_HOACH: 'Kế hoạch thực tập',
  NHAT_KY: 'Nhật ký thực tập',
  DE_CUONG: 'Đề cương thực tập',
  BAO_CAO_GIUA_KY: 'Báo cáo giữa kỳ',
  BAO_CAO_CUOI_KY: 'Báo cáo thực tập',
  NHAN_XET_DOANH_NGHIEP: 'Phiếu nhận xét doanh nghiệp',
  PHIEU_DANH_GIA: 'Phiếu đánh giá giảng viên',
  XAC_NHAN_HOAN_THANH: 'Xác nhận hoàn thành thực tập',
  KHAC: 'Tài liệu khác',
}
const statusLabels = { DA_NOP: 'Đã nộp', CHO_KIEM_TRA: 'Chờ duyệt', DA_DUYET: 'Đã duyệt', CAN_BO_SUNG: 'Cần bổ sung', TU_CHOI: 'Từ chối' }

function fileSize(bytes) {
  const size = Number(bytes)
  if (!Number.isFinite(size) || size <= 0) return 'Chưa có thông tin dung lượng'
  return size < 1024 * 1024 ? `${Math.max(1, Math.round(size / 1024))} KB` : `${(size / (1024 * 1024)).toFixed(1)} MB`
}

function fileFormat(name = '') {
  return name.split('.').pop()?.toUpperCase() || 'TỆP'
}

export default function StudentDocuments() {
  const [state, setState] = useState({ loading: true, documents: [], submissions: [], registrations: [] })
  const [form, setForm] = useState({ loaiTaiLieu: 'PHIEU_DANG_KY', dotThucTapId: '', taiLieuBieuMauId: '', file: null })
  const [search, setSearch] = useState('')
  const [typeFilter, setTypeFilter] = useState('ALL')
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState('')
  const [dragging, setDragging] = useState(false)
  const [revision, setRevision] = useState(0)

  useEffect(() => {
    const controller = new AbortController()
    Promise.all([getDocuments({}, controller.signal), getDocumentSubmissions(controller.signal), getMyRegistration(controller.signal)])
      .then(([documents, submissions, mine]) => {
        if (controller.signal.aborted) return
        const registrations = (Array.isArray(mine.data) ? mine.data : []).filter(item => ['DA_DUYET', 'DANG_THUC_TAP', 'HOAN_THANH'].includes(item.trangThai))
        setState({ loading: false, documents: documents || [], submissions: submissions || [], registrations })
        setForm(current => ({ ...current, dotThucTapId: current.dotThucTapId || String(registrations[0]?.dotThucTapId || '') }))
      })
      .catch(() => { if (!controller.signal.aborted) setState(current => ({ ...current, loading: false, error: true })) })
    return () => controller.abort()
  }, [revision])

  const selectedRegistration = state.registrations.find(item => String(item.dotThucTapId) === String(form.dotThucTapId))
  const availableTypes = useMemo(() => Object.entries(typeLabels).filter(([type]) => !(type === 'GIAY_TIEP_NHAN' && selectedRegistration?.tenFileXacNhan)), [selectedRegistration])
  const availableTemplates = state.documents.filter(item => item.loaiTaiLieu === form.loaiTaiLieu && (item.dotThucTapId == null || String(item.dotThucTapId) === String(form.dotThucTapId)))

  const visibleDocuments = useMemo(() => {
    const term = search.trim().toLocaleLowerCase('vi')
    return state.documents.filter(document => (typeFilter === 'ALL' || document.loaiTaiLieu === typeFilter)
      && (!term || `${document.tenTaiLieu} ${document.loaiTaiLieu} ${document.moTa || ''}`.toLocaleLowerCase('vi').includes(term)))
  }, [state.documents, search, typeFilter])

  const pendingCount = state.submissions.filter(item => ['DA_NOP', 'CHO_KIEM_TRA'].includes(item.trangThai)).length
  const approvedCount = state.submissions.filter(item => item.trangThai === 'DA_DUYET').length

  function chooseFile(file) {
    if (!file) return
    setForm(current => ({ ...current, file }))
  }

  async function send(event) {
    event.preventDefault()
    setBusy(true); setMessage('')
    try {
      if (!form.file) throw new Error('Vui lòng chọn tệp cần nộp.')
      const body = new FormData()
      body.append('dotThucTapId', form.dotThucTapId)
      body.append('loaiTaiLieu', form.loaiTaiLieu)
      if (form.taiLieuBieuMauId) body.append('taiLieuBieuMauId', form.taiLieuBieuMauId)
      body.append('file', form.file)
      await submitDocument(body)
      setMessage('Đã nộp hồ sơ. Trạng thái hiện tại: Chờ duyệt.')
      setForm(current => ({ ...current, file: null }))
      event.currentTarget.reset()
      setRevision(value => value + 1)
    } catch (error) {
      setMessage(error.response?.data?.message || error.message || 'Không thể nộp hồ sơ.')
    } finally { setBusy(false) }
  }

  return <>
    <StudentHeader title="Thủ tục & biểu mẫu" subtitle="Tải biểu mẫu đã công bố và theo dõi hồ sơ bạn đã nộp." />
    {state.error ? <div className="alert alert-danger">Không thể tải danh mục tài liệu.</div> : state.loading ? <p role="status">Đang tải biểu mẫu…</p> : <>
      <section className="row g-3 mb-3" aria-label="Thống kê hồ sơ">
        {[
          ['Biểu mẫu đã công bố', state.documents.length, 'file-earmark-text', 'text-primary', 'bg-primary-subtle'],
          ['Hồ sơ đã nộp', state.submissions.length, 'folder-check', 'text-info', 'bg-info-subtle'],
          ['Hồ sơ chờ duyệt', pendingCount, 'hourglass', 'text-warning', 'bg-warning-subtle'],
          ['Hồ sơ đã duyệt', approvedCount, 'check-circle', 'text-success', 'bg-success-subtle'],
        ].map(([label, value, icon, color, background]) => <div className="col-6 col-xl-3" key={label}>
          <article className="admin-panel h-100 d-flex align-items-center gap-3">
            <span className={`d-flex align-items-center justify-content-center rounded-3 ${background} ${color}`} style={{ width: 46, height: 46 }}><Icon name={icon} size={23} /></span>
            <div><small className="text-secondary d-block">{label}</small><strong className="fs-4">{value}</strong></div>
          </article>
        </div>)}
      </section>

      <section className="admin-panel mb-3">
        <div className="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
          <div><h2 className="h5 mb-1">Biểu mẫu đã công bố</h2><p className="text-secondary small mb-0">Tài liệu do hệ thống cung cấp; mở tệp để chỉnh sửa bằng ứng dụng phù hợp.</p></div>
          <span className="badge text-bg-light">{visibleDocuments.length} tài liệu</span>
        </div>
        <div className="row g-2 mb-3">
          <div className="col-md-7"><label className="visually-hidden" htmlFor="document-search">Tìm biểu mẫu</label><input id="document-search" className="form-control" placeholder="Tìm theo tên hoặc mô tả…" value={search} onChange={event => setSearch(event.target.value)} /></div>
          <div className="col-md-5"><label className="visually-hidden" htmlFor="document-type-filter">Loại tài liệu</label><select id="document-type-filter" className="form-select" value={typeFilter} onChange={event => setTypeFilter(event.target.value)}><option value="ALL">Tất cả loại tài liệu</option>{Object.entries(typeLabels).map(([key, label]) => <option value={key} key={key}>{label}</option>)}</select></div>
        </div>
        {visibleDocuments.length ? <div className="row g-3">{visibleDocuments.map(document => <article className="col-12 col-lg-6" key={document.id}>
          <div className="border rounded-3 p-3 h-100 d-flex align-items-start gap-3">
            <span className="d-flex align-items-center justify-content-center rounded-3 bg-primary-subtle text-primary flex-shrink-0" style={{ width: 44, height: 44 }}><Icon name="file-earmark-text" size={22} /></span>
            <div className="flex-grow-1 overflow-hidden">
              <strong className="d-block">{document.tenTaiLieu}</strong>
              <p className="small text-secondary my-1">{document.moTa || 'Chưa có mô tả.'}</p>
              <small className="text-secondary d-block">{fileFormat(document.tenFile)} · {fileSize(document.kichThuocBytes)} · v{document.phienBan}</small>
              <small className="text-secondary d-block">Công bố: {document.ngayCongBo ? new Date(document.ngayCongBo).toLocaleDateString('vi-VN') : 'Chưa có thông tin'}</small>
              <button type="button" className="btn btn-sm btn-outline-primary mt-2" onClick={() => downloadPrivateDocument('template', document.id, document.tenFile)}><Icon name="download" className="me-1" />Tải biểu mẫu</button>
            </div>
          </div>
        </article>)}</div> : <div className="text-center py-4"><Icon name="folder2-open" size={30} className="text-secondary mb-2" /><p className="text-secondary mb-0">{state.documents.length ? 'Không tìm thấy biểu mẫu phù hợp.' : 'Chưa có biểu mẫu được công bố cho tài khoản hoặc đợt thực tập của bạn.'}</p></div>}
      </section>

      <section className="admin-panel mb-3">
        <h2 className="h5 mb-1">Nộp hồ sơ thực tập</h2>
        <p className="small text-secondary">Chỉ nộp tài liệu cần Nhà trường xét duyệt. Nếu giấy tiếp nhận đã đính kèm hồ sơ đăng ký, bạn không cần nộp lại.</p>
        {message && <div className="alert alert-info" role="status">{message}</div>}
        <form className="row g-3" onSubmit={send}>
          <div className="col-md-4"><label className="form-label" htmlFor="document-period">Đợt thực tập</label><select id="document-period" className="form-select" required value={form.dotThucTapId} onChange={event => setForm(current => ({ ...current, dotThucTapId: event.target.value, taiLieuBieuMauId: '' }))}><option value="">Chọn đợt đã duyệt</option>{state.registrations.map(item => <option key={item.id} value={item.dotThucTapId}>{item.hocKy} · {item.namHoc}</option>)}</select></div>
          <div className="col-md-4"><label className="form-label" htmlFor="document-type">Loại hồ sơ</label><select id="document-type" className="form-select" required value={form.loaiTaiLieu} onChange={event => setForm(current => ({ ...current, loaiTaiLieu: event.target.value, taiLieuBieuMauId: '' }))}>{availableTypes.map(([key, label]) => <option key={key} value={key}>{label}</option>)}</select></div>
          <div className="col-md-4"><label className="form-label" htmlFor="document-template">Biểu mẫu tham chiếu (không bắt buộc)</label><select id="document-template" className="form-select" value={form.taiLieuBieuMauId} onChange={event => setForm(current => ({ ...current, taiLieuBieuMauId: event.target.value }))}><option value="">Không chọn biểu mẫu</option>{availableTemplates.map(document => <option key={document.id} value={document.id}>{document.tenTaiLieu}</option>)}</select></div>
          <div className="col-12">
            <label className="form-label" htmlFor="document-file">Tệp hồ sơ (PDF, DOC, DOCX, JPG, PNG; tối đa 10 MB)</label>
            <label className={`d-flex flex-column align-items-center justify-content-center border border-2 border-dashed rounded-3 p-4 text-center ${dragging ? 'bg-primary-subtle' : 'bg-light'}`} htmlFor="document-file" onDragOver={event => { event.preventDefault(); setDragging(true) }} onDragLeave={() => setDragging(false)} onDrop={event => { event.preventDefault(); setDragging(false); chooseFile(event.dataTransfer.files?.[0]) }}>
              <Icon name="cloud-arrow-up" size={30} className="text-primary mb-2" />
              <span>{form.file?.name || 'Kéo thả tệp vào đây hoặc nhấn để chọn'}</span>
              <input id="document-file" className="visually-hidden" type="file" accept=".pdf,.doc,.docx,.jpg,.jpeg,.png" required onChange={event => chooseFile(event.target.files?.[0])} />
              <small className="text-secondary mt-1">Tệp sẽ được kiểm tra định dạng trước khi lưu.</small>
            </label>
          </div>
          <div className="col-12"><button className="btn btn-primary" disabled={busy || !state.registrations.length}>{busy ? 'Đang gửi…' : 'Nộp hồ sơ'}</button></div>
        </form>
        {!state.registrations.length && <p className="text-secondary mt-2 mb-0">Cần có đăng ký thực tập đã được duyệt để nộp hồ sơ.</p>}
      </section>

      <section className="admin-panel"><h2 className="h5">Hồ sơ đã nộp</h2><div className="table-responsive"><table className="table align-middle"><thead><tr><th>Loại tài liệu</th><th>Đợt</th><th>Tệp</th><th>Ngày nộp</th><th>Trạng thái</th><th>Nhận xét</th><th /></tr></thead><tbody>
        {state.submissions.length ? state.submissions.map(item => <tr key={item.id}><td>{typeLabels[item.loaiTaiLieu] || item.loaiTaiLieu}</td><td>{item.hocKy} · {item.namHoc}</td><td>{item.tenFile}</td><td>{item.ngayNop ? new Date(item.ngayNop).toLocaleDateString('vi-VN') : '—'}</td><td><span className={`badge ${item.trangThai === 'DA_DUYET' ? 'text-bg-success' : item.trangThai === 'CAN_BO_SUNG' || item.trangThai === 'TU_CHOI' ? 'text-bg-warning' : 'text-bg-secondary'}`}>{statusLabels[item.trangThai] || item.trangThai}</span></td><td>{item.nhanXet || '—'}</td><td><button type="button" className="btn btn-sm btn-outline-primary" onClick={() => downloadPrivateDocument('submission', item.id, item.tenFile)}>Tải</button></td></tr>) : <tr><td colSpan="7" className="text-center text-secondary">Chưa có hồ sơ đã nộp.</td></tr>}
      </tbody></table></div></section>
    </>}
  </>
}
