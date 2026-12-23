import { useId, useState } from 'react'
import Icon from './Icon'

/** Khung nhãn + thông báo lỗi tại trường. Dùng render-prop để gắn id/aria cho control. */
export function Field({ label, hint, error, required, className = '', children }) {
  const id = useId()
  const describedBy = error ? `${id}-err` : hint ? `${id}-hint` : undefined
  return <div className={`ui-field ${error ? 'has-error' : ''} ${className}`.trim()}>
    {label && <label className="ui-label" htmlFor={id}>{label}{required && <span className="ui-required" aria-hidden="true"> *</span>}</label>}
    {typeof children === 'function' ? children({ id, 'aria-invalid': !!error || undefined, 'aria-describedby': describedBy }) : children}
    {error ? <p className="ui-field-error" id={`${id}-err`} role="alert"><Icon name="exclamation-circle" size={14} />{error}</p>
      : hint && <p className="ui-field-hint" id={`${id}-hint`}>{hint}</p>}
  </div>
}

export function Input({ label, hint, error, required, icon, type = 'text', className = '', wrapperClass = '', ...rest }) {
  const [show, setShow] = useState(false)
  const isPassword = type === 'password'
  return <Field label={label} hint={hint} error={error} required={required} className={wrapperClass}>
    {aria => <div className="ui-input-wrap">
      {icon && <span className="ui-input-icon"><Icon name={icon} size={17} /></span>}
      <input {...aria} {...rest} type={isPassword && show ? 'text' : type} className={`ui-input ${icon ? 'has-icon' : ''} ${isPassword ? 'has-action' : ''} ${className}`.trim()} />
      {isPassword && <button type="button" className="ui-input-action" onClick={() => setShow(v => !v)} aria-label={show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'} aria-pressed={show}><Icon name={show ? 'eye-slash' : 'eye'} size={17} /></button>}
    </div>}
  </Field>
}

export function Select({ label, hint, error, required, options, placeholder, className = '', wrapperClass = '', children, ...rest }) {
  return <Field label={label} hint={hint} error={error} required={required} className={wrapperClass}>
    {aria => <div className="ui-input-wrap ui-select-wrap">
      <select {...aria} {...rest} className={`ui-input ui-select ${className}`.trim()}>
        {placeholder !== undefined && <option value="">{placeholder}</option>}
        {options ? options.map(o => typeof o === 'string' ? <option key={o} value={o}>{o}</option> : <option key={o.value} value={o.value}>{o.label}</option>) : children}
      </select>
      <span className="ui-select-caret"><Icon name="chevron-down" size={16} /></span>
    </div>}
  </Field>
}

export function Textarea({ label, hint, error, required, className = '', wrapperClass = '', rows = 4, ...rest }) {
  return <Field label={label} hint={hint} error={error} required={required} className={wrapperClass}>
    {aria => <textarea {...aria} {...rest} rows={rows} className={`ui-input ui-textarea ${className}`.trim()} />}
  </Field>
}
