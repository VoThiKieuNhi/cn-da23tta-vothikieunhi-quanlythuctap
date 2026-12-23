import { useCallback, useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Icon } from './ui'
import { getNotifications, markAllNotificationsRead, markNotificationRead } from '../services/notificationService'
import '../styles/notifications.css'

const iconByType = {
  REGISTRATION_PENDING: 'clipboard-check', ASSIGNMENT_PENDING: 'person-lines-fill',
  DOCUMENT_SUBMITTED: 'file-earmark-text', REGISTRATION_REVIEW: 'clipboard-check',
  LECTURER_FEEDBACK: 'chat-left-text', MENTOR_FEEDBACK: 'chat-left-text',
  REPORT_REVIEW: 'file-earmark-text', REPORT_SUBMITTED: 'file-earmark-text',
  EVALUATION_PUBLISHED: 'award', DOCUMENT_REVIEW: 'file-earmark-check',
  LECTURER_ASSIGNED: 'mortarboard', PROGRESS_SUBMITTED: 'graph-up',
  MENTOR_STUDENT_ASSIGNED: 'people', MENTOR_PROGRESS: 'graph-up',
  MENTOR_DOCUMENT_SUBMITTED: 'file-earmark-text',
}

export default function NotificationMenu({ title = 'Thông báo' }) {
  const [open, setOpen] = useState(false)
  const [data, setData] = useState(null)
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  const root = useRef(null)
  const button = useRef(null)
  const request = useRef(null)
  const sequence = useRef(0)
  const writing = useRef(false)
  const navigate = useNavigate()

  const refresh = useCallback(() => {
    if (writing.current) return
    request.current?.abort()
    const controller = new AbortController()
    request.current = controller
    const current = ++sequence.current
    getNotifications(controller.signal).then(value => {
      if (!controller.signal.aborted && current === sequence.current) { setData(value); setError('') }
    }).catch(reason => {
      if (!controller.signal.aborted && current === sequence.current) setError(reason.response?.data?.message || 'Không thể tải thông báo.')
    })
  }, [])

  useEffect(() => {
    refresh()
    const timer = window.setInterval(refresh, 60000)
    const closeOutside = event => { if (!root.current?.contains(event.target)) setOpen(false) }
    const closeEscape = event => {
      if (event.key === 'Escape' && open) { setOpen(false); button.current?.focus() }
    }
    document.addEventListener('pointerdown', closeOutside)
    document.addEventListener('keydown', closeEscape)
    return () => {
      window.clearInterval(timer)
      request.current?.abort()
      document.removeEventListener('pointerdown', closeOutside)
      document.removeEventListener('keydown', closeEscape)
    }
  }, [refresh, open])

  async function openItem(item) {
    if (busy) return
    if (!item.isRead) {
      const previous = data
      writing.current = true; setBusy(true); setError('')
      setData(value => value && ({ ...value, unreadCount: Math.max(0, value.unreadCount - 1), items: value.items.map(row => row.id === item.id ? { ...row, isRead: true } : row) }))
      request.current?.abort(); ++sequence.current
      let failed = false
      try { setData(await markNotificationRead(item.id)) }
      catch (reason) { failed = true; setData(previous); setError(reason.response?.data?.message || 'Không thể đánh dấu thông báo đã đọc.') }
      finally { writing.current = false; setBusy(false); if (failed) window.setTimeout(refresh, 0) }
      if (failed) return
    }
    setOpen(false)
    if (item.link) navigate(item.link)
  }

  async function markAll() {
    if (busy || !data?.unreadCount) return
    const previous = data
    writing.current = true; setBusy(true); setError('')
    setData(value => value && ({ ...value, unreadCount: 0, items: value.items.map(row => ({ ...row, isRead: true })) }))
    request.current?.abort(); ++sequence.current
    let failed = false
    try { setData(await markAllNotificationsRead()) }
    catch (reason) { failed = true; setData(previous); setError(reason.response?.data?.message || 'Không thể đánh dấu tất cả đã đọc.') }
    finally { writing.current = false; setBusy(false); if (failed) window.setTimeout(refresh, 0) }
  }

  const unreadCount = data?.unreadCount || 0
  return <div className="shell-bell-wrap" ref={root}>
    <button type="button" ref={button} className="shell-bell" aria-label={`${title}${unreadCount ? `: ${unreadCount} chưa đọc` : ''}`} aria-expanded={open} aria-controls="workspace-notices" onClick={() => { setOpen(value => !value); if (!open) refresh() }}>
      <Icon name="bell" size={19} />{unreadCount > 0 && <span className="shell-bell-count">{unreadCount > 99 ? '99+' : unreadCount}</span>}
    </button>
    {open && <section id="workspace-notices" className="shell-popover shell-notice-panel" aria-label={title}>
      <header><strong>{title}</strong><button type="button" className="notice-readall" disabled={busy || !unreadCount} onClick={markAll}>Đánh dấu tất cả đã đọc</button></header>
      {error && <p className="notice-error" role="alert">{error}</p>}
      <div className="shell-notice-body" aria-busy={busy}>
        {!data && !error ? <p className="notice-empty" role="status">Đang tải thông báo...</p> : data?.items.length ? data.items.map(item => <button type="button" key={item.id} disabled={busy} className={`notice-item${item.isRead ? '' : ' unread'}`} onClick={() => openItem(item)}>
          <span className="notice-icon"><Icon name={iconByType[item.type] || 'bell'} size={18} /></span>
          <span className="notice-text"><strong>{item.title}</strong><span>{item.message}</span>{item.createdAt && <time dateTime={item.createdAt}>{new Date(item.createdAt).toLocaleString('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh' })}</time>}</span>
          {!item.isRead && <span className="notice-dot" aria-label="Chưa đọc" />}
        </button>) : <p className="notice-empty">Chưa có thông báo.</p>}
      </div>
    </section>}
  </div>
}
