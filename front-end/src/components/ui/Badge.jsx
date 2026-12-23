/** Huy hiệu trạng thái. tone: success | warning | danger | info | purple | neutral */
export default function Badge({ tone = 'neutral', dot = true, children, className = '' }) {
  return <span className={`ui-badge ui-badge-${tone} ${className}`.trim()}>{dot && <i className="ui-badge-dot" aria-hidden="true" />}{children}</span>
}
