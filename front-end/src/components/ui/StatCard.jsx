import { Link } from 'react-router-dom'
import Icon from './Icon'
import Skeleton from './Skeleton'
import useCountUp from '../../hooks/useCountUp'

const fmt = v => typeof v === 'number' ? v.toLocaleString('vi-VN') : v

function CountValue({ value }) {
  const shown = useCountUp(typeof value === 'number' ? value : NaN)
  return fmt(typeof value === 'number' ? shown : value)
}

/** Thẻ thống kê. value = null/undefined → hiển thị trạng thái chưa có dữ liệu. */
export default function StatCard({ label, value, icon, tone = 'blue', hint, to, loading = false }) {
  const body = <>
    <span className={`ui-stat-icon tone-${tone}`}><Icon name={icon} size={22} /></span>
    <div className="ui-stat-body">
      <span className="ui-stat-label">{label}</span>
      {loading ? <Skeleton width={70} height={26} style={{ marginTop: 6 }} /> : <strong className={`ui-stat-value ${typeof value === 'string' ? 'is-text' : ''}`}>{value == null ? '—' : <CountValue value={value} />}</strong>}
      {hint && !loading && <small className="ui-stat-hint">{hint}</small>}
    </div>
    {to && <Icon name="arrow-up-right" size={16} className="ui-stat-go" />}
  </>
  return to ? <Link to={to} className="ui-stat is-link">{body}</Link> : <section className="ui-stat">{body}</section>
}
export function StatGrid({ children, columns }) {
  return <div className="ui-stat-grid" style={columns ? { '--cols': columns } : undefined}>{children}</div>
}
