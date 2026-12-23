import { formatDate } from '../utils/studentWorkspace'
import StatusBadge from './StatusBadge'
import Icon from '../components/ui/Icon'

export default function StudentInternshipCard({ period, open, registration, disabled, selected, onSelect }) {
  const tone = Math.abs(Number(period.id) || 0) % 3
  return <article className={`st-internship-card pc-${tone} ${selected ? 'is-selected' : ''}`}>
    <header className="sic-head">
      <span className="sic-icon"><Icon name="calendar3" size={22} /></span>
      <div><h3>{period.tenDot || `Thực tập ${period.hocKy}`}</h3><p>{period.hocKy} · {period.namHoc}</p></div>
    </header>
    <StatusBadge status={registration?.trangThai || (open ? 'DANG_MO_DANG_KY' : period.trangThai)} label={!registration && !open && !period.trangThai ? 'Không mở đăng ký' : undefined} />
    <ul className="sic-meta">
      <li className="st-period-date"><Icon name="calendar3" aria-hidden="true" size={15} />{formatDate(period.ngayBatDauThucTap)} – {formatDate(period.ngayKetThucThucTap)}</li>
      {registration?.tenDoanhNghiep && <li><Icon name="buildings" aria-hidden="true" size={15} />{registration.tenDoanhNghiep}</li>}
    </ul>
    {!registration && period.blockedReason && <p className="small text-warning-emphasis">{period.blockedReason}</p>}
    <button className={`btn ${open && !registration ? 'btn-primary' : 'btn-outline-primary'}`} disabled={disabled || (!registration && period.canRegister === false)} onClick={onSelect}>{open && !registration ? 'Đăng ký ngay' : 'Xem chi tiết'}</button>
  </article>
}
