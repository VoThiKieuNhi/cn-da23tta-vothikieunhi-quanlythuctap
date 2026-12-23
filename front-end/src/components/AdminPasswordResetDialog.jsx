import { useEffect, useRef, useState } from 'react'
import PasswordInput from './PasswordInput'
import Icon from './ui/Icon'

export default function AdminPasswordResetDialog({ title, onClose, onSave, onSaved }) {
  const dialog = useRef(null)
  const [password, setPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [errors, setErrors] = useState({})
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  useEffect(() => { const element = dialog.current; element.showModal(); return () => element.close() }, [])

  async function submit(event) {
    event.preventDefault()
    const next = {}
    if (password.length < 8) next.password = 'M\u1eadt kh\u1ea9u ph\u1ea3i c\u00f3 \u00edt nh\u1ea5t 8 k\u00fd t\u1ef1.'
    if (confirmPassword !== password) next.confirmPassword = 'X\u00e1c nh\u1eadn m\u1eadt kh\u1ea9u kh\u00f4ng kh\u1edbp.'
    setErrors(next)
    if (Object.keys(next).length) return
    setBusy(true); setError('')
    try { const result = await onSave({ password, confirmPassword }); onSaved(result?.message || '\u0110\u00e3 \u0111\u1eb7t l\u1ea1i m\u1eadt kh\u1ea9u.') }
    catch (cause) { setError(cause.response?.data?.message || 'Kh\u00f4ng th\u1ec3 \u0111\u1eb7t l\u1ea1i m\u1eadt kh\u1ea9u. Vui l\u00f2ng th\u1eed l\u1ea1i.') }
    finally { setBusy(false) }
  }

  return <dialog ref={dialog} className="student-modal" aria-labelledby="admin-password-title" onCancel={event => { event.preventDefault(); if (!busy) onClose() }}>
    <header><h2 id="admin-password-title">{title}</h2><button type="button" className="admin-icon-button" aria-label={'\u0110\u00f3ng'} disabled={busy} onClick={onClose}><Icon name="x-lg" /></button></header>
    <form onSubmit={submit} noValidate><div className="student-modal-body">
      {error && <div className="alert alert-danger py-2" role="alert">{error}</div>}
      <div className="student-form-grid">
        <PasswordInput id="admin-reset-password" label={'M\u1eadt kh\u1ea9u m\u1edbi'} required value={password} onChange={event => setPassword(event.target.value)} error={errors.password} disabled={busy} />
        <PasswordInput id="admin-reset-confirm" label={'X\u00e1c nh\u1eadn m\u1eadt kh\u1ea9u'} required value={confirmPassword} onChange={event => setConfirmPassword(event.target.value)} error={errors.confirmPassword} disabled={busy} />
      </div>
    </div><footer><button type="button" className="btn btn-light border" disabled={busy} onClick={onClose}>{'H\u1ee7y'}</button><button type="submit" className="btn btn-primary" disabled={busy}>{busy ? '\u0110ang l\u01b0u...' : '\u0110\u1eb7t l\u1ea1i m\u1eadt kh\u1ea9u'}</button></footer></form>
  </dialog>
}
