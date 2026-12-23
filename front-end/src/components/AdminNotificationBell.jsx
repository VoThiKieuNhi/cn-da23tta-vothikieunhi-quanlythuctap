import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { getNotifications, readNotification, readAllNotifications } from '../services/adminNotificationService'
import { Icon } from './ui'
import '../styles/notifications.css'
const icons = { PENDING_REGISTRATION: 'clipboard-check', UNASSIGNED_STUDENT: 'person-lines-fill', LECTURER_CAPACITY: 'people', INTERNSHIP_PERIOD_CLOSING: 'calendar-event', PASSWORD_RESET_REQUEST: 'key' }
export default function AdminNotificationBell() {
  const [open, setOpen] = useState(false), [data, setData] = useState(null), [error, setError] = useState(''), [busy, setBusy] = useState(false)
  const root = useRef(null), bell = useRef(null), request = useRef(null), version = useRef(0), mounted = useRef(false), writing = useRef(false), refreshRef = useRef(null)
  const navigate = useNavigate()
  useEffect(() => {
    mounted.current = true
    const refresh = () => {
      if (writing.current) return
      request.current?.abort(); const controller = new AbortController(); request.current = controller
      const sequence = ++version.current
      getNotifications(controller.signal).then(value => { if (mounted.current && sequence === version.current) { setData(value); setError('') } }).catch(err => { if (!controller.signal.aborted && mounted.current) setError(err.response?.data?.message || 'Không thể tải thông báo.') })
    }
    refreshRef.current = refresh
    refresh(); const timer = setInterval(refresh, 30000)
    const close = e => { if (!root.current?.contains(e.target)) setOpen(false) }
    const escape = e => { if (e.key === 'Escape') { setOpen(false); if (root.current?.contains(document.activeElement)) bell.current?.focus() } }
    const onUpdated = () => refreshRef.current?.()
    window.addEventListener('focus', refresh); window.addEventListener('password-reset-requests-updated', onUpdated); document.addEventListener('pointerdown', close); document.addEventListener('keydown', escape)
    const stop = () => { mounted.current = false; refreshRef.current = null; ++version.current; request.current?.abort() }
    return () => { stop(); clearInterval(timer); window.removeEventListener('focus', refresh); window.removeEventListener('password-reset-requests-updated', onUpdated); document.removeEventListener('pointerdown', close); document.removeEventListener('keydown', escape) }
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
  const count = data?.notificationCount ?? data?.unreadCount ?? 0
  return <div className="shell-bell-wrap" ref={root}>
    <button type="button" ref={bell} className="shell-bell" aria-label={`Thông báo${count ? `: ${count} chưa đọc` : ''}`} aria-expanded={open} aria-controls="admin-notices" onClick={() => setOpen(v => !v)}><Icon name="bell" size={19} />{count > 0 && <span className="shell-bell-count">{count > 99 ? '99+' : count}</span>}</button>
    {open && <section id="admin-notices" className="shell-popover shell-notice-panel" aria-label="Thông báo quản trị">
      <header><strong>Thông báo</strong><button type="button" className="notice-readall" disabled={busy || !data?.items.some(item => !item.isRead)} onClick={() => mark()}>Đánh dấu đã đọc</button></header>
      {error && <p className="notice-error" role="alert">{error}</p>}
      <div className="shell-notice-body" aria-busy={busy}>
        {!data && !error ? <p className="notice-empty" role="status">Đang tải thông báo...</p> : data?.items.length === 0 ? <p className="notice-empty">Hiện không có thông báo cần xử lý.</p> : data?.items.map(item => <button type="button" key={item.id} disabled={busy} className={`notice-item ${item.isRead ? '' : 'unread'}`} onClick={() => mark(item)}>
          <span className="notice-icon"><Icon name={icons[item.type] || 'bell'} size={18} /></span>
          <span className="notice-text"><strong>{item.title}{item.count > 0 && <em>{item.count}</em>}</strong><span>{item.message}</span>{item.createdAt && <time dateTime={item.createdAt}>{new Date(item.createdAt).toLocaleString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh' })}</time>}</span>{!item.isRead && <span className="notice-dot" aria-label="Chưa đọc" />}
        </button>)}
      </div>
    </section>}
  </div>
}
