import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { getNotifications, readNotification, readAllNotifications } from '../services/adminNotificationService'
import '../assets/css/admin-notifications.css'
const icons = { PENDING_REGISTRATION: 'clipboard-check', UNASSIGNED_STUDENT: 'person-lines-fill', LECTURER_CAPACITY: 'people', INTERNSHIP_PERIOD_CLOSING: 'calendar-event' }
export default function AdminNotificationBell() {
  const [open, setOpen] = useState(false), [data, setData] = useState(null), [error, setError] = useState(''), [busy, setBusy] = useState(false)
  const root = useRef(null), bell = useRef(null), request = useRef(null), version = useRef(0), mounted = useRef(false), writing = useRef(false)
  const navigate = useNavigate()
  useEffect(() => {
    mounted.current = true
    const refresh = () => {
      if (writing.current) return
      request.current?.abort(); const controller = new AbortController(); request.current = controller
      const sequence = ++version.current
      getNotifications(controller.signal).then(value => { if (mounted.current && sequence === version.current) { setData(value); setError('') } }).catch(err => { if (!controller.signal.aborted && mounted.current) setError(err.response?.data?.message || 'Không thể tải thông báo.') })
    }
    refresh(); const timer = setInterval(refresh, 60000)
    const close = e => { if (!root.current?.contains(e.target)) setOpen(false) }
    const escape = e => { if (e.key === 'Escape') { setOpen(false); if (root.current?.contains(document.activeElement)) bell.current?.focus() } }
    window.addEventListener('focus', refresh); document.addEventListener('pointerdown', close); document.addEventListener('keydown', escape)
    const stop = () => { mounted.current = false; ++version.current; request.current?.abort() }
    return () => { stop(); clearInterval(timer); window.removeEventListener('focus', refresh); document.removeEventListener('pointerdown', close); document.removeEventListener('keydown', escape) }
  }, [])
  async function mark(item) {
    if (writing.current) return
    if (item?.informational) { setOpen(false); navigate(item.link); return }
    writing.current = true; setBusy(true); setError(''); request.current?.abort(); ++version.current
    try {
      const value = await (item ? readNotification(item.id) : readAllNotifications())
      if (!mounted.current) return
      setData(value)
      if (item) { setOpen(false); navigate(item.link) }
    } catch (err) { if (mounted.current) setError(err.response?.data?.message || 'Không thể đánh dấu đã đọc.') }
    finally { writing.current = false; if (mounted.current) setBusy(false) }
  }
  const count = data?.unreadCount || 0
  return <div className="admin-notice-root" ref={root}>
    <button type="button" ref={bell} className="admin-notification admin-notice-bell" aria-label={`Thông báo${count ? `: ${count} chưa đọc` : ''}`} aria-expanded={open} aria-controls="admin-notices" onClick={() => setOpen(v => !v)}><i className="bi bi-bell" aria-hidden="true" />{count > 0 && <span className="admin-notice-count">{count > 99 ? '99+' : count}</span>}</button>
    {open && <section id="admin-notices" className="admin-notice-panel" aria-label="Thông báo Admin">
      <header><strong>Thông báo</strong><button type="button" disabled={busy || !data?.items.some(item => !item.isRead)} onClick={() => mark()}>Đánh dấu đã đọc</button></header>
      {error && <p className="admin-notice-error" role="alert">{error}</p>}
      <div className="admin-notice-list" aria-busy={busy}>
        {!data && !error ? <p role="status">Đang tải thông báo...</p> : data?.items.length === 0 ? <p>Hiện không có thông báo cần xử lý.</p> : data?.items.map(item => <button type="button" key={item.id} disabled={busy} className={`admin-notice-item ${item.isRead ? '' : 'unread'}`} onClick={() => mark(item)}>
          <i className={`bi bi-${icons[item.type] || 'bell'}`} aria-hidden="true" /><span><strong>{item.title}{item.count > 0 && <small className="ms-2 badge text-bg-light">{item.count}</small>}</strong><span>{item.message}</span>{item.createdAt && <time dateTime={item.createdAt}>{new Date(item.createdAt).toLocaleString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh' })}</time>}</span>{!item.isRead && <span className="admin-notice-dot" aria-label="Chưa đọc" />}
        </button>)}
      </div>
    </section>}
  </div>
}
