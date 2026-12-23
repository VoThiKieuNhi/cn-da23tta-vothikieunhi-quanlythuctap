import { Link } from 'react-router-dom'
import { Icon } from '../ui'

/** Danh sách lối tắt: items = [{ to, label, hint, icon }] */
export default function QuickLinks({ items }) {
  return <nav className="quick-links" aria-label="Truy cập nhanh">{items.map(item => <Link key={item.to + item.label} to={item.to} className="quick-link">
    <span className="quick-link-icon"><Icon name={item.icon} size={19} /></span>
    <span className="quick-link-text"><strong>{item.label}</strong>{item.hint && <small>{item.hint}</small>}</span>
    <Icon name="arrow-right" size={16} className="quick-link-go" />
  </Link>)}</nav>
}
