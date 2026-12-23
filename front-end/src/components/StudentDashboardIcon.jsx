import calendar from 'bootstrap-icons/icons/calendar3.svg'
import document from 'bootstrap-icons/icons/file-earmark-text.svg'
import chart from 'bootstrap-icons/icons/bar-chart.svg'
import report from 'bootstrap-icons/icons/clipboard-check.svg'
import building from 'bootstrap-icons/icons/building.svg'
import office from 'bootstrap-icons/icons/buildings.svg'
import person from 'bootstrap-icons/icons/person.svg'
import graduate from 'bootstrap-icons/icons/mortarboard.svg'
import location from 'bootstrap-icons/icons/geo-alt.svg'
import check from 'bootstrap-icons/icons/check-circle.svg'
import circle from 'bootstrap-icons/icons/circle.svg'
import pdf from 'bootstrap-icons/icons/file-earmark-pdf.svg'
import book from 'bootstrap-icons/icons/book.svg'
import messages from 'bootstrap-icons/icons/chat-square-text.svg'
import notebook from 'bootstrap-icons/icons/journal-text.svg'
import star from 'bootstrap-icons/icons/star.svg'
import folder from 'bootstrap-icons/icons/folder2-open.svg'
import headset from 'bootstrap-icons/icons/headset.svg'
import arrow from 'bootstrap-icons/icons/arrow-right.svg'
import bell from 'bootstrap-icons/icons/bell.svg'

const icons = { calendar, document, chart, report, building, office, person, graduate, location, check, circle, pdf, book, messages, notebook, star, folder, headset, arrow, bell }

// Local SVG assets from the installed icon set; decorative icons inherit text color.
export default function StudentDashboardIcon({ name, tone, small = false }) {
  const icon = <span aria-hidden="true" className="sdh-glyph" style={{ maskImage: `url("${icons[name] || document}")`, WebkitMaskImage: `url("${icons[name] || document}")` }} />
  return tone ? <span className={`sdh-icon sdh-tone-${tone}${small ? ' sdh-icon-small' : ''}`}>{icon}</span> : icon
}

export function DashboardEmpty({ kind = 'document', title, children }) {
  return <div className="sdh-empty">
    <svg viewBox="0 0 160 100" width="144" height="90" aria-hidden="true" focusable="false">
      <ellipse cx="80" cy="88" rx="61" ry="7" fill="#e9f0fa" />
      <circle cx="80" cy="47" r="40" fill="#f0f6ff" />
      <path d="M29 80V57m0 14-10-12m10 5 10-14M131 81V64m0 10 10-12" fill="none" stroke="#a9c6e9" strokeWidth="3" strokeLinecap="round" />
      <rect x="51" y="16" width="59" height="68" rx="8" fill="#fff" stroke="#aec9eb" strokeWidth="2" />
      {kind === 'progress' ? <g fill="#93b8e9"><rect x="63" y="53" width="8" height="19" rx="2" /><rect x="77" y="42" width="8" height="30" rx="2" /><rect x="91" y="30" width="8" height="42" rx="2" /></g> : <g fill="none" stroke="#91b5e4" strokeWidth="3" strokeLinecap="round"><path d="M65 39h30M65 49h30M65 59h18" /><path d="M68 16v8h25v-8" /></g>}
      <circle cx="110" cy="75" r="13" fill="#dceaff" stroke="#fff" strokeWidth="3" />
      <path d="M105 75h10m-5-5v10" stroke="#3975c7" strokeWidth="2" strokeLinecap="round" />
    </svg>
    <strong>{title}</strong>{children && <p>{children}</p>}
  </div>
}
