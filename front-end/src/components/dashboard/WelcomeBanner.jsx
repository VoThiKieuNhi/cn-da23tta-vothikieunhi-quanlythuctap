import { Icon } from '../ui'
import { greeting, longDate } from '../../utils/greeting'
import campus from '../../assets/images/tvu-campus-aerial.jpg'

/** Shared dashboard banner with a real TVU campus photo. */
export default function WelcomeBanner({ title, subtitle, chips = [], children }) {
  return <section className="welcome has-photo" aria-label="Chào mừng">
    <img className="welcome-photo" src={campus} alt="" aria-hidden="true" loading="eager" width="1200" height="675" />
    <div className="welcome-copy">
      <p className="welcome-eyebrow"><span aria-hidden="true" />{greeting()} · {longDate()}</p>
      <h1>{title}</h1>
      {subtitle && <p className="welcome-sub">{subtitle}</p>}
      {chips.length > 0 && <ul className="welcome-chips">{chips.filter(c => c.label).map(c => <li key={c.label}><Icon name={c.icon} size={15} />{c.label}</li>)}</ul>}
    </div>
    {children && <div className="welcome-side">{children}</div>}
  </section>
}
