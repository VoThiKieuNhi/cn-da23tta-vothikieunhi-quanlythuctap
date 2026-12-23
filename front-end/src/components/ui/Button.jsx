import { Link } from 'react-router-dom'
import Icon from './Icon'

/** Nút bấm dùng chung. variant: primary | secondary | ghost | danger | soft. Truyền `to` để render dạng liên kết. */
export default function Button({ variant = 'primary', size = 'md', icon, iconRight, loading = false, block = false, to, className = '', children, disabled, type = 'button', ...rest }) {
  const cls = `ui-btn ui-btn-${variant} ui-btn-${size}${block ? ' ui-btn-block' : ''}${loading ? ' is-loading' : ''} ${className}`.trim()
  const content = <>
    {loading ? <span className="ui-spinner" aria-hidden="true" /> : icon && <Icon name={icon} size={size === 'sm' ? 15 : 17} />}
    {children && <span>{children}</span>}
    {iconRight && !loading && <Icon name={iconRight} size={size === 'sm' ? 15 : 17} />}
  </>
  if (to) return <Link className={cls} to={to} aria-disabled={disabled || undefined} {...rest}>{content}</Link>
  return <button type={type} className={cls} disabled={disabled || loading} aria-busy={loading || undefined} {...rest}>{content}</button>
}
