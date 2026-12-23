import { useCallback, useEffect, useState } from 'react'
import api from '../../services/api'
import { Badge, Button, DataTable, EmptyState, Icon, Input, PageHeader, Panel, Pagination, Select } from '../../components/ui'
import Modal from '../../components/ui/Modal'
import { useToast } from '../../components/ui/Toast'
import '../../styles/password-reset-requests.css'

const roleNames = { SINH_VIEN: 'Sinh viên', GIANG_VIEN: 'Giảng viên', MENTOR: 'Cán bộ doanh nghiệp' }
const statusNames = { pending: 'Đang chờ', resolved: 'Đã xử lý', rejected: 'Đã từ chối' }
const formatDate = value => value ? new Intl.DateTimeFormat('vi-VN', { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(value)) : '—'

export default function AdminPasswordResetRequests() {
  const toast = useToast()
  const [rows, setRows] = useState([]), [selected, setSelected] = useState(null)
  const [search, setSearch] = useState(''), [status, setStatus] = useState('pending')
  const [page, setPage] = useState(1), [total, setTotal] = useState(0), [pendingCount, setPendingCount] = useState(0)
  const [loading, setLoading] = useState(true), [error, setError] = useState(''), [busy, setBusy] = useState(false)
  const [temporaryPassword, setTemporaryPassword] = useState('')

  const load = useCallback(async () => {
    setLoading(true); setError('')
    try {
      const { data } = await api.get('/admin/password-reset-requests', { params: { page, limit: 20, status: status || undefined, search: search.trim() || undefined } })
      setRows(data.data || []); setTotal(Number(data.total) || 0); setPendingCount(Number(data.pendingCount) || 0)
    } catch (requestError) { setError(requestError.response?.data?.message || 'Không tải được danh sách yêu cầu.') }
    finally { setLoading(false) }
  }, [page, search, status])

  useEffect(() => { const timer = window.setTimeout(load, 250); return () => window.clearTimeout(timer) }, [load])
  async function openDetail(row) {
    setTemporaryPassword(''); setSelected({ loading: true })
    try { const { data } = await api.get(`/admin/password-reset-requests/${row.id}`); setSelected(data.data) }
    catch (requestError) { setSelected(null); toast.error(requestError.response?.data?.message || 'Không tải được chi tiết yêu cầu.') }
  }
  async function processRequest(action) {
    if (!selected?.id || busy) return
    if (action === 'reject' && !window.confirm('Từ chối yêu cầu đặt lại mật khẩu này?')) return
    setBusy(true)
    try {
      const { data } = await api.post(`/admin/password-reset-requests/${selected.id}/${action}`, { ghiChu: '' })
      setSelected(data.data); setRows(current => current.map(row => row.id === data.data.id ? { ...row, ...data.data } : row))
      setTemporaryPassword(action === 'approve' ? String(data.temporaryPassword || '') : '')
      toast.success(action === 'approve' ? 'Đã đặt lại mật khẩu. Hãy cung cấp mật khẩu tạm thời ngay.' : 'Đã từ chối yêu cầu.')
      window.dispatchEvent(new Event('password-reset-requests-updated'))
      await load()
    } catch (requestError) { toast.error(requestError.response?.data?.message || 'Không xử lý được yêu cầu.') }
    finally { setBusy(false) }
  }
  async function copyTemporaryPassword() {
    try { await navigator.clipboard.writeText(temporaryPassword); toast.success('Đã sao chép mật khẩu tạm thời.') }
    catch { toast.error('Không thể sao chép. Hãy chọn và sao chép mật khẩu thủ công.') }
  }

  const columns = [
    { key: 'hoTen', header: 'Họ tên', render: row => row.hoTen || '—' },
    { key: 'email', header: 'Email' },
    { key: 'vaiTro', header: 'Vai trò', render: row => roleNames[row.vaiTro] || row.vaiTro },
    { key: 'ngayYeuCau', header: 'Thời gian yêu cầu', render: row => formatDate(row.ngayYeuCau) },
    { key: 'trangThai', header: 'Trạng thái', render: row => <Badge tone={{ pending: 'warning', resolved: 'success', rejected: 'danger' }[row.trangThai] || 'neutral'}>{statusNames[row.trangThai] || row.trangThai}</Badge> },
    { key: 'actions', header: 'Thao tác', render: row => <Button variant="soft" size="sm" icon="eye" onClick={() => openDetail(row)}>Chi tiết</Button> },
  ]

  return <div className="admin-reset-page">
    <PageHeader title="Yêu cầu quên mật khẩu" subtitle="Tiếp nhận và xử lý yêu cầu đặt lại mật khẩu của sinh viên, giảng viên và cán bộ doanh nghiệp." actions={<div className={`admin-reset-pending${pendingCount > 0 ? ' has-pending' : ''}`}><Icon name="hourglass" size={18} /><strong>{pendingCount}</strong><span>Đang chờ</span></div>} />
    <form className="admin-panel admin-reset-filters" onSubmit={event => event.preventDefault()}>
      <Input wrapperClass="admin-reset-search" icon="search" aria-label="Tìm theo họ tên hoặc email" placeholder="Tìm theo họ tên hoặc email..." value={search} onChange={event => { setSearch(event.target.value); setPage(1) }} />
      <Select wrapperClass="admin-reset-status-filter" aria-label="Trạng thái" value={status} onChange={event => { setStatus(event.target.value); setPage(1) }} options={[{ value: '', label: 'Tất cả trạng thái' }, ...Object.entries(statusNames).map(([value, label]) => ({ value, label }))]} />
      <Button variant="secondary" icon="refresh" onClick={load} disabled={loading}>Làm mới</Button>
    </form>
    <Panel title="Danh sách yêu cầu" icon="inbox" flush className="admin-reset-data">
      {error && <div className="alert alert-danger admin-reset-error" role="alert">{error}</div>}
      <DataTable columns={columns} rows={rows} loading={loading} caption="Danh sách yêu cầu đặt lại mật khẩu" empty={<EmptyState icon="inbox" title="Chưa có yêu cầu phù hợp" description="Các yêu cầu mới sẽ xuất hiện tại đây." />} />
      <Pagination page={page} total={total} size={20} onPage={setPage} label="yêu cầu" />
    </Panel>
    {selected && <Modal title="Chi tiết yêu cầu" eyebrow={selected.loading ? 'Đang tải' : `Yêu cầu #${selected.id}`} size="md" busy={busy} onClose={() => { setSelected(null); setTemporaryPassword('') }} footer={<>
      {selected.trangThai === 'pending' && <><Button variant="secondary" disabled={busy} onClick={() => processRequest('reject')}>Từ chối</Button><Button disabled={busy} loading={busy} onClick={() => processRequest('approve')}>Chấp nhận và đặt lại</Button></>}
      {selected.trangThai !== 'pending' && <Button onClick={() => { setSelected(null); setTemporaryPassword('') }}>Đóng</Button>}
    </>}>
      {selected.loading ? <p role="status">Đang tải chi tiết…</p> : <>
        <dl className="admin-reset-detail"><div><dt>Họ và tên</dt><dd>{selected.hoTen || '—'}</dd></div><div><dt>Email tài khoản</dt><dd>{selected.email}</dd></div><div><dt>Vai trò</dt><dd>{roleNames[selected.vaiTro] || selected.vaiTro}</dd></div><div><dt>Thời gian gửi</dt><dd>{formatDate(selected.ngayYeuCau)}</dd></div><div><dt>Trạng thái</dt><dd>{statusNames[selected.trangThai] || selected.trangThai}</dd></div><div><dt>Thời gian xử lý</dt><dd>{formatDate(selected.ngayXuLy)}</dd></div><div><dt>Người xử lý</dt><dd>{selected.nguoiXuLy || '—'}</dd></div><div><dt>Ghi chú</dt><dd>{selected.ghiChu || '—'}</dd></div></dl>
        {temporaryPassword && <div className="admin-reset-secret" role="status"><strong>Mật khẩu tạm thời — chỉ hiển thị lần này</strong><code>{temporaryPassword}</code><Button variant="secondary" size="sm" icon="copy" onClick={copyTemporaryPassword}>Sao chép</Button><p>Hãy cung cấp mật khẩu này cho người dùng ngay. Đóng hộp thoại hoặc tải lại trang sẽ không thể xem lại.</p></div>}
      </>}
    </Modal>}
  </div>
}
