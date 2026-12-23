import { Link } from 'react-router-dom'
import { EmptyState } from './StudentWorkspace'
import StatusBadge from './StatusBadge'
import { Icon, SkeletonCard } from './ui'
import { formatDate } from '../utils/dateFormat'
import { registrationText } from '../utils/periodTime'

// Phần trăm thời gian thực tập đã trôi qua, tính từ ngày bắt đầu/kết thúc thật của đợt.
function timeline(period) {
  const start = Date.parse(period.ngayBatDauThucTap), end = Date.parse(period.ngayKetThucThucTap), now = Date.now()
  if (!Number.isFinite(start) || !Number.isFinite(end) || end <= start) return null
  if (now < start) return { pct: 0, label: 'Chưa bắt đầu' }
  if (now > end) return { pct: 100, label: 'Đã kết thúc' }
  return { pct: Math.round((now - start) / (end - start) * 100), label: 'Thời gian đã trôi qua' }
}

function Status({ period }) {
  return period.trangThai ? <StatusBadge status={period.trangThai} /> : <span className="period-reg">Đăng ký của bạn <StatusBadge status={period.registrationStatus} /></span>
}

export default function DashboardFeaturedPeriods({ periods, loading, error }) {
  if (loading) return <SkeletonCard lines={3} />
  if (error) return <EmptyState text="Chưa tải được danh sách đợt thực tập." detail="Vui lòng sử dụng nút Thử lại phía trên." />
  if (!periods?.length) return <EmptyState text="Chưa có đợt thực tập liên quan." detail="Đợt mở đăng ký và đợt bạn đã đăng ký sẽ xuất hiện tại đây." icon="calendar-event" />
  const [main, ...others] = periods.slice(0, 3)
  const title = period => period.tenDot || `${period.hocKy} · ${period.namHoc}`
  const progress = timeline(main)
  return <div className="period-layout">
    <article className="period-hero">
      <div className="period-hero-top">
        <span className="period-hero-tag"><Icon name="sparkles" size={14} />Đợt nổi bật</span>
        <Status period={main} />
      </div>
      <h3>{title(main)}</h3>
      {main.tenDot && main.tenDot !== `${main.hocKy} · ${main.namHoc}` && <p className="period-hero-sub">{main.hocKy} · {main.namHoc}</p>}
      <div className="period-hero-dates">
        <div><small>Bắt đầu</small><strong>{formatDate(main.ngayBatDauThucTap)}</strong></div>
        <Icon name="arrow-right" size={18} />
        <div><small>Kết thúc</small><strong>{formatDate(main.ngayKetThucThucTap)}</strong></div>
      </div>
      {progress && <div className="period-hero-bar" role="progressbar" aria-valuenow={progress.pct} aria-valuemin="0" aria-valuemax="100" aria-label="Thời gian thực tập">
        <div className="period-hero-track"><span style={{ width: `${progress.pct}%` }} /></div>
        <div className="period-hero-barlabel"><span>{progress.label}</span><strong>{progress.pct}%</strong></div>
      </div>}
      {(main.thoiGianMoDangKy || main.thoiGianDongDangKy) && <p className="period-hero-reg"><Icon name="clock" size={15} />Đăng ký: {main.thoiGianMoDangKy ? registrationText(main.thoiGianMoDangKy) : 'Chưa có dữ liệu'} – {main.thoiGianDongDangKy ? registrationText(main.thoiGianDongDangKy) : 'Chưa có dữ liệu'}</p>}
      <Link className="ui-btn ui-btn-gold" to="/student/internship-registration">Đến trang đăng ký<Icon name="arrow-right" size={17} /></Link>
    </article>
    {others.length > 0 && <div className="period-list">{others.map((period, index) => <article className={`period-card pc-${index % 3}`} key={period.id}>
      <header className="period-head"><span className="period-icon"><Icon name="calendar3" size={20} /></span><div><h3>{title(period)}</h3></div></header>
      <ul className="period-meta">
        <li><Icon name="calendar3" size={15} />{formatDate(period.ngayBatDauThucTap)} – {formatDate(period.ngayKetThucThucTap)}</li>
        {period.tenDoanhNghiep && <li><Icon name="buildings" size={15} />{period.tenDoanhNghiep}</li>}
      </ul>
      <footer className="period-foot"><Status period={period} /><Link className="ui-link" to="/student/internship-registration">Chi tiết<Icon name="arrow-right" size={15} /></Link></footer>
    </article>)}</div>}
  </div>
}
