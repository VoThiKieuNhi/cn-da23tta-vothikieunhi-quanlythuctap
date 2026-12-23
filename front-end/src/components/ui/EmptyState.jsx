import Icon from './Icon'

export default function EmptyState({ icon = 'inbox', title = 'Chưa có dữ liệu', description, action, compact = false, tone = 'default' }) {
  return <div className={`ui-empty ${compact ? 'is-compact' : ''} ${tone === 'error' ? 'is-error' : ''}`} role={tone === 'error' ? 'alert' : undefined}>
    <span className="ui-empty-art" aria-hidden="true"><i className="ui-empty-ring" /><i className="ui-empty-dot d1" /><i className="ui-empty-dot d2" /><i className="ui-empty-dot d3" /><span className="ui-empty-icon"><Icon name={icon} size={compact ? 20 : 28} strokeWidth={1.6} /></span></span>
    <strong>{title}</strong>
    {description && <p>{description}</p>}
    {action && <div className="ui-empty-action">{action}</div>}
  </div>
}
