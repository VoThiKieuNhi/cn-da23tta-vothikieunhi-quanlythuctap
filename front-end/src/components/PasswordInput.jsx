import { useState } from 'react'
import Icon from './ui/Icon'

export default function PasswordInput({ id, label, value, onChange, error, disabled = false, required = false, autoComplete = 'new-password' }) {
  const [visible, setVisible] = useState(false)
  return <div>
    <label className="form-label" htmlFor={id}>{label}{required && <span className="text-danger"> *</span>}</label>
    <div className="input-group">
      <input id={id} className={'form-control ' + (error ? 'is-invalid' : '')} type={visible ? 'text' : 'password'} value={value} onChange={onChange} minLength={8} autoComplete={autoComplete} disabled={disabled} required={required} aria-invalid={!!error} aria-describedby={error ? id + '-error' : undefined} />
      <button type="button" className="btn btn-light border" disabled={disabled} onClick={() => setVisible(current => !current)} aria-label={visible ? '\u1ea8n m\u1eadt kh\u1ea9u' : 'Hi\u1ec7n m\u1eadt kh\u1ea9u'} aria-pressed={visible}><Icon name={visible ? 'eye-slash' : 'eye'} /></button>
    </div>
    {error && <div className="invalid-feedback d-block" id={id + '-error'}>{error}</div>}
  </div>
}
