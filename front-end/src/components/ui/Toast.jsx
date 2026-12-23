import { createContext, useCallback, useContext, useMemo, useRef, useState } from 'react'
import Icon from './Icon'

const ToastContext = createContext(null)
const icons = { success: 'check-circle', error: 'exclamation-circle', warning: 'exclamation-triangle', info: 'info-circle' }

export function ToastProvider({ children }) {
  const [items, setItems] = useState([]), seq = useRef(0)
  const dismiss = useCallback(id => setItems(list => list.filter(item => item.id !== id)), [])
  const push = useCallback((tone, message, title) => {
    const id = ++seq.current
    setItems(list => [...list.slice(-3), { id, tone, message, title }])
    setTimeout(() => dismiss(id), tone === 'error' ? 7000 : 4500)
  }, [dismiss])
  const api = useMemo(() => ({ success: (m, t) => push('success', m, t), error: (m, t) => push('error', m, t), warning: (m, t) => push('warning', m, t), info: (m, t) => push('info', m, t) }), [push])
  return <ToastContext.Provider value={api}>
    {children}
    <div className="ui-toast-viewport" aria-live="polite" aria-atomic="false">
      {items.map(item => <div key={item.id} className={`ui-toast is-${item.tone}`} role={item.tone === 'error' ? 'alert' : 'status'}>
        <Icon name={icons[item.tone]} size={20} />
        <div>{item.title && <strong>{item.title}</strong>}<p>{item.message}</p></div>
        <button type="button" className="ui-icon-btn" aria-label="Đóng thông báo" onClick={() => dismiss(item.id)}><Icon name="x-lg" size={15} /></button>
      </div>)}
    </div>
  </ToastContext.Provider>
}
// eslint-disable-next-line react-refresh/only-export-components
export function useToast() {
  const ctx = useContext(ToastContext)
  if (!ctx) throw new Error('useToast phải được dùng bên trong <ToastProvider>')
  return ctx
}
