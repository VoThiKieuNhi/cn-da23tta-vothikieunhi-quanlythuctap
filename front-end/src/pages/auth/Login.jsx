import { useRef, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { isValidEmail } from '../../utils/validators'
import { dashboardPaths, login } from '../../services/authService'
import TvuLogo from '../../components/TvuLogo'
import { Button, Icon, Input } from '../../components/ui'
import campus from '../../assets/images/tvu-campus-aerial.jpg'
import '../../styles/auth.css'
import '../../styles/auth-plus.css'
import ForgotPasswordRequest from '../../components/ForgotPasswordRequest'

export default function Login({ admin = false }) {
  const navigate = useNavigate()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [remember, setRemember] = useState(false)
  const [loading, setLoading] = useState(false)
  const [errors, setErrors] = useState({})
  const [message, setMessage] = useState('')
  const submitting = useRef(false)
  const [capsOn, setCapsOn] = useState(false)
  const [forgotOpen, setForgotOpen] = useState(false)

  async function submit(event) {
    event.preventDefault()
    if (submitting.current) return
    const next = {}
    if (!email.trim()) next.email = 'Vui lòng nhập email.'
    else if (!isValidEmail(email)) next.email = 'Vui lòng nhập địa chỉ email hợp lệ.'
    if (!password) next.password = 'Vui lòng nhập mật khẩu.'
    setErrors(next)
    setMessage('')
    if (Object.keys(next).length) return

    submitting.current = true
    setLoading(true)
    try {
      const user = await login(email, password, remember, admin)
      navigate(dashboardPaths[user.vaiTro], { replace: true })
    } catch (error) {
      const status = error.response?.status
      setMessage(status === 401 ? 'Email hoặc mật khẩu không chính xác.'
        : status === 403 ? 'Tài khoản hiện không được phép đăng nhập.'
          : status === 400 ? 'Vui lòng kiểm tra lại địa chỉ email và mật khẩu.'
            : 'Không thể kết nối đến hệ thống. Vui lòng thử lại.')
    } finally {
      submitting.current = false
      setLoading(false)
    }
  }

  return <main className="auth">
    <aside className="auth-brand">
      <img className="auth-brand-bg" src={campus} alt="" aria-hidden="true" />
      <div className="auth-brand-shade" aria-hidden="true" />
      <div className="auth-brand-inner">
        <Link to="/" className="auth-brand-head" aria-label="Về trang chủ">
          <TvuLogo size={60} />
          <span><strong>Đại học Trà Vinh</strong><small>Hệ thống quản lý thực tập</small></span>
        </Link>
        <div className="auth-brand-copy">
          <p className="auth-slogan">Tri thức – Sáng tạo – Phát triển</p>
          <h2>Kiến tạo tương lai từ những trải nghiệm thực tiễn</h2>
          <p>Theo dõi toàn bộ hành trình thực tập — đăng ký, hướng dẫn, báo cáo và đánh giá — trên một nền tảng thống nhất.</p>
        </div>
        <div className="auth-brand-foot">
          <ul className="auth-features">
            {[['clipboard-check', 'Đăng ký trực tuyến', 'Chọn đợt, doanh nghiệp và cán bộ hướng dẫn'], ['graph-up', 'Theo dõi tiến độ', 'Nhật ký hằng tuần có nhận xét'], ['award', 'Báo cáo & đánh giá', 'Nộp báo cáo, nhận kết quả minh bạch']].map(([icon, title, text]) => <li key={title}><span><Icon name={icon} size={20} /></span><div><strong>{title}</strong><small>{text}</small></div></li>)}
          </ul>
          <ol className="auth-flow" aria-label="Quy trình thực tập">{['Đăng ký', 'Duyệt & phân công', 'Thực tập', 'Báo cáo', 'Đánh giá'].map(step => <li key={step}><i /><span>{step}</span></li>)}</ol>
        </div>
      </div>
    </aside>

    <section className="auth-form-side" aria-labelledby="auth-title">
      <span className="auth-orb auth-orb-a" aria-hidden="true" /><span className="auth-orb auth-orb-b" aria-hidden="true" /><span className="auth-dots" aria-hidden="true" />
      <div className="auth-card">
        <TvuLogo size={64} className="auth-mobile-logo" />
        {!admin && <Link to="/" className="auth-back"><Icon name="arrow-left" size={16} />Trang chủ</Link>}
        <div className="auth-card-emblem" aria-hidden="true"><Icon name="shield-check" size={25} strokeWidth={1.7} /></div>
        <h1 id="auth-title">{admin ? 'Đăng nhập quản trị' : 'Đăng nhập'}</h1>
        <p className="auth-sub">{admin ? 'Dành riêng cho tài khoản quản trị hệ thống.' : 'Chào mừng bạn quay lại! Vui lòng đăng nhập để tiếp tục.'}</p>
        <span className="auth-card-accent" aria-hidden="true" />

        <form onSubmit={submit} noValidate aria-busy={loading}>
          {message && <div className="auth-alert" role="alert"><Icon name="exclamation-circle" size={18} /><span>{message}</span></div>}

          <div className="auth-fields">
            <Input label="Email" icon="envelope" type="email" autoComplete="username" placeholder={admin ? 'Email quản trị' : 'Nhập địa chỉ email'}
              value={email} onChange={e => { setEmail(e.target.value); if (errors.email) setErrors(c => ({ ...c, email: '' })) }} disabled={loading} error={errors.email} />
            <Input label="Mật khẩu" icon="lock" type="password" autoComplete="current-password" placeholder="Nhập mật khẩu" hint={capsOn ? 'Caps Lock đang bật' : undefined} onKeyUp={e => setCapsOn(e.getModifierState?.('CapsLock') === true)} onBlur={() => setCapsOn(false)}
              value={password} onChange={e => { setPassword(e.target.value); if (errors.password) setErrors(c => ({ ...c, password: '' })) }} disabled={loading} error={errors.password} />
          </div>

          {!admin && <div className="login-options">
            <label className="auth-remember"><input className="form-check-input" type="checkbox" checked={remember} onChange={e => setRemember(e.target.checked)} disabled={loading} /><span>Ghi nhớ đăng nhập</span></label>
            <button type="button" className="forgot-password-link" onClick={() => setForgotOpen(true)}>Quên mật khẩu?</button>
          </div>}
          <Button type="submit" size="lg" block loading={loading} iconRight="arrow-right">{loading ? 'Đang đăng nhập…' : 'Đăng nhập'}</Button>
        </form>

        <ul className="auth-chips" aria-label="Chức năng chính">{[['clipboard-check', 'Đăng ký'], ['graph-up', 'Tiến độ'], ['file-earmark-text', 'Báo cáo'], ['award', 'Đánh giá']].map(([icon, label]) => <li key={label}><Icon name={icon} size={15} />{label}</li>)}</ul>

        {admin && <p className="auth-switch"><Link to="/login">Quay lại trang đăng nhập</Link></p>}
      </div>
      {forgotOpen && <ForgotPasswordRequest initialEmail={email} onClose={() => setForgotOpen(false)} />}
    </section>
  </main>
}
