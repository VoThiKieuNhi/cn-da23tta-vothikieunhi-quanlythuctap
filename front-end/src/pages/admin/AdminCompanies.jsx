import { formatDate } from '../../utils/dateFormat'
import { emailError, isValidPhone, isValidCompanyPhone, messages } from '../../utils/validators'
import { useEffect, useRef, useState } from 'react'
import { getCompanies, getCompanyById, createCompany, updateCompany, deleteCompany, createSupervisor, updateSupervisor, deleteSupervisor, setCompanyActive, setSupervisorActive, setDefaultSupervisor, createMentorAccount, getCompanyStudents } from '../../services/companyAdminService'
import Icon from '../../components/ui/Icon'
import { evaluationLabels, registrationLabels } from '../../utils/statusLabels'

const companyFields = [
  ['tenDoanhNghiep', 'Tên doanh nghiệp', 200, true], ['diaChi', 'Địa chỉ', undefined, true],
  ['soDienThoai', 'Số điện thoại', 20], ['email', 'Email liên hệ doanh nghiệp', 150],
  ['linhVucHoatDong', 'Lĩnh vực hoạt động', 200], ['nguoiDaiDien', 'Người đại diện', 150], ['maSoThue','Mã số thuế',30], ['website','Website',255],
]
const supervisorFields = [['hoTen', 'Họ tên', 150, true], ['chucVu', 'Chức vụ', 100], ['email', 'Email đăng nhập cán bộ', 150], ['soDienThoai', 'Số điện thoại', 20]]
function validate(data, fields) {
  const errors = {}
  for (const [key, label, max, required] of fields) {
    if (required && !data[key]?.trim()) errors[key] = `Vui lòng nhập ${label.toLowerCase()}.`
    else if (max && Array.from(data[key] || '').length > max) errors[key] = `Tối đa ${max} ký tự.`
  }
  if (data.email?.trim() && emailError(data.email)) errors.email = emailError(data.email)
  if (fields === supervisorFields && data.soDienThoai?.trim() && !isValidPhone(data.soDienThoai)) errors.soDienThoai = messages.phone
  if (fields === companyFields && data.soDienThoai?.trim() && !isValidCompanyPhone(data.soDienThoai)) errors.soDienThoai = 'Số điện thoại doanh nghiệp không hợp lệ.'
  return errors
}

function Dialog({ title, children, onClose, busy = false, compact = false }) {
  const ref = useRef(null)
  const titleId = compact ? 'supervisor-dialog-title' : 'company-dialog-title'
  useEffect(() => { const element = ref.current; element.showModal(); return () => element.close() }, [])
  return <dialog ref={ref} className={`student-modal ${compact ? 'company-supervisor-modal' : ''}`} aria-labelledby={titleId} onCancel={e => { e.preventDefault(); if (!busy) onClose() }}>
    <header><h2 id={titleId}>{title}</h2><button type="button" className="admin-icon-button" aria-label="Đóng" disabled={busy} onClick={onClose}><Icon name="x-lg" /></button></header>{children}
  </dialog>
}

