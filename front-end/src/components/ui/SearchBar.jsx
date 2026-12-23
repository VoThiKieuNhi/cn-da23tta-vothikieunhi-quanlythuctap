import Icon from './Icon'

/** Ô tìm kiếm: gọi onChange mỗi lần gõ, onSubmit khi nhấn Enter (nếu có). */
export default function SearchBar({ value, onChange, onSubmit, placeholder = 'Tìm kiếm…', label, className = '', maxLength = 200 }) {
  const Tag = onSubmit ? 'form' : 'div'
  return <Tag className={`ui-search ${className}`.trim()} role="search" {...(onSubmit ? { onSubmit: e => { e.preventDefault(); onSubmit(value) } } : {})}>
    <Icon name="search" size={17} />
    <input type="search" aria-label={label || placeholder} placeholder={placeholder} value={value} maxLength={maxLength} onChange={e => onChange(e.target.value)} />
    {value && <button type="button" className="ui-search-clear" aria-label="Xóa nội dung tìm kiếm" onClick={() => onChange('')}><Icon name="x-lg" size={14} /></button>}
  </Tag>
}
