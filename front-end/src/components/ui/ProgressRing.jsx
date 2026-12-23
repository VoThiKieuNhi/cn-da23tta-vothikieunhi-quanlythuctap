import { useId } from 'react'

/** Vòng tiến độ tròn (0–100). */
export default function ProgressRing({ value = 0, size = 76, stroke = 8, label }) {
  const pct = Math.max(0, Math.min(100, Math.round(value)))
  const r = (size - stroke) / 2, c = 2 * Math.PI * r
  const gradientId = `progress-ring-${useId().replace(/:/g, '')}`
  return <div className="ui-ring" style={{ width: size, height: size }} role="progressbar" aria-valuenow={pct} aria-valuemin="0" aria-valuemax="100" aria-label={label || 'Tiến độ'}>
    <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} aria-hidden="true">
      <defs><linearGradient id={gradientId} x1="0" y1="0" x2="1" y2="1"><stop offset="0%" stopColor="#3B82F6" /><stop offset="100%" stopColor="#16A34A" /></linearGradient></defs>
      <circle cx={size / 2} cy={size / 2} r={r} fill="none" stroke="#E8EEF7" strokeWidth={stroke} />
      <circle className="ui-ring-bar" cx={size / 2} cy={size / 2} r={r} fill="none" stroke={`url(#${gradientId})`} strokeWidth={stroke} strokeLinecap="round" strokeDasharray={c} strokeDashoffset={c * (1 - pct / 100)} transform={`rotate(-90 ${size / 2} ${size / 2})`} style={{ '--c': c }} />
    </svg>
    <strong>{pct}%</strong>
  </div>
}