function EditDialog({ mode, record, companyId, supervisor = false, onClose, onSaved }) {
  const fields = supervisor ? supervisorFields : companyFields
  const noun = supervisor ? 'cán bộ hướng dẫn' : 'doanh nghiệp'
  const [form, setForm] = useState(() => Object.fromEntries(fields.map(([key]) => [key, record?.[key] || ''])))
  const [busy, setBusy] = useState(false)
  const saving = useRef(false)
  const [error, setError] = useState('')
  const [errors, setErrors] = useState({})
  const [accountState, setAccountState] = useState({ loading: true })
  const [accountRevision, setAccountRevision] = useState(0)
  const [accountNotice, setAccountNotice] = useState('')
  const title = `${mode === 'create' ? 'Thêm' : mode === 'edit' ? 'Sửa' : 'Xóa'} ${noun}`
  useEffect(() => {
    if (supervisor || mode !== 'edit' || !record?.id) return
    const controller = new AbortController()
    getCompanyById(record.id, controller.signal)
      .then(data => { if (!controller.signal.aborted) setAccountState({ data }) })
      .catch(() => { if (!controller.signal.aborted) setAccountState({ error: true }) })
    return () => controller.abort()
  }, [supervisor, mode, record?.id, accountRevision])
  async function submit(e) {
    e.preventDefault()
    if (saving.current) return
    const next = mode === 'delete' ? {} : validate(form, fields)
    setErrors(next)
    if (Object.keys(next).length) return
    saving.current = true; setBusy(true); setError('')
    try {
      const data = Object.fromEntries(fields.map(([key]) => [key, form[key].trim()]))
      if (supervisor) {
        if (mode === 'delete') await deleteSupervisor(companyId, record.id)
        else if (mode === 'create') await createSupervisor(companyId, data)
        else await updateSupervisor(companyId, record.id, data)
      } else {
        if (mode === 'delete') await deleteCompany(record.id)
        else if (mode === 'create') await createCompany(data)
        else await updateCompany(record.id, data)
      }
      onSaved(`${title} thành công.`)
    } catch (err) {
      const duplicateField = err.response?.status === 409 ? err.response?.data?.field : null
      if (duplicateField) { setErrors(current => ({ ...current, [duplicateField]: err.response?.data?.message || 'Thông tin đã tồn tại.' })); setError(''); return }
      setError(err.response?.data?.message || 'Không thể lưu thay đổi. Vui lòng thử lại.')
    }
    finally { saving.current = false; setBusy(false) }
  }
  return <Dialog title={title} onClose={onClose} busy={busy} compact={supervisor}>
    <form onSubmit={submit} noValidate><div className="student-modal-body">
      {error && <div className="alert alert-danger py-2" role="alert">{error}</div>}
      {mode === 'delete' ? <><p>Bạn có chắc muốn xóa {noun} này?</p><div className="student-delete-person"><strong>{supervisor ? record.hoTen : record.tenDoanhNghiep}</strong>{!supervisor && <span>{record.diaChi}</span>}</div><p className="small text-secondary mt-3 mb-0">Thao tác không thể hoàn tác.{!supervisor && ' Các cán bộ chưa được sử dụng cũng sẽ bị xóa.'}</p></>
        : <div className="student-form-grid">{fields.map(([key, label, max, required]) => <div key={key}><label className="form-label" htmlFor={`${supervisor ? 'supervisor' : 'company'}-${key}`}>{label}{required && <span className="text-danger"> *</span>}</label><input id={`${supervisor ? 'supervisor' : 'company'}-${key}`} className={`form-control ${errors[key] ? 'is-invalid' : ''}`} type={key === 'email' ? 'email' : key === 'soDienThoai' ? 'tel' : 'text'} value={form[key]} maxLength={max} inputMode={key === 'soDienThoai' ? 'numeric' : undefined} disabled={busy} onChange={e => { setForm({ ...form, [key]: e.target.value }); setErrors(current => { const next={...current}; delete next[key]; return next }) }} aria-invalid={!!errors[key]} aria-describedby={errors[key] ? `company-error-${key}` : undefined} />{errors[key] && <div className="invalid-feedback d-block" id={`company-error-${key}`}>{errors[key]}</div>}</div>)}</div>}
    </div><footer><button type="button" className="btn btn-light border" disabled={busy} onClick={onClose}>Hủy</button><button className={`btn ${mode === 'delete' ? 'btn-danger' : 'btn-primary'}`} disabled={busy}>{busy ? <><span className="spinner-border spinner-border-sm me-2" />Đang xử lý...</> : mode === 'edit' ? 'Lưu thay đổi' : title}</button></footer></form>
    {!supervisor && mode === 'edit' && <div className="student-modal-body company-edit-accounts">{accountNotice && <div className="alert alert-success py-2" role="status">{accountNotice}</div>}<MentorAccountsPanel companyId={record.id} companyName={record.tenDoanhNghiep} records={accountState.data?.canBoHuongDan || []} loading={accountState.loading} error={accountState.error} onSaved={message => { setAccountNotice(message); setAccountRevision(value => value + 1) }} /></div>}
  </Dialog>
}

