import { Link } from 'react-router-dom'
import Icon from './Icon'

/** Khối nội dung có tiêu đề. */
export default function Panel({ title, subtitle, icon, action, to, linkLabel = 'Xem tất cả', flush = false, className = '', children }) {
  return <section className={`ui-panel ${flush ? 'is-flush' : ''} ${className}`.trim()}>
    {(title || action || to) && <header className="ui-panel-head">
      <div className="ui-panel-title">{icon && <span className="ui-panel-icon"><Icon name={icon} size={17} /></span>}<div><h2>{title}</h2>{subtitle && <p>{subtitle}</p>}</div></div>
      {action || (to && <Link className="ui-link" to={to}>{linkLabel}<Icon name="arrow-right" size={15} /></Link>)}
    </header>}
    {children}
  </section>
}
