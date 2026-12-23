import Icon from './Icon'

/** steps: [{ title, note, state: 'done' | 'current' | 'todo' }] — orientation: vertical | horizontal */
export default function Timeline({ steps, orientation = 'vertical', className = '' }) {
  return <ol className={`ui-timeline is-${orientation} ${className}`.trim()}>
    {steps.map((step, i) => <li key={step.title + i} className={`is-${step.state || 'todo'}`} aria-current={step.state === 'current' ? 'step' : undefined}>
      <span className="ui-timeline-dot">{step.state === 'done' ? <Icon name="check-lg" size={14} strokeWidth={3} /> : <i />}</span>
      <div className="ui-timeline-body"><strong>{step.title}</strong>{step.note && <small>{step.note}</small>}</div>
    </li>)}
  </ol>
}
