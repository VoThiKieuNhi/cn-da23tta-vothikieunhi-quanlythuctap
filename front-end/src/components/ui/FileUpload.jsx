import { useRef, useState } from 'react'
import Icon from './Icon'

const size = bytes => bytes >= 1048576 ? `${(bytes / 1048576).toFixed(1)} MB` : `${Math.max(1, Math.round(bytes / 1024))} KB`

/** Vùng chọn tệp: bấm hoặc kéo-thả. Component được điều khiển từ ngoài qua `file` và `onFile`. */
export default function FileUpload({ file, onFile, accept, hint, error, disabled = false, label = 'Chọn tệp' }) {
  const input = useRef(null), [drag, setDrag] = useState(false)
  const pick = f => { if (f && !disabled) onFile(f) }
  return <div className={`ui-upload ${drag ? 'is-drag' : ''} ${error ? 'has-error' : ''} ${disabled ? 'is-disabled' : ''}`}
    onDragOver={e => { e.preventDefault(); if (!disabled) setDrag(true) }} onDragLeave={() => setDrag(false)}
    onDrop={e => { e.preventDefault(); setDrag(false); pick(e.dataTransfer.files?.[0]) }}>
    <input ref={input} type="file" hidden accept={accept} disabled={disabled} onChange={e => { pick(e.target.files?.[0]); e.target.value = '' }} />
    {file ? <div className="ui-upload-file"><span className="ui-upload-icon"><Icon name="file-earmark-check" size={22} /></span><div><strong>{file.name}</strong><small>{size(file.size)}</small></div>
      <button type="button" className="ui-icon-btn" aria-label="Bỏ tệp đã chọn" disabled={disabled} onClick={() => onFile(null)}><Icon name="x-lg" size={16} /></button></div>
      : <button type="button" className="ui-upload-drop" disabled={disabled} onClick={() => input.current?.click()}><span className="ui-upload-icon"><Icon name="cloud-arrow-up" size={24} /></span><strong>{label}</strong><small>hoặc kéo thả tệp vào đây</small>{hint && <em>{hint}</em>}</button>}
    {error && <p className="ui-field-error" role="alert"><Icon name="exclamation-circle" size={14} />{error}</p>}
  </div>
}