function CreateMentorAccountDialog({ companyId, companyName, supervisor, onClose, onSaved }) {
  const [form, setForm] = useState({ hoTen: supervisor?.hoTen || '', chucVu: supervisor?.chucVu || '', email: supervisor?.email || '', soDienThoai: supervisor?.soDienThoai || '', dangHoatDong: supervisor?.dangHoatDong ?? true })
  const [errors, setErrors] = useState({})
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  async function submit(event) {
    event.preventDefault()
    const next = {}
    if (!supervisor && !form.hoTen.trim()) next.hoTen = 'Vui lòng nhập họ và tên cán bộ.'
    if (!form.email.trim() || emailError(form.email, 'MENTOR')) next.email = emailError(form.email, 'MENTOR') || 'Vui lòng nhập email.'
    if (form.soDienThoai.trim() && !isValidPhone(form.soDienThoai)) next.soDienThoai = messages.phone
    setErrors(next)
    if (Object.keys(next).length) return
    setBusy(true); setError('')
    try {
      const result = supervisor
        ? await createMentorAccount(companyId, supervisor.id, { email: form.email, dangHoatDong: form.dangHoatDong })
        : await createSupervisor(companyId, { ...form, createAccount: true })
      onSaved(result.message || 'Đã tạo tài khoản cán bộ doanh nghiệp.')
    } catch (cause) {
      const duplicateField = cause.response?.status === 409 ? cause.response?.data?.field : null
      if (duplicateField) { setErrors(current => ({ ...current, [duplicateField]: cause.response?.data?.message || 'Thông tin đã tồn tại.' })); setError(''); return }
      setError(cause.response?.data?.message || 'Không thể tạo tài khoản cán bộ doanh nghiệp.')
    }
    finally { setBusy(false) }
  }
  return <Dialog title="Tạo tài khoản cán bộ doanh nghiệp" onClose={onClose} busy={busy}>
    <form onSubmit={submit} noValidate><div className="student-modal-body">
      {error && <div className="alert alert-danger py-2" role="alert">{error}</div>}
      <div className="student-form-grid">
        <div><label className="form-label" htmlFor="mentor-company">Doanh nghiệp trực thuộc</label><input id="mentor-company" className="form-control" value={companyName} readOnly /></div>
        {!supervisor && <><div><label className="form-label" htmlFor="mentor-name">Họ và tên cán bộ *</label><input id="mentor-name" className={`form-control ${errors.hoTen ? 'is-invalid' : ''}`} value={form.hoTen} maxLength={150} onChange={event => { setForm({ ...form, hoTen: event.target.value }); setErrors(current => ({...current,hoTen:''})) }} />{errors.hoTen && <div className="invalid-feedback">{errors.hoTen}</div>}</div>
        <div><label className="form-label" htmlFor="mentor-position">Chức vụ</label><input id="mentor-position" className="form-control" value={form.chucVu} maxLength={100} onChange={event => setForm({ ...form, chucVu: event.target.value })} /></div></>}
        <div><label className="form-label" htmlFor="mentor-email">Email đăng nhập *</label><input id="mentor-email" type="email" className={`form-control ${errors.email ? 'is-invalid' : ''}`} value={form.email} maxLength={150} onChange={event => { setForm({ ...form, email: event.target.value }); setErrors(current => ({...current,email:''})) }} />{errors.email && <div className="invalid-feedback">{errors.email}</div>}</div>
        <div><label className="form-label" htmlFor="mentor-phone">Số điện thoại</label><input id="mentor-phone" type="tel" inputMode="numeric" className={`form-control ${errors.soDienThoai ? 'is-invalid' : ''}`} value={form.soDienThoai} maxLength={20} onChange={event => setForm({ ...form, soDienThoai: event.target.value })} />{errors.soDienThoai && <div className="invalid-feedback">{errors.soDienThoai}</div>}</div>
        <p className="small text-secondary mb-0">Mật khẩu khởi tạo là 12345678. Cán bộ có thể tự đổi mật khẩu trong trang Thông tin cá nhân.</p>
        <label className="form-check form-switch align-self-center"><input className="form-check-input" type="checkbox" checked={form.dangHoatDong} disabled={busy} onChange={event => setForm({ ...form, dangHoatDong: event.target.checked })} /> Tài khoản đang hoạt động</label>
      </div>
    </div><footer><button type="button" className="btn btn-light border" disabled={busy} onClick={onClose}>Hủy</button><button type="submit" className="btn btn-primary" disabled={busy}>{busy ? 'Đang tạo...' : 'Tạo tài khoản'}</button></footer></form>
  </Dialog>
}

