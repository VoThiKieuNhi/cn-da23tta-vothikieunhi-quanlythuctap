import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import TvuLogo from '../../components/TvuLogo'
import { Icon } from '../../components/ui'
import campus from '../../assets/images/tvu-campus.jpg'
import '../../styles/landing.css'
import '../../styles/landing-plus.css'

const roles = [
  { role: 'SINH_VIEN', icon: 'mortarboard', title: 'Sinh viên', text: 'Đăng ký thực tập, cập nhật tiến độ, nộp báo cáo và xem kết quả đánh giá.', tone: 'student' },
  { role: 'GIANG_VIEN', icon: 'school', title: 'Giảng viên', text: 'Theo dõi sinh viên được phân công, nhận xét tiến độ, duyệt báo cáo và chấm điểm.', tone: 'lecturer' },
  { role: 'MENTOR', icon: 'buildings', title: 'Cán bộ doanh nghiệp', text: 'Xem sinh viên được giao, nhận xét công việc hằng tuần và gửi đánh giá thực tập.', tone: 'mentor' },
]
const steps = [
  { icon: 'calendar-check', title: 'Đăng ký & hoàn thiện hồ sơ', text: 'Lựa chọn doanh nghiệp phù hợp, chuẩn bị hồ sơ và đăng ký thực tập.' },
  { icon: 'clipboard-check', title: 'Xét duyệt & phân công', text: 'Xét duyệt hồ sơ, phân công giảng viên và cán bộ hướng dẫn doanh nghiệp.' },
  { icon: 'graph-up', title: 'Thực tập & phát triển', text: 'Cập nhật tiến độ, tích lũy kinh nghiệm và tiếp nhận góp ý từ người hướng dẫn.' },
  { icon: 'file-earmark-text', title: 'Hoàn thiện báo cáo', text: 'Nộp báo cáo thực tập, tiếp nhận nhận xét và hoàn thiện nội dung.' },
  { icon: 'award', title: 'Đánh giá & hoàn thành', text: 'Đánh giá kết quả thực tập và ghi nhận những thành quả đạt được.' },
]
const features = [
  { icon: 'clipboard-check', tone: 'blue', title: 'Đăng ký thực tập trực tuyến', text: 'Chọn đợt, doanh nghiệp và cán bộ hướng dẫn; theo dõi trạng thái duyệt ngay trên hệ thống.' },
  { icon: 'graph-up', tone: 'green', title: 'Theo dõi tiến độ hằng tuần', text: 'Sinh viên ghi nhật ký, giảng viên và doanh nghiệp nhận xét theo từng tuần thực tập.' },
  { icon: 'file-up', tone: 'orange', title: 'Nộp và duyệt báo cáo', text: 'Nộp báo cáo trực tuyến, nhận phản hồi hoặc yêu cầu chỉnh sửa rõ ràng, có lưu vết.' },
  { icon: 'award', tone: 'purple', title: 'Đánh giá nhiều chiều', text: 'Giảng viên và cán bộ doanh nghiệp cùng đánh giá; nhà trường công bố kết quả.' },
  { icon: 'folder2-open', tone: 'navy', title: 'Biểu mẫu và tài liệu', text: 'Tập trung biểu mẫu, hướng dẫn thủ tục để sinh viên tải về và sử dụng đúng chuẩn.' },
  { icon: 'bar-chart-line', tone: 'gold', title: 'Thống kê và xuất dữ liệu', text: 'Tổng hợp số liệu theo đợt, ngành, trạng thái và xuất báo cáo phục vụ quản lý.' },
]
const floaters = [
  { icon: 'clipboard-check', label: 'Đăng ký thực tập' },
  { icon: 'graph-up', label: 'Theo dõi tiến độ' },
  { icon: 'award', label: 'Nhận xét & đánh giá' },
]

