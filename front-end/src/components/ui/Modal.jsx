import { useCallback, useEffect, useRef, useState } from 'react'
import Icon from './Icon'

/** Hộp thoại dùng thẻ <dialog> gốc: tự khóa focus, đóng bằng Esc, có hiệu ứng mở/đóng. */
export default function Modal({ title, eyebrow, onClose, children, footer, size = 'md', busy = false, labelledBy }) {
  const ref = useRef(null), [closing, setClosing] = useState(false)
  useEffect(() => { const el = ref.current; if (el && !el.open) el.showModal(); return () => { if (el?.open) el.close() } }, [])
  const requestClose = useCallback(() => {
    if (busy || closing) return
    setClosing(true)
    const reduce = window.matchMedia?.('(prefers-reduced-motion: reduce)').matches
    setTimeout(() => onClose?.(), reduce ? 0 : 150)
  }, [busy, closing, onClose])
  return <dialog ref={ref} className={`ui-modal ui-modal-${size} ${closing ? 'is-closing' : ''}`} aria-labelledby={labelledBy || 'ui-modal-title'}
    onCancel={e => { e.preventDefault(); requestClose() }} onMouseDown={e => { if (e.target === ref.current) requestClose() }}>
    <header className="ui-modal-head"><div>{eyebrow && <span className="ui-modal-eyebrow">{eyebrow}</span>}<h2 id={labelledBy || 'ui-modal-title'}>{title}</h2></div><button type="button" className="ui-icon-btn" aria-label="Đóng" disabled={busy} onClick={requestClose}><Icon name="x-lg" size={18} /></button></header>
    <div className="ui-modal-body">{children}</div>
    {footer && <footer className="ui-modal-foot">{footer}</footer>}
  </dialog>
}