function CopyLoginEmail({ email }) {
  const [state, setState] = useState('')
  async function copy() {
    try {
      if (!navigator.clipboard?.writeText) throw new Error('Clipboard unavailable')
      await navigator.clipboard.writeText(email)
      setState('Đã sao chép')
    } catch {
      setState('Không sao chép được')
    }
    window.setTimeout(() => setState(''), 1800)
  }
  return <span className="company-login-email"><span title={email}>{email}</span><button type="button" className="btn btn-sm btn-light border" onClick={copy} aria-label={`Sao chép email đăng nhập ${email}`} title="Sao chép email đăng nhập"><Icon name="copy" size={15} />{state || 'Sao chép'}</button></span>
}

function MentorAccountsPanel({ companyId, companyName, records = [], loading = false, error = false, onSaved, onEditRecord, onToggle }) {
  const [newAccount, setNewAccount] = useState(false)
  const [target, setTarget] = useState(null)
  const [defaultBusy, setDefaultBusy] = useState(null)
  const [defaultError, setDefaultError] = useState('')
  function saved(message) {
    setNewAccount(false)
    setTarget(null)
    onSaved?.(message || 'Đã lưu tài khoản cán bộ hướng dẫn.')
  }
  async function makeDefault(record) {
    setDefaultBusy(record.id); setDefaultError('')
    try { const result = await setDefaultSupervisor(companyId, record.id); onSaved?.(result.message) }
    catch (cause) { setDefaultError(cause.response?.data?.message || 'Không thể cập nhật cán bộ mặc định.') }
    finally { setDefaultBusy(null) }
  }
  return <section className="mentor-accounts-panel" aria-labelledby={`mentor-accounts-${companyId}`}>
    <div className="mentor-accounts-heading"><div><h3 id={`mentor-accounts-${companyId}`} className="company-detail-title">Tài khoản cán bộ hướng dẫn</h3><p className="small text-secondary mb-0">Email liên hệ doanh nghiệp được quản lý riêng; email bên dưới là email đăng nhập của từng cán bộ.</p></div><button type="button" className="btn btn-outline-primary btn-sm" onClick={() => setNewAccount(true)}><Icon name="user-plus" size={16} /> Thêm tài khoản</button></div>
    <p className="mentor-bootstrap-note">Mật khẩu khởi tạo của tài khoản thử nghiệm: <strong>12345678</strong> (chỉ còn đúng nếu người dùng chưa tự đổi). Mật khẩu hiện tại không được hiển thị.</p>
    {defaultError && <div className="alert alert-danger py-2" role="alert">{defaultError}</div>}
    {loading ? <p className="small text-secondary" role="status">Đang tải danh sách tài khoản...</p>
      : error ? <p className="small text-danger" role="alert">Không thể tải danh sách tài khoản cán bộ hướng dẫn.</p>
        : records.length === 0 ? <div className="mentor-accounts-empty"><Icon name="person-plus" /><span>Doanh nghiệp chưa có cán bộ hướng dẫn hoặc tài khoản đăng nhập.</span></div>
          : <div className="table-responsive mentor-accounts-table-wrap"><table className="table align-middle student-table mentor-accounts-table"><thead><tr><th>Họ và tên cán bộ</th><th>Email đăng nhập</th><th>Số điện thoại</th><th>Chức vụ</th><th>Trạng thái tài khoản</th><th>Thao tác</th></tr></thead><tbody>{records.map(row => {
            const linked = Boolean(row.daCapTaiKhoan && row.emailDangNhap)
            const active = row.taiKhoanHoatDong === true
            return <tr key={row.id}><td className="fw-semibold">{row.hoTen}</td><td>{linked ? <><CopyLoginEmail email={row.emailDangNhap} />{row.laMacDinh && <span className="student-badge active d-inline-flex mt-1">Cán bộ mặc định</span>}</> : <span className="mentor-no-account">Chưa có tài khoản{row.email ? <small>Email hồ sơ: {row.email}</small> : null}</span>}</td><td>{row.soDienThoai || '—'}</td><td>{row.chucVu || '—'}</td><td><span className={`student-badge ${linked ? active ? 'active' : 'locked' : 'pending'}`}>{linked ? active ? 'Đang hoạt động' : 'Đã khóa' : 'Chưa cấp'}</span></td><td><div className="mentor-account-actions">{!linked && <button type="button" className="btn btn-sm btn-primary" onClick={() => setTarget(row)}>Cấp tài khoản</button>}{linked && active && !row.laMacDinh && <button type="button" className="btn btn-sm btn-outline-primary" disabled={defaultBusy !== null} onClick={() => makeDefault(row)}>{defaultBusy === row.id ? 'Đang lưu...' : 'Đặt mặc định'}</button>}{onEditRecord && <button type="button" className="btn btn-sm btn-light border" onClick={() => onEditRecord(row)} aria-label={`Sửa thông tin ${row.hoTen}`}><Icon name="pencil-square" size={15} /> Sửa</button>}{linked && onToggle && <button type="button" className="btn btn-sm btn-light border" onClick={() => onToggle(row)}>{active ? 'Khóa' : 'Mở khóa'}</button>}</div></td></tr>
          })}</tbody></table></div>}
    {newAccount && <CreateMentorAccountDialog companyId={companyId} companyName={companyName} onClose={() => setNewAccount(false)} onSaved={saved} />}
    {target && <CreateMentorAccountDialog key={target.id} companyId={companyId} companyName={companyName} supervisor={target} onClose={() => setTarget(null)} onSaved={saved} />}
  </section>
}