export default function Landing() {
  const [showBackToTop, setShowBackToTop] = useState(false)
  const [navSolid, setNavSolid] = useState(false)
  useEffect(() => { const on = () => setNavSolid(window.scrollY > 60); on(); window.addEventListener('scroll', on, { passive: true }); return () => window.removeEventListener('scroll', on) }, [])
  const [contactOpen, setContactOpen] = useState(false)

  useEffect(() => {
    const updateScrollState = () => setShowBackToTop(window.scrollY > 240)
    updateScrollState()
    window.addEventListener('scroll', updateScrollState, { passive: true })
    return () => window.removeEventListener('scroll', updateScrollState)
  }, [])

  useEffect(() => {
    if (!contactOpen) return undefined
    const closeOnEscape = event => {
      if (event.key === 'Escape') setContactOpen(false)
    }
    window.addEventListener('keydown', closeOnEscape)
    return () => window.removeEventListener('keydown', closeOnEscape)
  }, [contactOpen])

  useEffect(() => {
    const revealItems = document.querySelectorAll('.landing .lp-reveal')
    if (!('IntersectionObserver' in window)) {
      revealItems.forEach(item => item.classList.add('is-visible'))
      return undefined
    }

    const observer = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (!entry.isIntersecting) return
        entry.target.classList.add('is-visible')
        observer.unobserve(entry.target)
      })
    }, { threshold: 0.12, rootMargin: '0px 0px -24px 0px' })

    revealItems.forEach(item => observer.observe(item))
    return () => observer.disconnect()
  }, [])

  return <div className="landing">
    <Link className="skip-link" to="/login">Đến phần đăng nhập</Link>
    <section className="lp-hero" aria-labelledby="lp-heading">
      <header className={`lp-topbar ${navSolid ? 'is-solid' : ''}`}>
        <Link to="/" className="lp-brand" aria-label="Đại học Trà Vinh — Hệ thống quản lý thực tập">
          <TvuLogo size={56} />
          <span><strong>Đại học Trà Vinh</strong><small>Hệ thống quản lý thực tập</small></span>
        </Link>
        <Link className="lp-topbar-link" to="/login"><Icon name="box-arrow-in-right" size={17} />Đăng nhập</Link>
      </header>
      <div className="lp-hero-inner">
        <div className="lp-copy">
          <p className="lp-slogan"><span aria-hidden="true" />Tri thức – Sáng tạo – Phát triển</p>
          <h1 id="lp-heading"><span>Kết nối tri thức</span> <span>Kiến tạo tương lai</span></h1>
          <p className="lp-lead">Nền tảng quản lý thực tập toàn diện, kết nối sinh viên, giảng viên và doanh nghiệp trên hành trình phát triển nghề nghiệp.</p>
          <div className="lp-cta">
            <Link className="ui-btn ui-btn-gold ui-btn-lg" to="/login">Đăng nhập hệ thống<Icon name="arrow-right" size={18} /></Link>
            <a className="ui-btn ui-btn-lg lp-btn-ghost" href="#quy-trinh">Tìm hiểu thêm</a>
          </div>
        </div>
        <div className="lp-floaters" aria-hidden="true">
          {floaters.map(({ icon, label }, index) => <div key={label} className="lp-floater" style={{ '--i': index }}><span><Icon name={icon} size={20} /></span>{label}</div>)}
        </div>
      </div>
    </section>

    <section id="dang-nhap" className="lp-roles" aria-labelledby="lp-roles-title">
      <h2 id="lp-roles-title" className="lp-roles-title">Đăng nhập hệ thống</h2>
      <div className="lp-role-grid">
        {roles.map(item => <Link key={item.role} to="/login" className={`lp-role lp-role-${item.tone}`}>
          <span className="lp-role-icon"><Icon name={item.icon} size={26} /></span>
          <strong>{item.title}</strong>
          <p>{item.text}</p>
          <span className="lp-role-go">Đăng nhập<Icon name="arrow-right" size={16} /></span>
        </Link>)}
      </div>
    </section>

    <section id="quy-trinh" className="lp-process" aria-labelledby="lp-process-title">
      <figure className="lp-campus">
        <a className="lp-campus-link lp-reveal" href="https://www.tvu.edu.vn/" target="_blank" rel="noopener noreferrer" aria-label="Khám phá Đại học Trà Vinh — mở trang web chính thức trong tab mới">
          <img src={campus} alt="Khuôn viên Đại học Trà Vinh" loading="lazy" width="1179" height="829" />
          <span className="lp-campus-overlay" aria-hidden="true" />
          <span className="lp-campus-action" aria-hidden="true">Khám phá Đại học Trà Vinh<Icon name="arrow-up-right" size={18} /></span>
        </a>
        <figcaption><TvuLogo size={40} /><span>Kiến tạo tương lai từ những trải nghiệm thực tiễn</span></figcaption>
      </figure>
      <div className="lp-process-body lp-reveal">
        <p className="lp-process-eyebrow">ĐỒNG HÀNH CÙNG SINH VIÊN</p>
        <h2 id="lp-process-title">Hành trình thực tập của sinh viên</h2>
        <p className="lp-process-lead">Từ bước chuẩn bị hồ sơ đến hoàn thành thực tập, mọi hoạt động được kết nối và quản lý trên một nền tảng thống nhất.</p>
        <ol className="lp-steps">
          {steps.map(({ icon, title, text }, index) => <li key={title} className="lp-reveal" tabIndex={0} style={{ '--lp-reveal-delay': `${index * 100}ms` }}>
            <span className="lp-step-icon" aria-hidden="true"><Icon name={icon} size={22} /></span>
            <strong>{title}</strong>
            <p>{text}</p>
          </li>)}
        </ol>
      </div>
    </section>

    <section className="lp-features" aria-labelledby="lp-features-title">
      <div className="lp-section-head lp-reveal">
        <p className="lp-process-eyebrow">CHỨC NĂNG NỔI BẬT</p>
        <h2 id="lp-features-title">Mọi công việc thực tập trên một nền tảng</h2>
        <p>Từ đăng ký đến đánh giá, mỗi vai trò đều có không gian làm việc riêng, dữ liệu thống nhất và minh bạch.</p>
      </div>
      <div className="lp-feature-grid">
        {features.map(({ icon, tone, title, text }, index) => <article key={title} className={`lp-feature lp-reveal lp-tone-${tone}`} style={{ '--lp-reveal-delay': `${(index % 3) * 90}ms` }}>
          <span className="lp-feature-icon"><Icon name={icon} size={24} /></span>
          <h3>{title}</h3>
          <p>{text}</p>
        </article>)}
      </div>
    </section>

    <section className="lp-cta-band lp-reveal" aria-labelledby="lp-cta-title">
      <div>
        <h2 id="lp-cta-title">Sẵn sàng bắt đầu hành trình thực tập?</h2>
        <p>Đăng nhập bằng tài khoản được nhà trường cấp để vào không gian làm việc của bạn.</p>
      </div>
      <Link className="ui-btn ui-btn-gold ui-btn-lg" to="/login">Đăng nhập hệ thống<Icon name="arrow-right" size={18} /></Link>
    </section>

    <footer className="lp-footer"><TvuLogo size={32} /><span>© Đại học Trà Vinh · Tri thức – Sáng tạo – Phát triển</span><Link className="lp-admin-login" to="/admin/login">Đăng nhập quản trị viên</Link></footer>

    <div className="lp-fab-stack" aria-label="Tiện ích trang chủ">
      {showBackToTop && <button type="button" className="lp-fab-button lp-fab-top" title="Về đầu trang" aria-label="Về đầu trang" onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}><Icon name="arrow-up" size={21} /></button>}
      <button type="button" className="lp-fab-button" title="Liên hệ hỗ trợ" aria-label="Liên hệ hỗ trợ" aria-expanded={contactOpen} aria-controls="lp-contact-panel" onClick={() => setContactOpen(open => !open)}><Icon name="phone" size={20} /></button>
      <section id="lp-contact-panel" className={`lp-contact-panel${contactOpen ? ' is-open' : ''}`} role="dialog" aria-label="Liên hệ hỗ trợ thực tập" aria-hidden={!contactOpen}>
        <header className="lp-contact-heading"><h2>Liên hệ hỗ trợ thực tập</h2><button type="button" className="lp-contact-close" aria-label="Đóng khung liên hệ" onClick={() => setContactOpen(false)}><Icon name="x-lg" size={18} /></button></header>
        <a className="lp-contact-row" href="tel:+842943855246"><Icon name="phone" size={19} /><span><small>Điện thoại</small>0294 3855 246 (nội bộ 135 hoặc 203)</span></a>
        <a className="lp-contact-row" href="mailto:ktcn@tvu.edu.vn"><Icon name="mail" size={19} /><span><small>Email</small>ktcn@tvu.edu.vn</span></a>
        <div className="lp-contact-row"><Icon name="map-pin" size={19} /><span><small>Địa chỉ</small>126 Nguyễn Thiện Thành, phường Hòa Thuận, tỉnh Vĩnh Long</span></div>
      </section>
    </div>
  </div>
}