function CompanyDetail({ id, onClose, onChanged }) {
  const [state, setState] = useState({ loading: true })
  const [revision, setRevision] = useState(0)
  const [child, setChild] = useState(null)
  const [notice, setNotice] = useState('')
  const [students,setStudents]=useState([])
  useEffect(() => {
    const controller = new AbortController()
    Promise.all([getCompanyById(id, controller.signal),getCompanyStudents(id,controller.signal)]).then(([data,companyStudents]) => { if (!controller.signal.aborted) {setState({ data });setStudents(companyStudents)} })
      .catch(() => { if (!controller.signal.aborted) setState({ error: true }) })
    return () => controller.abort()
  }, [id, revision])
  function retry() { setState({ loading: true }); setRevision(value => value + 1) }
  function saved(message) { setChild(null); setNotice(message); retry(); onChanged() }
  const data = state.data
  return <Dialog title="Chi tiết doanh nghiệp" onClose={onClose} busy={!!child}>
    <div className="student-modal-body">
      {notice && <div className="alert alert-success py-2" role="status">{notice}</div>}
      {state.loading ? <p role="status"><span className="spinner-border spinner-border-sm me-2" />Đang tải thông tin...</p>
        : state.error ? <div role="alert"><p>Không thể tải thông tin doanh nghiệp.</p><button className="btn btn-primary" onClick={retry}>Thử lại</button></div>
          : data && <><h3 className="company-detail-title">Thông tin doanh nghiệp</h3><dl className="student-details">{companyFields.map(([key, label]) => <div key={key}><dt>{label}</dt><dd>{data[key] || '—'}</dd></div>)}<div><dt>Trạng thái</dt><dd>{data.dangHoatDong?'Đang hoạt động':'Đã ngừng hoạt động'}</dd></div><div><dt>Ngày tạo</dt><dd>{formatDate(data.ngayTao)}</dd></div></dl>
            <div className="company-supervisor-heading"><h3 className="company-detail-title">Hồ sơ cán bộ hướng dẫn</h3><button className="btn btn-primary" onClick={() => setChild({ mode: 'create' })}><Icon name="plus-lg" className="me-2" />Thêm cán bộ</button></div>
            <MentorAccountsPanel companyId={id} companyName={data.tenDoanhNghiep} records={data.canBoHuongDan || []} onSaved={saved} onEditRecord={record => setChild({ mode: 'edit', record })} onToggle={async record => { try { await setSupervisorActive(id, record.id, record.dangHoatDong === false); saved('Đã cập nhật trạng thái cán bộ.'); } catch (e) { setNotice(e.response?.data?.message || 'Không thể cập nhật trạng thái.'); } }} />
            <h3 className="company-detail-title mt-4">Sinh viên đã đăng ký tại doanh nghiệp</h3><div className="table-responsive"><table className="table align-middle student-table"><thead><tr><th>Sinh viên</th><th>Đợt</th><th>Trạng thái đăng ký</th><th>Đánh giá giảng viên</th></tr></thead><tbody>{students.map(s=><tr key={s.id}><td>{s.hoTen}<small className="d-block">{s.maSinhVien}</small></td><td>{s.hocKy} · {s.namHoc}</td><td className="status-cell">{registrationLabels[s.trangThai] || 'Chưa xác định'}</td><td className="status-cell">{evaluationLabels[s.trangThaiDanhGia] || 'Chưa đánh giá'}</td></tr>)}{!students.length&&<tr><td colSpan={4} className="text-center">Chưa có sinh viên đăng ký doanh nghiệp này.</td></tr>}</tbody></table></div>
          </>}
    </div><footer><button className="btn btn-light border" onClick={onClose} disabled={!!child}>Đóng</button></footer>
    {child && <EditDialog {...child} supervisor companyId={id} onClose={() => setChild(null)} onSaved={saved} />}
  </Dialog>
}

export default function AdminCompanies() {
  const [draft, setDraft] = useState({ search: '', linhVuc: '' })
  const [query, setQuery] = useState({ search: '', linhVuc: '', page: 1, limit: 10 })
  const [state, setState] = useState({ loading: true })
  const [options, setOptions] = useState([])
  const [revision, setRevision] = useState(0)
  const [modal, setModal] = useState(null)
  const [notice, setNotice] = useState('')
  useEffect(() => {
    const controller = new AbortController()
    getCompanies(query, controller.signal).then(response => {
      if (controller.signal.aborted) return
      if (query.page > Math.max(1, response.pagination.totalPages)) { setQuery(prev => ({ ...prev, page: Math.max(1, response.pagination.totalPages) })); return }
      setState({ response }); setOptions(response.filters.linhVuc)
    }).catch(() => { if (!controller.signal.aborted) setState({ error: true }) })
    return () => controller.abort()
  }, [query, revision])
  function reload() { setState({ loading: true }); setRevision(value => value + 1) }
  function change(next) { setState({ loading: true }); setQuery(next) }
  function saved(message) { setModal(null); setNotice(message); reload() }
  async function toggleCompany(record){try{await setCompanyActive(record.id,record.dangHoatDong===false);setNotice('Đã cập nhật trạng thái doanh nghiệp.');reload()}catch(e){setNotice(e.response?.data?.message||'Không thể cập nhật trạng thái doanh nghiệp.')}}
  const result = state.response, pagination = result?.pagination
  const pageCount = Math.max(1, pagination?.totalPages || 0)
  const start = Math.max(1, Math.min(query.page - 2, pageCount - 4))
  const pages = Array.from({ length: Math.min(5, pageCount) }, (_, i) => start + i)
  return <div className="student-admin company-admin">
    <div className="student-page-heading"><div><h1>Quản lý doanh nghiệp</h1><p>Quản lý thông tin doanh nghiệp và cán bộ hướng dẫn.</p></div><button className="btn btn-primary" onClick={() => setModal({ mode: 'create' })}><Icon name="plus-lg" className="me-2" />Thêm doanh nghiệp</button></div>
    {notice && <div className="alert alert-success d-flex align-items-center justify-content-between py-2" role="status">{notice}<button className="btn-close" aria-label="Đóng thông báo" onClick={() => setNotice('')} /></div>}
    <section className="admin-panel student-list-panel"><form className="student-filters" onSubmit={e => { e.preventDefault(); change({ ...query, ...draft, page: 1 }) }}>
      <div className="student-search"><Icon name="search" /><input className="form-control" placeholder="Tìm doanh nghiệp, email liên hệ hoặc email đăng nhập cán bộ..." aria-label="Tìm doanh nghiệp theo tên, địa chỉ, email liên hệ, email đăng nhập cán bộ hoặc người đại diện" maxLength={200} value={draft.search} onChange={e => setDraft({ ...draft, search: e.target.value })} /></div>
      <select className="form-select" aria-label="Lọc lĩnh vực" value={draft.linhVuc} onChange={e => { const next = { ...draft, linhVuc: e.target.value }; setDraft(next); change({ ...query, ...next, page: 1 }) }}><option value="">Tất cả lĩnh vực</option>{options.map(value => <option key={value} value={value}>{value}</option>)}</select>
      <button className="btn btn-primary">Tìm kiếm</button><button className="btn btn-light border" type="button" onClick={() => { setDraft({ search: '', linhVuc: '' }); change({ search: '', linhVuc: '', page: 1, limit: 10 }); setNotice('') }}><Icon name="arrow-clockwise" className="me-1" />Làm mới</button>
    </form>
      {state.loading ? <div className="admin-loading" role="status"><span className="spinner-border spinner-border-sm text-primary" /><p>Đang tải danh sách doanh nghiệp...</p></div>
        : state.error ? <div className="admin-empty" role="alert"><p>Không thể tải danh sách doanh nghiệp.</p><button className="btn btn-primary" onClick={reload}>Thử lại</button></div>
          : !result?.data.length ? <div className="admin-empty"><Icon name="buildings" /><p>{query.search || query.linhVuc ? 'Không tìm thấy doanh nghiệp phù hợp với bộ lọc.' : 'Chưa có doanh nghiệp trong hệ thống.'}</p>{!query.search && !query.linhVuc && <button className="btn btn-primary" onClick={() => setModal({ mode: 'create' })}>Thêm doanh nghiệp đầu tiên</button>}</div>
            : <div className="table-responsive company-table-scroll"><table className="table align-middle student-table admin-company-table"><thead><tr>{['STT', 'Tên doanh nghiệp', 'Địa chỉ', 'Lĩnh vực', 'Email liên hệ', 'Tài khoản hướng dẫn', 'Số điện thoại', 'Cán bộ HD', 'Trạng thái', 'Thao tác'].map(label => <th key={label} scope="col">{label}</th>)}</tr></thead><tbody>{result.data.map((record, index) => <tr key={record.id}><td>{(pagination.page - 1) * pagination.limit + index + 1}</td><td className="fw-semibold"><span className="company-cell-clamp" title={record.tenDoanhNghiep}>{record.tenDoanhNghiep}</span></td><td><span className="company-address company-cell-clamp" title={record.diaChi}>{record.diaChi}</span></td><td><span className="company-field-clamp" title={record.linhVucHoatDong || ''}>{record.linhVucHoatDong || '—'}</span></td><td className="company-contact-cell" title={record.email || ''}>{record.email || '—'}</td><td><div className="company-account-cell">{Number(record.soTaiKhoanHuongDan) > 0 ? <><span className="student-badge active">{record.soTaiKhoanHuongDan} tài khoản</span><button type="button" className="btn btn-sm btn-light border" onClick={() => setModal({ mode: 'view', record })}>Xem danh sách</button></> : <span className="company-no-account">Chưa có tài khoản</span>}</div></td><td className="text-nowrap">{record.soDienThoai || '—'}</td><td><span className="student-badge locked">{record.soCanBoHuongDan}</span></td><td>{record.dangHoatDong===false?'Ngừng':'Hoạt động'}</td><td><div className="student-actions">{[['view', 'Xem', 'eye'], ['edit', 'Sửa', 'pencil-square'], ['delete', 'Xóa', 'trash3']].map(([mode, label, icon]) => <button key={mode} className="btn btn-sm" title={label} aria-label={`${label} ${record.tenDoanhNghiep}`} onClick={() => setModal({ mode, record })}><Icon name={icon} /> <span>{label}</span></button>)}<button className="btn btn-sm" title={record.dangHoatDong===false?'Kích hoạt':'Ngừng'} onClick={()=>toggleCompany(record)}>{record.dangHoatDong===false?'Kích hoạt':'Ngừng'}</button></div></td></tr>)}</tbody></table></div>}
      {pagination && <div className="student-pagination"><span>{pagination.total} doanh nghiệp · Trang {pagination.totalPages ? pagination.page : 0} / {pagination.totalPages}</span><nav aria-label="Phân trang doanh nghiệp"><button disabled={query.page <= 1} onClick={() => change({ ...query, page: query.page - 1 })}>Trước</button>{pages.map(page => <button key={page} className={query.page === page ? 'active' : ''} aria-current={query.page === page ? 'page' : undefined} disabled={!pagination.totalPages} onClick={() => change({ ...query, page })}>{page}</button>)}<button disabled={query.page >= pageCount} onClick={() => change({ ...query, page: query.page + 1 })}>Sau</button></nav></div>}
    </section>
    {modal?.mode === 'view' ? <CompanyDetail id={modal.record.id} onClose={() => setModal(null)} onChanged={reload} /> : modal && <EditDialog {...modal} onClose={() => setModal(null)} onSaved={saved} />}
  </div>
}
